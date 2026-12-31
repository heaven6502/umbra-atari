"""Pre-rendered round parts of the ships: glossy tanks, bright bone for skulls and eyes, glows of engines and plasma.

A ball looks the same from every side, so one picture per size does the job of a few hundred polygons.
Every size is stored shifted by 0..7 pixels (big ones by 0, 2, 4, 6), column by column like the polygon buffer.
usage: python3 graphics/sprites.py [preview.png]"""
import math, os, sys
import numpy as np
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data')
B4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]])
SIZES = [2, 3, 4, 5, 6, 8, 10, 12, 16]                     # radii of the solid balls, the last one only for tanks
GLOWS = [2, 3, 4, 5, 6, 8]
SHIFTS = lambda r, kind: range(8) if r < (4 if kind == 'glow' else 6) else range(0, 8, 2)   # big ones move by two pixels
L = np.array([-.42, .70, .58]); L /= np.linalg.norm(L)


def picture(r, kind):
    n = 2 * r + 1
    m = np.zeros((n, n), bool); p = np.zeros((n, n), bool)
    for j in range(n):
        for i in range(n):
            x, y = (i - r) / (r + .35), (r - j) / (r + .35); q = x * x + y * y
            if q > 1: continue
            m[j, i] = 1; z = math.sqrt(1 - q); d = x * L[0] + y * L[1] + z * L[2]
            v = 0
            if kind == 'glow': v = 1.35 - q * 1.25
            elif kind == 'tank':
                v = max(0, d) ** 1.35 * 1.15 + .05
                if z < .36 and d < .1: v = .42             # light from the rim on the dark side
            elif kind == 'bone': v = min(1.2, .62 + .95 * d) if d > -.15 else .40
            p[j, i] = v * 16 > B4[j & 3][i & 3] + .5
    if kind == 'mask': return ~m
    if kind == 'glow' and r == 1: p[:] = [[0, 1, 0], [1, 1, 1], [0, 1, 0]]
    if kind != 'glow':                                     # closed outline
        for j in range(n):
            for i in range(n):
                if m[j, i] and any(not (0 <= j + a < n and 0 <= i + b < n and m[j + a, i + b]) for a, b in ((0, 1), (1, 0), (0, -1), (-1, 0))): p[j, i] = 1
    return p


def columns(a, s, w, fill):
    """picture shifted right by s pixels -> bytes, column by column"""
    n = a.shape[0]
    b = np.full((n, w * 8), fill, bool); b[:, s:s + a.shape[1]] = a
    return bytes(int(''.join('1' if v else '0' for v in b[j, c * 8:c * 8 + 8]), 2) for c in range(w) for j in range(n))


def main():
    width = lambda r, k: (2 * r + 1 + max(SHIFTS(r, k)) + 7) // 8
    data = bytearray(); ptr = {}
    def add(r, k):
        pic = picture(r, k)
        for s in SHIFTS(r, k): ptr[k, r, s] = len(data); data.extend(columns(pic, s, width(r, k), k == 'mask'))
    # ---- mask and tank with the largest size in front of the others, so that one distance per kind
    # leads from a mask to its picture
    for k in ('mask', 'tank'):
        add(SIZES[-1], k)
        for r in SIZES[:-1]: add(r, k)
    for r in SIZES[:-1]: add(r, 'bone')
    for r in GLOWS: add(r, 'glow')
    pics = [('mask', r) for r in SIZES] + [('glow', r) for r in GLOWS]
    near = lambda r, l: min(l, key=lambda q: (abs(q - r), q))
    o = ['ballPtr:                    ; 8 positions per picture']
    for k, r in pics: o.append('        DW ' + ','.join(f'ballPix+{ptr[k, r, max(q for q in SHIFTS(r, k) if q <= s)]}' for s in range(8)))
    dist = [ptr[k, 2, 0] - ptr['mask', 2, 0] for k in ('tank', 'bone')]
    o += ['        ALIGN 256', 'ballSize:                   ; radius 0..16 -> picture, then the same for glows',
          '        DB ' + ','.join(str(SIZES.index(near(r, SIZES))) for r in range(17)), '        DB ' + ','.join(str(len(SIZES) + GLOWS.index(near(r, GLOWS))) for r in range(17)),
          'ballInfo:                   ; radius', '        DB ' + ', '.join(str(r) for k, r in pics),
          'ballKind:                   ; way from the mask to the picture', '        DW ' + ','.join(map(str, dist)), '        ASSERT high ballSize == high $', 'ballPix: INCBIN "sprites.bin"', '        ALIGN 256', 'RUNS:   INCBIN "runs.bin"']
    open(os.path.join(OUT, 'sprites.inc'), 'w').write('\n'.join(o) + '\n')
    open(os.path.join(OUT, 'sprites.bin'), 'wb').write(bytes(data))
    print(f'sprites: {len(data)} bytes')
    if len(sys.argv) > 1:
        from PIL import Image
        rows = []
        for k, sz in (('tank', SIZES), ('bone', SIZES), ('glow', GLOWS)):
            ims = [np.pad(picture(r, k), 2) for r in sz]; h = 37
            row = np.hstack([np.pad(i, ((0, h - i.shape[0]), (0, 0))) for i in ims]); rows.append(np.pad(row, ((0, 0), (0, 260 - row.shape[1]))))
        a = np.vstack(rows).astype(np.uint8) * 255
        Image.fromarray(a).resize((a.shape[1] * 5, a.shape[0] * 5), Image.NEAREST).save(sys.argv[1])


main()
