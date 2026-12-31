"""exact_prof.py [top] - exact share of every routine in the pictures of the heavy snapshots (new build, interpreter)"""
import collections, bisect, glob, sys
import same_picture as S, prof
from concurrent.futures import ProcessPoolExecutor
BIG = 'nmi_handler far_enter z_ldi z_ldi_n z_ldir z_mulp z_muln z_mulp_alt rnd readInput flightFrame next_view hide_old sweep clear_cell hide_cross draw_stars erase_stars note_star plot note_cell crosshair brackets draw_cells draw_dust draw_sky limb_cell mul_step build_limb set_mask moveStars rotVec project mulS setTurn drawEdges visible_edge steep_edge shallow_edge long_step drawDots winding shipOut blit blit_one_row clear_columns row_colours drawBalls draw_ball ball_cells draw_glow stamp sunlit'.split()
def one(f):
    b = S.load(S.R); snap = open(f, 'rb').read(); t = collections.Counter(); st = S.M.step
    old = S.load(S.R + 'build/before/')
    def step(self):
        a = (self.cur if 0x4000 <= self.pc < 0x8000 else 11, self.pc); o = self.m[self.pc]; st(self); t[a] += S.CYC[o]
    S.M.step = step
    try: S.picture(b, old, snap, 2)
    finally: S.M.step = st
    return t
if __name__ == '__main__':
    only = '_c' if 'close' in sys.argv else '_'; fs = [f for f in sorted(glob.glob(S.R + 'build/snaps/*.bin')) if only in f and not f.endswith(('_0.bin', '_1.bin', '_2.bin', '_3.bin'))]
    with ProcessPoolExecutor(8) as p: r = sum(p.map(one, fs), collections.Counter())
    code, names = prof.listing(); T = sum(r.values()); g = collections.Counter()
    P = {b: sorted((a, n) for a, n in names[b] if n in BIG or (b in (0, 3, 4, 5, 7) and '__' not in n and not __import__('re').match(r'[a-z]{2}\d+[a-z]?$|turn_|tmp_|[a-z]{2}_', n) and n not in ('gen',))) for b in names}
    for (b, a), c in r.items():
        i = bisect.bisect_right(P[b], (a, '~')) - 1; g[prof.BANKS[b] + ':' + (P[b][i][1] if i >= 0 else '?')] += c
    k = 2 * len(fs); by = collections.Counter()
    for (b, a), c in r.items(): by[prof.BANKS[b]] += c
    print({x: v // k for x, v in by.most_common()}); print('cycles per picture', T // k); print(' | '.join('%s %d' % (n, c // k) for n, c in g.most_common(int(sys.argv[1]) if len(sys.argv) > 1 else 60)))
