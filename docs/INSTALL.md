# Install and use

## What you need

* **RetroArch with Slang shader support** (Vulkan video driver recommended; developed and tested on RetroArch 1.22.2 / Vulkan on Batocera v44). Batocera, Windows, Linux and macOS builds all use the same files.
* A **3840x2160 SDR display**. The tube face is a 4:3 area (2688x2016) centred on a 3840x2160 frame, and the mask is drawn on the real sub-pixels of the panel. It also runs at lower resolutions: the face scales with the screen (1344x1008 at 1080p, 1792x1344 at 1440p, the same 70 % x 93 % of the screen) with a coarser mask (see Other displays).
* A GPU that can run a 23-pass chain at 4K. See "Performance" below.

## What is in the zip

```
shaders/
  VCRT/
    VCRT_Astro_City_MS9-29_AUTO_Physics.slangp
    VCRT_Aero_City_MS9-29_24kHz_Physics.slangp
    VCRT_Blast_City_MS2931_AUTO_Physics.slangp
    VCRT_Sony_KV-32XBR48_Physics.slangp
    shaders/vcrt/   (the shader passes and two small textures; do not rename or move)
    README.txt
```

The presets find their shaders by relative path (`shaders/vcrt/...` next to the preset), so keep the `VCRT` folder together.

## Install: RetroArch (Windows, Linux, macOS)

1. Close RetroArch.
2. Unzip the release into your RetroArch folder so that `shaders/VCRT/` sits inside RetroArch's `shaders` folder (next to `shaders_slang`). If RetroArch uses a different shaders directory (Settings > Directory > Video Shaders), put the `VCRT` folder there instead.
3. Start RetroArch and a game.

## Install: Batocera

1. From another PC, open the Batocera share (`\\BATOCERA\share` on Windows, `smb://batocera/share` on macOS / Linux) and go to `shaders`. If it does not exist, create it (`/userdata/shaders/`).
2. Copy the `VCRT` folder from the zip into it, so you have `/userdata/shaders/VCRT/VCRT_Astro_City_MS9-29_AUTO_Physics.slangp` and so on.
3. Start a game and open the RetroArch menu in the game (the in-game RetroArch menu hotkey of your controller mapping).
4. Per the Batocera wiki, a per-system preset can also be set in `/userdata/system/batocera.conf` with `<system>-renderer.shader=VCRT/<preset name without .slangp>`. We have not tested that route; the in-game menu route below is the one we use.

## Load a preset

1. In game, open the RetroArch menu: **Quick Menu > Shaders**.
2. **Video Shaders: On**.
3. **Load Shader Preset** and browse to the `VCRT` folder. Pick one preset (Astro for most arcade games; Sony for console games on a consumer TV).
4. **Shader Parameters** lists every control. The list starts with `[ VCRT INPUT SIGNAL ]` (readout and pixel clock), then `[ VCRT ]`. Everything is explained in [PARAMETERS.md](PARAMETERS.md).

To keep the preset for a core or a game: **Quick Menu > Shaders > Save > Save Core Preset** (or Content Directory / Game Preset). That saves your parameter changes without touching the shipped files.

## Recommended RetroArch and display settings

These are the settings the presets were calibrated with.

| Where | Setting |
|---|---|
| Settings > Video | Video driver **Vulkan**; Fullscreen; resolution 3840x2160 |
| Settings > Video > Scaling | **Aspect ratio: 4/3** (a fixed 4:3 viewport; on Batocera it also keeps the bezel), **Integer scale: Off**. The shader draws its own 4:3 tube face and fits it inside the viewport, so a fixed 4:3 viewport gives the same tube size on every core and every core option. With Core Provided the tube shrinks whenever a core reports a narrower aspect (for example snes9x set to uncorrected, 8:7, about 8% smaller). With Full the face is centred in a 16:9 viewport, and on Batocera Full removes the bezel. Do not use Overscale or Smart integer scaling. |
| Settings > Video > Output | Video filter: leave it to the preset (the presets set it); HDR **off** (SDR only) |
| Display | Game mode on; RGB 4:4:4 / full chroma (no chroma subsampling); BT.709; display gamma 2.2 |
| Shader Parameters | `PANEL_GAMMA` = your display's gamma (2.2); `VCRT_SUBPX` = your panel's sub-pixel layout; `VCRT_PANELH` = your panel's native height |

