# From the Spectrum to the Atari: how the port works

What was interesting, difficult or surprising. For the memory map, the build and the tests see [TECHNICAL.md](TECHNICAL.md).

## The plan

Umbra is a Z80 program written closely around the Spectrum 128. The port splits it in two:

| Part | How it got to the Atari |
|---|---|
| Rules of the game: flight, enemies, docking, trade, menus, the music data | translated from Z80 to 6502 **by a script** |
| Everything that draws, sounds or touches the hardware | **written again** for the 6502 |

So the game behaves like the original, and the time goes where it counts: into the drawing.

## Translating Z80 to 6502

[z80to6502.py](tools/z80to6502.py) does not read the source but the listing of the assembler sjasmplus. There all macros are expanded and
all addresses known. About 7,900 Z80 instructions go through it, and nobody edits the result by hand.

- **Registers:** A stays A. B C D E H L IX IY live in the zero page. HL and DE are stored low byte first, so they work directly as 6502 pointers.
- **Carry:** after a subtraction the 6502 has the opposite carry of the Z80. The script follows every carry through the whole program from where it is made
  to where it is used, and keeps it inverted where it only comes from subtractions and compares. Most corrections disappear that way.
- **Zero and sign:** used straight from the 6502 if nothing disturbs them in between, otherwise the result is remembered.
- **Self-modifying code:** the changed operands become normal variables.
- **Banks:** a call into another bank goes through a small stub that remembers the old bank on the stack.

Afterwards [optimize.py](tools/optimize.py) removes loads and stores that nobody needs. Changes to the game logic itself are few, and all of them are listed in [patch_z80.py](tools/patch_z80.py).

## Solid ships without filling a face

The idea comes from the original. No face is ever filled:

1. Every edge between two faces drops the **XOR of their two dither patterns** into a small buffer, once per line.
2. One running XOR over each line turns all of that into filled, shaded faces.

Nothing is sorted, and the time depends on the edges, not on the area. On the Atari the buffer is stored by columns: the page is the column, the low byte is the line.
That suits the index registers of the 6502. See [polygons.asm](atari/polygons.asm).

## Planets from dither tiles

Planets, suns and nebulae are rotated maps. Every 8x8 cell of the screen takes one sample and gets one dither tile, chosen by brightness **and** direction of the shading.
A full cell costs about 110 cycles. Only the edge of a planet is worked out to the pixel, so it stays round. See [sky.asm](atari/sky.asm).

Flying straight ahead leaves the sky as it is. Then only the cells are drawn again that a ship has flown over.

## Colour in a mode that has none

Hires on the Atari (ANTIC mode F) knows one colour. But a **player on top gives its hue to the lit pixels**; the black pixels only get a faint tint of it.
With fourfold width one bit of a player covers exactly one column of characters.

- **Cockpit:** four players, and the four missiles as a fifth colour. An interrupt changes the hues every 8 lines.
- **Logo:** no players, but the colour of the whole line, changed every 4 lines: bars of colour with the logo in front.
- **Planet at the station:** two players lie on top of each other on each half. Where they overlap the Atari ORs their hues, which makes **three colours out of two**.
  Every 2 lines they move along the edge of the disc. Which cell gets which colour is measured from the finished picture.

In flight the view stays black and white: there the picture moves too much for shapes of players that would have to be made anew every time.

## The title music: why it crackled, and why it crashed

The title uses all of POKEY: a 16 bit lead, noise, and 4 bit samples every 8 lines. The lead sounds like a SID, because a timer interrupt gives the two halves of its wave different lengths.

Every single half wave needs its interrupt in time. Next to the logo that went wrong: the colour interrupt used about 310 of every 456 cycles, up to **18 % of the half waves there got the wrong length**,
and that 50 times a second. This was the crackle.

The first cure was clever: **one routine that kept the processor for all 44 lines of the logo**, moved a player per letter, changed the colours and served the music at fixed lines.
It sounded right, and it passed every test in the emulator. **On a real Atari the title crashed after a few seconds.**

One weakness could be proved. When a timer interrupt starts in exactly the cycle in which ANTIC asks for its own, the 6502 loses ANTIC's. One loss was enough: the long routine then started below the logo
and ran into the vertical blank, which took it for a music interrupt and changed the wrong bytes of the stack. Repairing that alone did not stop the crash on the real machine.

So the clever parts went. Now there are no players in the title, only a short interrupt every 4 lines that changes three colours. It reads from the beam which bar it is, so a lost interrupt costs one bar for one frame.
And a vertical blank that comes in the middle of a music interrupt sets a flag instead of changing return addresses. The music waits less than before: 301 cycles at most instead of 551.

The test for it takes interrupts away, one by one and all together. See [dli_loss.py](tools/dli_loss.py).

## The AY music on POKEY

In the game the original music still computes the registers of an AY chip, 50 times a second, and [pokey.asm](atari/pokey.asm) turns them into POKEY's.
Three voices with exact pitch are too much for POKEY, so the **lowest voice** gets the two joined channels with 16 bit, where errors would be heard most.
It may only take them when it starts a note: moving a voice that is still sounding makes a click, and The Blue Danube had about 350 of them per minute before.

## Memory and loading

The program takes 155 KB in 12 banks. Each bank is packed on its own with Exomizer 3, and the loader unpacks straight into the bank. That made 64 KB of it.
The operating system is off during the game; the ROM area holds the two views and the cockpit.

## Where the time goes

One PAL frame has 35,568 cycles. A picture with one ship close by takes about 118,000, which gives 9 to 12 pictures per second. The profile is flat: no single routine is a big waste any more.

Two lessons from measuring:

- **Compare builds with the same scene.** In free play the ships drift apart, and a comparison once showed +70 % where +15 % was true.
- **Prove that the picture stays the same.** [same_picture.py](tools/same_picture.py) lets the old and the new build draw the same memory snapshots in a 6502 interpreter. Every pixel must be equal, and the cycles are exact.
