import Foundation
import CoreGraphics

// MARK: - Epson ET-8550 driver constants (taken from the installed Epson driver's PPD)

struct MediaType: Identifiable, Hashable {
    let code: String
    let name: String
    var id: String { code }
}

enum Printer {
    static let model = "ET-8550"
    static let defaultQueue = "EPSON_ET_8550_Series"
    /// Text that identifies this printer's CUPS queue when the saved name is gone.
    static let queueMatch = "8550"

    /// EPIJ_Medi codes from the ET-8550 PPD, photo papers first.
    static let mediaTypes: [MediaType] = [
        MediaType(code: "13", name: "Epson Premium Glossy"),
        MediaType(code: "15", name: "Epson Premium Semigloss"),
        MediaType(code: "92", name: "Epson Ultra Glossy"),
        MediaType(code: "145", name: "Photo Paper Glossy"),
        MediaType(code: "53", name: "Velvet Fine Art Paper"),
        MediaType(code: "12", name: "Epson Matte"),
        MediaType(code: "2", name: "Epson Photo Quality Ink Jet"),
        MediaType(code: "159", name: "Thick paper 1 (0.8 mm)"),
        MediaType(code: "160", name: "Thick paper 2 (1.3 mm)"),
        MediaType(code: "0", name: "Plain paper"),
    ]

    static func mediaName(_ code: String) -> String {
        mediaTypes.first(where: { $0.code == code })?.name ?? "Media \(code)"
    }

    /// Pixels per inch the image is resampled to before color conversion.
    static let targetPPI: Double = 360

    /// Raster resolution sent to the driver. The PPD defaults to 360 dpi, which is too coarse for photos.
    static let resolution = "720x720dpi"

    /// Rear Paper Feed Slot pages keep a 20 mm margin at the bottom (from the PPD's ManuFeedBM20mm sizes).
    static let rearSlotBottomMargin: Double = 56.6

    /// Path to the Epson driver's PPD for a queue, if the queue uses it.
    static func queueUsesEpsonDriver(_ queue: String) -> Bool {
        let ppd = "/etc/cups/ppd/\(queue).ppd"
        guard let text = try? String(contentsOfFile: ppd, encoding: .isoLatin1) else { return false }
        return text.contains("*OpenUI *EPIJ_Medi")
    }
}

// MARK: - Paper feed

/// Where the sheet goes into the printer. Codes are EPIJ_FdSo values, except the rear slot,
/// which the driver selects through Page Setup (EPIJ_PSrc 76).
enum PaperFeed: String, CaseIterable, Identifiable {
    case auto, cassette1, cassette2, rearFeeder, rearSlot
    var id: String { rawValue }
    var label: String {
        switch self {
        case .auto: return "Auto"
        case .cassette1: return "Cassette 1"
        case .cassette2: return "Cassette 2"
        case .rearFeeder: return "Rear feeder"
        case .rearSlot: return "Rear slot"
        }
    }
    var note: String {
        switch self {
        case .auto: return "The printer picks the tray loaded with this size."
        case .cassette1: return "Front photo cassette. Print side down."
        case .cassette2: return "Front main cassette. Print side down."
        case .rearFeeder: return "Rear paper feeder. Print side facing you."
        case .rearSlot: return "One thick sheet at a time (up to 1.3 mm). No borderless, 20 mm bottom margin."
        }
    }
    var feedSource: String {
        switch self {
        case .auto: return "11"
        case .cassette1: return "2"
        case .cassette2: return "3"
        case .rearFeeder, .rearSlot: return "0"
        }
    }
}

// MARK: - Sheet sizes

struct SheetSize: Identifiable {
    let id: String
    let label: String
    let ppdName: String?    // PageSize value in the PPD; nil for sizes the driver only knows as custom
    let epijSize: String?   // EPIJ_Size value; nil for custom sizes
    let paperW: Double      // points, portrait
    let paperH: Double
    let margin: Double      // driver margin on every side, points
    var markScale: Double = 1   // crop mark size relative to the standard marks; smaller sheets get smaller marks
    var borderless = true       // the driver has a borderless (.NMgn) version of this size
    var rearSlot = true         // the driver allows the Rear Paper Feed Slot for this size

