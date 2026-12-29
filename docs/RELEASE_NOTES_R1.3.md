# VCRT Release 1.3

**The signal now drives the picture: a pixel clock that sets where the raster is drawn, a width coil on every chassis, and a readout that shows what the shader found.**

**Please read this first.** With the pixel clock on Auto (the default), a picture is drawn as wide as its board's clock makes it, as on a real monitor. A 256-pixel arcade board on a 6.00 MHz clock now sits narrower on the face with bars at the sides, and a long picture is cropped at the glass. For the Release 1.2 behaviour (every picture fills the face) set `VCRT_BOARD_CLK` to 0. `VCRT_SUBPX` now defaults to 1 (RGB): on an LG WOLED set it to 3.

**New**
* **Pixel clock (`VCRT_BOARD_CLK`, Auto).** Raster width = source pixels / (pixel clock x the monitor's video window). The beam's sweep speed, the focus spot and the amplifier blur are lengths on the glass and stay put; in source pixels they scale with the clock. Auto takes arcade clocks from MAME / FBNeo timing data and hardware sources, and on the Sony preset applies home-console rules (NES, SNES, Master System, Mega Drive, PlayStation, Saturn, PC Engine, Nintendo 64 NTSC and PAL, Neo Geo CD). No match: the picture fills the face. Off and Manual are available.
* **Signal readout.** R refresh, H hum beat, A actual rate, P pixel clock, S width-coil position, V source pixels across the glass. New menu section `[ VCRT INPUT SIGNAL ]` at the top.
* **Width coil on the Sony**, and coil travel for every chassis taken from the service manuals (Astro / Aero / Sony 3.85 %, Blast 1.89 %).
* **Panel layout test card** (`VCRT_SUBPX_CAL`) for finding your sub-pixel layout.

**Enhancements**
* Sony: one overscan zoom on both axes.
* Stray light re-grounded: glass veil 0.66 to 0.98 % (Blast 1.347 to 2.00 %), long-range tail 0.49 to 0.03 %.
* Sony grille halation raised into the measured band; sourced vertical spot-growth exponent above the anchor current.
* Defaults: `VCRT_SUBPX` 1, `MAINS_SEL` Auto. Clearer menu labels.

**Fixes**
* Raster-end edge smear (first / last column repeated at the line ends).
* H size no longer widens the focus spot.
* Unsourced edge brightening removed (corners 1 to 2 % dimmer).
* Eizo MS-2931 video windows from one table in every pass.

**How it was checked.** Static gate 32 shaders 0 failures; half-precision emulation render identical to the normal render on all four presets; 34-case pixel-clock regression; clock readouts read on the author's rig for Mega Drive, NES, PlayStation, Saturn, PC Engine and Nintendo 64 (NTSC and PAL). Judged at the glass by the author on one display only. Full list and known limits: [CHANGELOG.md](../CHANGELOG.md).

**Download:** `VCRT-CRT-Shaders_R1.3.zip`. Unzip it into your RetroArch or Batocera folder so that `shaders/VCRT/` lands inside your `shaders` folder (replace the old files). Settings: Aspect ratio 4/3, integer scale Off, `VCRT_SUBPX` = your panel's sub-pixel layout (3 = LG WOLED, 1 = RGB). Full steps in `docs/INSTALL.md`.

**Licence:** GPL-2.0-or-later, no warranty. See `LICENSE`.
