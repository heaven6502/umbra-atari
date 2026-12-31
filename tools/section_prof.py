"""section_prof.py from to [step] - cycles and passes per picture for every label between two labels (close fights)"""
import sys, glob, collections, bisect
import exact_prof as e, same_picture as S
from concurrent.futures import ProcessPoolExecutor
def one(f):
    b = S.load(S.R); snap = open(f, 'rb').read(); t = collections.Counter(); st = S.M.step; old = S.load(S.R + 'build/before/')
    def step(self):
        a = self.pc; o = self.m[a]; st(self); t[a, 0] += S.CYC[o]; t[a, 1] += 1
    S.M.step = step
    try: S.picture(b, old, snap, 2)
    finally: S.M.step = st
    return t
if __name__ == '__main__':
    L = S.load(S.R)[0]; lo, hi = L[sys.argv[1]], L[sys.argv[2]]
    fs = glob.glob(S.R + 'build/snaps/*_c*.bin')
    with ProcessPoolExecutor(8) as p: r = sum(p.map(one, fs), collections.Counter())
    P = sorted((v, k) for k, v in L.items() if lo <= v < hi); c = collections.Counter(); n = {}
    for (a, w), v in r.items():
        if w == 0 and lo <= a < hi: c[P[bisect.bisect_right(P, (a, '~')) - 1]] += v
    k = 2 * len(fs)
    for q in P: print('%s %d x%.1f' % (q[1], c[q] / k, r[q[0], 1] / k), end=' | ')