    /// PageSize option for lp.
    func pageSize(borderless bl: Bool, rearSlot rs: Bool) -> String {
        guard let name = ppdName else {
            return "Custom.\(Int(paperW.rounded()))x\(Int(paperH.rounded()))"
        }
        if bl { return name + ".NMgn" }
        if rs { return name + ".ManuFeedBM20mm" }
        return name
    }

    static let all: [SheetSize] = [
        SheetSize(id: "4x6", label: "4 × 6", ppdName: "EPKG", epijSize: "74",
                  paperW: 288, paperH: 432, margin: 8.4, markScale: 0.5, rearSlot: false),
        SheetSize(id: "5x7", label: "5 × 7", ppdName: "EPPhotoPaper2L", epijSize: "76",
                  paperW: 360, paperH: 504.4, margin: 8.4, markScale: 0.6, rearSlot: false),
        SheetSize(id: "8x10", label: "8 × 10", ppdName: "EP8x10in", epijSize: "29",
                  paperW: 576, paperH: 720, margin: 8.4, markScale: 0.75),
        SheetSize(id: "letter", label: "8.5 × 11", ppdName: "Letter", epijSize: "4",
                  paperW: 612, paperH: 792, margin: 8.4, markScale: 0.75),
        SheetSize(id: "11x14", label: "11 × 14", ppdName: nil, epijSize: nil,
                  paperW: 792, paperH: 1008, margin: 8.4, borderless: false),
        SheetSize(id: "12x18", label: "12 × 18", ppdName: nil, epijSize: nil,
                  paperW: 864, paperH: 1296, margin: 8.4, borderless: false),
        SheetSize(id: "13x19", label: "13 × 19", ppdName: "EP13x19", epijSize: "10",
                  paperW: 932.6, paperH: 1369.2, margin: 8.4),
    ]
}

// MARK: - Simple enums

enum LayoutMode: String, CaseIterable, Identifiable {
    case fit, bleed, custom, half
    var id: String { rawValue }
    var label: String {
        switch self {
        case .fit: return "Fit"
        case .bleed: return "Full bleed"
        case .custom: return "Custom"
        case .half: return "Half sheet"
        }
    }
}

enum PaperOrientation: String, CaseIterable, Identifiable {
    case auto, portrait, landscape
    var id: String { rawValue }
    var label: String {
        switch self {
        case .auto: return "Auto"
        case .portrait: return "Portrait"
        case .landscape: return "Landscape"
        }
    }
}

enum Intent: String, CaseIterable, Identifiable {
    case relative, perceptual, saturation, absolute
    var id: String { rawValue }
    var label: String {
        switch self {
        case .relative: return "Relative Colorimetric"
        case .perceptual: return "Perceptual"
        case .saturation: return "Saturation"
        case .absolute: return "Absolute Colorimetric"
        }
    }
    /// Little CMS intent codes.
    var cmsCode: Int {
        switch self {
        case .perceptual: return 0
        case .relative: return 1
        case .saturation: return 2
        case .absolute: return 3
        }
    }
}

enum HAlign: String, CaseIterable, Identifiable {
    case left, center, right
    var id: String { rawValue }
    var label: String {
        switch self {
        case .left: return "Left"
        case .center: return "Center"
        case .right: return "Right"
        }
    }
    var factor: Double {
        switch self {
        case .left: return 0
        case .center: return 0.5
        case .right: return 1
        }
    }
}

enum VAlign: String, CaseIterable, Identifiable {
    case top, middle, bottom
    var id: String { rawValue }
    var label: String {
        switch self {
        case .top: return "Top"
        case .middle: return "Middle"
        case .bottom: return "Bottom"
        }
    }
    /// Page coordinates have the origin at the bottom, so top is 1.
    var factor: Double {
        switch self {
        case .top: return 1
        case .middle: return 0.5
        case .bottom: return 0
        }
    }
}

enum HalfPosition: String, CaseIterable, Identifiable {
    case top, bottom, left, right
    var id: String { rawValue }
    var label: String {
        switch self {
        case .top: return "Top"
        case .bottom: return "Bottom"
        case .left: return "Left"
        case .right: return "Right"
        }
    }
}

// MARK: - Crop marks

enum CropMarks {
    static let baseOffset: Double = 4.5     // gap between the image corner and the mark, points
    static let baseLength: Double = 18      // length of each mark, points

