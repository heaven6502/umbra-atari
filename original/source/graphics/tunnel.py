"""Hyperspace (whirl) and the way in and out of a station (corridor).

Whirl: the picture never moves. It is a set of numbered bands of light, shaded with threads that follow the
stream, and no cell knows more than two neighbouring bands: odd numbers in ink, even ones in paper. A small
table gives every band its colour of the moment, so 512 attributes per television frame make the whole view
flow. Two versions, shifted by half a band, sit on the two screens and take turns, which doubles the smoothness.
The picture looks the same upside down if all numbers move on by half a turn, so the upper half is enough:
64 lines, then 8 x 32 numbers.

Corridor: a real one, in perspective, drawn anew 25 times per second (corridor.asm). A column of a wall or a
row of the floor looks at one place of the corridor, however far along; the kind of that place (rib, gap, panel,
lamp) picks one of a few fixed patterns."""
import math, os, sys
import numpy as np
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data')
yy, xx = np.mgrid[0:128, 0:256]
X, Y = xx - 127.5, yy - 63.5
K_, B, R, M, G, C, Ye, W = range(8)

# ---------------------------------------------------------------- whirl
N = 18                                                      # numbers of the bands: 0..17, two arms of nine (so nothing flashes more than 3 times a second)
RAMPS = [[K_, B, R, M, Ye, W, Ye, M, R, K_, B, M, C, W, C, G, C, B], [K_, B, M, R, Ye, W, Ye, R, M, K_, M, B, C, W, W, C, B, M],
         [K_, B, G, C, W, C, G, B, M, K_, B, M, Ye, W, Ye, M, R, B], [K_, B, M, C, W, C, M, B, M, K_, B, C, W, Ye, W, C, B, M]]
HOLE = 31                                                   # cell of the black hole alone; 32..49: hole and one band


def noise(u, knots, rng):
    """smooth, repeats after 1"""
    a = rng.uniform(-1, 1, knots); f = (u % 1) * knots; i = np.floor(f).astype(int); f = f - i; f = f * f * (3 - 2 * f)
    return a[i % knots] * (1 - f) + a[(i + 1) % knots] * f


def whirl(half):
    """bands, threshold of every pixel between its band and the next one, hole"""
    x, y = X * .84, Y
    r, th = np.hypot(x, y), np.arctan2(y, x) / (2 * np.pi)
    rr = np.arange(0, 220, .25)
    integ = lambda f: np.interp(r, rr, np.cumsum(f(rr)) * .25)
    u = th - integ(lambda q: .5 / np.maximum(24, q * 1.25))        # one thread = one u: they bend more and more
    rng = np.random.default_rng(3)
    wild = 1.3 * (noise(2 * u, 13, rng) + .5 * noise(2 * u, 27, rng)) * np.clip((r - 16) / 55, 0, 1)
    p = integ(lambda q: 1 / np.maximum(9.5, q / 4.4)) + th * N + wild + 40 + half * .5
    # 28 threads near the hole; they double three times on the way out, new ones grow between the old ones
    tri = lambda n: np.abs(((u * n) % 1) * 2 - 1)
    lv = np.log2(np.maximum(r, 9) / 17.); n0 = np.floor(lv).clip(0, 3); f = np.clip(lv - n0, 0, 1); f = f * f * (3 - 2 * f)
    thr = np.zeros_like(r)
    for q in range(4): thr = np.where(n0 == q, tri(28 * 2 ** q) * (1 - f) + tri(56 * 2 ** q) * f, thr)
    return p, .05 + .9 * thr, r < 16


