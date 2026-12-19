# VCRT Release 1 (build 267)

A complete rebuild of the chain as a physics-based CRT model for RetroArch (Slang). It replaces the earlier LUT-based v32 to v35 packs.

**Download:** `VCRT-CRT-Shaders_R1_build267.zip`. Unzip it into your RetroArch or Batocera folder so that `shaders/VCRT/` lands inside your `shaders` folder, then in RetroArch: Quick Menu > Shaders > Load Shader Preset > VCRT.

**Presets:** Astro (Nanao MS9-29, 15 kHz slot mask), Aero (MS9-29 at 24 kHz), Blast (Eizo MS-2931, tri-sync), Sony (KV-32XBR48 aperture grille, 224 visible lines).

**Needs:** RetroArch with Slang / Vulkan, a 3840x2160 SDR display, aspect ratio Full, integer scale Off. Set `VCRT_SUBPX` to your panel's sub-pixel layout (3 = LG WOLED, 1 = RGB).

**Measured against sourced CRT data wherever it exists, with the gaps listed** (stand-in tube primaries, D65 default white, Sony colour knob 1.10, Blast white about 17 % low, raster-edge fringe when size is pulled in). All numbers are bench measurements; the look is judged at the glass on one display. See the README for the full list.

Docs: [Install](docs/INSTALL.md), [Every setting](docs/PARAMETERS.md), [Changelog](CHANGELOG.md).