    /// How far the marks reach out from the trim corner, points. `scale` comes from the sheet size.
    static func extent(scale: Double) -> Double { (baseOffset + baseLength) * scale }

    /// Eight short line segments, two at every corner of the image, outside the image.
    static func segments(for r: CGRect, scale: Double = 1) -> [(CGPoint, CGPoint)] {
        let o = CGFloat(baseOffset * scale)
        let l = CGFloat(baseLength * scale)
        var segs: [(CGPoint, CGPoint)] = []
        for (cx, dx) in [(r.minX, CGFloat(-1)), (r.maxX, CGFloat(1))] {
            for (cy, dy) in [(r.minY, CGFloat(-1)), (r.maxY, CGFloat(1))] {
                segs.append((CGPoint(x: cx + dx * o, y: cy), CGPoint(x: cx + dx * (o + l), y: cy)))
                segs.append((CGPoint(x: cx, y: cy + dy * o), CGPoint(x: cx, y: cy + dy * (o + l))))
            }
        }
        return segs
    }
}

// MARK: - Layout

struct LayoutResult {
    var canvasW: Double     // physical page sent to the printer (portrait), points
    var canvasH: Double
    var pageW: Double       // the page as you hold it (swapped when landscape)
    var pageH: Double
    var landscape: Bool
    var bleed: Bool
    var margin: Double
    var rect: CGRect        // where the image goes, in page coordinates, origin bottom-left
    var trim: CGRect        // the image plus its white border; crop marks sit at the corners of this
    var otherCell: CGRect?  // the free half in half-sheet mode
    var cropMarks: Bool
    var markScale: Double   // crop mark size for this sheet
}

enum LayoutEngine {
    /// Gap kept between the two prints in half-sheet mode, points.
    /// Largest white border around the photo, inches.
    static let maxBorderInches: Double = 0.5
    static let halfGap: Double = 36            // 0.5 in

    /// Gap between the two prints when crop marks are on: room for both prints' marks, never under 0.5 in.
    static func halfGapWithMarks(markScale: Double) -> Double {
        max(halfGap, 2 * CropMarks.extent(scale: markScale) + 12)
    }

