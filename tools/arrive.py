"""arrive.py old|new first count - garbage check after a jump: bytes that are not 0 in cells marked as open sky (more than a star)"""
import sys, re, os
import run, play as P
L = run.LAB
if sys.argv[1] == 'old':
    L.clear()
    for l in open(run.U + 'build/before/umbra.lab'):
        m = re.match(r'([0-9A-F]+)\s+([0-9A-F]+)\s+(\S+)', l)
        if m: L[m[3]] = int(m[2], 16)
    P.U = run.U + 'build/before/'
def garbage(a):
    r = []
    for v in (0, 1):
        at = a.peek(0xF000 + v * 512, 512); px = a.peek(0xC000 + v * 0x2000, 0x1000)
        r.append(sum(at[c] == 0x47 and sum(px[(c >> 8) * 0x800 + (c & 255) + i * 256] != 0 for i in range(8)) > 3 for c in range(512)))
    return r
with run.connect() as a:
    P.play(a, 'boot fire 10 none 250'.split())
    for i in range(int(sys.argv[2]), int(sys.argv[2]) + int(sys.argv[3])):
        a.poke(L['course'], i); a.poke(L['shield'], 100); a.poke(L['fuel'], 70); a.poke(L['leave'], L['LV_HYPER'])
        out = []
        for k in range(8): a.frame(40); out.append(garbage(a) if a.peek(L['state'], 2) else 0)
        a.joy(0, 'right' if i & 1 else 'left'); a.frame(70); a.joy(0, 'centre'); a.frame(200)
        print(sys.argv[1], i, out[4:], garbage(a), flush=True)
