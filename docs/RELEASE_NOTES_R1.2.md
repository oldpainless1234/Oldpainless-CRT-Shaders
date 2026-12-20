# VCRT Release 1.2

**Two compatibility fixes. On AMD / Mesa the picture is bit-identical to Release 1.1.**

**1. NVIDIA Vulkan (Windows): the green circle is fixed.**
Symptom: the picture is normal inside a sharp circle and only green outside it, with coarse scanlines, in all four presets.
Cause: 19 of our shaders declared `precision mediump float;`. In Vulkan that is permission to compute in 16-bit floats, and NVIDIA's driver does. Our convergence maths squares distances in millimetres, which overflows a 16-bit float (maximum 65504), giving NaN in red and blue while green (the reference gun) survived. AMD / Mesa drivers and OpenGL (glcore) always ran the same shaders in 32-bit, so they were never affected (switching to glcore hid it).
Fix: those shaders now declare `precision highp float;`.

**2. RetroArch development builds: `Failed to find format "R32G32_SFLOAT"` is fixed.**
Some development (nightly) builds from late 2026 have a bug in their shader format parser that rejects `R32G32_SFLOAT`. The two passes that used it now use `R32G32B32A32_SFLOAT`, which every RetroArch version accepts.

**How it was checked.** Bit-identical to Release 1.1 on all four presets on the bench (maximum difference 0). The NVIDIA fault was reproduced on the bench by emulating half-precision execution; the old shaders show the circle, the new ones render identically to the normal picture. It has not yet been confirmed on NVIDIA hardware, so please report back.

**Download:** `VCRT-CRT-Shaders_R1.2.zip`. Unzip it into your RetroArch or Batocera folder so that `shaders/VCRT/` lands inside your `shaders` folder (replace the old files). Settings: Aspect ratio 4/3, integer scale Off, `VCRT_SUBPX` = your panel's sub-pixel layout (3 = LG WOLED, 1 = RGB). Full steps in `docs/INSTALL.md`.

**Licence:** GPL-2.0-or-later, no warranty. See `LICENSE`.
