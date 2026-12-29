# VCRT parameter reference

Every control in the RetroArch menu (Quick Menu > Shaders > Shader Parameters), in the order the menu shows them. The list opens with `[ VCRT INPUT SIGNAL ]` (the readout, the pixel clock and everything that describes the incoming signal), followed by `[ VCRT ]`.

Each entry gives the menu name, the shader default, the range, what the preset sets for the four presets (Astro / Aero / Blast / Sony; `-` = the preset leaves the shader default), and who it is for:

* **user**: settings an ordinary player may want to change.
* **operator (service pots)**: the real chassis / deflection-board pots. They behave as on the real set; leave them at the preset values unless you want to play service technician.
* **designer**: constants of the tube and chassis model. They are exposed so a new tube or chassis profile can be built; changing them in normal use moves the calibration off the measured and sourced values.

Changing a value only changes the picture for that session unless you save it (Quick Menu > Shaders > Save > Save Core / Content Directory / Game Preset). Save a preset under a new name; do not overwrite the shipped files.


## VCRT Input Signal

**Readout (R refresh, H hum, A actual, P clock, S size, V px)**  
`FPS_READOUT` | default 0 | range 0 to 1 (step 1) | presets: - / - / - / - | for: user  
Shows a readout box in the top-left corner of the picture. Display only: the picture is unchanged. R = refresh rate every time constant runs on; H = beat of the mains hum against it in Hz (0.00 = locked); A = the rate the frames actually arrive at (wall clock); P = pixel clock in use, MHz (`--.--` = none, the picture fills the face); S = H-size coil position in % (00.00 = factory width); V = source pixels across the glass. Use it to see which clock Auto found and to set the overscan lines. Off for play.

**Pixel clock: 0 Off, 1 Auto (game table), 2 Manual**  
`VCRT_BOARD_CLK` | default 1 | range 0 to 2 (step 1) | presets: 1 / 1 / 1 / 1 | for: user  
The board's pixel (dot) clock, which says where the raster is drawn. A CRT has no aspect flag: the picture is as wide as the beam spends time drawing the line, width = source pixels / (pixel clock x the monitor's video window). A 256-pixel board on a 6.00 MHz clock draws 42.7 us of the MS9-29's 50.0 us window, so it sits narrower on the face with bars at the sides; a faster clock narrows the picture, a slower one widens it (and a picture longer than the window is cropped at the glass, not squeezed). The clock changes only where the picture sits. The beam's sweep speed, the focus spot and the amplifier blur are lengths on the glass and do not change with it (in source pixels they scale with the clock), and the light per area follows the width coil only. 0 = Off: the raster fills the face, as in Release 1.2. 1 = Auto (default): the clock is looked up from the frame size and the refresh rate the core reports: arcade boards from MAME and FBNeo timing data (with hardware sources for Cave, Metro, Williams and Neo Geo boards) and, on the Sony preset, the home-console rules (NES, SNES, Master System, Mega Drive, PlayStation, Saturn, PC Engine, Nintendo 64 NTSC and PAL, Neo Geo). No match = the picture fills the face; a clock is never guessed. 2 = Manual: the clock typed with the three digit controls below. The readout row P shows the clock in use.

**Manual pixel clock MHz: units digit**  
`VCRT_BOARD_MHZ_I` | default 0 | range 0 to 16 (step 1) | presets: 0 / 0 / 0 / 0 | for: user  
Units digit of the manual pixel clock. Used only when Pixel clock is 2 (Manual). Clock = units + 0.1 x tenths + 0.01 x hundredths, in MHz: 6.00 is 6 / 0 / 0, 6.14 is 6 / 1 / 4. Three short lists, because RetroArch has no keypad for shader parameters.

**Manual pixel clock MHz: tenths digit**  
`VCRT_BOARD_MHZ_T` | default 0 | range 0 to 9 (step 1) | presets: 0 / 0 / 0 / 0 | for: user  
Tenths digit of the manual pixel clock (see the units digit).

**Manual pixel clock MHz: hundredths digit**  
`VCRT_BOARD_MHZ_H` | default 0 | range 0 to 9 (step 1) | presets: 0 / 0 / 0 / 0 | for: user  
Hundredths digit of the manual pixel clock (see the units digit).