Set `VCRT_SUBPX` first: the default (1) is an ordinary RGB panel. For an LG WOLED (R-W-B-G) use 3; for a BGR panel 2. The mask will look wrong on the wrong layout. `VCRT_SUBPX_CAL` (boxes or dots, then off) is a test card that shows which layout your panel has.

Use `VCRT_GAMMA_CAL` (on, then off) to show a built-in gamma pattern if you want to check `PANEL_GAMMA` on your display.

## Which preset for which game

* **Astro**: 15 kHz arcade boards (most 1980s-90s arcade games). Shows the whole raster.
* **Aero**: arcade boards at 24 kHz.
* **Blast**: high-resolution arcade and console content (Dreamcast, GameCube, PS2 and similar; tri-sync 15 / 24 / 31 kHz).
* **Sony**: consoles on a consumer TV (NES, SNES, Mega Drive, Saturn, PC Engine, PlayStation). The set hides the outer lines like a TV does (224 of 240 lines visible).

### The pixel clock and the readout

A CRT has no aspect flag: the picture is as wide as the beam spends time drawing the line, which is the board's pixel clock against the monitor's video window. `VCRT_BOARD_CLK` is **Auto** by default. It looks the clock up from the frame size and the refresh rate the core reports (arcade boards from MAME / FBNeo timing data; on the Sony preset also the NES, SNES, Mega Drive, PlayStation, Saturn, PC Engine, Nintendo 64 and Neo Geo CD rules). So a 256-pixel board on a 6.00 MHz clock sits narrower on the face with bars at the sides, and a picture longer than the window is cropped at the glass. That is what the real monitor does. A game that is not in the table fills the face. Set it to **0 (Off)** to make every picture fill the face, or **2 (Manual)** and type the clock with the three digit lists (6.14 MHz is 6 / 1 / 4).

Turn on `FPS_READOUT` to see what the shader found. The box in the top-left corner shows R refresh rate, H mains-hum beat, A actual frame rate, **P the pixel clock in use** (`--.--` = none), **S the width-coil position in %**, and **V the number of source pixels across the glass**. On the Sony preset, V lets you set `VCRT_WINDOW_LINES` by the number.

### Vertical (TATE) games

