# Changelog

## Release 1.3.1, 2026-12-30: the glass keeps its size on 1080p and 1440p screens

**What to expect on upgrading.** On a 1080p or 1440p output the tube face is now smaller, exactly as large on the screen as it is at 2160p (70 % of the width, 93 % of the height, centred). Before, it filled the whole height of the screen at those resolutions. Nothing changes at 2160p: the picture is pixel-identical to Release 1.3.

### Fixes

* **Glass size at 1080p and 1440p.** The face was a fixed 2016 rows that was only shrunk until it touched the edge of the screen. At 2160p that leaves a margin (93 % of the height); at 1080p and 1440p it left none (100 %), so the glass looked too large. The face is now scaled with the output: 1344 x 1008 at 1080p, 1792 x 1344 at 1440p, 2688 x 2016 at 2160p. The TV does not change size with the output resolution, so the glass takes the same share of it at every resolution. Measured on the bench (all four presets, and the rotated tube): the same picture and the same light on the glass at 1080p and 2160p (mean light within 0.1 %).
* **One face rule in every pass.** The mask-grain pass kept its own copy of the face-size rule. With `VCRT_MPXMIN` above 0 (no preset sets it) it laid the grain on a face 7 % different from the one drawn at 1080p. Both now use the same rule; with the shipped settings the picture is unchanged.

## Release 1.3, 2026-12-29: the signal drives the picture (pixel clock, width coil, readout)

**What to expect on upgrading.** With the new pixel clock on Auto (the default), a picture is drawn as wide as its board's clock makes it, as on a real monitor. A 256-pixel arcade board on a 6.00 MHz clock now sits narrower on the face with bars at the sides, and a long picture is cropped at the glass. Set `VCRT_BOARD_CLK` to 0 (Off) for the Release 1.2 behaviour, where every picture fills the face. Also: `VCRT_SUBPX` now defaults to 1 (RGB); on an LG WOLED set it to 3. Settings you saved with a core, content or game preset keep the values they were saved with.

### New