**Refresh rate Hz (0 = core's own if known, else 59.94)**  
`FIELD_HZ` | default 0 | range 0 to 75 (step 0.01) | presets: - / - / - / - | for: user  
Refresh rate in Hz that every time constant runs on (phosphor persistence, ABL, EHT, mains hum). 0 = the rate the core reports (RetroArch frame-time uniforms), else 59.94. Set by hand (for example 50) only if the core does not report the real rate.

**Mains hum: 0 Auto (follows refresh rate), 1 50 Hz, 2 60 Hz**  
`MAINS_SEL` | default 0 | range 0 to 2 (step 1) | presets: - / - / - / - | for: user  
Mains frequency of the room the tube stands in, for the stray-field hum and supply ripple: 0 = Auto (default; follows the refresh rate: above 55 Hz = 60 Hz mains, else 50 Hz, so the hum bend is locked as on a set built for that supply), 1 = 50 Hz, 2 = 60 Hz. 60 Hz content on 50 Hz mains gives the 10 Hz beat a real UK set would show: set 1 on 50 Hz mains (UK / EU) if you want that. The mains of your room is not in the signal, so Auto is a region match, not a measurement.

**Line rate: 0 Auto, 1 15 kHz, 2 24 kHz, 3 31 kHz (Astro 3 = mod)**  
`CHASSIS_SYNC` | default 0 | range 0 to 3 (step 1) | presets: 0 / 2 / 0 / 1 | for: user  
Horizontal scan class: 0 Auto, 1 = 15 kHz, 2 = 24 kHz, 3 = 31 kHz. Auto reads the line count: interlaced or up to ~296 lines = 15 kHz, ~296-400 lines = 24 kHz, above ~400 lines = 31 kHz (31 kHz only on the Eizo profile). It sets the line rate used for the mains-hum phase and the line timing. Aero forces 2, Sony forces 1.

**Interlace detection (0 off, 1 on)**  
`INTERLACE_MODE` | default 1 | range 0 to 5 (step 1) | presets: 1 / 1 / 1 / 1 | for: user  
Interlace detection master switch: 0 = off, above 0 = on. When on, a frame with INTERLACE_LINES or more lines is treated as an interlaced field (one line per field).

**Interlace: Auto/Force Prog/Force Interlace**  
`USER_INTERLACE` | default 0 | range 0 to 2 (step 1) | presets: - / 1 / 1 / - | for: user  
Manual override of interlace detection: 0 = automatic, 1 = force progressive, 2 = force interlaced. Aero and Blast force progressive (24 and 31 kHz modes are not interlaced).

**Treat as interlaced from this many source lines**  
`INTERLACE_LINES` | default 375 | range 0 to 800 (step 25) | presets: 400 / 800 / 800 / 400 | for: user  
A frame of this many lines or more cannot be a 15 kHz progressive signal (262.5 lines per 59.94 Hz field, 312.5 per 50 Hz field), so it is flagged as an interlaced field. Astro and Sony: 400. Aero and Blast: 800 (never, their high-line modes are progressive).

**Overscan: visible lines of 240 (0 = all)**  
`VCRT_WINDOW_LINES` | default 0 | range 0 to 248 (step 1) | presets: - / - / - / 224 | for: user  
Visible window (consumer overscan): how many lines of a 240-line raster are on the face; the rest are scanned but hidden. 0 = the whole raster (arcade chassis, 0 % overscan). Sony preset 224 (8 lines hidden top and bottom). Frames of 249 lines or more are shown whole. On the Sony it is one overscan zoom on both axes: the visible width is the same fraction of the video window (48.67 us at 224 lines), so the pixel clock decides how many source pixels fit across the glass. The readout row V counts them, so this can be set by the number.

## VCRT Chassis

**Chassis: 0 Nanao MS9-29, 1 Sony KV-32XBR48, 2 Eizo MS-2931**  
`CHASSIS_PROFILE` | default 0 | range 0 to 2 (step 1) | presets: 0 / 0 / 2 / 1 | for: user  
Which chassis is modelled: 0 = Nanao MS9-29 (Astro, Aero), 1 = Sony KV-32XBR48, 2 = Eizo MS-2931 (Blast). Selects the chassis circuit constants (ABL sense network, colour board, saturation law). Each preset sets it; changing it on another preset gives that chassis's electronics on the wrong tube.

**Tube turned 90 deg (TATE)**  
`TATE` | default 0 | range 0 to 1 (step 1) | presets: - / - / - / - | for: user  
Tube turned 90 degrees (TATE cabinet). Scanlines then run vertically; curvature, size and position controls swap axes. Turn on when a core delivers a rotated picture for a vertical game.

## VCRT Tone / Video

**Remote Board: Contrast (VR283) volts**  
`CHASSIS_CONTRAST_V` | default 7.19 | range 3.67 to 10 (step 0.01) | presets: 7.6723 / 7.7419 / 7.7947 / 7.7419 | for: operator (service pots)  
Contrast pot (VR283) as the voltage on the preamp contrast pin. Sets the video gain, so the white level. The preset value is calibrated so signal code 255 = 143.9 nit (42 ft-L, the MS9-29 reference) on the 15 % window; raising it brightens everything and makes the beam limiter work harder.

**Remote Board: Brightness (VR284) cathode volts**  
`CHASSIS_BRIGHT_V` | default 0 | range -90 to 35 (step 0.1) | presets: 0 / 0 / 0 / 0 | for: operator (service pots)  
Brightness (VR284): a DC pedestal on the cathode drive, in cathode volts. 0 = factory black level. Negative deepens black (raster off), positive lifts black into a visible raster.

**Remote Board: Sub-Contrast (VR204) dB**  
`NANAO_SUBCON` | default 0 | range -12 to 12 (step 0.1) | presets: 0 / 0 / 0 / 0 | for: operator (service pots)  
Sub-contrast (VR204), dB. A trim of the overall video gain after the contrast pot. 0 = factory.

**Colour control (chroma gain, chassis colour knob)**  
`CHROMA_GAIN` | default 1 | range 0 to 2 (step 0.05) | presets: - / - / - / 1.1 | for: user  
Colour control (chassis colour knob): c' = Y + g (c - Y) on the signal before the gun law, input clamped, limited to each pixel's own peak channel. 1.0 = neutral, below 1 desaturates, above 1 saturates. Sony preset 1.10 (a look fitted at the glass; not a sourced value).

**Chassis: ABL (Beam Limiter) 0 Off 1 CRT**  
`VCRT_ABL` | default 1 | range 0 to 1 (step 1) | presets: 1 / 1 / 1 / 1 | for: user  
Automatic beam limiter. 1 = the chassis circuit (the video gain falls with the mean beam current the tube draws, with the sense-network time constant of that chassis), 0 = off. With 1, a large bright area dims the whole picture as on a real set.

**White 0 D65 1 D55 2 D75 3 D93 4 MS9-29 5 MS9-29w 6 MS2931 7 xy**  
`VCRT_WP` | default 0 | range 0 to 7 (step 1) | presets: 0 / 0 / 0 / 0 | for: user  
White point (factory white balance). 0 = D65 (default, all presets), 1 = D55, 2 = D75, 3 = D93 (9305 K, Japanese monitor white), 4 = MS9-29 service-manual white (x .274 y .280), 5 = MS9-29 warm tolerance corner (x .294 y .300), 6 = MS-2931 manual white (x .285 y .285), 7 = custom (VCRT_WPX / VCRT_WPY). Lowers the strongest gun's share so the white level falls, never clips.

## VCRT White Balance

**Remote Board: R Input Gain (VR280) volts**  
`NANAO_R_GAIN_V` | default 4.4 | range 2.53 to 5.63 (step 0.01) | presets: 4.4 / 4.4 / 4.4 / 4.4 | for: operator (service pots)  
Red input gain (VR280), volts on the preamp. With G and B gain this is the grey-scale tracking at high drive (white balance). 4.40 V on all three = the factory setting.

**Remote Board: G Input Gain (VR281) volts**  
`NANAO_G_GAIN_V` | default 4.4 | range 2.53 to 5.63 (step 0.01) | presets: 4.4 / 4.4 / 4.4 / 4.4 | for: operator (service pots)  
Green input gain (VR281), volts. See R gain.

**Remote Board: B Input Gain (VR282) volts**  
`NANAO_B_GAIN_V` | default 4.4 | range 2.53 to 5.63 (step 0.01) | presets: 4.4 / 4.4 / 4.4 / 4.4 | for: operator (service pots)  
Blue input gain (VR282), volts. See R gain.

**Chassis: R Cut-off / Bias (VR201) cathode volts**  
`NANAO_R_CUTOFF_V` | default 0 | range -15 to 15 (step 0.1) | presets: 0 / 0 / 0 / 0 | for: operator (service pots)  
Red cut-off / bias (VR201), cathode volts. White balance at low drive: tints the black level and shadows. 0 = factory.

**Chassis: G Cut-off / Bias (VR202) cathode volts**  
`NANAO_G_CUTOFF_V` | default 0 | range -15 to 15 (step 0.1) | presets: 0 / 0 / 0 / 0 | for: operator (service pots)  
Green cut-off / bias (VR202), cathode volts. See R cut-off.

**Chassis: B Cut-off / Bias (VR203) cathode volts**  
`NANAO_B_CUTOFF_V` | default 0 | range -15 to 15 (step 0.1) | presets: 0 / 0 / 0 / 0 | for: operator (service pots)  
Blue cut-off / bias (VR203), cathode volts. See R cut-off.

## VCRT Beam

**Beam: Physical Spot/Screen-Height Ratio (chassis-specific)**  
`SIGMA_FLOOR` | default 0.9 | range 0.05 to 2 (step 0.01) | presets: 1.05 / 1.05 / 0.5471 / 1.03 | for: user  
Vertical focus: the Gaussian sigma of the beam spot at low beam current, in thousandths of the screen height. Smaller = finer lines and deeper gaps between scanlines; larger = softer lines that fill the gaps. Astro / Aero 1.05, Sony 1.03, Blast 0.547. The beam then grows with current (BLOOM_K).

**Beam: Horizontal Focus**  
`HORIZ_SHARP` | default 0.26 | range 0.02 to 1.5 (step 0.01) | presets: 0.26 / 0.26 / 0.171 / 0.26 | for: user  
Horizontal focus: the Gaussian sigma of the spot along the line, in source pixels (the video bandwidth and spot width together). Smaller = sharper across the line. 0.26 on Astro / Aero / Sony, 0.171 on Blast.

**Beam: Current-driven Spot Growth**  
`BLOOM_K` | default 1 | range 0 to 3 (step 0.01) | presets: 1 / 1 / 1 / 1 | for: designer  
How much the spot grows with beam current (spot = focus sigma x growth law). 1.0 = the sourced growth law on every preset, 0 = no growth.

**Beam: Emission Curve**  
`BLOOM_EXP` | default 1.5 | range 1 to 2.5 (step 0.05) | presets: 1.5 / 1.5 / 1.5 / 1.5 | for: designer  
Beam current against grid drive: I ~ (drive)^BLOOM_EXP. 1.5 = the space-charge (Child-Langmuir) law of the gun.

## VCRT Geometry / Convergence

**Curvature HORIZONTAL (glass sag across width)**  
`CURV_H` | default 0 | range 0 to 0.25 (step 0.001) | presets: 0.0337 / 0.0337 / 0.0188 / 0.04 | for: user  
Faceplate sag across the width (0 = flat glass). Sets the curvature of the screen face; Astro 0.0337, Blast 0.0188, Sony 0.040. CURV_V is kept at 3/4 of it (4:3 face).

**Curvature VERTICAL (glass sag across height)**  
`CURV_V` | default 0 | range 0 to 0.25 (step 0.001) | presets: 0.0253 / 0.0253 / 0.0141 / 0.03 | for: user  
Faceplate sag across the height. 3/4 of CURV_H on a 4:3 tube.

**Curvature CORNER relief (0 = sphere)**  
`CURV_C` | default 0.2 | range 0 to 0.6 (step 0.01) | presets: 0.2 / 0.2 / 0 / 0.2 | for: designer  
Corner relief of the faceplate sag: sag z = A u^2 + B v^2 - CURV_C (A+B) u^2 v^2. 0 = a sphere. Astro / Aero / Sony 0.20 (fitted to the MS9-29 manual contour), Blast 0.

**Screen corner radius (x half-width)**  
`CORNER_R` | default 0.02 | range 0 to 0.35 (step 0.01) | presets: 0.02 / 0.02 / 0.02 / 0.02 | for: user  
Radius of the rounded corners of the lit face, as a fraction of the half-width. 0.02 on all presets.

**V40 Screen Height mm (405 = MS9-29 / MS-2931)**  
`VCRT_SCRH` | default 405 | range 200 to 700 (step 0.1) | presets: 405 / 405 / 405 / 487.7 | for: designer  
Physical height of the visible raster in millimetres: it fixes how many mm one output pixel is, so mask pitch, spot sizes and glass geometry come out in true units. 405 = MS9-29 / MS-2931 (manual), 487.7 = Sony KV-32XBR48 (240 lines over 487.7 mm).

**Convergence: R-B error at screen centre (mm)**  
`CONV_CENTER_MM` | default 0.3 | range 0 to 1.5 (step 0.05) | presets: - / - / - / - | for: user  
Red-to-blue misconvergence at the centre of the screen, mm. 0.30 default (a normal set). 0 for perfect.

**Convergence: R-B error at screen corners (mm, 0 = off)**  
`CONV_CORNER_MM` | default 1.2 | range 0 to 3 (step 0.05) | presets: - / - / - / - | for: user  
Misconvergence at the corners, mm, rising with distance from the centre. 1.2 default. 0 = off (no corner error).

## VCRT Deflection Board

**Deflection: H Size (VR285) %**  
`GEO_HSIZE` | default 0 | range -10 to 10 (step 0.1) | presets: 0 / 0 / 0 / 0 | for: operator (service pots)  
Deflection board H size (VR285), %. Pull negative to underscan: the raster no longer fills the face and the strip it leaves is black. The size pot enlarges or shrinks the picture, not the beam spot. It is one fixed setting, as on the real set: it does not follow the game. A picture longer than the video window (a slow pixel clock) is cropped at the glass, a shorter one leaves bars at the sides; this pot (inside the H.S.LIM limit) is what changes that. The Sony has this coil too (HSIZ).

**Deflection: V Size (VR287) %**  
`GEO_VSIZE` | default 0 | range -10 to 10 (step 0.1) | presets: 0 / 0 / 0 / 0 | for: operator (service pots)  
V size (VR287), %. Negative leaves black bands top and bottom.

**Deflection: H Position (VR286) % of width**  
`GEO_HPOS` | default 0 | range -5 to 5 (step 0.1) | presets: 0 / 0 / 0 / 0 | for: operator (service pots)  
H position (VR286), % of the width.

**Deflection: V Position (VR288) % of height**  
`GEO_VPOS` | default 0 | range -5 to 5 (step 0.1) | presets: 0 / 0 / 0 / 0 | for: operator (service pots)  
V position (VR288), % of the height.

**Deflection: H Size Limit (H.S.LIM VR452) %**  
`GEO_HSLIM` | default 10 | range 0 to 10 (step 0.1) | presets: 3.85 / 3.85 / 1.89 / 3.85 | for: operator (service pots)  
H size limit (H.S.LIM VR452), %: how far the width coil can widen the picture past its factory width. Set per chassis from the service manuals: the Nanao MS-2932 alignment puts the everyday picture 10 mm inside the bezel and the size limit at the bezel (540/520 - 1 = 3.85 %), the Eizo MS-2931 puts it 5 mm inside (1.89 %). The MS9-29 and the Sony manuals give no figure, so they reuse 3.85 % (an assumption). On the Sony the coil is the HSIZ register of the CXA2025AS. The coil shrinks down to -10 %.

**Deflection: V Linearity (VR401) % pitch at ends**  
`GEO_VLIN` | default 0 | range -10 to 10 (step 0.1) | presets: 0 / 0 / 0 / 0 | for: operator (service pots)  
Vertical linearity (VR401), % change of line pitch at the ends.

**Deflection: Trapezoid (TRAP VR453) % size L-R**  
`GEO_TRAP` | default 0 | range -6 to 6 (step 0.1) | presets: 0 / 0 / 0 / 0 | for: operator (service pots)  
Trapezoid (TRAP VR453), % difference of width between the left and the right.

**Deflection: Parallelogram (PARA VR552) deg**  
`GEO_PARA` | default 0 | range -2 to 2 (step 0.05) | presets: 0 / 0 / 0 / 0 | for: operator (service pots)  
Parallelogram (PARA VR552), degrees.

**Deflection: Side Pincushion (SPC15 VR450) % bow**  
`GEO_SPC` | default 0 | range -3 to 3 (step 0.1) | presets: 0 / 0 / 0 / 0 | for: operator (service pots)  
Side pincushion (SPC15 VR450), % bow of the vertical edges.

**Yoke: Tilt (mechanical) deg**  
`GEO_TILT` | default 0 | range -2 to 2 (step 0.05) | presets: 0 / 0 / 0 / 0 | for: operator (service pots)  
Yoke tilt (mechanical), degrees.

## VCRT Mask

**V40 Mask 0Delta 1Slot 2Grille**  
`VCRT_MTYPE` | default 1 | range 0 to 2 (step 1) | presets: 1 / 1 / 1 / 2 | for: designer  
Mask type: 0 = delta shadow mask (dot triads), 1 = slot mask, 2 = aperture grille (vertical wires). Astro / Aero / Blast 1, Sony 2.

**V40 Triad Pitch H mm**  
`VCRT_PH` | default 0.72 | range 0.3 to 1.2 (step 0.01) | presets: 0.72 / 0.72 / 0.8 / 0.93 | for: designer  
Horizontal triad pitch, mm. Astro / Aero 0.72, Blast 0.80, Sony 0.93 (read from close-up photographs of the real set).

**V40 Slot Pitch V mm**  
`VCRT_PV` | default 0.56 | range 0.3 to 1.2 (step 0.01) | presets: 0.56 / 0.56 / 0.6 / 0.56 | for: designer  
Slot pitch (vertical period of the slots), mm. Slot masks only. 0.56 (Blast 0.60).

**V40 Slot Bridge Fraction**  
`VCRT_BR` | default 0.15 | range 0 to 0.5 (step 0.01) | presets: 0.15 / 0.15 / 0.15 / 0.15 | for: designer  
Slot bridge: the fraction of the slot period taken by the web between slots. 0.15.

**V40 Stripe Fill of Colour Pitch**  
`VCRT_STRIPE` | default 0.6 | range 0.2 to 1 (step 0.01) | presets: 0.6 / 0.6 / 0.6 / 0.6 | for: designer  
Width of each phosphor stripe as a fraction of the colour pitch (one third of the triad). 0.60.

**V40 Phosphor Dot Radius mm**  
`VCRT_DOT_R` | default 0.175 | range 0.08 to 0.3 (step 0.01) | presets: - / - / - / - | for: designer  
Phosphor dot radius, mm. Used by the delta (dot) mask type only.

## VCRT Mask On Glass

**V40 Mask Pitch Growth H-Edge**  
`VCRT_MPG` | default 0.125 | range 0 to 0.5 (step 0.01) | presets: 0.125 / 0.125 / 0.125 / 0.125 | for: designer  
Mask pitch growth toward the left and right edges (quadratic law). 0.125 = the horizontal pitch is 12.5 % larger at the edge of the face, from the glass curvature.

**V40 Mask Pitch Growth V-Edge**  
`VCRT_MPGY` | default 0 | range -0.5 to 0.5 (step 0.01) | presets: 0 / 0 / 0 / 0 | for: designer  
Mask pitch growth toward the top and bottom edges. 0 (the sign of this growth is not sourced; left at 0).

**V40 Mask Glass Radius mm 0Flat**  
`VCRT_MRAD` | default 0 | range 0 to 20000 (step 10) | presets: 1220 / 1220 / 2400 / 0 | for: designer  
Equivalent sphere radius of the glass the mask sits on, mm. 0 = flat (Sony, a flat-grille cylinder). Astro / Aero 1220, Blast 2400.

**V40 Mask Glass View Distance mm 0Ortho**  
`VCRT_MD` | default 0 | range 0 to 10000 (step 50) | presets: 0 / 0 / 0 / 0 | for: designer  
Viewing distance, mm, for the glass-view perspective of the mask lattice. 0 = orthographic (off).

**V40 Glass Faceplate Thickness mm**  
`VCRT_GLASS_T` | default 13.3 | range 6 to 25 (step 0.1) | presets: 13.3 / 13.3 / 13.3 / 13.3 | for: designer  
Faceplate glass thickness, mm. Scales the width of the faceplate halo (glass veil). 13.3.

## VCRT Your Display

**V40 Panel Layout 0Off 1RGB 2BGR 3RWBG 4RGWB 5WBGR 6BWRG**  
`VCRT_SUBPX` | default 1 | range 0 to 6 (step 1) | presets: 1 / 1 / 1 / 1 | for: user  
Your panel's sub-pixel layout: 0 = off (no sub-pixel model), 1 = RGB (default), 2 = BGR, 3 = RWBG (LG WOLED), 4 = RGWB, 5 = WBGR, 6 = BWRG. The mask is drawn on the real sub-pixels of the panel, so this must match your display. Use 1 for an ordinary RGB LCD or OLED monitor, 2 for BGR.

**V42 Layout card 0Off 1Boxes 2Dots**  
`VCRT_SUBPX_CAL` | default 0 | range 0 to 2 (step 1) | presets: 0 / 0 / 0 / 0 | for: user  
A test card for finding your panel's sub-pixel layout, drawn with the mask, veil and dither off. 1 = Boxes: six boxes, the digit under each is a `VCRT_SUBPX` value; each box has a yellow half and a magenta half of vertical bars (two primaries only, so a white sub-pixel stays dark). Look from 50 to 100 cm in Game / PC mode with no sharpening: the box for your real layout has clean single-colour bars, the others show red / green or red / blue edges. 2 = Dots: one-pixel yellow, cyan and magenta lines for a phone macro lens or magnifier, with a key on the left showing which sub-pixel slots light for each layout; match what you see to a row. Use it if you cannot see the difference between the boxes (it is small on a white-sub-pixel panel). 0 = off (leave off to play).

**V40 Mask Colour 0RGB 1Neutral 2WOLED**  
`VCRT_CHROMA` | default 2 | range 0 to 2 (step 1) | presets: 0 / 0 / 0 / 0 | for: user  
Colour of the mask lattice: 0 = RGB lattice (all presets), 1 = colour-neutral lattice (the mask carries the luma on all three channels), 2 = neutral only on panels with a white sub-pixel (layouts 3-6), RGB on RGB-stripe panels (the shader default).

**V40 Panel Native Height px**  
`VCRT_PANELH` | default 2160 | range 540 to 4320 (step 1) | presets: - / - / - / - | for: user  
Native height of your panel in pixels (2160 for 4K). When the shader draws at a lower resolution than the panel, an integer ratio above 1.49 gives several panel pixels per output pixel, each with its own sub-pixel sequence. Set 1080 for a 1080p panel, 1440 for 1440p.

**Display Headroom: CRT White vs SDR Ceiling**  
`VCRT_WHITE` | default 1 | range 0.2 to 1 (step 0.005) | presets: 1 / 1 / 1 / 1 | for: user  
Display headroom: the tube's own white (line mean) sits at this share of your display's SDR ceiling so the scanline crests (above the mean) are not clipped at code 255. 1.0 = no headroom (all presets). Lower it if bright lines clip on your display.

**Panel gamma (encode exponent)**  
`PANEL_GAMMA` | default 2.2 | range 1 to 5 (step 0.05) | presets: 2.2 / 2.2 / 2.2 / 2.2 | for: user  
Gamma of your display, as the encode exponent the output is written with. 2.2 default. Set it to your display's real gamma (check with VCRT_GAMMA_CAL).

**V42 Panel gamma calibration pattern 0Off 1On**  
`VCRT_GAMMA_CAL` | default 0 | range 0 to 1 (step 1) | presets: 0 / 0 / 0 / 0 | for: user  
Shows a built-in panel gamma calibration pattern (V42) so you can check PANEL_GAMMA on your display. 0 = off (leave off to play).

## VCRT Designer (Tube And Chassis Model)

**Chassis: Cathode White Swing volts (cut-off to white)**  
`CRT_SWING_V` | default 66 | range 20 to 200 (step 1) | presets: 66 / 66 / 70 / 150 | for: designer  
Cathode drive swing from cut-off to white, volts (the video amplifier output). Astro / Aero 66 V, Blast 70 V, Sony 150 V.

**Tube: Cut-off volts per G2 volt**  
`CRT_CUTOFF_K` | default 0.15 | range 0.05 to 0.4 (step 0.005) | presets: 0.15 / 0.15 / 0.15 / 0.15 | for: designer  
Cut-off voltage per volt of G2 (screen grid). 0.15 = the middle of the published 0.125-0.175 range (National Semiconductor AN-656).

**Chassis: Screen (G2) volts rel. to raster-off**  
`NANAO_G2_SCREEN_V` | default -7.7224 | range -100 to 100 (step 0.1) | presets: -7.7224 / -7.7224 / -8.1905 / -17.551 | for: designer  
Screen grid (G2) volts relative to raster-off. With CRT_CUTOFF_K this sets the cut-off of the tube. Values differ by chassis.

**PHYS: LAW1 Gun Exponent above Knee**  
`LAW_A1` | default 2.5 | range 1.8 to 3.4 (step 0.01) | presets: 2.5 / 2.5 / 2.5 / 2.5 | for: designer  
The gun law: light = drive^LAW_A1. 2.5 (Poynton 2.35-2.55). One gun law applied once; changing it moves the whole tone scale off the calibration.

**Signal gamma (exponent of the input code)**  
`SIGNAL_GAMMA` | default 2.4 | range 1 to 5 (step 0.05) | presets: 2.4 / 2.4 / 2.4 / 2.4 | for: designer  
Exponent used inside the chassis for the black pedestal and the pre-limiter. 2.4. It is NOT a decode of the signal; the signal stays a code value until the gun law.

**Phosphor GB Saturation Scale (Eizo profile fixed 0.40)**  
`SAT_SCALE` | default 0.3 | range 0.1 to 2 (step 0.01) | presets: 0.3 / 0.3 / 0.3 / 0.3 | for: designer  
Strength of the green / blue phosphor saturation compression in the beam core. 0.30 on all presets; the Eizo profile ignores it and uses a fixed 0.40.

**White point custom x (preset 7 only)**  
`VCRT_WPX` | default 0.3127 | range 0.2 to 0.45 (step 0.001) | presets: 0.3127 / 0.3127 / 0.3127 / 0.3127 | for: designer  
Custom white point x, used only when VCRT_WP = 7.

**White point custom y (preset 7 only)**  
`VCRT_WPY` | default 0.329 | range 0.2 to 0.45 (step 0.001) | presets: 0.329 / 0.329 / 0.329 / 0.329 | for: designer  
Custom white point y, used only when VCRT_WP = 7.

**EHT sag: drop of a full white field, % of V0 (0 = off)**  
`EHT_DROP` | default 3 | range 0 to 8 (step 0.1) | presets: 3 / 3 / 3 / 3 | for: designer  
Sag of the extra-high-tension (final anode) voltage for a full white field, as a percent of its no-load value. 3 %. 0 = no sag. The sag follows the beam current line by line.

**EHT sag: aquadag reservoir time constant, ms**  
`EHT_TAU` | default 4.7 | range 1 to 12 (step 0.1) | presets: 4.7 / 4.7 / 4.7 / 4.7 | for: designer  
Time constant of the anode (aquadag) reservoir, ms. 4.7.

**V40 Glass Veil Percent**  
`VCRT_VEILP` | default 0.98 | range 0 to 5 (step 0.05) | presets: - / - / 2 / - | for: designer  
Glass veil: the share of the light scattered in the faceplate into a halo, in percent. 0.98 default (the glass Monte Carlo with the sourced reflectance of a stripe / slot screen, 0.43, at the MS9-29 faceplate transmission of 39 %); Blast 2.00 (MS-2931, 49 %).

**V40 Mask Peak Light**  
`VCRT_MASK_PEAK` | default 2 | range 1 to 8 (step 0.05) | presets: 3.7546 / 3.7546 / 3.7546 / 3.0352 | for: designer  
Mask depth ceiling: the light at the crest of the mask lattice relative to its mean at full depth. The preset value is the lattice's own full-depth peak at 2160p (slot 3.7546, grille 3.0352); lower output resolutions clamp to full depth.

**V40 Mask Min px Per Triad 0Phys**  
`VCRT_MPXMIN` | default 0 | range 0 to 8 (step 0.1) | presets: 0 / 0 / 0 / 0 | for: designer  
Minimum output pixels per triad for the mask lattice. 0 = physical (no extra minimum).

**V40 Mask Output Height px 0Auto**  
`VCRT_MRES` | default 0 | range 0 to 4320 (step 1) | presets: - / - / - / - | for: designer  
Output height, pixels, used to turn millimetres into pixels for the mask. 0 = automatic from the final viewport.

**V40 Mask Whole px 0Phys 1Whole**  
`VCRT_MSCALE` | default 1 | range 0 to 1 (step 1) | presets: 1 / 1 / 1 / 1 | for: designer  
Whole-pixel mask lattice: 1 = the triad is rounded to a whole number of output pixels so every triad is identical (no beating), and never narrower than 3 px; 0 = strictly physical.
