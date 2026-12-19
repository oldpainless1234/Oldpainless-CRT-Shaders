# VCRT Release 1.2 - TEST BUILD (not the final release)

**This is a test build for people who got "Failed to compile shader" with `Failed to find format "R32G32_SFLOAT"` in the RetroArch log.** If you are on a normal RetroArch release and Release 1.1 works for you, you do not need this.

**Cause:** some RetroArch development (nightly) builds from late 2026 have a bug in their shader format parser that rejects the format names `R32G32_SFLOAT` and `R16G16_SFLOAT`. Two of our passes used the first one. In this build they use `R32G32B32A32_SFLOAT`, which every RetroArch version accepts.

**The picture is identical to Release 1.1** (checked bit for bit on all four presets on the bench). Only three files differ: `vcrt_abl_sums_b.slang`, `vcrt_abl_sums_c.slang` and the zip's `README.txt`.

**Please report:** does it load now? Reply on the forum thread with your RetroArch version, video driver and GPU. Once it is confirmed this becomes Release 1.2.

**Install:** unzip into your RetroArch or Batocera folder so that `shaders/VCRT/` lands inside your `shaders` folder (replace the old files). Set aspect ratio 4/3, integer scale Off.

**Licence:** GPL-2.0-or-later, no warranty. See `LICENSE`.