    static func compute(sheet: SheetSize,
                        mode: LayoutMode,
                        orientation: PaperOrientation,
                        pixels: CGSize,
                        dpi: Double,
                        borderInches: Double,
                        customScale: Double,
                        hAlign: HAlign,
                        vAlign: VAlign,
                        half: HalfPosition,
                        cropMarks: Bool,
                        bottomMargin: Double = 0) -> LayoutResult {
        let pw = max(Double(pixels.width), 1)
        let ph = max(Double(pixels.height), 1)
        let aspect = pw / ph
        let useDPI = dpi > 1 ? dpi : 300

        let landscape: Bool
        switch orientation {
        case .auto: landscape = (mode == .half) ? false : (pw >= ph)
        case .portrait: landscape = false
        case .landscape: landscape = true
        }

        let bleed = (mode == .bleed)
        let marks = cropMarks && !bleed
        let markInset = marks ? CropMarks.extent(scale: sheet.markScale) : 0

        // The canvas is always the paper size. For borderless, the ET-8550 driver enlarges the page slightly
        // itself (the PPD's .NMgn sizes), so the photo just has to cover the sheet.
        let canvasW = sheet.paperW
        let canvasH = sheet.paperH
        let pageW = landscape ? canvasH : canvasW
        let pageH = landscape ? canvasW : canvasH

        // Printable area. The sheet is fed portrait, so the canvas bottom (where the rear slot needs its
        // 20 mm) is the page's left edge when the page is turned for landscape.
        let extra = bleed ? 0 : max(bottomMargin - sheet.margin, 0)
        func area(_ m: Double) -> CGRect {
            let left = m + (landscape ? extra : 0)
            let bottom = m + (landscape ? 0 : extra)
            return CGRect(x: left, y: bottom,
                          width: max(pageW - left - m, 1), height: max(pageH - bottom - m, 1))
        }

        var rect: CGRect
        var other: CGRect? = nil
        let b = bleed ? 0 : min(max(borderInches, 0), maxBorderInches) * 72   // white border around the photo, points

        switch mode {
        case .fit:
            let avail = area(sheet.margin + markInset + b)
            var w = Double(avail.width)
            var h = w / aspect
            if h > Double(avail.height) {
                h = Double(avail.height)
                w = h * aspect
            }
            rect = place(w, h, in: avail, hAlign: hAlign, vAlign: vAlign)

        case .bleed:
            var w = pageW
            var h = w / aspect
            if h < pageH {
                h = pageH
                w = h * aspect
            }
            rect = CGRect(x: (pageW - w) / 2, y: (pageH - h) / 2, width: w, height: h)

        case .custom:
            let w = pw / useDPI * 72 * max(customScale, 0.01)
            let h = ph / useDPI * 72 * max(customScale, 0.01)
            let avail = area(sheet.margin + markInset)
            let t = place(w + 2 * b, h + 2 * b, in: avail, hAlign: hAlign, vAlign: vAlign)
            rect = t.insetBy(dx: CGFloat(b), dy: CGFloat(b))

        case .half:
            let gap = marks ? halfGapWithMarks(markScale: sheet.markScale) : halfGap
            let box = area(sheet.margin + markInset)
            let cellH = max((Double(box.height) - gap) / 2, 1)
            let cellW = max((Double(box.width) - gap) / 2, 1)
            let cell: CGRect
            var ha = HAlign.center
            var va = VAlign.middle
            switch half {
            case .top:
                cell = CGRect(x: box.minX, y: box.maxY - cellH, width: box.width, height: cellH)
                other = CGRect(x: box.minX, y: box.minY, width: box.width, height: cellH)
                va = .top
            case .bottom:
                cell = CGRect(x: box.minX, y: box.minY, width: box.width, height: cellH)
                other = CGRect(x: box.minX, y: box.maxY - cellH, width: box.width, height: cellH)
                va = .bottom
            case .left:
                cell = CGRect(x: box.minX, y: box.minY, width: cellW, height: box.height)
                other = CGRect(x: box.maxX - cellW, y: box.minY, width: cellW, height: box.height)
                ha = .left
            case .right:
                cell = CGRect(x: box.maxX - cellW, y: box.minY, width: cellW, height: box.height)
                other = CGRect(x: box.minX, y: box.minY, width: cellW, height: box.height)
                ha = .right
            }
            let inner = cell.insetBy(dx: CGFloat(b), dy: CGFloat(b))
            var w = Double(inner.width)
            var h = w / aspect
            if h > Double(inner.height) {
                h = Double(inner.height)
                w = h * aspect
            }
            rect = place(w, h, in: inner, hAlign: ha, vAlign: va)
        }

        return LayoutResult(canvasW: canvasW, canvasH: canvasH, pageW: pageW, pageH: pageH,
                            landscape: landscape, bleed: bleed, margin: sheet.margin,
                            rect: rect, trim: rect.insetBy(dx: CGFloat(-b), dy: CGFloat(-b)),
                            otherCell: other, cropMarks: marks, markScale: sheet.markScale)
    }

    /// Puts a w x h box inside avail using the alignment. If the box is bigger than the space, it is centered.
    private static func place(_ w: Double, _ h: Double, in avail: CGRect,
                              hAlign: HAlign, vAlign: VAlign) -> CGRect {
        let slackX = Double(avail.width) - w
        let slackY = Double(avail.height) - h
        let x = slackX >= 0 ? Double(avail.minX) + slackX * hAlign.factor : Double(avail.minX) + slackX / 2
        let y = slackY >= 0 ? Double(avail.minY) + slackY * vAlign.factor : Double(avail.minY) + slackY / 2
        return CGRect(x: x, y: y, width: w, height: h)
    }
}

// MARK: - Papers

struct PaperPreset: Identifiable, Hashable {
    let id: String          // profile file name
    var name: String
    var url: URL
    var mediaCode: String
    var hidden: Bool
}

struct PaperOverride: Codable {
    var mediaCode: String?
    var hidden: Bool?
    var feed: String?        // PaperFeed raw value; where this paper is usually loaded
    var thickPaper: Bool?    // "Thick paper and envelopes": raises the head to avoid scuffs
    var highSpeed: Bool?     // bidirectional printing (driver default in this app: on)
}

