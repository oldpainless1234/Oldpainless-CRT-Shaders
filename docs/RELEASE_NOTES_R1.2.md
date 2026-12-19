# VCRT Release 1.2

**The picture is identical to Releases 1 and 1.1 (checked bit for bit on all four presets).** This release fixes a load failure on some RetroArch development builds.

**Fixed:** "Failed to compile shader", with `Failed to find format "R32G32_SFLOAT"` in the RetroArch log. Some RetroArch nightly builds from late 2026 have a bug in their shader format parser that rejects the format names `R32G32_SFLOAT` and `R16G16_SFLOAT`. Two of our passes used the first one. They now use `R32G32B32A32_SFLOAT`, which every RetroArch version accepts. Stable RetroArch releases were never affected.

**Needs:** RetroArch with Slang / Vulkan, a 3840x2160 SDR display, aspect ratio 4/3, integer scale Off. Set `VCRT_SUBPX` to your panel's sub-pixel layout (3 = LG WOLED, 1 = RGB).

**Download:** `VCRT-CRT-Shaders_R1.2.zip`. Unzip it into your RetroArch or Batocera folder so that `shaders/VCRT/` lands inside your `shaders` folder (replace the old files). Full steps are in `docs/INSTALL.md`; every setting is in `docs/PARAMETERS.md`.

**Licence:** GPL-2.0-or-later, no warranty. See `LICENSE`.
