# Umbra – source code

Z80 assembly for the ZX Spectrum 128, +2, +2A and +3, for the assembler [sjasmplus](https://github.com/z00m128/sjasmplus).

**Only the program:** `sjasmplus main.asm` makes `umbra.sna`, a 128K snapshot that starts in an emulator.

**Everything:** `./build.sh` draws the graphics again, compiles the game and makes the tape `umbra.tap`.
It also needs Python 3 with numpy.

**+3 disk:** From the repository root, run `python3 source/graphics/disk.py umbra.tap umbra-plus3.dsk`.
This uses SjASMPlus and the existing tape image. Mount the disk in drive A: of a Spectrum +3 and select **Loader**.

- `*.asm` – the program; `main.asm` includes everything else, `mem.asm` shows the memory map
- `graphics/` – scripts that draw the graphics straight as Spectrum pixels and colours, the loading
  picture (`loading.scr`, a plain Spectrum screen) and the tape maker
- `data/` – what the program includes: the drawn graphics, 3D models, music, stars and tables

| Script | Draws |
|---|---|
| `gen_tables.py`, `zxart.py` | planets, suns, nebulae, dither patterns, colours, maths tables |
| `art.py` | letters, cockpit, title logo, laser bolts |
| `sprites.py`, `marks.py` | round parts of the ships, eyes and docking ports |
| `tunnel.py` | hyperspace whirl and launch tunnel |
