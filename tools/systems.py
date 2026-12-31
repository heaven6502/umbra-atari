"""systems.py <first> <count> - jumps to star systems and takes a picture of each, some seconds after the arrival and later"""
import sys, os
from run import *
from play import play, sheet
S = U + 'build/'
with connect() as a:
    play(a, 'boot fire 10 none 250'.split()); p = []
    f, n = int(sys.argv[1]), int(sys.argv[2])
    for i in range(f, f + n):
        a.poke(LAB['course'], i); a.poke(LAB['shield'], 100); a.poke(LAB['fuel'], 70); a.poke(LAB['leave'], LAB['LV_HYPER'])
        a.frame(320); p.append(shot(a).crop((40, 24, 296, 216)))
        a.joy(0, 'right' if i & 1 else 'left'); a.frame(70); a.joy(0, 'centre'); a.frame(120); a.poke(LAB['shield'], 100); a.poke(LAB['hull'], 100); a.frame(120)
        p.append(shot(a).crop((40, 24, 296, 216)))
    sheet(p, 4, 1).save(S + 'sys%d.png' % f)
