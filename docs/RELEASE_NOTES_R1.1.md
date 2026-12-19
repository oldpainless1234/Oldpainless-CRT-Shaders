# VCRT Release 1.1

**Same shaders as Release 1 (build 267): every .slang, .slangp and texture is byte-identical.** This release corrects the recommended video setting and the install notes.

**Change: set Aspect ratio to 4/3, not Full.**
* The shader draws its own 4:3 tube face and fits it inside the viewport. A fixed 4:3 viewport gives the same tube size on every core and every core option. With Core Provided the tube shrinks whenever a core reports a narrower aspect (for example snes9x set to uncorrected, 8:7, about 8% smaller). With Full the face sits centred in a 16:9 viewport.
* Batocera: Game Aspect Ratio = Full (or any ratio wider than 4:3) removes the bezel for that system. 4/3 keeps it. Confirmed on Batocera v44 with several consoles.

**Needs:** RetroArch with Slang / Vulkan, a 3840x2160 SDR display, aspect ratio 4/3, integer scale Off. Set `VCRT_SUBPX` to your panel's sub-pixel layout (3 = LG WOLED, 1 = RGB).

**Download:** `VCRT-CRT-Shaders_R1.1.zip`. Unzip it into your RetroArch or Batocera folder so that `shaders/VCRT/` lands inside your `shaders` folder. Full steps are in `docs/INSTALL.md`; every setting is in `docs/PARAMETERS.md`.

**Licence:** GPL-2.0-or-later, no warranty. See `LICENSE`.