* **Pixel clock (`VCRT_BOARD_CLK`, Auto by default).** A CRT has no aspect flag. What it draws comes from the timing of the signal and the beam that draws it, and the chain now models that in three ways.
  * *Where the raster is drawn in space.* Width on the glass = source pixels / (pixel clock x the monitor's video window), so a faster clock gives a narrower picture, a slower clock a wider one, and a picture longer than the window is cropped, not squeezed. Height follows the line count.
  * *How fast each line is drawn.* The beam crosses the face in the monitor's video window (about 50 us on the arcade monitors, 48.7 us on the Sony). That sweep speed belongs to the monitor and does not change with the clock; light per area follows the width coil only.
  * *How a CRT blurs.* The video amplifier's bandwidth and the beam spot are lengths on the glass. They do not change with the clock; in source pixels they scale with it. A narrowed raster matches the same picture padded with black on the bench.
  * *Where the clock comes from.* Auto looks it up from the frame size and the refresh rate the core reports. Arcade boards: MAME and FBNeo timing data, with hardware sources for Cave, Metro, Williams and Neo Geo boards. Sony preset: the home-console rules (NES, SNES, Master System, Mega Drive NTSC and PAL, PlayStation, Saturn NTSC / PAL / hi-res, PC Engine, Nintendo 64 NTSC and PAL, Neo Geo CD). No match means the picture fills the face; a clock is never guessed. 0 = Off, 2 = Manual (three digit lists: 6.14 MHz is 6 / 1 / 4).
* **Signal readout (`FPS_READOUT`).** A display-only box in the top-left corner: R refresh, H hum beat, A actual rate, **P pixel clock in use, S width-coil position, V source pixels across the glass**. P, S and V are new. Off by default. Menu section `[ VCRT INPUT SIGNAL ]` is new, at the top of the shader menu; it holds the readout, the clock, refresh rate, mains hum, line rate, interlace and overscan controls.
* **Width coil on the Sony, and coil travel from the manuals.** The H size coil is one fixed setting (`GEO_HSIZE`), as on a real set; it does not follow the game. Its upward travel (`GEO_HSLIM`) comes from the service manuals: Astro and Aero 3.85 %, Blast 1.89 %, Sony 3.85 % (the MS9-29 and Sony manuals give no figure, so they reuse the Nanao one). The Sony coil is the CXA2025AS HSIZ register.
* **Panel layout test card (`VCRT_SUBPX_CAL`).** Boxes and Dots cards for finding your panel's sub-pixel layout. Off by default.

### Enhancements

* **Sony: one overscan zoom on both axes.** The visible window is the same fraction of the raster horizontally and vertically (`VCRT_WINDOW_LINES`, 224 of 240 by default), as on a TV. The readout row V counts the source pixels that fit across the glass.
* **Stray light re-grounded in sourced mechanisms.** Glass veil `VCRT_VEILP` 0.66 to 0.98 % (Astro, Aero, Sony) and 1.347 to 2.00 % (Blast): the glass Monte Carlo now uses the sourced reflectance of a stripe / slot screen (0.43, US 5,760,540) instead of an assumed 0.5. The long-range tail drops from 0.49 % to 0.03 % (calculated funnel and shield return). Judged at the glass by the author against the previous build.
* **Sony aperture grille halation.** The electron rebound share of the grille is now equal to the slot-mask share. The Sony's halation test reading rises from 1.45 / 1.70 % to 2.39 / 2.76 % (with the stray-light change above), inside the 1.9 to 5.2 % band measured on aperture-grille monitors (NIDL, IEC halation test).
* **Vertical spot growth above the anchor current** uses the sourced exponent 0.08 (shadow-mask measurement, slope 0.075 to 0.08); below the anchor the glass-calibrated law is kept. Sony, Astro and Aero (Blast already used 0.08). Effect on the bench (Astro): the valleys between lines are deeper at high levels, so a small white window reads 3.6 % lower (about 134 nit, was 139.3) and valley / peak at code 192 falls 8.6 %; flat fields are unchanged within 0.1 %.
* **Defaults.** `VCRT_SUBPX` 3 to 1 (ordinary RGB panel). `MAINS_SEL` 1 (50 Hz) to 0 (Auto: the hum follows the refresh rate). Set `MAINS_SEL` 1 on 50 Hz mains if you want 60 Hz content to beat against it.
* **Menu labels** now say what they are: "Line rate" (was Chassis Sync), "Refresh rate Hz" (was Field rate), "Overscan: visible lines of 240", and the readout rows. Parameter names, ranges and presets are unchanged, so saved overrides keep working.

### Fixes

* **Raster-end edge smear.** The first and last source columns were repeated at the left and right ends of the picture (worst at the top and bottom, and with a narrowed raster) because the end of the line was cut straight while the picture bows with the tube. The end of the line now follows the tube geometry.
* **H size no longer widens the focus spot.** The spot is a fixed length on the glass; pulling H size out used to make it proportionally wider. The amplifier blur still grows with the picture, as on a real chassis.
* **Edge brightening removed.** Two unsourced terms brightened the picture toward its edges (about +1.1 % at the sides, +1.8 % in the corners). No CRT mechanism does that, so corners and edges are now 1 to 2 % dimmer; the centre is unchanged. The centre-to-corner fall stays inside the sourced 20 to 30 %.
* **Eizo MS-2931 (Blast) video windows** now come from one table, the service manual timing charts (49.17 / 30.69 / 25.92 us). Different passes had used different values (up to 8 % apart at 31 kHz).

### How it was checked

* Static gate: 32 shaders, 0 failures (no relaxed precision, allowed formats only). The Release 1.2 compatibility fixes (NVIDIA Vulkan, R32G32 format) are unchanged.
* Half-precision emulation render against the normal render: maximum difference 0 on all four presets.
* Pixel-clock regression, 34 frame / refresh combinations, before and after the Nintendo 64 PAL rule: the 31 that must not change are identical; the 2 that must change do.
* Clock readouts read on the author's rig (Batocera v44, RetroArch 1.22.2, Vulkan, WOLED), Sony preset: Mega Drive 6.71 / 5.37 MHz, NES 5.37, PlayStation 5.37 / 6.71 / 7.67 / 10.73 / 13.42, Saturn NTSC 6.71 and PAL 7.11, PC Engine 7.16, Nintendo 64 NTSC 12.16 and PAL 12.41; each equals the model value.
* The look has been judged at the glass by the author on one display only; everything else above is bench-verified, not glass-verified.

### Known limits

* **PC Engine, core-padded 320-pixel screens.** The core pads narrower screens out to 320 pixels in its 7.16 MHz mode, and a PlayStation 320-pixel mode on the same frame size and refresh rate takes 6.71 MHz. Nothing in the signal tells them apart, so such a PC Engine screen is drawn about 6.7 % too wide. Setting the core's horizontal overscan to Off gives a 343-pixel frame and the correct clock (checked on one game).
* **Nintendo 64.** The clock follows the console's video interface timing (NTSC 12.17 MHz, PAL 12.41 MHz at 640 pixels, whatever the framebuffer width). The resulting widths are model values, not compared with footage of a real N64 on a CRT.
* **Coil travel.** The MS9-29 and Sony manuals publish no travel figure; 3.85 % is the Nanao MS-2932 value reused. Real cabinets differ by operator.
* **Sony window.** The 224-line window is a calibration; no measured KV-32XBR48 figure exists, so Mega Drive, SNES and PC Engine pictures show thin side bars (about 1 % per side) and Neo Geo CD art loses a few pixels per side.
* Earlier limits (tube primaries, white point, performance, integer scale) are unchanged; see the README.

## Release 1.2, 2026-12-20: two compatibility fixes (picture on AMD / Mesa unchanged)

* **NVIDIA Vulkan (Windows): green circle fixed.** On NVIDIA's Vulkan driver the picture was normal inside a sharp circle and green only outside it, with coarse scanlines, in all four presets. Cause: 19 shaders (the electron-line passes, cathode emission and chroma lock) declared `precision mediump float;`. Vulkan treats that as permission for 16-bit arithmetic, and NVIDIA's driver uses it. The convergence maths squares distances in millimetres, which overflows a 16-bit float (maximum 65504), producing NaN in red and blue while green, the reference gun, survived. The shaders now declare `precision highp float;` (full 32-bit). AMD / Mesa drivers and OpenGL (glcore) always ran these in 32-bit, which is why they were never affected.
* **RetroArch development builds: `Failed to find format "R32G32_SFLOAT"` fixed.** Some development (nightly) builds from late 2026 reject that format name. The two passes that used it (`vcrt_abl_sums_b`, `vcrt_abl_sums_c`) now use `R32G32B32A32_SFLOAT`, which every RetroArch version accepts.
* Verified on the bench: the picture is bit-identical to Release 1.1 on all four presets (maximum difference 0). The NVIDIA fault was reproduced on the bench with a layer that emulates half-precision execution of relaxed-precision values; the old shaders show the circle, the new ones are identical to the normal render.
* `docs/INSTALL.md`: troubleshooting entries for both faults and for colour fringes in a normal (non-Game) TV picture mode.

## Release 1.1, 2026-12-19: video setting correction (shaders unchanged)

* Every shader, preset and texture is byte-identical to Release 1 (build 267).
* Recommended Aspect ratio is now **4/3** (was Full). It keeps the tube the same size on every core, and on Batocera it keeps the bezel (Full removes it).
* `README.txt` in the zip, `README.md` and `docs/INSTALL.md` updated to match, with a Batocera bezel troubleshooting entry.

## Release 1 (build 267), 2026-12-18: first public release of the VCRT chain

A complete rebuild. This replaces the earlier LUT-based v32 to v35 presets, which are gone from the repository.

**What the release contains**
* Four presets: Astro (Nanao MS9-29, 15 kHz), Aero (MS9-29 at 24 kHz), Blast (Eizo MS-2931, tri-sync), Sony (KV-32XBR48 aperture grille).
* A 23-pass physics chain, see the README for the stages.
* 75 controls in 11 menu sections, all documented in `docs/PARAMETERS.md`.

**Licence:** GPL-2.0-or-later. Every shader and preset carries a licence header (comments only; the picture is bit-identical), and the release zip includes the LICENSE file.

**Last changes before release (builds 265 to 267)**
* Build 267: the parameter menu is reordered into logical sections (Chassis, Tone / Video, White Balance, Signal, Beam, Geometry / Convergence, Deflection Board, Mask, Mask on Glass, Your Display, Designer). The mains hum has an Auto setting (follows the field rate); the default is unchanged at 50 Hz. The saturation-scale label no longer says "1.06 Stock". The picture is bit-identical to build 266.
* Build 266: the raster ends where the scan ends. With H or V size pulled in, the strip the raster no longer covers is now black on both sides. (It used to smear the edge pixels across it on one side.)
* Build 265: a chroma gain (colour knob) on the signal before the gun law; Sony defaults to 1.10.

**Main steps of the chain's development (build numbers)**
* 135: deflection board pots (size, position, linearity, trapezoid, parallelogram, pincushion, tilt).
* 139: the beam limiter as the chassis circuit (video gain falls with the mean beam current).
* 141: multi-field power-law phosphor afterglow.
* 168 to 171: faceplate geometry as the viewer sees a recessed face (curvature, corner relief, TATE).
* 193 to 195: mains hum phase from the real scan timing; EHT sag per scan line; every time constant on the content's field rate.
* 196: the beam spot is a fixed size on the glass under raster zoom.
* 202: Sony ABL sense-node time constant from the service data.
* 215: mask colour by panel class (white sub-pixel panels).
* 238 to 241: balanced sub-pixel drive and the mask depth tied to the resolution.
* 250: the visible window (consumer overscan).
