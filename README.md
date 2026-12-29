# VCRT: a physics-based CRT shader chain for RetroArch

**The Analog Absolute.** A 23-pass Slang shader chain that models a cathode-ray tube from the signal to the glass: the video amplifier and its beam limiter, the electron gun, the beam spot, the high-tension supply, the phosphors and their afterglow, the shadow mask or aperture grille, the faceplate and the room hum. It is built to run on a 4K panel, SDR, and to be judged at the glass against the real monitors.

Built by Oldpainless, with Claude (Anthropic), Grok (xAI) and Gemini (Google). Copyright stays with the author (see Licence).

## The four presets

| Preset | Tube it models | Mask | Scan | Notes |
|---|---|---|---|---|
| `VCRT_Astro_City_MS9-29_AUTO_Physics` | Nanao MS9-29 (Sega Astro City cabinets) | slot mask, 0.72 mm triad | 15 kHz, auto-detects | the reference preset; arcade fill, 0 % overscan |
| `VCRT_Aero_City_MS9-29_24kHz_Physics` | the same tube driven at 24 kHz | slot mask | 24 kHz | for 24 kHz arcade boards |
| `VCRT_Blast_City_MS2931_AUTO_Physics` | Eizo (Nanao) MS-2931, tri-sync | slot mask, 0.80 mm | 15 / 24 / 31 kHz, auto | for high-resolution arcade and console content |
| `VCRT_Sony_KV-32XBR48_Physics` | Sony KV-32XBR48 (Trinitron TV) | aperture grille, 0.93 mm | 15 kHz | consumer set: 224 visible lines (overscan), colour knob 1.10 |

## Install in one minute

1. Unzip the release into your RetroArch or Batocera folder so that `shaders/VCRT/` lands inside your `shaders` folder.
2. Start a game, open the RetroArch menu: **Quick Menu > Shaders > Load Shader Preset**, open `VCRT`, pick a preset.
3. Set the video aspect to **4/3** (Batocera and RetroArch: a fixed 4:3 viewport, keeps the bezel), with integer scaling **Off**, SDR, 3840x2160.

Full steps for RetroArch and Batocera, and the recommended settings, are in [docs/INSTALL.md](docs/INSTALL.md). Every setting is explained in [docs/PARAMETERS.md](docs/PARAMETERS.md).

## What is modelled

The chain follows the path through a real set, from the signal to the viewer's eye:

1. **Signal and scan timing**: line count, 15 / 24 / 31 kHz class, interlace, refresh rate from the core, and the board's pixel clock, which sets where the raster is drawn (width = pixels / (clock x the monitor's video window)), with the width coil that sizes it.
2. **Chassis colour board**: contrast, sub-contrast, per-colour gain and cut-off, brightness (M51387P-class preamp pots), chroma gain, factory white point, and the automatic beam limiter (the chassis circuit that pulls the video gain down as the tube draws more current).
3. **Cathode and gun law**: drive in volts, cut-off and G2, then the single gun law (light = drive^2.5).
4. **Electron beam**: spot size (focus), spot growth with beam current, horizontal bandwidth, line pitch, the anode (EHT) sag line by line, scan geometry (size, position, linearity, trapezoid, parallelogram, pincushion, tilt), the raster edge, and the convergence error (where the three beams land).
5. **Shadow mask or aperture grille**: the beam passes the mask or grille: slot / wire pitch in millimetres, pitch growth toward the edges of the curved glass, and the halo of electrons backscattered from the mask.
6. **Phosphor**: colour and saturation of the phosphors and their power-law afterglow over several fields.
7. **Glass faceplate**: the light leaves through the glass: stray light in the faceplate (veil), faceplate curvature, corner radius.
8. **Your panel**: the mask lattice is drawn on the real sub-pixels of your display (RGB, BGR, and the four white-sub-pixel layouts of LG WOLED panels). This is why the shader draws the mask last: it has to land on your panel's pixels, although physically the mask sits before the phosphor and the glass.
9. **Environment**: mains-frequency hum and ripple, which sway the beam and beat against the field rate.

## How it was checked