enum PaperCatalog {
    static func displayName(for file: String) -> String {
        let base = (file as NSString).deletingPathExtension
        // Epson's own profiles, installed with the driver: "EPSON ET-8550 L8180 Series Premium Glossy"
        let epsonPrefix = "EPSON ET-8550 L8180 Series "
        if base.hasPrefix(epsonPrefix) {
            let rest = String(base.dropFirst(epsonPrefix.count))
            return rest == "Standard" ? "Plain paper (Epson)" : "Epson " + rest
        }
        if base.hasPrefix("RR ") {
            return "Red River " + String(base.dropFirst(3))
        }
        return base.replacingOccurrences(of: "_", with: " ")
    }

    static func splitCamel(_ s: String) -> String {
        var out = ""
        for (i, ch) in s.enumerated() {
            if i > 0, ch.isUppercase, let last = out.last, last != " ", last != "-" {
                out.append(" ")
            }
            out.append(ch)
        }
        return out
    }

    /// First guess at the Epson media type for a profile. Editable in the app.
    static func guessMedia(for file: String) -> String {
        let n = file.lowercased()
        if n.contains("ultra glossy") || n.contains("ultraglossy") { return "92" }
        if n.contains("premium glossy") || n.contains("premiumglossy") { return "13" }
        if n.contains("photo glossy") || n.contains("photo paper glossy") { return "145" }
        if n.contains("photo quality ink jet") { return "2" }
        if n.contains("standard") || n.contains("plain") { return "0" }
        // The ET-8550 driver has no luster setting; Epson pairs its luster paper with Premium Semigloss.
        if n.contains("luster") || n.contains("lustre") || n.contains("semigloss") || n.contains("semi-gloss")
            || n.contains("satin") || n.contains("pearl") || n.contains("baryta") { return "15" }
        if n.contains("velvet") || n.contains("rag") || n.contains("cotton") || n.contains("fine art")
            || n.contains("watercolor") { return "53" }
        if n.contains("matte") { return "12" }
        if n.contains("gloss") { return "13" }
        return "15"
    }

    static func guessHidden(for file: String) -> Bool {
        let n = file.lowercased()
        return n.contains("standard") || n.contains("canvas")
    }

    /// The paper picked when nothing else has been chosen yet.
    static let defaultProfile = "EPSON ET-8550 L8180 Series Premium Glossy.icc"

    static func build(overrides: [String: PaperOverride]) -> [PaperPreset] {
        var presets: [PaperPreset] = []
        for url in ProfileScanner.printerProfiles() {
            let file = url.lastPathComponent
            let o = overrides[file]
            presets.append(PaperPreset(
                id: file,
                name: displayName(for: file),
                url: url,
                mediaCode: o?.mediaCode ?? guessMedia(for: file),
                hidden: o?.hidden ?? guessHidden(for: file)
            ))
        }
        presets.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        return presets
    }
}

// MARK: - ICC profile discovery

enum ProfileScanner {
    static var folders: [URL] {
        [
            URL(fileURLWithPath: "/Library/ColorSync/Profiles"),
            FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/ColorSync/Profiles"),
            // Epson's ET-8550 profiles, installed with the driver
            URL(fileURLWithPath: "/Library/Printers/EPSON/InkjetPrinter2/ICCProfiles/EP2006PM1.profiles/Contents/Resources"),
        ]
    }

    static func printerProfiles() -> [URL] {
        var seen = Set<String>()
        var result: [URL] = []
        let fm = FileManager.default
        for folder in folders {
            guard let en = fm.enumerator(at: folder, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles]) else {
                continue
            }
            for case let url as URL in en {
                let ext = url.pathExtension.lowercased()
                guard ext == "icc" || ext == "icm" else { continue }
                let file = url.lastPathComponent
                if seen.contains(file) { continue }
                if isPrinterRGB(url) {
                    seen.insert(file)
                    result.append(url)
                }
            }
        }
        return result
    }

    /// True for output-class (printer) profiles with an RGB color space.
    static func isPrinterRGB(_ url: URL) -> Bool {
        guard let fh = try? FileHandle(forReadingFrom: url) else { return false }
        defer { try? fh.close() }
        guard let data = try? fh.read(upToCount: 128), data.count == 128 else { return false }
        let cls = String(data: data.subdata(in: 12..<16), encoding: .ascii)
        let space = String(data: data.subdata(in: 16..<20), encoding: .ascii)
        return cls == "prtr" && space == "RGB "
    }
}
