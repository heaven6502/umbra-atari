"""same_picture.py [new build dir] [n] - runs n complete pictures (flightFrame) of every snapshot in a 6502 interpreter with the old and the
new build: screen, attributes and game state must be equal. Prints the cycles of both"""
import sys, re, glob, os
sys.path.insert(0, os.environ.get('CPU6502', os.path.dirname(os.path.abspath(__file__)) + '/../../rof/koronis'))        # cpu6502.py, a 6502 interpreter (not in this repository)
from cpu6502 import CPU
from concurrent.futures import ProcessPoolExecutor
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))).replace('\\', '/') + '/'
def load(folder):
    L = {}
    for l in open(folder + ('build/umbra.lab' if folder == R else 'umbra.lab')):
        m = re.match(r'([0-9A-F]+)\s+([0-9A-F]+)\s+(\S+)', l)
        if m: L.setdefault(m[3], int(m[2], 16))
    f = folder + 'build/umbra_raw.xex'; d = open(f if __import__('os').path.exists(f) else folder + 'umbra.xex', 'rb').read(); p = 0; seg = []
    while p < len(d):
        if d[p:p+2] == b'\xff\xff': p += 2
        a, b = d[p] | d[p+1] << 8, d[p+2] | d[p+3] << 8
        if 0x4000 <= a < 0x8000: seg.append((a, d[p+4:p+5+b-a]))
        p += 5 + b - a
    banks = []
    for a, s in seg[:-1]: b = bytearray(0x4000); b[a-0x4000:a-0x4000+len(s)] = s; banks.append(b)
    return L, banks, seg[-1][1]
CYC = [7,6,0,0,0,3,5,0,3,2,2,0,0,4,6,0, 2,5,0,0,0,4,6,0,2,4,0,0,0,4,7,0, 6,6,0,0,3,3,5,0,4,2,2,0,4,4,6,0, 2,5,0,0,0,4,6,0,2,4,0,0,0,4,7,0,
       6,6,0,0,0,3,5,0,3,2,2,0,3,4,6,0, 2,5,0,0,0,4,6,0,2,4,0,0,0,4,7,0, 6,6,0,0,0,3,5,0,4,2,2,0,5,4,6,0, 2,5,0,0,0,4,6,0,2,4,0,0,0,4,7,0,
       0,6,0,0,3,3,3,0,2,0,2,0,4,4,4,0, 2,6,0,0,4,4,4,0,2,5,2,0,0,5,0,0, 2,6,2,0,3,3,3,0,2,2,2,0,4,4,4,0, 2,5,0,0,4,4,4,0,2,4,2,0,4,4,4,0,
       2,6,0,0,3,3,5,0,2,2,2,0,4,4,6,0, 2,5,0,0,0,4,6,0,2,4,0,0,0,4,7,0, 2,6,0,0,3,3,5,0,2,2,2,0,4,4,6,0, 2,5,0,0,0,4,6,0,2,4,0,0,0,4,7,0]
class M(CPU):
    def __init__(self, mem, banks): super().__init__(mem); self.b = banks; self.cur = None
    def wr(self, a, v):
        a &= 0xFFFF
        if a == 0xD301:
            n = v >> 2
            if n == self.cur: return
            if self.cur is not None: self.b[self.cur][:] = self.m[0x4000:0x8000]
            self.cur = n if n < len(self.b) else None
            if self.cur is not None: self.m[0x4000:0x8000] = self.b[self.cur]
        if not 0xD000 <= a < 0xD800: self.m[a] = v & 255
PERSIST = ('ik_last', 'order_at', 'border')
def picture(build, base, snap, n):
    L, banks, res = build; B = base[0]; m = bytearray(snap); m[0x200:0x4000] = bytes(0x3E00); m[0x200:0x200+len(res)] = res
    for k in L:                                              # variables among the code
        if k in B and 0x200 <= L[k] < 0x4000 and (k.endswith('__imm') or k in PERSIST):
            m[L[k]] = snap[B[k]]; m[L[k]+1] = snap[B[k]+1]
    st = snap[B['state']] | snap[B['state']+1] << 8
    name = next((k for k in B if B[k] == st and re.match(r'(x_)?st[A-Z]', k)), None)
    m[L['state']], m[L['state']+1] = L[name] & 255, L[name] >> 8
    for i in range(11): m[0x200+i] = i << 2
    m[0xD300], m[0xD010], m[0xD01F], m[0xD20F], m[0xD40B] = 15, 1, 7, 255, 100
    c = M(m, [bytearray(b) for b in banks]); out = []
    for i in range(n):
        if m[L['flipReq']]: m[L['shown_view']] ^= 1; m[L['flipReq']] = 0
        m[L['ticks']] = (m[L['ticks']] + 4) & 255; m[L['frameTicks']] = 4; m[L['sinceFlip']] = 4
        c.s = 0xFD; m[0x1FE], m[0x1FF] = 0xFF, 0xFF; c.wr(0xD301, 5 << 2); m[L['cur_port']] = 5 << 2; c.pc = L['flightFrame']; t = c.cycles
        while c.pc != 0:
            p = c.pc; o = m[p]; c.step(); c.cycles += CYC[o] + (o & 31 == 16 and c.pc != p + 2)     # (page crossings are not counted)
            if c.cycles - t > 900000: raise Exception('runaway ' + hex(c.pc))
        out.append(c.cycles - t)
    return m, out
def job(a):
    f, folder, n = a; old, new = load(R + 'build/before/'), load(folder); s = open(f, 'rb').read()
    try:
        x, tx = picture(old, old, s, n); y, ty = picture(new, old, s, n)
    except Exception as e: return f, None, None, [repr(e)]
    L = old[0]; inv = sorted((v, k) for k, v in L.items() if v >= 0x8000)
    skip = {L['state'], L['state']+1} | set(range(L['axR'], L['axT']+16)) | set(range(L['mdlFaces'], L['mdlFaces']+12)) | set(range(L['ROWBUF'], L['ROWBUF']+32))     # (axR...: in the zero page now)
    d = [i for i in range(0x8000, 0x10000) if x[i] != y[i] and i not in skip and not 0xD000 <= i < 0xD800]
    names = []
    for i in d:
        k = [k for v, k in inv if v <= i][-1]
        if not names or names[-1][0] != k: names.append([k, 0, hex(i), x[i], y[i]])
        names[-1][1] += 1
    return f, tx, ty, names
if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 and '/' in sys.argv[1] else R; n = int(sys.argv[-1]) if sys.argv[-1].isdigit() else 2
    with ProcessPoolExecutor(8) as p: r = list(p.map(job, [(f, folder, n) for f in sorted(glob.glob(R + 'build/snaps/*.bin'))]))
    A = B = bad = 0
    for f, a, b, names in r:
        if names: bad += 1; print(os.path.basename(f), 'DIFFERENT', names[:8])
        if a: A += sum(a); B += sum(b)
        if '-v' in sys.argv: print(os.path.basename(f), a, b)
    k = sum(len(x[1]) for x in r if x[1]) or 1
    print('snapshots', len(r), 'different', bad, 'cycles per picture: before', A // k, 'now', B // k, 'saved %.1f%%' % (100 - 100 * B / max(A, 1)))
