# Renslow Print Studio: User Guide

Every screen, control and option, and when to use it. For installation, see the [README](../README.md).

**Contents**

1. [How the app works](#1-how-the-app-works)
2. [First-time setup](#2-first-time-setup)
3. [The window](#3-the-window)
4. [Paper](#4-paper)
5. [Sheet and orientation](#5-sheet-and-orientation)
6. [Paper feed](#6-paper-feed)
7. [Layout](#7-layout)
8. [Color](#8-color)
9. [Pages (multi-page PDFs)](#9-pages-multi-page-pdfs)
10. [Print](#10-print)
11. [Extras (this paper)](#11-extras-this-paper)
12. [Advanced](#12-advanced)
13. [The Printer tab](#13-the-printer-tab)
14. [Working from Photoshop](#14-working-from-photoshop)
15. [Recipes](#15-recipes)
16. [Troubleshooting](#16-troubleshooting)
17. [Reference](#17-reference)

---

## 1. How the app works

When you press Print, the app:

1. **Resizes** the photo to 360 pixels per inch at the size it will print. If the photo doesn't have that many
   pixels, it's left at its own resolution rather than enlarged, and the Log says so.
2. **Converts the colors** from the photo's embedded profile (for example Adobe RGB or sRGB) into the paper's
   ICC profile, using Little CMS, the same color engine many pro tools use. Your brightness, contrast and
   saturation adjustments are applied here too.
3. **Lays the page out** at the exact sheet size and writes it as a PDF.
4. **Sends the PDF to Epson's driver** with every setting the paper needs: media type, quality, paper feed,
   page size, 720 dpi, and the driver's own color management **turned off**, so the colors aren't converted
   a second time.

This is what Photoshop calls "Photoshop Manages Colors." The difference is that the app sets the Epson options
for you each time, so a print can't come out wrong because one checkbox in the print dialog was left on the
wrong setting.

---

## 2. First-time setup

### Use Epson's driver, not AirPrint

macOS often adds the ET-8550 with **AirPrint**, which ignores the paper type, quality and color settings.
The app checks for this and won't print to an AirPrint printer. To fix it:

1. Install the ET-8550 **macOS printer driver** from Epson's support site.
2. Open **System Settings → Printers & Scanners**, select the ET-8550, and click **Remove Printer**.
3. Click **Add Printer, Scanner or Fax…** and select the ET-8550.
4. Change **Use** to **EPSON ET-8550 Series**. If it isn't listed, choose **Select Software…** and search
   for 8550. Click **Add**.

### Add paper profiles

- Epson's profiles for its own papers come with the driver and appear automatically.
- For other papers, download the paper maker's ET-8550 profile and copy the `.icc` file into
  `~/Library/ColorSync/Profiles`. In Finder, press Shift-Cmd-G and paste that path. Then restart the app.
- Each profile download usually comes with instructions that name a **media type**. Write it down; you'll
  enter it in [Paper → Edit…](#editing-papers).

### Do a test print

Before printing on expensive paper, make a 4×6 on Epson Premium Glossy from Cassette 1. If it looks right, the
driver setup is working.

---

## 3. The window

### Tabs

The control at the top center switches between:

- **Print**: preview on the left, controls on the right. This is where you work.
- **Printer**: ink levels, print counts and print history. See [The Printer tab](#13-the-printer-tab).

### Toolbar

| Control | What it does |
|---|---|
| **New print** (pencil icon, Cmd-N) | Keeps the current print open as a tab in a strip above the preview and starts a blank one. Click a tab to switch back; click its × to close it. Useful for setting up several prints and sending them one after another. |
| **Theme menu** (moon or sun icon) | **Control Room** is a standard dark theme. **Safelight** is a dim red theme, easy on the eyes at night. **Auto** switches to Safelight at night. **Show Log** (Cmd-L) opens the log. |
| **Status pill** (top right) | Appears only while the printer is printing, has jobs waiting, or is offline. |

### Image info

At the top of the controls:

- **File name.**
- **Capture date**, read from the photo's metadata. It's selectable, so you can copy it to write on the back
  of the print. "No date" means the file doesn't have one.
- **Pixel size, resolution, and embedded color profile.** A photo with no color profile is treated as sRGB,
  and the Log notes it.

### Preview

- **White rectangle**: the sheet, at its true shape.
- **Gray dashed line**: the printable area, about 3 mm (0.12 in) in from each edge. Hidden for full bleed.
- **Arrow and "TOP: INTO PRINTER FIRST"**: the edge to feed in first. In landscape it points right, because
  the sheet still goes in portrait and the app turns the picture for you.
- **Blue dashed box**: the free half of the sheet, in Half sheet layout.
- **White corner squares**: drag handles for resizing, in Custom layout.
- **Summary line** below the preview: print size, resolution and layout in words.

### Opening files

- Drag a TIFF, JPEG, PNG or PDF onto the window, press Cmd-O, or use Photoshop
  ([Working from Photoshop](#14-working-from-photoshop)).
- PDFs need **Advanced → Multi-page PDF printing** turned on. If it's off, the preview offers an
  **Enable & import** button.

---

## 4. Paper

### Choosing a paper

The **Paper** menu lists one entry per ICC profile. The line below it shows the **printer media** paired with
that profile, which is the media type the driver receives.

Picking a paper also restores that paper's own [feed](#6-paper-feed) and [extras](#11-extras-this-paper), so
each paper keeps its own setup.

### Editing papers

Click **Edit…** to see every printer profile found in:

- `~/Library/ColorSync/Profiles`, your own profiles
- `/Library/ColorSync/Profiles`, profiles installed for all users
- Epson's ET-8550 profile folder inside the driver

For each profile:

- **Checkbox**: show or hide it in the Paper menu. Hiding doesn't delete anything. Plain-paper and canvas
  profiles start hidden.
- **Media type menu**: the setting the driver gets with this paper. **This matters as much as the profile.**
  The profile describes how the paper looks *with one particular media setting*, so always use the one the
  paper maker names.

The app guesses a media type from the profile's file name, such as "Rag" → Velvet Fine Art or "Luster" →
Premium Semigloss. Check each guess against the paper maker's instructions.

### Media types

| Media type | Black ink used | Typical papers |
|---|---|---|
| Epson Premium Glossy | Photo Black | Glossy photo papers |
| Epson Premium Semigloss | Photo Black | Semigloss, luster, satin and pearl papers, and glossy barytas |
| Epson Ultra Glossy | Photo Black | Very high gloss papers |
| Photo Paper Glossy | Photo Black | Epson's basic glossy paper |
| Velvet Fine Art Paper | Matte Black | Cotton rag and matte fine art papers (Hahnemühle Photo Rag, Canson Rag) |
| Epson Matte | Photo Black* | Matte photo papers, presentation matte |
| Epson Photo Quality Ink Jet | Photo Black* | Coated matte papers for proofs |
| Thick paper 1 (0.8 mm) / Thick paper 2 (1.3 mm) | — | Very heavy boards, usually from the rear slot |
| Plain paper | Matte Black | Copy paper, test layouts |

\* Which black Epson uses for these isn't documented. Go by the paper maker's instructions.

> **Don't print glossy or semigloss papers with a matte setting** (Velvet Fine Art, Matte). Matte Black ink
> stays on the surface of glossy papers and smears.

> The ET-8550's Mac driver has **no Luster setting**. Profiles made with Epson's "Ultra Premium Photo Paper
> Luster" setting (often marked "UPPPL" in the file name) are closest to **Premium Semigloss**, but colors may
> not match exactly. Check whether the paper maker publishes a Mac-specific profile.

---

## 5. Sheet and orientation

### Sheet

| Sheet | Borderless | Rear slot | Notes |
|---|---|---|---|
| 4 × 6 | ✓ | — | Cassette 1 |
| 5 × 7 | ✓ | — | Cassette 1 |
| 8 × 10 | ✓ | ✓ | |
| 8.5 × 11 | ✓ | ✓ | |
| 11 × 14 | — | ✓ | Sent as a custom size |
| 12 × 18 | — | ✓ | Sent as a custom size |
| 13 × 19 | ✓ | ✓ | The largest the ET-8550 takes |

Epson's driver has no built-in 11×14 or 12×18, so the app sends them as custom page sizes. The driver can't
print custom sizes borderless.

### Orientation

- **Auto**: landscape for photos wider than tall, portrait otherwise. Half sheet layout always uses portrait.
- **Portrait / Landscape**: forces one or the other.

Paper always goes into the printer the same way. In landscape the app turns the picture on the sheet for you.

---

## 6. Paper feed

**Feed** says which tray or slot the sheet comes from. The app remembers it **for each paper**, so a fine art
paper can live in the rear slot while glossy paper uses a cassette.

| Feed | Use it for | How to load |
|---|---|---|
| **Auto** | Most prints. The printer picks the tray you've told it holds this size, using the paper size it asks for on its screen when you load a cassette. | — |
| **Cassette 1** | 4×6 and 5×7 photo paper | Print side **down**, short edge toward the back |
| **Cassette 2** | Letter and other everyday sizes | Print side **down** |
| **Rear feeder** | Large sheets (11×14, 12×18, 13×19) and papers you don't want bent through a cassette | Print side **facing you** |
| **Rear slot** | One thick sheet at a time (heavy fine art, up to 1.3 mm), fed straight through | Print side **facing you**, one sheet |

**Rear slot limits:**

- Only 8×10, 8.5×11, 11×14, 12×18 and 13×19.
- **No borderless.**
- A **20 mm (0.79 in) bottom margin**. The layout keeps that strip clear automatically, so the photo sits a
  little higher on the sheet.

If the sheet, feed and layout can't go together, an orange note under **Feed** explains why, and Print won't
send anything until you change one of them.

---

## 7. Layout

### Layout modes

**Fit**
: The whole photo, as large as it fits inside the margins and any border. Nothing is cropped. Use the position
buttons to push it to one side.

**Full bleed**
: Borderless. The photo covers the whole sheet; if its shape differs from the sheet's, the extra is cropped
evenly from both ends.
- Epson **enlarges borderless prints slightly** so no white edge shows, which trims about 3–5 mm off each edge
  (about 0.19 in at 13×19). Keep important detail away from the edges.
- Not available at 11×14 or 12×18, or from the rear slot.
- Border and crop marks are turned off.

**Custom**
: You set the print size.
- **Scale**: 100% prints the photo at its own size, using the resolution saved in the file. A 3000-pixel-wide
  photo saved at 300 ppi prints 10 in wide.
- **W / H**: type a width or height and the other follows, keeping the proportions.
- **Drag a corner handle** on the preview to resize. It can't grow past the sheet.
- The position buttons decide which edge or corner stays fixed as it grows.

**Half sheet**
: Puts the photo on one half of the sheet and leaves the other half free, shown as the blue box.
- Choose **Top, Bottom, Left or Right**.
- The gap between halves is at least 0.5 in, and wider with crop marks so both prints' marks fit.
- To use the free half: print once, put the same sheet back in, choose the other half, and print again.

### Other layout controls

**Units**
: Inches or centimeters, for every length shown. Settings are kept the same whichever you choose.

**Border**
: A white border of 0 to 0.5 in around the photo, added on top of the printer's margin. In Fit the photo shrinks
to make room; in Custom the border is added outside the photo's size.

**Position** (Fit and Custom only)
: **Top / Middle / Bottom** and **Left / Center / Right**. For example, Top + Center leaves extra white space
below the photo, which is handy for writing a title or signing under it.

**Crop marks**
: Short black lines just outside each corner, showing where to trim. With a border, the marks sit at the
border's outer edge, so trimming there leaves a clean white border. Not available in Full bleed. On small
sheets the marks are drawn smaller.

---

## 8. Color

### Rendering intent

How colors the paper **can't** reproduce are handled. Colors it can reproduce come out the same either way
(except with Absolute).

| Intent | What it does | When to use |
|---|---|---|
| **Relative Colorimetric** (default) | Keeps every printable color exact and moves unprintable ones to the nearest color the paper can print. | Most photos. Gives the most accurate color. |
| **Perceptual** | Shifts all colors slightly to make room, so very saturated areas keep their detail instead of flattening. | Photos with lots of vivid color (sunsets, flowers, neon) on papers with a smaller color range, like matte. |
| **Saturation** | Pushes colors to be vivid rather than accurate. | Charts and graphics, not photos. |
| **Absolute Colorimetric** | Also imitates the white of the paper the photo was prepared for, by printing faint ink in the highlights. | Proofing for another paper or press. Not for finished prints. |

### Intent suggestions

The app checks each photo against the selected paper. When it has a suggestion, a note appears under the intent
menu:

- **On Relative, with a lot out of range** (2% or more of the photo, or 0.5% or more if those colors shift a
  lot): suggests Perceptual, but only if this paper's Perceptual setting really treats those colors
  differently. If it wouldn't change anything, the note says so instead.
- **On Perceptual, when almost everything fits** (under 0.5% out of range): suggests Relative, since
  Perceptual would shift colors for nothing.
- **On Saturation or Absolute**: suggests a photo intent.

The buttons in the note:

- **Use …** switches to the suggested intent.
- **Show where** turns on the out-of-range highlight.
- **Auto-fit** lowers Saturation just enough that 5% or less of the photo is out of range, but never below −35.
  A note says what it did. This changes the whole photo; for a photo with a few very vivid areas, it's usually
  better to tone down just those areas in Photoshop.

### Black point compensation

On by default. It makes the photo's deepest black match the darkest black the paper can print, so shadow detail
doesn't turn solid black. Leave it on for nearly everything. Turn it off only if a paper maker's instructions
say to, or when proofing with Absolute.

### Preview options

**Soft proof**
: Shows the preview as it will print on the chosen paper, with the chosen intent and adjustments, using the same
conversion as the real print. Saturated colors that fall outside the paper's range look duller, as they will
on paper.

**Simulate paper white and black** (appears with Soft proof)
: Also shows the paper's own white, which is a little darker and warmer than your screen, and its own black,
which is lighter than your screen's. Matte papers look noticeably flatter, which is accurate. Your eyes adapt
after a few seconds; compare the print and screen side by side in good light.

**Highlight colors it can't print**
: Paints colors outside the paper's range bright magenta on the preview. The line below the preview says what
share of the photo that is. It works with soft proof on as well.

A screen can't fully show paper texture, surface sheen or the light you view prints under. Treat the soft proof
as a guide, not a guarantee.

### Adjustments

Three sliders, each from −50 to +50:

- **Brightness**: lightens or darkens the midtones. Pure black and pure white don't move, so nothing is
  clipped.
- **Contrast**: +50 adds a stronger S-curve; negative values flatten it. Black and white also stay put.
- **Saturation**: +50 doubles color intensity, −50 halves it.

**Reset all** sets all three back to 0. Adjustments affect the print, the preview and the soft proof. They're
saved with each print, so **Print again** brings them back. A newly opened photo starts at 0.

Use these for small corrections specific to a paper, such as lifting shadows a little on matte paper. Do real
editing in Photoshop or Lightroom.

---

## 9. Pages (multi-page PDFs)

First turn on **Advanced → Multi-page PDF printing**, then open a PDF. A **Pages** section appears.

| Control | What it does |
|---|---|
| **‹ Page n of N ›** | Steps through pages in the preview |
| **Print pages** | Which pages to print. Empty or `all` means every page. Use commas for separate pages and dashes for ranges: `1-12, 15, 20-` prints 1 to 12, 15, and 20 to the end. |
| **All / Odd only / Even only** | Narrows the pages chosen above. For two-sided printing by hand, print Odd, flip the stack, then print Even. |
| **Last page first** | Prints in reverse order, so the stack comes out in reading order. |

Every page gets the same paper, sheet, layout and color settings.

**How PDFs are sent:**

- Pages are converted and sent **6 at a time**. The app keeps at most one batch waiting behind the one printing,
  so a long PDF never fills your disk.
- While it runs, the **Stop** button cancels everything not yet sent. Pages already sent finish printing.
- **Preview pages** opens only the **first 4** of your chosen pages, so it stays quick.

---

## 10. Print

**Copies**
: 1 to 20. Shown only for images; a PDF prints its selected pages once.

**Print** (Cmd-P)
: Converts the photo and sends it. The button shows **Sending…** and then **Sent to printer**. Before sending,
the app checks that:
- the printer uses Epson's driver, not AirPrint
- the printer isn't offline or paused
- no other job is waiting. If one is, nothing is sent and the Log says why; press **Print** again within
  **20 seconds** to send anyway. This stops an accidental double-click from printing two copies.
- the sheet, feed and layout work together

**Preview PDF** / **Preview pages**
: Makes the exact file that would be sent and opens it in Preview, without printing. Use it before any print on
expensive paper.

**Cancel all jobs**
: Clears every job in the ET-8550's queue, including jobs from other apps, and removes those prints from the
history, since they never finished.
- If a job is being sent to the printer at that moment, the app asks you to press it again within 20 seconds.
  Cancelling from the Mac mid-send can knock the printer offline, so the printer's own cancel button is safer.
- If the printer shows as offline afterward, switch it off and on, wait a minute, then print again.

**Quality**

| Setting | Use it for |
|---|---|
| **Best Quality** (default) | Final prints. Slowest, finest detail. |
| **High Quality** | Test prints and drafts. Noticeably faster, still photo quality. |

Both print at 720 dpi with the driver's own color management off.

**Status line**
: The latest message from the app, in plain words, appears at the bottom of the controls. Click it to open the
Log, which has the full detail, including the exact print command sent.

---

## 11. Extras (this paper)

Settings saved **with the selected paper**.

**Thick paper (raises the print head)**
: Lifts the print head so it can't rub thick or slightly curled sheets. Turn it on if heavy fine art paper
comes out with scuff marks or smudged edges. Off by default.

**High speed (prints both directions)**
: The head prints moving left and right, which is about twice as fast. Turning it off prints in one direction
only: slower, and sometimes slightly smoother in fine gradients. On by default.

---

## 12. Advanced

**Print queue**
: The printer's name in macOS, normally `EPSON_ET_8550_Series`. If the printer gets re-added under a different
name, the app finds it by itself and updates this field, preferring a version that uses Epson's driver.

**Tag PDF with paper profile (tested: leave off)**
: Testing showed that with this on, macOS converts the colors a second time on the way to the driver. **Leave it
off.** The paper-free color check (`python3 check_color_pipeline.py`) re-runs that test.

**Multi-page PDF printing**
: Lets you open and print PDFs. See [Pages](#9-pages-multi-page-pdfs).

**Load test chart**
: Opens an 8.5×11 chart with color patches, gray steps, smooth gradients and fine lines. Print it on each new
paper, and compare intents or settings side by side.

---

## 13. The Printer tab

### Ink

- A bar for each of the ET-8550's six inks: **Matte Black, Photo Black, Cyan, Yellow, Magenta, Gray**.
- **Refresh** reads the levels from the printer over the network.
- **Enter levels…** lets you type levels in by hand, if the printer can't be reached. Copy them from System
  Settings → Printers & Scanners → ET-8550 → Options & Supplies → Supply Levels.
- Once a few prints are logged, each ink shows how many prints it has been used for, how much was used, and a
  rough estimate of how many 13×19 prints are left.

### Printing

- **Prints**: total prints made from this app.
- **Last 30 days**: prints in the past month.
- **Paper used**: total area printed, in square feet.

Below these are counts **by paper**, **by sheet** and **by black ink**.

### Print history

Every print you send is saved in `~/Pictures/Renslow Print History`, with a copy of the file, a thumbnail and
every setting used. Each history entry has:

- **Print again**: opens that print with its exact settings (paper, sheet, layout, intent, adjustments, feed),
  ready to print.
- **Show in Finder**: opens the saved copy in Finder.
- **Remove**: for a job that never actually printed. It removes the entry from history and the counts, and
  moves its saved copy to the Trash.

**All prints** opens the full history in its own window, where you can search by title, paper or sheet.
**Open history folder** opens the folder in Finder.

---

## 14. Working from Photoshop

`Photoshop/SendToPrintStudio.jsx` sends the open document to the app in one step.

**Set it up once:**

1. In Photoshop, choose **File → Scripts → Browse…**, select `SendToPrintStudio.jsx`, and run it.
2. For a menu item, copy the script into Photoshop's `Presets/Scripts` folder and restart Photoshop. It then
   appears under **File → Scripts**.
3. To give it a shortcut, open **Edit → Keyboard Shortcuts**, then **File → Scripts → SendToPrintStudio**.

**What happens when you run it:**

- The app opens right away.
- Photoshop saves a flattened TIFF copy with its color profile embedded, and the app loads it automatically
  once the save finishes.
- Your Photoshop document isn't changed or saved.

Do your editing, sharpening and sizing in Photoshop. Do the paper, layout and printing in the app.

---

## 15. Recipes

### Borderless 4×6 snapshot

Paper: Epson Premium Glossy · Sheet: 4×6 · Feed: Cassette 1 (or Auto) · Layout: Full bleed · Intent: Relative ·
Quality: Best.

### 8×10 on 8.5×11 with crop marks

Sheet: 8.5×11 · Layout: Custom · W: 8 in (H follows) · Crop marks on · Position: Middle, Center. Trim at the
marks after printing.

### Fine art print on heavy rag paper

Paper: your Hahnemühle or Moab rag profile (media: Velvet Fine Art) · Sheet: 13×19 · Feed: Rear slot · Layout:
Fit with a 0.5 in Border · Extras: Thick paper on · Intent: Relative, then compare with Perceptual using Soft
proof · Black point compensation on · Quality: Best.

### Two 5×7s on one letter sheet

Sheet: 8.5×11 · Layout: Half sheet · Half: Top · Print. Put the same sheet back in the same way and open the
second photo. Half: Bottom · Print.

### Test a new paper before a big print

Load the paper's profile and check its media type in Edit… · Load test chart · Print at 8.5×11 with High
Quality · Let it dry for 15–30 minutes, then compare to the screen with Soft proof and Simulate paper white on.

---

## 16. Troubleshooting

| Problem | Fix |
|---|---|
| "Isn't using Epson's ET-8550 driver" | The printer was added with AirPrint. Re-add it with **Use: EPSON ET-8550 Series** ([setup](#use-epsons-driver-not-airprint)). |
| "No ET-8550 print queue found" | The printer isn't added in macOS. Add it in System Settings → Printers & Scanners. |
| "Looks offline or paused" | Turn the printer on and check its network connection. Resume it in System Settings if it's paused. |
| "Already in the print queue" | Another job is waiting. Press Print again within 20 seconds to send anyway, or use **Cancel all jobs**. |
| A paper doesn't appear | Make sure the `.icc` file is in `~/Library/ColorSync/Profiles` and restart the app. Check **Edit…** in case it's hidden. Only RGB printer profiles are listed. |
| Print is too dark or colors are off | Check the paper's **media type** in Edit… against the paper maker's instructions. Check that **Tag PDF** is off. Use Soft proof to compare. |
| Scuffs or smears on heavy paper | Turn on **Thick paper** in Extras. Use the rear slot for very thick sheets. |
| Smearing on glossy paper | It's paired with a matte media type. Switch to Premium Glossy or Premium Semigloss. |
| White edge on a borderless print | Check that the paper is loaded straight and the sheet size matches. |
| "Source is smaller than 360 ppi" in the Log | The photo has fewer pixels than ideal for that size. It still prints, but may look softer up close. Print smaller, or enlarge it in Photoshop first. |
| Photo sits higher on the sheet | You're using the rear slot, which needs a 20 mm bottom margin. |

---

## 17. Reference

| What | Value |
|---|---|
| Printable margin | 3 mm (0.12 in) on each side; 20 mm at the bottom from the rear slot |
| Print resolution | 360 ppi image, 720 dpi to the driver |
| Profiles searched | `~/Library/ColorSync/Profiles`, `/Library/ColorSync/Profiles`, Epson's ET-8550 profile folder |
| Print history | `~/Pictures/Renslow Print History` |
| Photoshop inbox | `~/Library/Application Support/RenslowPrintStudio/Inbox` |
| Paper-free color check | `python3 check_color_pipeline.py` writes `color-check.txt` |
| Keyboard shortcuts | Cmd-O open · Cmd-N new print · Cmd-P print · Cmd-L log |
