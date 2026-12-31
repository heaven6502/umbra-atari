"""title_soak.py [frames] - does the title keep running? The emulator halts when the program crashes, so every step has a time limit"""
import sys, threading, os, time
from run import *
N = int(sys.argv[1]) if len(sys.argv) > 1 else 20000
def late(): print('HANGS after', done, 'frames', flush=True); os._exit(1)
done = 0
with connect() as a:
    a.config('memory', '320K'); a.boot(U + 'umbra.xex'); s = set()
    while done < N:
        t = threading.Timer(15, late); t.start(); a.frame(97); s.add(a.regs()['S']); t.cancel(); done += 97
    k = a.peek(LAB['ticks'])[0]; a.frame(50); print('ran', done, 'frames, music on', a.peek(LAB['title_music_is_on'])[0], 'ticks go on', (a.peek(LAB['ticks'])[0] - k) & 255 == 50, 'stack', min(s), max(s))
