import Foundation
import AppKit
import CoreGraphics

enum PrintQuality: String, CaseIterable {
    case high, max
    var label: String { self == .max ? "Best Quality" : "High Quality" }
    var qual: String { self == .max ? "307" : "306" }   // EPIJ_Qual: Best Quality = 307, High Quality = 306
    var note: String { self == .max ? "Best · slowest, for final prints" : "High · faster, still photo quality" }
}

/// Printer-side settings that travel with a job (everything the driver needs besides the page).
struct DriverSettings {
    var feed: PaperFeed
    var thickPaper: Bool
    var highSpeed: Bool
    var quality: PrintQuality

    /// Bottom margin the layout must keep clear for this feed, points.
    var bottomMargin: Double { feed == .rearSlot ? Printer.rearSlotBottomMargin : 0 }

    /// Explains why this feed can't print this sheet, or nil when it can.
    func problem(sheet: SheetSize, borderless: Bool) -> String? {
        if feed == .rearSlot && !sheet.rearSlot {
            return "The rear slot can't take \(sheet.label) sheets. Pick another feed."
        }
        if borderless && feed == .rearSlot {
            return "Borderless isn't available from the rear slot. Pick another feed or layout."
        }
        if borderless && !sheet.borderless {
            return "The ET-8550 driver has no borderless \(sheet.label). Use Fit or Custom instead."
        }
        return nil
    }
}

struct PrintJob {
    let imageURL: URL
    let pixels: CGSize
    let layout: LayoutResult
    let sheet: SheetSize
    let paper: PaperPreset
    let intent: Intent
    let blackPoint: Bool
    let tagWithPaperProfile: Bool
    let queue: String
    let copies: Int
    let driver: DriverSettings
    let tone: Tone

    /// Runs the whole job. Returns a status message for the log.
    func run(dryRun: Bool) throws -> String {
        var lines: [String] = []

        let aspect = Double(pixels.width / max(pixels.height, 1))
        let wantW = Int((layout.rect.width / 72 * Printer.targetPPI).rounded())
        let tw = max(16, min(Int(pixels.width), wantW))
        let th = max(16, Int((Double(tw) / aspect).rounded()))
        if tw < wantW {
            lines.append("Source is smaller than \(Int(Printer.targetPPI)) ppi at this size, left at native resolution.")
        } else {
            lines.append("Resampled to \(tw) x \(th) px (\(Int(Printer.targetPPI)) ppi).")
        }

        let converted = try ColorPipeline.convert(url: imageURL,
                                                  targetW: tw, targetH: th,
                                                  paperProfile: paper.url,
                                                  intent: intent,
                                                  blackPoint: blackPoint,
                                                  tagWithPaperProfile: tagWithPaperProfile,
                                                  tone: tone)
        lines.append(contentsOf: converted.notes)
        var toneNotes: [String] = []
        if tone.brightness != 0 { toneNotes.append(String(format: "brightness %+d", Int(tone.brightness.rounded()))) }
        if tone.contrast != 0 { toneNotes.append(String(format: "contrast %+d", Int(tone.contrast.rounded()))) }
        if tone.saturation != 0 { toneNotes.append(String(format: "saturation %+d", Int(tone.saturation.rounded()))) }
        if !toneNotes.isEmpty { lines.append("Adjusted: " + toneNotes.joined(separator: ", ") + ".") }
        lines.append("Converted to \(paper.name), \(intent.label)\(blackPoint ? ", black point compensation" : "").")

        let pdf = try PDFWriter.write(image: converted.image, layout: layout, title: imageURL.displayName)

        if dryRun {
            DispatchQueue.main.async { NSWorkspace.shared.open(pdf) }
            lines.append("PDF opened in Preview (nothing was sent to the printer).")
            return lines.joined(separator: "\n")
        }

        let result = try Spooler.submit(pdf: pdf, queue: queue, sheet: sheet, bleed: layout.bleed,
                                        mediaCode: paper.mediaCode, copies: copies,
                                        driver: driver, title: imageURL.displayName)
        lines.append(result)
        return lines.joined(separator: "\n")
    }
}

enum PDFWriter {
    static func write(image: CGImage, layout: LayoutResult, title: String) throws -> URL {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent("RenslowPrintStudio", isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let stamp = Int(Date().timeIntervalSince1970)
        let safe = title.replacingOccurrences(of: "/", with: "-")
        let url = dir.appendingPathComponent("\(safe)-\(stamp).pdf")

        var box = CGRect(x: 0, y: 0, width: layout.canvasW, height: layout.canvasH)
        guard let ctx = CGContext(url as CFURL, mediaBox: &box, nil) else {
            throw PipelineError.failed("Could not create the PDF.")
        }
        ctx.beginPDFPage(nil)
        PDFWriter.drawPage(ctx: ctx, image: image, layout: layout)
        ctx.endPDFPage()
        ctx.closePDF()
        return url
    }

    /// Draws a converted image into an already-open PDF page context, applying the landscape rotation
    /// and crop marks. Called by both single-image and multi-page PDF paths.
    static func drawPage(ctx: CGContext, image: CGImage, layout: LayoutResult) {
        if layout.landscape {
            // The sheet is always fed portrait, so a landscape page is the portrait page turned 90 degrees.
            ctx.translateBy(x: CGFloat(layout.canvasW), y: 0)
            ctx.rotate(by: .pi / 2)
        }
        ctx.interpolationQuality = .high
        ctx.draw(image, in: layout.rect)

        if layout.cropMarks && !layout.bleed {
            // Stroke in the same color space as the image so the marks take the same path to the printer.
            if let cs = image.colorSpace, cs.model == .rgb {
                ctx.setStrokeColorSpace(cs)
                ctx.setStrokeColor([0, 0, 0, 1])
            } else {
                ctx.setStrokeColor(gray: 0, alpha: 1)
            }
            ctx.setLineWidth(0.5)
            for (a, b) in CropMarks.segments(for: layout.trim, scale: layout.markScale) {
                ctx.move(to: a)
                ctx.addLine(to: b)
            }
            ctx.strokePath()
        }
    }
}

enum Spooler {
    enum Preflight { case ok, offline(String), queued(Int) }