Turn `TATE` on and let the core rotate the picture (for MAME, set the core's Screen Rotation Mode to **libretro**).

### Where does the picture start?

A CRT draws what the signal gives it; it does not re-centre a game. Each game places its own picture inside the raster. The core decides which lines of the raster it hands the shader (for example the PC Engine core's Initial / Last Scanline). For a consumer-signal game that sits too low, use the Sony preset (which models the TV's hidden lines) or raise the core's Initial Scanline: that is the V-position pot. Full discussion in the Known limits section of the README.

## Other displays

* **1080p**: set `VCRT_PANELH` to 1080. The mask lattice is rounded to whole pixels at low resolution, so it is coarser; the picture is otherwise the same, and the glass takes the same share of the screen as at 2160p (Release 1.3.1).
* **1440p**: set `VCRT_PANELH` to 1440.
* **8K**: not tested; there is a spill margin at the face edge we have not verified.
* **HDR**: not supported. The chain is calibrated for SDR.
* **LCD / non-WOLED panels**: set `VCRT_SUBPX` to 1 (RGB) or 2 (BGR). Black level and contrast are then limited by the backlight, as with any LCD.

## Performance

The chain is heavy: 23 passes at 4K. On the development machine (ASRock DeskMini X300, Batocera v43) 240p content ran at about 56 to 60 fps, which is why the chain was kept lean. If the frame rate is low:

1. Check you are on **Vulkan**.
2. Make sure no other shader or overlay is on top.
3. Reduce the output resolution (and set `VCRT_PANELH` to match).

## Troubleshooting

| Symptom | Fix |
|---|---|
| "Invalid #pragma parameter line" or the preset will not load | The `shaders/vcrt` folder must be next to the preset; do not move or rename files inside `VCRT`. |
| "Failed to compile shader" with `Failed to find format "R32G32_SFLOAT"` in the log | A bug in some RetroArch development (nightly) builds from late 2026: their shader format parser rejects the names `R32G32_SFLOAT` and `R16G16_SFLOAT`. Release 1.1 and earlier use `R32G32_SFLOAT`; **Release 1.2 avoids it.** Alternatively use a stable RetroArch release (1.22.2 or earlier). |
| NVIDIA (Windows, Vulkan): a sharp circle with the picture normal inside and only green outside, scanlines look coarse | Fixed in **Release 1.2**. Releases 1 and 1.1 declared "relaxed" 16-bit precision (`precision mediump float`) in 19 shaders; NVIDIA's Vulkan driver runs that in half precision, which overflows the convergence maths. 1.2 declares full precision. Switching the video driver to glcore also hid it. AMD / Mesa drivers were never affected. |
| Picture is stretched or the face is off-centre | Aspect ratio **4/3**, integer scale **Off**. |
| Picture is narrower than the screen, with black bars at the sides | Normal with the pixel clock on Auto: the board's clock makes the picture that wide (read P in the readout). Set `VCRT_BOARD_CLK` to 0 to fill the face. If the readout shows a clock that is wrong for your core, use Manual. |
| Picture is cropped at the left and right | The board's clock gives a picture longer than the monitor's window (a slow clock). A real set does the same; `GEO_HSIZE` (negative) pulls the picture in, or set `VCRT_BOARD_CLK` to 0. |
| Mask shows green / magenta fringes | Wrong `VCRT_SUBPX`. Set it to your panel: 3 = LG WOLED, 1 = RGB, 2 = BGR (the `VCRT_SUBPX_CAL` test card shows which). |
| Magenta / green colour fringes on the picture in a normal (non-Game) TV picture mode | A TV picture mode other than Game usually subsamples colour (4:2:2 / 4:2:0), which cannot carry the fine red / green / blue phosphor stripes. Use **Game mode** (4:4:4). If you cannot, try `VCRT_CHROMA` = 1 (Mask Colour: Neutral). |
| Picture too dark | A real CRT is only about 144 nit at 42 ft-L; the beam limiter also dims big white areas. Check `PANEL_GAMMA`, and your TV's brightness / picture mode (Game mode, no dynamic contrast). |
| Hum bend on the picture | Intentional (mains hum). `MAINS_SEL` 0 (Auto, the default) locks it to the refresh rate; choose 1 / 2 for 50 / 60 Hz mains (set 1 in the UK / EU to see 60 Hz content beat against it). |
| Batocera: the bezel disappears when Game Aspect Ratio is Full | Seen on Neo Geo CD in Batocera v44 (SNES and Mega Drive on the default Core Provided were not affected): with Game Aspect Ratio = **Full** Batocera writes no bezel for that system, and with **4/3** (or Core Provided) the bezel returns. This is Batocera's own rule (`bezel()` in `batocera_launch_libretro/emulator.py`): ratio `full` returns no bezel, and so does any numeric ratio wider than 4:3 (16/9, 16/10 and so on). 4/3 and Core Provided keep it. The shader draws the same 4:3 face either way (in a 4:3 viewport it fills it, in a 16:9 viewport it sits centred), so use 4/3 on any system where you want the bezel. A viewport narrower than 4:3 shrinks the face to fit it. |
| Edge of a pulled-in raster shows a coloured line | A partly lit triad tints, as on a real mask tube. Not a bug. |

For a bug report please send the preset name, RetroArch version, video driver, display and resolution, core and game, and a screenshot.
