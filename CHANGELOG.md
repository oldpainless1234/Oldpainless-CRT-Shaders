# Changelog

## Release 1.2 TEST BUILD, 2026-12-19: fix for some RetroArch nightly builds (picture unchanged; awaiting confirmation)

* Fixes "Failed to compile shader" / `Failed to find format "R32G32_SFLOAT"` on RetroArch development builds from late 2026, whose shader format parser rejects that name. The two passes that used it (`vcrt_abl_sums_b`, `vcrt_abl_sums_c`) now declare `R32G32B32A32_SFLOAT`, which every RetroArch version accepts.
* The rendered picture is bit-identical to Release 1.1 on all four presets (checked on the bench, maximum difference 0).
* Troubleshooting entry added to `docs/INSTALL.md`.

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
