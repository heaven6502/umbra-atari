# How the Atari version of Umbra works

The game itself, download and keys: [README.md](README.md). The story of the port and its tricks: [PORTING.md](PORTING.md).

## What is different from the original
- The view has one brightness instead of colours: every colour pair became a dither density (`tools/tables.py`), clouds are kept dim on purpose.
- A planet's shading no longer flips for a moment when the sun direction exceeds 16384: the original 8 step multiplication overflows there.
- Players and missiles colour the logo, the cockpit and, when docked, the planet (`atari/colors.asm`, `colorset.asm`; shapes from `tools/tables.py`). The view in flight stays black and white.
- RANGE is inverted when the laser reaches the target (it was green).
- The tunnels are drawn with characters (ANTIC mode 2, dither tiles as letters), 50 pictures per second. The corridor is a new, simpler one.
- POKEY plays the AY music: lowest voice on the joined channels 1+2, the others on 3 and 4; drums replace the tone of their voice.
- The title has its own music: a dream trance version of the original tune (same notes, chords and tempo) with the player of the Hardbass tracker: SID pulse lead on channels 1+2, hats on 3, kick, snare and bass as 4 bit samples on 4. The game keeps its AY music.
- Speed in Altirra: title about 10 pictures/s (12 with the old music), 25 pictures/s in open space, 16 and more with ships at a distance, 9.5-12 with one ship close by, about 7 with two of them (the cockpit colours cost about 4 %) (the Spectrum: 21-23).

## How it is made
`python tools/build.py` builds `umbra.xex` (the download, `umbra_a8_320kb_pal.xex`, is a copy of it); with `-t` it translates the Z80 source again. It needs:

