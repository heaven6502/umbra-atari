# Umbra for the Atari XL/XE

A 3D space flight game with solid ships, shaded planets, nebulae and round explosions, on an Atari 8-bit in hires.
This is a port of [**Umbra** for the ZX Spectrum 128](https://github.com/slvslvslv/zx-umbra) by [slvslvslv](https://github.com/slvslvslv).

![Title screen](media/title.gif)

## Download

**[⬇ Download umbra_a8_320kb_pal.xex](https://github.com/heaven6502/umbra-atari/raw/main/umbra_a8_320kb_pal.xex)** (64 KB)

You need an **Atari XL or XE with 320 KB or more** (Rambo, Compy, 576K, 1088K), PAL. In an emulator such as
[Altirra](https://www.virtualdub.org/altirra.html): choose XL/XE, PAL and 320K memory, then open the file.

**[♫ Listen to the title music](https://github.com/heaven6502/umbra-atari/raw/main/music/umbra_title.wav)** (WAV, 92 seconds, 8 MB; rendered by the Hardbass tracker, not recorded from the Atari)

**[📦 Complete package (zip)](https://github.com/heaven6502/umbra-atari/releases/download/atari-1.2/umbra_atari_1.2.zip)**: game, title music, screenshots and notes. All files are on the [release page](https://github.com/heaven6502/umbra-atari/releases/latest).

What is in this version: [release notes](CHANGELOG.md).

## In motion

Recorded in Altirra at true speed.

| | |
|---|---|
| ![Two pirates attack](media/fight.gif) Pirates attack | ![The hyperspace whirl](media/hyperspace.gif) Hyperspace, 50 pictures per second |
| ![Out of the station](media/launch.gif) Launch | ![Station with its planet](media/station.png) In the station |
| ![Star map](media/star-map.png) Star map | ![Fight with a pirate](media/fight.png) Two pirates |
| ![Title](media/title.png) Title | ![Loading screen](media/loading.png) Loading |

## The game

Launch, fight pirates and aliens, and collect the cargo they leave behind. Fly to the station and dock, sell your cargo,
repair and upgrade your ship. Then pick one of 32 stars on the map and jump. The stars marked **DEADLY** are where the aliens wait.

## Controls

| Action | Atari |
|---|---|
| Steer | joystick, O P Q A or the cursor keys |
| Fire, choose in menus | fire button or SPACE |
| Rocket | SELECT or M |
| Boost (not while enemies are near) | OPTION, B or RETURN |
| Jump to the chosen star | START, J or H |
| Invert up and down | I |
| **Help pages** (the game waits) | **HELP** |

![The six help pages](media/help.png)

## What is new on the Atari

- **Hires in black and white, with colour added:** players and missiles for the cockpit and the planets at the stations, bars of colour for the logo.
- **Title music:** a dream trance version of the original tune, made with the [Hardbass tracker](https://github.com/heaven6502/hardbass-tracker): a lead with the pulse of a SID, kick, snare and bass as 4 bit samples. In the game POKEY plays the original music.
- **Help pages** on the HELP key.
- The game logic is the original Z80 code, translated to 6502 by a script. Graphics, sound and the kernel are written for the Atari.

Speed: 25 pictures per second in open space, 16 and more with ships at a distance, 9 to 12 with one ship close by and about 7 with two.

## Good to know

- Developed and tested in the Altirra emulator. Versions 1.0 and 1.1 crashed at the title screen on a real Atari: please use 1.2 or later. NTSC was tried in the emulator only.
- Loading unpacks 155 KB, which takes about 4 seconds on top of the drive.

## How the port works

**[From the Spectrum to the Atari](PORTING.md)**: how a script translated the Z80 code, how the ships are filled without filling a face, colour in a mode that has none,
and why the title crashed on a real Atari.

## Source code

Memory map, building and testing: [TECHNICAL.md](TECHNICAL.md).

| Folder | |
|---|---|
| [atari](atari) | the 6502 source (MADS) |
| [original](original) | the ZX Spectrum version, untouched, with its own [README](original/README.md) |
| [z80](z80) | its source with the changes for the port, made by `tools/patch_z80.py` |
| [tools](tools) | translator, build, tests |
| [text](text), [music](music) | help pages, title song and its WAV |

## Credits

- **Original game:** slvslvslv, 2026
- **Atari version:** Heaven, with Claude
- **Title music player:** Hardbass tracker by Heaven, based on the bass routine by HARD
- **Docking music:** *The Blue Danube* by Johann Strauss
- **Tools:** Exomizer 3 by Magnus Lind, MADS by Tebe

## Licence

[MIT](LICENSE), like the original. The Exomizer unpacker (`atari/exodecrunch3.inc`) has its own licence, at the top of the file.