def cells(p, thr, hole):
    band = np.floor(p).astype(int); lvl = band + (p - band > thr)
    bits, num = np.zeros((128, 256), np.uint8), np.zeros((16, 32), np.uint8)
    for j in range(8):
        for i in range(32):
            s = np.s_[j * 8:j * 8 + 8, i * 8:i * 8 + 8]
            q, c = lvl[s], hole[s]
            if c.all(): num[j, i] = HOLE; continue
            v, n = np.unique(q[~c], return_counts=True)
            if c.any():                                     # the hole takes the other colour, whichever that is
                k = v[np.argmax(n)]; num[j, i] = HOLE + 1 + k % N; bits[s] = np.where(c, ~k & 1, k & 1); continue
            k = v[0] if len(v) == 1 else v[max(range(len(v) - 1), key=lambda z: n[z] + n[z + 1])]
            num[j, i] = k % N; bits[s] = np.where(q <= k, k, k + 1) & 1
    low = num[:8][::-1, ::-1]                               # upside down: half a turn further, so odd and even change places
    num[8:] = np.where(low == HOLE, low, np.where(low > HOLE, HOLE + 1 + (low - HOLE - 1 + N // 2) % N, (low + N // 2) % N))
    bits[64:] = 1 - bits[:64][::-1, ::-1]
    return bits, num


def whirlAttrs(num, ramp, t):
    """what the Spectrum does for every television frame; t in half bands"""
    c = [ramp[(n + t // 2) % N] for n in range(N)]
    tab = [64 | (c[n] << 3 | c[(n + 1) % N] if n % 2 == 0 else c[(n + 1) % N] << 3 | c[n]) for n in range(N)]
    tab += [64] * (HOLE + 1 - N) + [64 | (c[n] << 3 if n % 2 == 0 else c[n]) for n in range(N)]
    return np.array(tab)[num]


# ---------------------------------------------------------------- corridor
B8 = np.array([[0, 32, 8, 40, 2, 34, 10, 42], [48, 16, 56, 24, 50, 18, 58, 26], [12, 44, 4, 36, 14, 46, 6, 38], [60, 28, 52, 20, 62, 30, 54, 22],
               [3, 35, 11, 43, 1, 33, 9, 41], [51, 19, 59, 27, 49, 17, 57, 25], [15, 47, 7, 39, 13, 45, 5, 37], [63, 31, 55, 23, 61, 29, 53, 21]])
COLS = 112                                                  # columns of the left half that are more than eight pixels from the middle
P, Q, RIB, LAMP = 1, 2, 4, 8                                # kinds: dim, lit, rib; in the slot: lamp; bits 4-6 = level:
OK = 16                                                     # 0 not lit at all, 1 nothing, 2-7 width of the arrow on the floor
RIM = OK | LAMP | RIB
DEEP = 128 / .6 * 128                                       # depth of a column, 128 steps per segment, * distance from the middle
PHASE = np.floor(DEEP / (127.5 - np.arange(128))).astype(int)      # of the left half's columns
bright = lambda r: np.clip(1.2 * (r / 128.) ** .8, 0, 1) * np.clip((r - 8) / 18., 0, 1)
WALL, FLOOR, CEIL = (.16, .40, 1.0), (.22, .5, 1.1), (.08, .26, .75)
KINDS = (P, Q, RIB)
LINES = {k: np.array([[d * bright(127.5 - x) * 64 > B8[q][x & 7] + 1 for x in range(128)] for q in range(4)]) for k, d in zip(KINDS, WALL)}


def flat(k, x):
    """pattern of the row that meets the wall at column x: odd ones lie on the floor, even ones on the ceiling"""
    d = (127 - x) // 2; y = 64 + d if x & 1 else 63 - d
    v = (FLOOR if x & 1 else CEIL)[KINDS.index(k)] * bright(2 * d + 1.) * 64
    return sum(128 >> i for i in range(8) if v > B8[y & 7][i] + .5)


ROWS = {k: [flat(k, x) for x in range(128)] for k in KINDS}
# the profile of two segments as runs: steps, kind
RUNS = []
for rib in (18, 10):
    v = np.full(128, P); v[:rib] = RIB; v[rib:rib + 6] = 0; v[122:] = 0; v[40:108] = Q
    v[52:96] |= LAMP; v |= OK
    for q in range(60): v[40 + q] = v[40 + q] & 15 | 7 - q // 10 << 4
    a = 0
    for q in range(1, 129):
        if q == 128 or v[q] != v[a]: RUNS.append((q - a, int(v[a]))); a = q
PROFILE = np.array([k for n, k in RUNS for _ in range(n)])
# the slot in the walls, 16 lines high: rows of lamps and place of the rail, counted from the middle
LAMPH = [int(round((124 - 8 * b) / 2 * .09)) for b in range(13)]
RAILH = [min(7, int(round((124 - 8 * b) / 2 * .125))) for b in range(13)]


def arrow(lev, e):
    """byte left of the middle, bit 0 next to it: edge of the runway, and an arrow that gets narrower with the distance"""
    if lev == 0: return 0
    w = min(round((8 * e + 4) * (lev - 1) / 55.), max(0, e - 1))
    return 1 << e | (1 << w) - 1


def clamp(lev, e):
    """lamps on the ceiling"""
    return (1 << e + 1) - 1 if 3 <= lev <= 6 else (1 << max(0, e - 1)) - 1 if lev in (2, 7) else 0


def kinds(t, x0=0, x1=128):
    """columns x0..x1-1 are lit; bright frames at both ends"""
    k = np.zeros(128, int); k[x0:x1] = PROFILE[(PHASE[x0:x1] + t) & 255]
    if x1 < 128: k[max(x0, x1 - max(1, 128 - x1 >> 3)):x1] = RIM
    if x0 > 0: k[x0:min(x1, x0 + max(1, 128 - x0 >> 3))] = RIM
    return k


def picture(t, x0=0, x1=128):
    k = kinds(t, x0, x1)
    lines = sum((LINES[q] & (k & 7 == q)).astype(int) for q in KINDS)
    img = np.zeros((128, 256), int)
    for y in range(128):
        d = 63 - y if y < 64 else y - 64                    # distance from the middle
        if d < 8: continue                                  # the slot
        c = 127 - 2 * d; x = c if y >= 64 else c - 1; kr = k[x]
        pat = ROWS[kr & 7][x] if kr & 7 else 0
        gap = {7: (c - 1, c), 5: (c - 1, c + 1), 3: (c - 1, c + 1), 1: (c - 1, c + 1)}[c & 7]
        row = lines[y & 3].copy(); row[gap[0]:gap[1] + 1] = 0
        for i in range(gap[1] + 1, 128): row[i] = pat >> (7 - (i & 7)) & 1
        full = np.concatenate([row, row[::-1]])
        for i in range(128, 255 - gap[1]): full[i] = pat >> (7 - (i & 7)) & 1
        img[y] = full
        b = 15 - d // 2                                     # seams
        if d < 32 and k[8 * b + 4] & 7: img[y, 124 - 4 * d:128 - 4 * d] = img[y, 128 + 4 * d:132 + 4 * d] = 1
        if kr & 7: img[y, 127 - d] = img[y, 128 + d] = 1
        m = (arrow if y >= 64 else clamp)(kr >> 4, d >> 3)
        for q in range(8): img[y, 127 - q] = img[y, 128 + q] = m >> q & 1
    for b in range(13):
        for x in range(b * 8, b * 8 + 8):
            for q in range(8):
                v = int(k[x] & LAMP and q < LAMPH[b] or k[x] & 7 and q == RAILH[b])
                img[63 - q, x] = img[64 + q, x] = img[63 - q, 255 - x] = img[64 + q, 255 - x] = v
    return img


# colours of wall, floor, ceiling, slot, arrows, lamps on the ceiling; wall, floor, ceiling further away
SCHEMES = [(M, C, B, Ye, W, R, R, B, M), (Ye, M, R, C, W, Ye, R, B, M), (C, G, B, Ye, W, R, B, C, B), (G, C, G, W, Ye, R, C, B, B)]
NEAR = 3                                                    # so many rows of cells from the edge are near


def zones(s):
    wall, floor, ceil, slot, arr, lamp, wall2, floor2, ceil2 = s
    a = np.zeros((16, 32), int)
    for j in range(16):
        e = min(j, 15 - j)
        a[j] = (ceil if e < NEAR else ceil2) if j < 8 else (floor if e < NEAR else floor2)
        for x in range(2 * e + 1): a[j, x] = a[j, 31 - x] = wall if x < 2 * NEAR + 1 else wall2
        if j in (7, 8): a[j] = slot
        elif j > 8: a[j, 15:17] = arr
        else: a[j, 15:17] = lamp
    return a


# stars behind the way out: place, and the last column of the corridor's end for which they can be seen
STARS = [(101, 47), (160, 41), (139, 82), (77, 39), (181, 90), (116, 22), (210, 33), (52, 97), (232, 78), (148, 113), (24, 43), (93, 106), (190, 8), (62, 12)]


def star(x, y):
    d = 63 - y if y < 64 else y - 64
    return min(x, 255 - x, 127 - 2 * d) - 1, (y & 0x38) << 2 | x >> 3, (y >> 6) << 3 | y & 7, 128 >> (x & 7)


def rgb(c): return np.stack([(c >> 1) & 1, (c >> 2) & 1, c & 1], -1) * 255


def show(img, ink, paper=None):
    ink = np.asarray(ink).repeat(8, 0).repeat(8, 1); paper = np.zeros_like(ink) if paper is None else np.asarray(paper).repeat(8, 0).repeat(8, 1)
    return np.where(np.asarray(img)[..., None] > 0, rgb(ink), rgb(paper)).astype(np.uint8)


def main():
    data, full = b'', []
    for half in (0, 1):
        bits, num = cells(*whirl(half)); full.append((bits, num))
        data += np.packbits(bits[:64], axis=1).tobytes() + num[:8].tobytes()
    open(os.path.join(OUT, 'whirl.bin'), 'wb').write(data)
    # tables of the corridor, 128 bytes each, in the order in which they are copied (corridor.asm)
    rev = lambda v: int(f'{v:08b}'[::-1], 2)
    middle = lambda f: [(rev if e & 8 else int)(f(lev, e & 7)) for lev in range(8) for e in range(16)]
    t = [PHASE & 255] + [ROWS[k] for k in KINDS] + [middle(arrow), middle(clamp)]
    open(os.path.join(OUT, 'corridor.bin'), 'wb').write(bytes(int(v) for a in t for v in a))
    # lines of the walls: dim, lit, rib in turn, four lines per cell, columns 0-13
    pk = {k: np.packbits(LINES[k], axis=1) for k in KINDS}
    db = lambda n, v: ''.join(f"{n + ':' if not i else ''} DB {','.join(str(int(x)) for x in v[i:i + 24])}\n" for i in range(0, len(v), 24))
    with open(os.path.join(OUT, 'corridor.inc'), 'w') as f:
        f.write(db('corWall', [pk[k][q][b] for b in range(COLS // 8) for q in range(4) for k in KINDS]))
        f.write(db('corRuns', [v for r in RUNS for v in r] + [0]) + db('corSlot', [v for b in range(13) for v in (LAMPH[b], RAILH[b])]))
        f.write(db('corColours', [64 | c for s in SCHEMES for c in s]) + f'CORRIM EQU {RIM}\nCORNEAR EQU {2 * NEAR + 1}\n')
        f.write(db('corStars', [v for x, y in STARS for v in star(x, y)] + [255]))
    open(os.path.join(OUT, 'whirl.inc'), 'w').write(db('artRamps', [c for r in RAMPS for c in r]) + f'BANDS EQU {N}\nHOLE EQU {HOLE}\n')
    print('whirl', len(data), 'bytes, corridor', 128 * len(t), 'bytes of tables,', len(RUNS), 'runs, lamps', LAMPH, 'rails', RAILH)


if __name__ == '__main__': main()
