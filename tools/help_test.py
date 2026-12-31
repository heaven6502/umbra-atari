"""help_test.py build, then help_test.py <out.png> [title|flight|station|map|over|pages] - presses HELP there, goes back, compares picture and memory with the moment before.
pages: every page as a contact sheet"""
import sys, threading, os
from run import *; import play as P
import subprocess
from sample_timing import quiet
TEST = 'build/umbra_test_keys.xex'
if 'build' in sys.argv:                      # the same program, only the keys come from memory (hardware.asm)
    subprocess.run([os.environ.get('MADS', U + '../../mads.exe'), 'main.asm', '-c', '-d:TEST_KEYS=1', '-o:../build/umbra_test_raw.xex', '-t:../build/umbra_test.lab'], cwd=U + 'atari', check=True, capture_output=True)
    subprocess.run([sys.executable, 'pack.py', 'build/umbra_test_raw.xex', TEST], cwd=U + 'tools', check=True, capture_output=True); print('built'); raise SystemExit
from PIL import ImageChops
where = sys.argv[2] if len(sys.argv) > 2 else 'flight'
threading.Timer(80, lambda: (print(where, 'HANGS', flush=True), os._exit(1))).start()
WAY = {'title': '', 'pages': '', 'flight': 'fire 10 none 500', 'station': 'fire 10 none 500', 'map': 'fire 10 none 500', 'over': 'fire 10 none 500'}
L = LAB; view = lambda a: b''.join(a.peek(p, 256) for r in ((0xC000, 0xD000), (0xD800, 0xF400)) for p in range(*r, 256))
KEYS = {'HELP': 0x11, 'ESC': 0x1C}
def press(a, k, n=5): a.poke(0x32F0, KEYS[k]); a.poke(0x32F1, 0xFB); a.frame(n); a.poke(0x32F1, 0xFF); a.frame(20)
with connect() as a:
    quiet(a); a.config('memory', '320K'); a.boot(U + TEST); a.frame(540); a.poke(0x32F1, 0xFF); P.play(a, WAY[where].split()); shown = lambda: a.peek(L['help_is_shown'])[0]
    if where in ('station', 'map'):
        a.poke(L['leave'], L['LV_DOCK'])
        for i in range(60):
            a.frame(20)
            if a.peek(L['state'], 2) == bytes([L['stDocked'] & 255, L['stDocked'] >> 8]): break
        a.frame(420)
    if where == 'over': a.poke(L['leave'], L['LV_DEAD']); a.frame(300)
    if where == 'map': P.play(a, 'down 6 none 20 down 6 none 20 down 6 none 20 fire 6 none 150'.split())
    pics = [shot(a)]; t0 = a.peek(L['ticks'])[0]; press(a, 'HELP'); print(where, 'help is shown', shown())
    pics.append(shot(a))
    if where == 'pages':
        for i in range(a.peek(L['help_page_now'])[0], L['HELP_PAGES'] - 1): P.play(a, 'right 4 none 8'.split()); pics.append(shot(a))
        P.play(a, 'right 4 none 8'.split()); print('after the last page', a.peek(L['help_page_now'])[0]); P.play(a, 'left 4 none 8'.split()); print('back', a.peek(L['help_page_now'])[0]); pics.pop(0)
    else:
        v = view(a); saved = v[0x800:]; a.frame(100); w = view(a); print('memory of the game changed while waiting', sum(x != y for x, y in zip(saved, w[0x800:])))
    k = 'HELP' if where != 'flight' else 'ESC'; press(a, k); print('closed by', k, 'shown', shown(), 'wanted', a.peek(L['help_wanted'])[0]); pics.append(shot(a)); a.frame(100); pics.append(shot(a))
    s = a.peek(L['shown_view'])[0]; n = 0
    for i in range(100):
        a.frame(1); x = a.peek(L['shown_view'])[0]; n += x != s; s = x
    print('pictures/s', n / 2, 'title music', a.peek(L['title_music_is_on'])[0]); P.play(a, ['none']); press(a, 'HELP'); P.play(a, 'fire 5 none 10'.split()); print('closed by fire, shown', shown(), 'leave', a.peek(L['leave'])[0], 'title music', a.peek(L['title_music_is_on'])[0]); a.profile_start('insns') if 0 else None
    P.sheet([p.crop((40, 24, 296, 216)) for p in pics], 3 if where == 'pages' else 4).save(sys.argv[1])
sys.stdout.flush(); os._exit(0)
