"""pack_test.py - stops where the loader starts the game and compares every bank with the program before packing"""
import time
from run import *
from pack import pieces, join, R
want = [join(p) for k, v, p in pieces(R / 'build/umbra_raw.xex')[1:]]
with connect() as a:
    a.config('memory', '320K'); go = LAB['start_game']; a.boot(U + 'umbra.xex'); n = 0; a.bp_set(go); a.resume()
    for i in range(80):
        time.sleep(.3); p, q = (int(a.regs()['PC'].strip('$'), 16) for _ in 'ab')
        if p == q == go: break
    print('stopped at', hex(p), 'expected', hex(go)); a.pause(); banks = a.peek(LAB['found_banks'], 16); bad = 0
    for i, (s, d) in enumerate(want):
        a.hwpoke(0xD301, banks[i] if i < len(want) - 1 else 0xFF); g = b''.join(a.peek(s + j, min(256, len(d) - j)) for j in range(0, len(d), 256))
        diff = [j for j in range(len(d)) if g[j] != d[j]]; bad += len(diff); print(i, hex(s), len(d), 'different', len(diff), [hex(s + j) for j in diff[:4]])
    print('bytes different', bad); a.bp_clear_all()
