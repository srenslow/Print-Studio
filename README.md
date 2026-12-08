# Renslow Print Studio

A small Mac app that replaces Photoshop's print dialog for the **Epson EcoTank ET-8550**. The app does the
color conversion itself (like Photoshop's "Photoshop Manages Colors") and sends the job with the right Epson
driver settings, so you pick a paper and print.

Forked from [kalinaworld/Print-Studio](https://github.com/kalinaworld/Print-Studio), which was built for the
Epson SC-P900.

## Features

- **Paper presets.** Each ICC profile is paired with an Epson media type. Epson's ET-8550 profiles are found
  automatically.
- **Sheets.** 4×6, 5×7, 8×10, 8.5×11, 11×14, 12×18 and 13×19, in portrait or landscape.
- **Paper feed.** Auto, Cassette 1, Cassette 2, Rear feeder, or Rear slot for thick fine art paper.
  The app remembers the feed for each paper.
- **Layouts.** Fit, Full bleed (borderless), Custom size with drag to resize, Half sheet, and optional crop marks.
- **Color.** Rendering intent, black point compensation, soft proofing, a warning for colors the paper can't
  print, and brightness, contrast and saturation sliders.
- **Quality.** Best or High, at 720 dpi, with the driver's own color management always off.
- **Preview PDF.** Shows exactly what would be sent, without using paper or ink.
- **Extras.** Photoshop script, multi-page PDF printing, print history with one-click reprint, and ink levels.

## Requirements

- macOS 13 or newer
- Xcode Command Line Tools: run `xcode-select --install` in Terminal. Full Xcode isn't needed.
- **Epson's ET-8550 driver, not AirPrint.** Download the macOS driver from Epson's support site. Then in
  System Settings → Printers & Scanners, add the printer and set **Use** to **"EPSON ET-8550 Series"**.
  AirPrint ignores the paper, quality and color settings, so the app won't print to an AirPrint printer.

## Install

```sh
git clone https://github.com/srenslow/Print-Studio.git
cd Print-Studio
./build.sh --open
```

The app installs to `~/Applications/Renslow Print Studio.app`. To open it later, use Spotlight
(Cmd-Space, type "Renslow").

## Add paper profiles

Put `.icc` files from paper makers (Hahnemühle, Moab, Red River, Canson…) in `~/Library/ColorSync/Profiles`,
then restart the app. In **Paper → Edit…**, check that each profile is paired with the media type the paper
maker recommends. You can also hide profiles you don't use there.

## Print

1. Open a photo: drag it onto the window, press Cmd-O, or send it from Photoshop (below).
2. Pick the **paper**, **sheet** and **feed**, then a **layout**.
3. Click **Preview PDF** to check it.
4. Load the paper. The arrow on the preview shows which edge goes in first.
   - Cassettes: print side down.
   - Rear feeder and rear slot: print side facing you.
5. Press **Print** (Cmd-P).

## From Photoshop

In Photoshop, choose File → Scripts → Browse… and pick `Photoshop/SendToPrintStudio.jsx`. It sends a flattened
copy of the open document to the app. To make it a menu item with a keyboard shortcut, copy the script into
Photoshop's `Presets/Scripts` folder.

## Good to know

- **Full bleed:** Epson enlarges borderless prints slightly, so a few millimeters are trimmed off each edge.
- **No borderless at 11×14 or 12×18:** Epson's driver only knows these as custom sizes.
- **Rear slot:** one sheet at a time, with a 20 mm bottom margin and no borderless.
- **Color check without paper:** run `python3 check_color_pipeline.py` to confirm colors reach the driver
  unchanged.

Every control and option is explained in the **[User Guide](docs/GUIDE.md)**, including recipes and troubleshooting.

## License

MIT, see [LICENSE](LICENSE). Original app by Noah Kalina; ET-8550 port by Skylar Renslow. Little CMS in
`Sources/CLcms2` keeps its own MIT license.
