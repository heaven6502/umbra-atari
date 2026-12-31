"""dock_values.py station|map|market <out> [frames] [move] - The Blue Danube when docked: POKEY registers of every frame, to compare the screens"""
import sys, pickle
from run import *; import play as P
from sample_timing import quiet
L = LAB; where = sys.argv[1]; N = int(sys.argv[3]) if len(sys.argv) > 3 else 700
with connect() as a:
    quiet(a); a.bp_clear_all(); P.play(a, 'boot fire 10 none 500'.split()); a.poke(L['leave'], L['LV_DOCK']); a.frame(1500)
    P.play(a, {'station': 'none 78 none 206', 'map': 'down 6 none 20 down 6 none 20 down 6 none 20 fire 6 none 200', 'market': 'down 6 none 20 none 52 fire 6 none 200'}[where].split())
    o = []
    for i in range(N):
        if 'move' in sys.argv: a.joy(0, 'down' if i % 90 < 6 else 'centre', False)        # through the lines, one every 90 frames
        a.frame(1); p = a.pokey(); o.append((a.peek(L['ticks'])[0], tuple(p[k + str(c)] for c in (1, 2, 3, 4) for k in ('AUDF', 'AUDC')) + (p['AUDCTL'], p['IRQEN'])))
    shot(a).save(U + 'build/dock_%s.png' % where); pickle.dump(o, open(sys.argv[2], 'wb')); print(where, len(o), 'page', a.peek(L['page'])[0])
