#version 450
// VCRT shader chain (The Analog Absolute) - Copyright (C) 2026 Oldpainless
// SPDX-License-Identifier: GPL-2.0-or-later
// This program is free software; you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation;
// either version 2 of the License, or (at your option) any later version. This program is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY;
// without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License (the LICENSE file) for more details.
//   alpha constants are consumed, and they are the only thing this pass writes (RGB = 0):
//     (pkg201: every texel) .r = 1 / SIGNAL_GAMMA   (Chroma reads it as the tube-law exponent it decodes/encodes with)
//     (pkg201: every texel) .g = 0.25 if the source is an interlaced field (source lines >= INTERLACE_LINES and INTERLACE_MODE > 0), else 1.0   (beam passes read < 0.35 as "interlaced": one line per field)
//   The interlace rule (pkg200, our wording): a frame of INTERLACE_LINES or more source lines cannot be a progressive 15 kHz signal (262.5 lines per field at 59.94 Hz, 312.5 at 50 Hz, T1 NTSC / PAL line standards) and is flagged as an interlaced field; INTERLACE_MODE 0 turns the flag off. 25-31 kHz progressive arcade / VGA modes (up to 400 lines) stay below the default trigger of the presets (400).
// PHYSICS: the signal is a voltage. SignalPass keeps the code value (a drive voltage). The single gun law (empirical light-vs-drive power law, exponent 2.5, T2 Poynton 2.35-2.55; not Child-Langmuir, LAW1 = 1, LAW_A1 = LAW_A2 = 2.5) is applied exactly once, in the Cathode pass
//   (post_linearize_cathode_emission_s143_phys.slang), not here. SIGNAL_GAMMA is therefore not a decode of the signal in this chain; it is the exponent the downstream passes were told to use for their own encode/decode pairs.
// Output size = source size (scale_type source 1.0), RGBA32F as before (pass 6 had float_framebuffer).
layout(push_constant) uniform Push { vec4 OriginalSize; vec4 OutputSize; uint FrameCount; float SIGNAL_GAMMA; float INTERLACE_LINES; float INTERLACE_MODE; float VCRT_WINDOW_LINES; float OriginalFPS; float TATE; float CHASSIS_SYNC; float CHASSIS_PROFILE; float VCRT_BOARD_CLK; float VCRT_BOARD_MHZ_I; float VCRT_BOARD_MHZ_T; float VCRT_BOARD_MHZ_H; float GEO_HSIZE; float GEO_HSLIM; } params;   // p43: the last six are preset parameters declared (pragma) in other passes
layout(std140, set = 0, binding = 0) uniform UBO { mat4 MVP; } global;
#pragma parameter SIGNAL_GAMMA "          Signal gamma (exponent of the input code)" 2.4 1.0 5.0 0.05
#pragma parameter INTERLACE_LINES "          Treat as interlaced from this many source lines" 375.0 0.0 800.0 25.0
#pragma parameter VCRT_WINDOW_LINES "          Overscan: visible lines of 240 (0 = all)" 0.0 0.0 248.0 1.0
#pragma parameter INTERLACE_MODE "          Interlace detection (0 off, 1 on)" 1.0 0.0 5.0 1.0
#pragma parameter TATE "          Tube turned 90 deg (TATE)" 0.0 0.0 1.0 1.0
#pragma parameter CHASSIS_SYNC      "Line rate: 0 Auto, 1 15 kHz, 2 24 kHz, 3 31 kHz (Astro 3 = mod)" 0.0000  0.00 3.00 1.00
#pragma parameter CHASSIS_PROFILE   "Chassis: 0 Nanao MS9-29, 1 Sony KV-32XBR48, 2 Eizo MS-2931" 0.0000  0.00 2.00 1.00
#pragma parameter VCRT_BOARD_CLK "          Pixel clock: 0 Off, 1 Auto (game table), 2 Manual" 1.0 0.0 2.0 1.0
#pragma parameter VCRT_BOARD_MHZ_I "          Manual pixel clock MHz: units digit" 0.0 0.0 16.0 1.0
#pragma parameter VCRT_BOARD_MHZ_T "          Manual pixel clock MHz: tenths digit" 0.0 0.0 9.0 1.0
#pragma parameter VCRT_BOARD_MHZ_H "          Manual pixel clock MHz: hundredths digit" 0.0 0.0 9.0 1.0
#pragma parameter GEO_HSIZE "Deflection: H Size (VR285) %" 0.0 -10.0 10.0 0.1
#pragma parameter GEO_HSLIM "Deflection: H Size Limit (H.S.LIM VR452) %" 10.0 0.0 10.0 0.1
#pragma stage vertex
layout(location = 0) in vec4 Position;
layout(location = 1) in vec2 TexCoord;
layout(location = 0) out vec2 vTexCoord;
void main() { gl_Position = global.MVP * Position; vTexCoord = TexCoord; }
#pragma stage fragment
layout(location = 0) in vec2 vTexCoord;
layout(location = 0) out vec4 FragColor;
layout(set = 0, binding = 2) uniform sampler2D Original;
layout(set = 0, binding = 3) uniform sampler2D ClockLUT;   // p41: board dot clock table, 2 texels per entry (RGBA8, nearest), sorted by key
// p41/p44 BOARD CLOCK TABLE (T1 data: MAME 0.289 -listxml timing of every raster machine).  Key = (frame width, frame height, core refresh floored to 0.01 Hz).  p44 rule: every machine on the key has a real clock, the machines are
// compared by the raster WIDTH their clock gives (within 3 %), and the key is kept when the biggest group holds a clear majority of the games (a parent and its clones count once); the stored clock is that group's median.
// Keys shared with a console / computer rate or a refresh-only machine (no clock in MAME) are not in the table.  p45: keys at exactly 60.00 Hz (the rate the FBNeo core reports for every driver that sets none) are built from
// FBNeo's own driver list plus the MAME machines at 60.00 Hz, one vote per game family, plain majority (see gen_clock_lut.py).  p46: FBNeo's hand-set refresh rates add keys of their own, and the empty slots within +-0.02 Hz of a key
// (same frame size) repeat that key's clock, because FBNeo versions differ from MAME by 0.01-0.02 Hz (55.00 / 55.02 vs MAME 55.017606).  0 = no match.
// Entry = texel0 (W hi, W lo, H hi, H lo) + texel1 (centi-Hz hi, lo, clock kHz hi, lo).  Binary search, one fragment per frame.
float vcrt_board_lut(vec2 osz, float fps)
{
	ivec2 sz = textureSize(ClockLUT, 0);
	uint ka = (uint(osz.x + 0.5) << 16) | uint(osz.y + 0.5);
	uint kb = uint(max(floor(fps * 100.0 + 0.01), 0.0));
	int lo = 0, hi = sz.y - 1;
	for (int i = 0; i < 12 && lo <= hi; i++)
	{
		int mid = (lo + hi) >> 1;
		uvec4 t0 = uvec4(texelFetch(ClockLUT, ivec2(0, mid), 0) * 255.0 + 0.5);
		uvec4 t1 = uvec4(texelFetch(ClockLUT, ivec2(1, mid), 0) * 255.0 + 0.5);
		uint ea = (((t0.r << 8) | t0.g) << 16) | (t0.b << 8) | t0.a;
		uint eb = (t1.r << 8) | t1.g;
		if (ea == ka && eb == kb) return float((t1.b << 8) | t1.a) * 0.001;
		if (ea < ka || (ea == ka && eb < kb)) lo = mid + 1; else hi = mid - 1;
	}
	return 0.0;
}
// p53 NEO GEO (all chassis, Auto, when the arcade table has no entry).  Own crystal, not the NTSC family: cartridge (AES / MVS) 6.000 MHz pixel clock, 384 x 264 total, 15 625 Hz / 264 = 59.1856 Hz; Neo Geo CD 6.041957 MHz, 59.5997 Hz (FBNeo source: NEO_HREFRESH 15625, NEO_CDVREFRESH 6041957 / (264 x 384); T2).  Visible width 304 or 320 px (core / overscan setting).
float vcrt_neo_clk(vec2 osz, float fps)
{
	float cf = floor(fps * 100.0 + 0.01);
	float n  = (params.TATE > 0.5) ? osz.y : osz.x;
	if (n < 300.0 || n > 324.0) return 0.0;
	if (abs(cf - 5918.0) <= 2.0) return 6.0;
	if (abs(cf - 5959.0) <= 2.0) return 6.041957;
	return 0.0;
}
// p51 HOME CONSOLES (Sony chassis, Auto, only when the arcade table and the Neo Geo rule have no entry for the frame).  NTSC home systems derive the dot clock from one crystal: 53.693175 MHz (3.579545 x 15) / d, and PAL from 53.203425 MHz (4.43361875 x 12) / d, with
// d = 10 (256 px), 8 (320), 7 (352-384), 5 (512), 4 (640): NES / SNES / Master System / Mega Drive 256 = 5.37 MHz, Mega Drive and PlayStation 320 = 6.71, PlayStation 384 = 7.67, 512 = 10.74, 640 = 13.42 (T3: community dot clock table, pineight.com, agrees with the crystal
// arithmetic; the PAL values are that arithmetic, not read from a console document).  The frame width picks d = round(2560 / N) (the usual 47.7 us of picture); p53: a frame of 200 px or less (Atari 2600, Intellivision: one pixel per colour clock) is d = 15 (3.58 MHz).  Only for the console field rates (the table leaves these out because arcade
// games collide with them): NTSC 59.94 / 59.92 (Mega Drive, Master System, Atari 2600) / 60.10 (NES, SNES) / 59.82 (PC Engine, PlayStation, Saturn); PAL 50.00 / 50.007 (NES, SNES) / 49.70 (Mega Drive, Master System).  Field rate = crystal / (clocks per line x lines), e.g. Mega Drive
// 53.693175 MHz / (3420 x 262) = 59.9227 Hz, PAL / (3420 x 313) = 49.7017 Hz; NES / SNES 21.477272 MHz / (1364 x 262) = 60.0988 Hz, PAL 21.28137 MHz / (1364 x 312) = 50.0070 Hz.  Known exceptions (use Manual): (p82: Saturn frames 330 / 660 px of a core that shows the overscan are handled) (p81: Saturn PAL is now automatic) (p80: Saturn 704 px is now automatic) (p79: the N64 is now automatic) (p77: PC Engine / Saturn 336-359 px = 7.159 is now automatic).
float vcrt_home_clk(vec2 osz, float fps)
{
	float cf = floor(fps * 100.0 + 0.01);
	if (abs(cf - 6002.0) < 0.5 && ((params.TATE > 0.5) ? osz.y : osz.x) >= 300.0) return ((params.TATE > 0.5) ? osz.y : osz.x) * 0.019016;   // p79: NINTENDO 64 (core field rate exactly 60.02 Hz, 300 px or wider: the arcade table has no 60.02 Hz key at that width; 60.00-60.01 and 60.03-60.05 keys are arcade FBNeo / MAME rates and stay with the table).  The VI draws a fixed active window of 640 VI pixels = 52.59 us whatever the framebuffer width (n64brew Video Interface: H_START 108 / H_END 748, line 3094 clocks of 48.681812 MHz; pineight: 320 px = 1071/176 = 6.0852 MHz, T3), so clock = N / 52.59 us for 320, 640 or a core's upscaled frame (6.085 / 12.17 MHz)
	if (abs(cf - 5001.0) < 0.5 && (((params.TATE > 0.5) ? osz.y : osz.x) >= 600.0 || (((params.TATE > 0.5) ? osz.y : osz.x) >= 300.0 && ((params.TATE > 0.5) ? osz.y : osz.x) <= 359.0))) return ((params.TATE > 0.5) ? osz.y : osz.x) * 0.0193971;   // p85: NINTENDO 64 PAL (core field rate 50.01 Hz, frame 300-359 px or 600 px and wider).  The N64 Video Interface draws the same 640 VI-pixel window whatever the framebuffer width: PAL H_START 0x080 = 128, H_END 0x300 = 768 (typical, n64brew Video Interface), pixel clock = VI clock / 4 = 49.65653 / 4 = 12.4141 MHz, so 640 px = 2560 / 49.65653 = 51.55 us (NTSC 52.59 us, p79) and clock = N x 0.0193971 MHz (T3).  Width test: NES / SNES PAL (50.007 Hz, 256 / 512 px) and the arcade table's 560 x 229 key at 50.0x Hz stay out; a PlayStation 2 / GameCube / Dreamcast PAL core reports 50.00 and is not this rule.
	// p82: a Saturn core that shows the horizontal overscan sends 330 px for the 320 mode, 352, 660 px for the 640 mode and 704: 330 (below the 336 px PC Engine floor) and 660 (below the 672 px hi-res floor) fall to the generic divider rule (330 -> 6.71 MHz, true 6.7185; 660 -> 13.42 MHz, true 13.437), 0.1 % off.
	if (abs(cf - 4992.0) <= 3.0)   // p81: SEGA SATURN PAL (field rate 49.92 Hz = 26.6877 MHz / (1708 x 313) = 28.4377 MHz / (1820 x 313)).  The VDP2 dot clock is the master clock / 4 (320 / 352 px modes) or / 2 (640 / 704 px); master 26.6877 MHz (320 / 640 modes) or 28.4377 MHz (352 / 704 modes) (T3: Sega Saturn Overview Manual table 3.1.1 PAL clocks; the divide rule is from a developer thread).  Only the four Saturn width classes answer: the arcade table holds 280 x 216 and 504 x 296 keys at 49.90-49.95 Hz, which stay with the table.
	{
		float sw = (params.TATE > 0.5) ? osz.y : osz.x;
		if (sw >= 300.0 && sw <= 335.0) return 6.671925;
		if (sw >= 336.0 && sw <= 359.0) return 7.109425;
		if (sw >= 600.0 && sw <= 671.0) return 13.34385;
		if (sw >= 672.0 && sw <= 720.0) return 14.21885;
	}
	bool ntsc = (abs(cf - 5994.0) <= 3.0) || (abs(cf - 6009.0) <= 3.0) || (abs(cf - 5982.0) <= 3.0);
	bool pal  = (abs(cf - 5000.0) <= 4.0) || (abs(cf - 4970.0) <= 3.0);
	if (!ntsc && !pal) return 0.0;
	float n = (params.TATE > 0.5) ? osz.y : osz.x;
	if (abs(cf - 5982.0) <= 3.0 && n >= 336.0 && n <= 359.0) return 7.159091;   // p78: PC Engine / Saturn / PlayStation field rate 59.82 only (a Mega Drive 334 px frame at 59.92 Hz is H40 + overscan, 6.71 MHz); p77: PC Engine mid resolution (HuC6270 dot clock 21.477272 MHz / 3 = 7.159 MHz; the Saturn 352 px mode is the same 7.159 MHz): 336-352 px is not a PlayStation / Mega Drive width (256 / 320 / 368 / 512 / 640), whose rule below would give 6.71 or 7.67
	if (abs(cf - 5982.0) <= 3.0 && n >= 672.0 && n <= 720.0) return 14.318182;   // p80: SEGA SATURN high resolution 704 px mode (field rate 59.83 Hz, 660-720 px: the frame is 704 px or the core's overscan-masked 682 px).  The VDP2 dot clock is the master clock / 2 in the hi-res modes and / 4 in the normal ones; master = 28.636364 MHz in the 352 / 704 modes (T3: Sega Saturn Overview Manual table 3.1.1 gives the 352 dot mode system clock 28.6364 MHz; the divide-by-2 hi-res rule is the VDP2 dot clock rule from a developer thread, not read from a Sega document).  704 px / 14.318 MHz = 49.2 us, the same picture time as 352 px / 7.159 MHz.  No other console on 59.82 Hz is this wide (the PlayStation tops out at 640 px), so the generic d = 4 (13.42 MHz, the PlayStation 640 value) would have been 6.7 % too slow.
	float d = (n <= 200.0) ? 15.0 : clamp(floor(2560.0 / max(n, 1.0) + 0.5), 4.0, 10.0);
	return (ntsc ? 53.693175 : 53.203425) / d;
}
// p43 RASTER WIDTH, ONE SOURCE.  Width fraction of the face = N_px / (f_clk x t_video) (T1: the picture is as wide as the beam spends time drawing pixels out of the video window the monitor is set for).  f_clk = Off (none) / Auto (the table above) / Manual (digits).
// t_video = the video window of the monitor timing chart: Nanao MS9-29 50.0 us (15.58 kHz) / 31.0 us (24.39 kHz) / 23.96 us (31 kHz, extrapolated at the 24 kHz duty); Eizo MS-2931 49.17 / 30.69 / 25.92 us (p.I-5 / I-6); Sony KV-32XBR48 52.148 us x L/240 (p58: 52.148 us is the 4:3 picture of a 525-line signal, 704 samples at 13.5 MHz = 640 square pixels at 12.27 MHz, nesdev / ITU-R BT.601; L = 'Overscan: visible lines of 240', default 224 = 48.67 us.  A TV's overscan is one zoom of the raster, so the same fraction cuts both axes and the pixel shape stays the published one (SNES 8:7, Mega Drive H40 32:35, Neo Geo 45:44; T1); the size of the fraction is set-dependent, T2).  Auto sync follows the line count
// (296..399 lines = the 24 kHz class).  p54: a picture longer than the window (slow clock) is CROPPED at the edges, as a monitor at its set width does (the H-SIZE pot is the operator's remedy); it is no longer squeezed to the full face.  1.0 = Off.  Read by every pass that converts source pixels to length on the glass (texel (1,0), .r).
float vcrt_board_clk(vec2 osz)   // the board clock in MHz that is in use (0 = none: Off or no table match)
{
	float mode = params.VCRT_BOARD_CLK;
	if (mode < 0.5) return 0.0;
	if (mode < 1.5)   // Auto
	{
		float c = 0.0;
		bool home_tv = (params.CHASSIS_PROFILE > 0.5 && params.CHASSIS_PROFILE < 1.5);
		if (home_tv)   // p76: the Sony is a home TV.  A frame on a console field rate (59.94 / 59.92 / 60.10 / 59.82 NTSC, 50 / 49.70 PAL) is a console first: the arcade table also holds arcade machines on those rates (PC Engine 256 @ 59.83 met an arcade key at 5.644 MHz, SNES 512 @ 60.10 one at 12.096 MHz, both wrong by 5-12 %), so the order here is Neo Geo, home console, then the table
		{
			c = vcrt_neo_clk(osz, params.OriginalFPS);
			if (c < 0.001) c = vcrt_home_clk(osz, params.OriginalFPS);
		}
		if (c < 0.001) c = vcrt_board_lut((params.TATE > 0.5) ? osz.yx : osz, params.OriginalFPS);   // (p44: a TATE frame is the game's native raster turned 90 degrees, so the table key is the frame size swapped)
		if (c < 0.001) c = vcrt_neo_clk(osz, params.OriginalFPS);   // p53: Neo Geo cartridge / CD
		return c;
	}
	return params.VCRT_BOARD_MHZ_I + 0.1 * params.VCRT_BOARD_MHZ_T + 0.01 * params.VCRT_BOARD_MHZ_H;   // Manual
}
float vcrt_board_w(vec2 osz, float mhz)
{
	if (mhz < 0.001) return 1.0;
	bool tate = (params.TATE > 0.5);
	float n_px = tate ? osz.y : osz.x;
	float lines = tate ? osz.x : osz.y;
	float s = (params.CHASSIS_SYNC > 0.5) ? params.CHASSIS_SYNC : ((lines >= 296.0 && lines < 400.0) ? 2.0 : 1.0);
	float t_us = (params.CHASSIS_PROFILE > 1.5) ? ((s < 1.5) ? 49.17 : ((s < 2.5) ? 30.69 : 25.92))
	           : (params.CHASSIS_PROFILE > 0.5) ? 52.148 * ((params.VCRT_WINDOW_LINES > 0.5) ? min(params.VCRT_WINDOW_LINES, 240.0) : 240.0) / 240.0
	           : ((s < 1.5) ? 50.0 : ((s < 2.5) ? 31.0 : 23.96));
	return min(n_px / (mhz * t_us), 4.0);   // p54: > 1 = the picture is longer than the window the monitor shows: the edges are cut off (T1), no longer squeezed to fit; 4 = sanity bound (a 1 MHz manual clock)
}
// p60 H-SIZE: the game image is never cut off.  The H-SIZE control of the arcade monitors is an adjustable width coil (Nanao MS9-29 manual: VR285 user control, H.S.LIM VR452 its sealed travel limit; MS-2931/2932 "size" adjustment) and
// cabinets are set up so the whole game image shows (T4: service practice; project operating point 0 % overscan).  A board whose video period is LONGER than the monitor's window (w > 1, e.g. Altered Beast: 320 px at 6.2937 MHz = 50.84 us against 50.0 us)
// would have its edges cut at the factory coil position, so the coil is turned DOWN until the picture just fits, as far as its travel allows: pot = clamp(100 (1 / w - 1), -10, 0) %.  p72: a board shorter than the window (w < 1) is widened too, until it fills the glass or the coil reaches H.S.LIM (a size coil works both ways and its top limit is the glass edge, Nanao MS-2932 p.IV-5, T1; the earlier p60 text here, 'left at the factory position', is dropped: it gave CPS1 0.96 with bars while the p56 widening predicted Defender 0.803 against the real photo 0.81, T3).  The manual H SIZE is then added (the same coil) and the sum is held inside the travel [-10, H.S.LIM].  Texel (3,0).r = the coil position in %, read by every pass that sizes the picture.
// A board that needs more than the travel allows (w > 1.11) keeps its cut edges.  p73: the UPWARD travel is H.S.LIM, and the manuals give it: the everyday size alignment leaves the cross-hatch picture inside the bezel (Nanao MS-2932 p.I-8 / IV-7: 10 mm, Eizo MS-2931 p.IV-7 step O: 5 mm) and the sealed size limit sets the raster edge at the bezel (0 +-3 mm: MS-2932 p.IV-5, MS-2931 step P), so the pot can only widen the picture by 540/520 - 1 = 3.85 % (Nanao; MS9-29 reuses it, T4: its manual gives no figure) or 540/530 - 1 = 1.89 % (Eizo).  p71/p72 had assumed +10 %, which stretched narrow boards (6 MHz 256 px) by up to 10 % (T4 assumption, replaced); the Sony reuses 3.85 % (HSIZ travel unpublished, T4).  p70: the Sony KV-32XBR48 has the same kind of control (CXA2025AS service register HSIZ, 0-63, factory initial 20, 32-34 in average 36: service manual p.35-36, T1; its travel in % is not published, the arcade travel above is reused, T4), so it is fitted to the signal the same way (the earlier 'no size control' was wrong).  p71: on the Sony a picture shorter than the window (w < 1: Mega Drive, SNES, PC Engine 47.68 us against the 48.67 us window) is widened until it just fills the glass, inside H.S.LIM: the size coil's own upper limit is the glass edge (Nanao MS-2932 manual p.IV-5, 'H/V size limit adjustment': size at maximum, raster edge = CRT edge within 0 +-3 mm, T1; the Sony's travel in % is not published, GEO_HSLIM 10 % reused, T4).
float vcrt_hsize(float w)
{
	float fit = 0.0;
	float up = params.GEO_HSLIM;   // p72: every chassis' coil also WIDENS a short picture up to its limit H.S.LIM (p71 did it for the Sony only; the arcade p60 shrink-only rule is replaced, see below)
	fit = clamp(100.0 * (1.0 / max(w, 0.05) - 1.0), -10.0, up);   // p70: every chassis (the Sony included)
	return clamp(fit + params.GEO_HSIZE, -10.0, params.GEO_HSLIM);
}
void main()
{
	// pkg248 CORE SIGNAL: the emulator core knows what the console is scanning out; it writes that into the alpha byte of the first pixel of the frame
	// (0x33 progressive, 0x55 / 0xAA field 0 / field 1 of an interlaced pair, delivered one field per frame at the field's own line count). A frame
	// without a token (alpha anything else) falls back to the old line-count rule below.
	float a = texelFetch(Original, ivec2(0, 0), 0).a * 255.0;
	bool tok_prog  = abs(a - 51.0)  < 0.5;
	bool tok_f0    = abs(a - 85.0)  < 0.5;
	bool tok_f1    = abs(a - 170.0) < 0.5;
	bool core_field = tok_f0 || tok_f1;
	float il_by_lines = (params.INTERLACE_LINES <= params.OriginalSize.y && params.INTERLACE_MODE > 0.5) ? 0.25 : 1.0;
	float il_flag = (tok_prog || core_field) ? 1.0 : il_by_lines;   // a field frame is scanned like a progressive 15 kHz picture (one line per source line); only its half-line shift differs
	float field_code = core_field ? (tok_f1 ? 0.75 : 0.25) : 0.5;
	vec4 meta = vec4(1.0 / params.SIGNAL_GAMMA, il_flag, field_code, params.VCRT_WINDOW_LINES);
	if (ivec2(gl_FragCoord.xy) == ivec2(1, 0)) { float p43_mhz = vcrt_board_clk(params.OriginalSize.xy); meta.r = vcrt_board_w(params.OriginalSize.xy, p43_mhz); meta.g = p43_mhz; }   // p43: texel (1,0): .r = the raster width fraction (1 = Off), .g = the board clock in MHz in use (0 = none, read by the readout); every other texel is unchanged
	if (ivec2(gl_FragCoord.xy) == ivec2(4, 0))   // p69: texel (4,0): .r = the source pixels that lie across the face = N / (raster width fraction x the coil's deflection gain) (readout row V; Off = the whole frame width)
	{
		vec2 osz = params.OriginalSize.xy;
		float w4 = vcrt_board_w(osz, vcrt_board_clk(osz));
		meta.r = ((params.TATE > 0.5) ? osz.y : osz.x) / (w4 * (1.0 + 0.01 * vcrt_hsize(w4)));
	}
	if (ivec2(gl_FragCoord.xy) == ivec2(2, 0) || ivec2(gl_FragCoord.xy) == ivec2(3, 0))
	{
		float p56_hs = vcrt_hsize(vcrt_board_w(params.OriginalSize.xy, vcrt_board_clk(params.OriginalSize.xy)));   // p56: the H-SIZE coil position in % (fitted to the board + manual trim, inside its travel)
		if (ivec2(gl_FragCoord.xy) == ivec2(3, 0)) meta.r = p56_hs;                           // texel (3,0): .r = the coil position, %
		else meta.r = 1.0 / (1.0 + 0.01 * p56_hs);                                            // texel (2,0): .r = 1 / the coil's deflection gain: the focus spot is a fixed length on the glass (p47)
	}
	FragColor = meta;   // pkg201: one value per pass, read at the centre: .r = 1 / SIGNAL_GAMMA, .g = interlace flag, .b = field shift code (pkg248: 0.25 / 0.75 field 0 / 1 signalled by the core, 0.5 none)
}
