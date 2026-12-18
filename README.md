# VCRT: a physics-based CRT shader chain for RetroArch

**The Analog Absolute.** A 23-pass Slang shader chain that models a cathode-ray tube from the signal to the glass: the video amplifier and its beam limiter, the electron gun, the beam spot, the high-tension supply, the phosphors and their afterglow, the shadow mask or aperture grille, the faceplate and the room hum. It is built to run on a 4K panel, SDR, and to be judged at the glass against the real monitors.

Author: Oldpainless.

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
3. Set the video aspect to **Full** with integer scaling **Off**, SDR, 3840x2160.

Full steps for RetroArch and Batocera, and the recommended settings, are in [docs/INSTALL.md](docs/INSTALL.md). Every setting is explained in [docs/PARAMETERS.md](docs/PARAMETERS.md).

## What is modelled

The chain runs in the order the signal takes through a real set:

1. **Signal and scan timing**: line count, 15 / 24 / 31 kHz class, interlace, field rate from the core.
2. **Chassis colour board**: contrast, sub-contrast, per-colour gain and cut-off, brightness (M51387P-class preamp pots), chroma gain, factory white point.
3. **Cathode and gun law**: drive in volts, cut-off and G2, then the single gun law (light = drive^2.5).
4. **Electron beam**: spot size (focus), spot growth with beam current, horizontal bandwidth, line pitch, scan geometry (size, position, linearity, trapezoid, parallelogram, pincushion, tilt) and the raster edge.
5. **Beam limiter and high tension**: the automatic beam limiter as the chassis circuit, and the anode (EHT) sag line by line.
6. **Phosphor**: colour and saturation of the phosphors and their power-law afterglow over several fields.
7. **Glass**: stray light in the faceplate (veil), electron rebound off the mask, faceplate curvature, corner radius, convergence error.
8. **Mask and panel**: the slot mask or grille drawn on the sub-pixels of your panel (RGB, BGR, and the four white-sub-pixel layouts of LG WOLED panels), with true pitch in millimetres.
9. **Environment**: mains-frequency hum and ripple that beat against the field rate.

## How it was checked

All numbers below were measured in a test harness that renders the chain frame by frame (3840x2160, single 15 % white window for the white level, mean of per-pixel light). They are bench numbers; the author judges the look at the glass.

| Quantity | Result | Reference |
|---|---|---|
| White level, Astro | 139.3 nit | 143.9 nit (42 ft-L, MS9-29 manual) |
| Tone, Astro, grey codes 96 to 192 | within about 4 % of V^2.5 on the 143.9 nit white | Poynton CRT band V^2.3 to V^2.6 |
| Black end, codes 16 to 128 | between pure V^2.5 and BT.1886 Annex 1 | the two sourced curves bracket it |
| Grey-scale error, 15 % windows | du'v' at most 0.0003 | MS9-29 manual limit 0.0057 |
| Scanline modulation, Astro | valley / peak 0.45 at code 128, 0.63 at code 192 | the glass-approved reference of the author |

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
