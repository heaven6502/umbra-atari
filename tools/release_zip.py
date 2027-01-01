"""release_zip.py <version> - build/umbra_atari_<version>.zip: the game, title music, pictures, notes, licence"""
import pathlib, sys, zipfile
R = pathlib.Path(__file__).resolve().parent.parent; v = sys.argv[1]; top = 'umbra_atari_%s/' % v
TEXT = """UMBRA for the Atari XL/XE, version %s

Start:    umbra_a8_320kb_pal.xex
Needs:    Atari XL or XE with 320 KB or more, PAL. In Altirra: XL/XE, PAL, 320K memory.
Keys:     press HELP in the game.

Steer     joystick, O P Q A or the cursor keys
Fire      fire button or SPACE
Rocket    SELECT or M
Boost     OPTION, B or RETURN
Jump      START, J or H
Invert    I

Original game for the ZX Spectrum 128: slvslvslv, github.com/slvslvslv/zx-umbra
Atari version: Heaven, with Claude, github.com/heaven6502/umbra-atari
Title music player: Hardbass tracker by Heaven, based on the bass routine by HARD
Docking music: The Blue Danube, Johann Strauss
Unpacker: Exomizer 3 by Magnus Lind

Developed and tested in the Altirra emulator. Versions 1.0 and 1.1 crashed at the title
screen on a real Atari, fixed in 1.2. NTSC was tried in the emulator only.
Licence: MIT, see LICENSE.txt
""" % v
out = R / ('build/umbra_atari_%s.zip' % v)
with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    z.writestr(top + 'README.txt', TEXT.replace('\n', '\r\n'))
    for f, n in [('umbra_a8_320kb_pal.xex',) * 2, ('music/umbra_title.wav', 'umbra_title.wav'), ('LICENSE', 'LICENSE.txt'), ('CHANGELOG.md',) * 2, ('PORTING.md',) * 2]: z.write(R / f, top + n)
    for p in sorted((R / 'media').glob('*.png')): z.write(p, top + 'screenshots/' + p.name)
print(out.name, out.stat().st_size, zipfile.ZipFile(out).testzip() or 'ok', *[i.filename for i in zipfile.ZipFile(out).infolist()], sep='\n  ')
