# VCRT Release 1.3.1

**The glass now keeps its size on 1080p and 1440p screens.**

On a 1080p or 1440p output the tube face filled the whole height of the screen, so it looked too large next to 2160p. It is now the same share of the screen at every resolution: 70 % of the width and 93 % of the height, centred (1344 x 1008 at 1080p, 1792 x 1344 at 1440p, 2688 x 2016 at 2160p). **2160p is unchanged**: the picture is pixel-identical to Release 1.3.

**Fixes**
* Glass size at 1080p and 1440p (the face is scaled with the output instead of only shrunk to fit).
* The mask-grain pass now uses the same face rule as the output pass (no change with the shipped settings).

**How it was checked.** Bench renders of all four presets at 1080p, 1440p and 2160p, and the rotated tube (TATE) at 1080p: face 70 % x 93 % of the screen each time; the same picture at 1080p and 2160p carries the same light (mean within 0.1 %); 2160p identical to Release 1.3; no shader errors. A capture from the author's rig at 1080p (PlayStation 2 game, Sony preset) measures the face at 93 % of the screen height.

**Download:** `VCRT-CRT-Shaders_R1.3.1.zip`. Unzip it into your RetroArch or Batocera folder so that `shaders/VCRT/` lands inside your `shaders` folder (replace the old files). Settings as for Release 1.3: Aspect ratio 4/3, integer scale Off, `VCRT_SUBPX` = your panel's sub-pixel layout.

**Licence:** GPL-2.0-or-later, no warranty. See `LICENSE`.
