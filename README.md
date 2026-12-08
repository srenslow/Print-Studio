# Renslow Print Studio

A small Mac app that replaces Photoshop's print dialog for the Epson EcoTank ET-8550.
Forked from [kalinaworld/Print-Studio](https://github.com/kalinaworld/Print-Studio) (built for the SC-P900) and
adapted to the ET-8550's driver.

Only the controls you use: paper (profile + media type paired), sheet size, paper feed, orientation,
fit in margins / full bleed / custom size, rendering intent, black point compensation, copies.

Fixed on purpose: Color, Custom mode, 720 dpi raster, driver color management Off.
The app does the color conversion itself (Little CMS), the same way Photoshop Manages Colors does.

## Requirements

- macOS 13 or newer, and the Xcode Command Line Tools (`xcode-select --install`). Full Xcode is not needed.
- **Epson's own ET-8550 driver**, not AirPrint. Install the macOS driver from Epson's support site, then in
  System Settings > Printers & Scanners add the printer with Use: "EPSON ET-8550 Series". An AirPrint queue
  ignores every paper, quality and color setting, so the app refuses to print to one.
- ICC profiles. Epson's ET-8550 profiles come with the driver and are picked up automatically. Put any others
  (Canson, Hahnemühle, Red River…) in ~/Library/ColorSync/Profiles.

## Build and install

    cd Print-Studio
    ./build.sh --open

Installs to ~/Applications/Renslow Print Studio.app.

## From Photoshop

1. Photoshop: File > Scripts > Browse... and pick Photoshop/SendToPrintStudio.jsx (or copy it into
   Photoshop's Presets/Scripts folder so it shows up in File > Scripts, then give it a shortcut under
   Edit > Keyboard Shortcuts).
2. Run it. It saves a flattened copy of the open document (profile embedded) and opens Renslow Print Studio.

You can also drop a TIFF/JPEG/PNG on the window or press Cmd-O.

## Sheets and paper feed

Sheets: 4×6, 5×7, 8×10, 8.5×11, 11×14, 12×18, 13×19. 11×14 and 12×18 are not built into Epson's driver, so they are
sent as custom sizes, which have no borderless option.

Feed (remembered for each paper):
- Auto: the printer uses the tray loaded with that size.
- Cassette 1 / Cassette 2: the front cassettes. Print side down.
- Rear feeder: print side facing you.
- Rear slot: one thick sheet at a time (up to 1.3 mm). Keeps a 20 mm bottom margin, no borderless,
  and only 8×10, 8.5×11, 11×14, 12×18 and 13×19.

Full bleed uses the driver's borderless mode, which enlarges the page slightly, so a few millimeters are
trimmed off each edge (about 0.19 in on 13×19).

Quality: Best Quality or High Quality. Extras per paper: Thick paper (raises the print head) and High speed
(bidirectional, on by default).

## Layout options

- Fit / Full bleed / Custom / Half sheet (top, bottom, left or right, leaves the other half free, 0.5 in gap)
- Position buttons for Fit and Custom
- Crop marks (not available in Full bleed)

## Gamut warning and intent suggestion

- Under Color, "Show colors the paper can't print" paints the colors the chosen paper cannot reproduce magenta on the
  page preview, using the intent and black point setting you have selected. The line under the preview says how much
  of the photo that is.
- The app also checks every photo against the selected paper with Relative Colorimetric. When a lot of it is out of
  gamut it suggests Perceptual, but only if that paper's Perceptual table really renders those colors differently from
  Relative. If it doesn't, it says so instead of suggesting a switch that would change nothing. It also nudges you off
  Saturation and Absolute for photos, and off Perceptual when almost everything fits.
- The check runs on a reduced copy of the preview, so it is quick. It follows the Brightness slider.

## Brightness, contrast and saturation

Three sliders under Color, each -50 to +50, all applied to the print and the preview (and so to the soft proof).
Brightness lifts or darkens the midtones. Contrast adds (or removes) an S-curve. Brightness and contrast keep pure
black and white where they are, so nothing clips. Saturation scales color strength, +50 doubling it and -50 halving it.
They are saved with each print, so Print again restores them, and each photo starts at 0.

Under the gamut note, "Fit colors to paper" looks for the gentlest Saturation setting (never lower than -35) that
leaves 5% or less of the photo outside what the paper can print, then moves the slider there. It is a global change,
so for a photo with a few very vivid colors, easing just those in Photoshop will look better.

## Soft proof

Under Color, "Soft proof: show how it will print" shows the page preview as the chosen paper and intent will render
it. It runs the same photo-to-paper conversion the print uses, then shows those paper values on your screen, so it
follows the intent, black point compensation, brightness and paper you have selected.

"Simulate paper white and black" also keeps the paper's own white and black. Without it, paper white is shown as
screen white. With it, a matte paper looks flatter and slightly warmer, closer to the real print. A screen still can't
show everything about a print (surface, texture, light), so treat it as a guide and not a proof.

The gamut overlay works on top of the soft proof.

## Paper-free color check

    python3 check_color_pipeline.py

Pushes a patch chart through the app's color pipeline and the Epson driver's rasterizer (the last step, the
printer's own encoder, only runs inside a real print job), writes the result to a file instead of the printer,
and compares the colors. Uses no ink or paper. Report goes to color-check.txt.

## Test without wasting paper

"Preview PDF" renders exactly what would be sent and opens it in Preview. Nothing is printed.

## Files

- Sources/PrintStudio: the app (SwiftUI)
- Sources/CLcms2: Little CMS (MIT license) plus a small shim

## License

MIT, see [LICENSE](LICENSE). Little CMS in Sources/CLcms2 keeps its own MIT license (LICENSE-lcms2.txt).
Original app by Noah Kalina; ET-8550 port by Skylar Renslow.
