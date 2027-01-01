# Changelog of the Atari version

The changes of the ZX Spectrum version are in [original/CHANGELOG.md](original/CHANGELOG.md).

## 1.2 – 2027-01-01

- **Fixed: crash on real hardware at the title screen**, after a few seconds. The emulator never showed it. The colours of the logo and the music interrupts are written again, much simpler: bars of colour behind the logo instead of players, and no more changes to return addresses on the stack.
- Interrupts of the serial bus are switched off at the start, in case a disk device left them on.

## 1.1 – 2026-12-31

- The Blue Danube at the stations crackled: notes that were still sounding moved to another channel of the sound chip. Now they stay. The fight music gains as well.

## 1.0 – 2026-12-31

First release, based on Umbra 1.1 for the ZX Spectrum 128. For the Atari XL/XE with 320 KB, PAL.

**The game**
- The complete game: launch, flight, fights, docking, market, shipyard, star map with 32 stars, title and game over.
- Joystick and keyboard; START, SELECT and OPTION jump, fire a rocket and boost.
- Key **I** inverts up and down, as in version 1.1 of the original.

**New on the Atari**
- Colours by players and missiles: title logo, cockpit, and planets in three colours at the stations and on the star map.
- Title music of its own: a dream trance version of the original tune with a SID-like lead and 4 bit samples. Listen: [umbra_title.wav](music/umbra_title.wav).
- Six help pages on the key **HELP**. The game waits meanwhile.
- Credits on the loading screen.

**Improved on the way to the release**
- Fights are faster: the translated code and the drawing of the ships were optimised.
- The title music crackled, because the colours of the logo held up its interrupts. Now one routine does both.
- The file is packed with Exomizer: 64 KB instead of about 155 KB.

**Known limits**
- Tested in the Altirra emulator only, not on a real Atari and not on NTSC.
- Close fights run at 7 to 12 pictures per second.
