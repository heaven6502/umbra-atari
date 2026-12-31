"""arrive2.py old|new first count delay - the sequence of systems.py with the garbage check of arrive.py; saves a picture when there is some"""
import sys
sys.argv, args = [sys.argv[0], sys.argv[1], '0', '0'], sys.argv
from arrive import *
f, n, d = map(int, args[2:5])
with run.connect() as a:
    P.play(a, ('boot fire 10 none %d' % (250 + d)).split()); r = []
    for i in range(f, f + n):
        a.poke(L['course'], i); a.poke(L['shield'], 100); a.poke(L['fuel'], 70); a.poke(L['leave'], L['LV_HYPER'])
        a.frame(320); g = garbage(a)
        a.joy(0, 'right' if i & 1 else 'left'); a.frame(70); a.joy(0, 'centre'); a.frame(120); a.poke(L['shield'], 100); a.poke(L['hull'], 100); a.frame(120); h = garbage(a)
        r.append((i, g, h) if max(g + h) > 5 else i)
        if max(g + h) > 5: run.shot(a).save('../build/garbage_%s_%d.png' % (args[1], i))
    print(args[1], 'delay', d, r)