All numbers below were measured in a test harness that renders the chain frame by frame (3840x2160, single 15 % white window for the white level, mean of per-pixel light). They are bench numbers; the author judges the look at the glass. Release 1.3 re-measured only the two rows that moved (white level and scanline modulation, Astro, 1.2 against 1.3 on the same frames): the sourced spot-growth exponent above the anchor current (see the changelog) makes the valleys between lines deeper at high levels, so a small white window reads 3.6 % lower and valley / peak at code 192 falls 8.6 %. Flat fields (codes 128 and 192) are unchanged within 0.1 %, so the tone rows stand. The other presets were not re-measured.

| Quantity | Result | Reference |
|---|---|---|
| White level, Astro (15 % window) | about 134 nit | 143.9 nit (42 ft-L, MS9-29 manual) |
| Tone, Astro, grey codes 96 to 192 | within about 4 % of V^2.5 on the 143.9 nit white | Poynton CRT band V^2.3 to V^2.6 |
| Black end, codes 16 to 128 | between pure V^2.5 and BT.1886 Annex 1 | the two sourced curves bracket it |
| Grey-scale error, 15 % windows | du'v' at most 0.0003 | MS9-29 manual limit 0.0057 |
| Scanline modulation, Astro | valley / peak about 0.45 at code 128, about 0.58 at code 192 | the glass-approved reference of the author (1.2: 0.45 and 0.63) |

## Known limits and open items

Stated plainly, so nobody has to discover them:

* **Tube primaries are a stand-in.** The chain uses EBU-class P22 primaries. They are within 0.020 in xy of the mean of five measured P22 monitors, but tube-specific primaries for the MS9-29, MS-2931 and KV-32XBR48 tubes are not published anywhere we found.
* **Default white is D65** on every preset (a decision, not a sourced value). The factory whites of the MS9-29 (x .274 y .280) and MS-2931 (x .285 y .285) are available in `VCRT_WP`.
* **Sony colour knob 1.10** is a look fitted at the glass, not a sourced value.
* **Blast white level is about 17 % under the 143.9 nit reference** (about 120 nit). The mid-tones are on the law; only the white is low, because the narrow spot leaves gaps between lines.
* **Raster edge**: pulling H / V size in leaves a one-triad coloured fringe at the edge (about 0.8 mm), because a partly lit triad tints. A real mask tube does the same thing; we found no photograph of a real tube edge to compare.
* **Integer scale**: use Off. Overscale / Smart integer modes fight the fixed 4:3 face and are not supported.
* **The mask is drawn on your sub-pixels.** `VCRT_SUBPX` must match the panel.
* **Performance**: the chain is heavy. It was developed on a small-form-factor PC (ASRock DeskMini X300) at 4K with 240p content; faster GPUs are advised for high-resolution cores.
* **Pixel clock (Auto).** A game the table does not know is drawn full width; a clock is never guessed. Some console frames cannot be told apart from the signal: a PC Engine screen the core pads to 320 pixels looks like a PlayStation 320-pixel mode and gets 6.71 MHz instead of 7.16 (about 6.7 % too wide; set the core's horizontal overscan to Off for the correct clock). Nintendo 64 widths follow the console's video timing and are model values, not compared with a real N64 on a CRT.
* **Width coil travel.** The Nanao MS-2932 and Eizo MS-2931 manuals give the size-limit travel (3.85 % and 1.89 %); the MS9-29 and Sony manuals give none, so the preset reuses 3.85 %. The Sony's 224-line window is a calibration, with no measured KV-32XBR48 figure behind it.
* **Bench, not glass**: the numbers above are measured in a harness. The look has been judged at the glass by the author on one display (LG WOLED), not on every panel.

## Files

```
shaders/VCRT/                     drop this folder into your RetroArch / Batocera shaders folder
  VCRT_*_Physics.slangp           the four presets
  shaders/vcrt/                   the shader passes and two small textures
docs/INSTALL.md                   how to install and use it
docs/PARAMETERS.md                every setting, what it does
CHANGELOG.md                      release history
```

## Licence

Copyright (C) 2026 Oldpainless.

This program is free software; you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation; either version 2 of the License, or (at your option) any later version.

This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the [LICENSE](LICENSE) file for the full text.