| Tool | Where the build looks | or set |
|---|---|---|
| Python 3, Node.js | in the path | |
| [MADS](https://github.com/tebe6502/Mad-Assembler) | `../../mads.exe` | `MADS` |
| Exomizer 3 | `../../Mad-Assembler-2.1.6/examples/compression/exomizer/pc/` | `EXOMIZER` |
| [Hardbass tracker](https://github.com/heaven6502/hardbass-tracker) (`core.js`, for the title song) | `../hardbass_tracker/` | |
| sjasmplus, only for `-t` | `../../zxspectrum/sjasmplus/` | `SJASMPLUS` |
| AltirraBridge, only for the tests | `../AltirraBridge-nightly-windows-x86_64/` | `ALTIRRA_BRIDGE` |

MADS writes `build/umbra_raw.xex` (155 KB); `tools/pack.py` packs each piece with Exomizer 3 into `umbra.xex` (62 KB). The loader unpacks from $8000 into the bank, about 4 seconds in all.

**Changing the help pages:** edit `text/help.txt` (32 letters x 22 lines per page, checked by `tools/help_pages.py`) and run the build. The credits stand there on the last page and once more in `atari/loader.asm` (loading screen).

**Changing the title music:** open `music/umbra_title.json.hbs` in the Hardbass tracker, save it there again, run the build. `tools/title_song.js` made this song from the notes of the original; running it again overwrites your changes. The player here has the SID pulse, but no tones on channel 3.

    original/  the repository, untouched          z80/   port source tree, written by patch_z80.py (do not edit)
    tools/patch_z80.py + z80_atari/  changes to the Z80 source, Atari memory map, list of native routines
    tools/z80to6502.py, translate.py  sjasmplus listing -> atari/gen/*.asm (logic, AI, menus, ships, music)
    tools/optimize.py, paths6502.py   optimizer for the translated code, vertex paths of the models
    tools/tables.py   palettes, tiles, pictures, edge and tunnel tables
    atari/*.asm       written by hand: kernel, flight, sky, polygons, balls, vectors, objects, shipmath, cockpit, pokey, tunnel, loader

| Address | Contents |
|---|---|
| $0200-$30FF | resident code, display lists, tables of squares |
| $3110-$320F | places of the players on the planet |
| $3300-$37FF, $3C00-$3FFF | shapes of the players: cockpit or planet; second set for the planet ($3210 display list of the help pages, then free; $32F0/1 keys of the test build) |
| $3800-$3BFF | title music: interrupts, two sample buffers, start and stop, rest free (page $1F00: colours of the title, behind them `help_kernel.asm`) |
| $4000-$7FFF | bank: ship, maps A, maps B, logic, game1, game2, balls, hud, sound, art, start image of $8000, title music (12 of the 16 banks of a 320 KB machine) |
| $8000-$BFFF | tables, tiles, objects, polygon buffer $A100 |
| $C000 / $E000 | the two views (32x128 lines each), $D800 cockpit, $F000 cell attributes, $F400 lists of cells |

Things to know
- A player over GR.8 gives its hue to the lit pixels (their luminance is COLPF1) and a dark tint to the black ones, so its shape has to follow the picture.
- P/M DMA runs only in the 64 lines below the view (a display list interrupt switches it on and off), when docked in the whole picture. The row is read from VCOUNT, nothing is counted.
- Title: no players. `title_colors` changes COLPF2 (hue of the pixels), COLBK (border) and COLPF1 every 4 lines; VCOUNT says which bar. The first version had one object per letter and a 44-line routine; it crashed on a real Atari. `logo_test.py` checks the colours.
- Planet when docked, three colours: two overlaid fourfold players per half (PRIOR bit 5 ORs their hues), moved along the edge every 2 lines where needed (26 interrupts).
  `planetShapes` counts the pixels of every 8x8 cell of the finished picture and picks dark, middle or light; the limits are where the original changed its ink.
  The shapes go into the set that is not shown and appear with the page flip. Hues: `planet_first`, `planet_second`, `planet_mix` in colorset.asm.
- The cockpit display list ends with a jump to view A: the interrupt must set DLISTL/H on **every** frame.
- Lost interrupts: a 6502 loses a DLI or a vertical blank when an IRQ sequence begins in cycle 4 of its line. In the title every interrupt must be able to go missing. `tools/dli_loss.py` takes them away, `tools/title_stress.py phase|ram` restarts the timers at odd moments or fills unused memory with garbage (`UMBRA_MACHINE="video=ntsc"` and others), `tools/real_atari.py` builds the title without music or without colours to find a culprit on the real machine.
- A vertical blank in the middle of a music interrupt only sets `music_is_due`; the interrupt does the work when it is over, or the next one. Nothing on the stack is changed.
- AY music: a voice that goes on sounding stays on its POKEY channel, only a new low note may take the exact channels 1+2. Without that rule the waltz moved sounding voices about 350 times a minute, and each move clicked.
- Title music: the samples lie in the bank, the vertical blank copies the next 39 into a buffer outside, so the interrupt switches no bank. The colour interrupts hold up the music by 2 lines at most (a half wave is reloaded after 301 cycles at the latest, `pulse_test.py`). No half wave may be shorter than `SHORTEST_HALF_WAVE` (600 cycles). Move the start line of timer 4 (`SAMPLE_TIMER_START_VCOUNT` and the WSYNCs in `title_player.asm`) and the samples beside the logo may come late: check with `tools/sample_timing.py`, the lead with `tools/pulse_test.py`.
- Help (`help.asm` in bank art, `help_kernel.asm`): `readInput` does not return until the page is closed, so the game stands still. Letters and screen borrow $C000-$C7FF of view A and give them back. The vertical blank remembers the key for 25 frames, because the game asks only once per picture; pressed in a tunnel, the page opens afterwards or not at all.
- `common.asm` lies at the same address in game1 and game2.
- `.align` needs a fill value (`.align $100,0`), otherwise the segments of the XEX break.
- A stub `x_name` calls a routine in another bank; the old bank waits on the stack.
- The music interrupt writes $15-$1D and $9C-$A3 at any time. After a change in the zero page run `tools/zp_use.py`: the interpreter runs no interrupts, so `same_picture.py` cannot see such a clash.

## Tests
Pictures and GIFs of the project page: `page_pictures.py`. `keys_test.py` and `same_picture.py` need a 6502 interpreter in Python that is not in this repository (`CPU6502`).

The rest (tools/, AltirraBridge server needed: see run.py for the log file it expects)
`play.py` script + contact sheet, `pilot.py` autopilot looking for hangs, `systems.py` all 32 stars, `states_test.py` docking/fight/end,
`fight.py` + `prof.py` speed with bank aware profile, `voice_hops.py` the four AY songs on POKEY: clicks, lost voices, pitch (interpreter), `dock_values.py` POKEY registers of every frame when docked, `memory_test.py`, `sun_test.py`, `keys_test.py` (interpreter).
Colours: `color_test.py` contact sheet, `logo_test.py` every pixel of the logo, `color_watch.py title|dock` every frame of the screen changes, `planet_test.py` all types of planets, `planet_steady.py` flicker and pictures/s when docked (station 10, star map 25).
Title music: `title_music_test.py [frames] [skip]` every frame against the tracker's own calculation, `sample_timing.py` evenness of the samples, `pulse_test.py [skip] [rounds]` length of every half wave of the lead, `title_soak.py [frames]` does the title keep running. Help: `help_test.py build`, then `help_test.py <out.png> title|flight|station|map|over|pages` (a test build that reads the keys from memory: the bridge cannot hold a key down). Packing: `pack_test.py` compares all banks after unpacking.
Speed: `same_picture.py` draws the snapshots in `build/snaps` with an old build (`build/before`) and the new one in a 6502 interpreter: screen and game state
must be equal, and it prints exact cycles. `exact_prof.py 60 close` = profile of the same pictures, `close_fight.py old|new` = pictures/s with the enemy held in place.
`bench.py` is no use for comparing builds: the ships drift out of view and an empty sky always gives 25.

## Open
Not tried on a real Atari or on NTSC. Close fights are limited by the processor (about 118000 cycles per picture with one ship), and the profile is flat:
no single routine is a big waste any more. A tile cache for the sky does not pay: only 2 of 28 cells keep their tile while turning.
