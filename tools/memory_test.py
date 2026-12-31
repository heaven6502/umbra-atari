"""memory_test.py <type> [ntsc] - does it start on this machine? Prints the state, saves a picture"""
import sys
from run import *
with connect() as a:
    if 'ntsc' in sys.argv: print({k: v for k, v in a.config('machine', '800XL').items() if k == 'video'})
    try: a.config('memory', sys.argv[1])
    except Exception as e: print(sys.argv[1], 'refused', e); raise SystemExit
    a.boot(U + 'umbra.xex'); a.frame(600); t = a.peek(LAB['ticks'])[0]; a.frame(10)
    ok = (a.peek(LAB['ticks'])[0] - t) & 255 == 10
    shot(a).save(U + 'build/mem_%s.png' % sys.argv[1]); print(sys.argv[1], 'runs' if ok else 'does not run', 'banks', a.peek(0x200, 11).hex())
    a.config('memory', '320K')