    /// Looks at the print queue (local only, never touches the USB link) before anything is sent.
    static func preflight(queue: String) -> Preflight {
        if !Printer.queueUsesEpsonDriver(queue) {
            return .offline("The print queue \"\(queue)\" isn't using Epson's ET-8550 driver (AirPrint ignores the paper, quality and color settings), so nothing was sent. In System Settings > Printers & Scanners, remove the printer and add it again with Use: \"EPSON ET-8550 Series\".")
        }
        let status = (InkReader.shell("/usr/bin/lpstat", ["-p", queue]) ?? "").lowercased()
        if status.contains("offline") || status.contains("disabled") || status.contains("paused") {
            return .offline("The printer looks offline or paused, so nothing was sent. Check that it is on and connected to the network (or USB), then try again.")
        }
        let jobs = (InkReader.shell("/usr/bin/lpstat", ["-o", queue]) ?? "")
            .split(separator: "\n").filter { !$0.isEmpty }.count
        return jobs > 0 ? .queued(jobs) : .ok
    }

    /// Finds the CUPS queue to print to. If the saved name no longer exists (for example after the
    /// printer was re-added over the network), falls back to a queue for this printer model, preferring
    /// one that uses the Epson driver.
    static func resolveQueue(_ preferred: String) -> String? {
        let out = InkReader.shell("/usr/bin/lpstat", ["-p"]) ?? ""
        var names: [String] = []
        for line in out.split(separator: "\n") {
            let parts = line.split(separator: " ", omittingEmptySubsequences: true)
            if parts.count >= 2, parts[0] == "printer" { names.append(String(parts[1])) }
        }
        if names.contains(preferred) { return preferred }
        let matches = names.filter { $0.lowercased().contains(Printer.queueMatch) }
        return matches.first(where: Printer.queueUsesEpsonDriver) ?? matches.first
    }

    /// Sends the PDF to CUPS with the ET-8550 driver options baked in.
    static func submit(pdf: URL, queue: String, sheet: SheetSize, bleed: Bool,
                       mediaCode: String, copies: Int,
                       driver: DriverSettings, title: String) throws -> String {
        if let problem = driver.problem(sheet: sheet, borderless: bleed) {
            throw PipelineError.failed(problem)
        }
        let rearSlot = driver.feed == .rearSlot
        // Page Setup: 2 = Standard, 3 = Borderless, 76 = Rear Paper Feed Slot
        let pageSetup = rearSlot ? "76" : (bleed ? "3" : "2")
        var options: [(String, String)] = [
            ("PageSize", sheet.pageSize(borderless: bleed, rearSlot: rearSlot)),
            ("EPIJ_PSrc", pageSetup),
            ("EPIJ_FdSo", driver.feed.feedSource),
            ("EPIJ_Medi", mediaCode),
            ("EPIJ_Ink_", "1"),                       // Color
            ("EPIJ_Mode", "3"),                       // Custom (not Automatic)
            ("EPIJ_CMat", "3"),                       // Off (No Color Adjustment)
            ("EPIJ_Qual", driver.quality.qual),
            ("Resolution", Printer.resolution),
            ("EPIJ_OPT_Bi_D", driver.highSpeed ? "1" : "0"),  // Bidirectional printing
            ("EPIJ_PGEx", driver.thickPaper ? "1" : "0"),     // Thick paper and envelopes
            ("print-scaling", "none"),
        ]
        if let size = sheet.epijSize { options.insert(("EPIJ_Size", size), at: 1) }

        var args = ["-d", queue, "-n", String(max(1, copies)), "-t", title]
        for (k, v) in options {
            args.append("-o")
            args.append("\(k)=\(v)")
        }
        args.append(pdf.path)

        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/usr/bin/lp")
        p.arguments = args
        let pipe = Pipe()
        p.standardOutput = pipe
        p.standardError = pipe
        try p.run()
        p.waitUntilExit()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        let text = (String(data: data, encoding: .utf8) ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        let cmd = "lp " + args.map { $0.contains(" ") ? "\"\($0)\"" : $0 }.joined(separator: " ")
        if p.terminationStatus != 0 {
            throw PipelineError.failed("lp failed: \(text)\n\(cmd)")
        }
        return "Sent to \(queue): \(text)\n\(cmd)"
    }
}
