"""real_atari.py - three files for a crash that only the real machine shows: build/real_atari/. 1 = the game as it is, 2 = title without music
(no timer interrupts), 3 = title without colours (no display list interrupts). The one that runs names the culprit"""
import os, shutil, subprocess, sys
from run import U
O = U + 'build/real_atari/'; os.makedirs(O, exist_ok=True); shutil.copy(U + 'umbra.xex', O + 'umbra_1_normal.xex')
for n, d in (('umbra_2_no_title_music', 'TEST_NO_TITLE_MUSIC'), ('umbra_3_no_title_colours', 'TEST_NO_TITLE_COLORS')):
    subprocess.run([os.environ.get('MADS', U + '../../mads.exe'), 'main.asm', '-c', '-d:%s=1' % d, '-o:../build/%s_raw.xex' % n], cwd=U + 'atari', check=True, capture_output=True)
    subprocess.run([sys.executable, 'pack.py', 'build/%s_raw.xex' % n, 'build/real_atari/%s.xex' % n], cwd=U + 'tools', check=True, capture_output=True)
    print(n, os.path.getsize(O + n + '.xex'))
