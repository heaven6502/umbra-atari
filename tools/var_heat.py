"""var_heat.py - which bytes in absolute addressing are touched most often (candidates for the zero page)"""
import collections, glob, bisect
import same_picture as S
from concurrent.futures import ProcessPoolExecutor
ABS = {0x0D,0x2D,0x4D,0x6D,0x8D,0xAD,0xCD,0xED,0x2C,0x8C,0x8E,0xAC,0xAE,0xCC,0xEC,0x0E,0x2E,0x4E,0x6E,0xCE,0xEE}
def one(f):
    b = S.load(S.R); snap = open(f, 'rb').read(); t = collections.Counter(); st = S.M.step; old = S.load(S.R + 'build/before/')
    def step(self):
        p = self.pc
        if self.m[p] in ABS: t[self.m[p+1] | self.m[p+2] << 8] += 1
        st(self)
    S.M.step = step
    try: S.picture(b, old, snap, 2)
    finally: S.M.step = st
    return t
if __name__ == '__main__':
    fs = [f for f in sorted(glob.glob(S.R + 'build/snaps/*.bin')) if not f.endswith(('_0.bin', '_1.bin', '_2.bin', '_3.bin'))]
    with ProcessPoolExecutor(8) as p: r = sum(p.map(one, fs), collections.Counter())
    L = S.load(S.R)[0]; inv = sorted((v, k) for k, v in L.items() if '__' not in k or 'imm' in k); k = 2 * len(fs)
    print('all', sum(r.values()) // k)
    for a, c in r.most_common(90): i = bisect.bisect_right(inv, (a, '~')) - 1; print('%04X %s+%d %.0f' % (a, inv[i][1], a - inv[i][0], c / k), end=' | ')
