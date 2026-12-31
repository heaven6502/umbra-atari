"""Marks on balls: eye sockets, irises, docking ports, teeth.

A round mark on a ball is seen as an ellipse that gets thinner towards the rim. Its outline only depends on
the place of the mark relative to the ball, so all ellipses are drawn in advance as one run (first, last
pixel) per line, for 5 x 5 places in a quarter of the ball. The quarters differ by reading the lines backwards."""
import math, os
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data')
SIZES = [2, 3, 4, 5, 6, 8, 10, 12, 16]                     # radii of the balls, as in sprites.py
POS = [0, .25, .5, .72, .90]                               # places of the mark, fractions of the ball's radius
LIMIT = [.125, .375, .61, .81]
NARROW = [.6, 1.0, 1.5, 2.0, 2.5, 3.0, 3.6]                # radii of marks up to 8 pixels wide
WIDE = [4.3, 5.2, 6.2]                                     # these consist of two halves
USE = dict(socket=[.6, 1.0, 1.5, 1.5, 2.0, 2.5, 3.0, 3.6, 3.6], nose=[.6, .6, .6, .6, .6, 1.0, 1.0, 1.5, 1.5], pupil=[.6, .6, .6, .6, 1.0, 1.5, 2.0, 2.0, 2.5],
           iris=[1.0, 1.5, 2.0, 2.5, 3.0, 4.3, 5.2, 6.2, 6.2], port=[1.0, 1.0, 1.5, 2.0, 2.5, 3.6, 4.3, 5.2, 6.2])


def ellipse(r, a, b):
    n = math.hypot(a, b)
    if n > 1.1: a = b = .7
    n = math.hypot(a, b)
    if n > .95: a *= .95 / n; b *= .95 / n
    k = 1 - b * b; dz = math.sqrt(1 - a * a - b * b)
    H = r * math.sqrt(k); W = r * dz / math.sqrt(k); s = -a * b / k; out = []
    h = int(H + .5)
    for y in range(-h, h + 1):
        w = W * math.sqrt(max(0, 1 - (y / (H + .01)) ** 2)); c = s * y
        x0, x1 = math.ceil(c - w - .35), math.floor(c + w + .35)
        if x1 < x0: x0 = x1 = round(c)
        out.append((x0, x1))
    for y in range(h): x0, x1 = out[y]; out[2 * h - y] = (-x1, -x0)          # the lower half mirrors the upper one
    return out


def block(name, shapes, cols):
    """half the offset of all shapes, then their data: way from the leftmost pixel to the centre, lines, runs"""
    data, off, seen = [], [], {}
    for rows in shapes:
        rows = [r for r in rows]
        left = min((r[0] for r in rows if r), default=0)
        rec = (-left & 255, len(rows)) + tuple(63 if r is None else (r[0] - left) * 8 + r[1] - left for r in rows)
        assert all(r is None or r[1] - left < 8 for r in rows), name
        if rec not in seen: seen[rec] = len(data) // 2; data += rec + (0,) * (len(rec) & 1)
        off.append(seen[rec])
    assert max(off) < 256, (name, max(off))
    return [f'{name}:'] + ['        DB ' + ','.join(map(str, l[i:i + 100])) for l in (off, data) for i in range(0, len(l), 100)], len(off) + len(data)


def main():
    o, size, names = [], 0, {}
    grid = [(a, b) for b in POS for a in POS]
    def add(*a):
        nonlocal size
        l, n = block(*a); o.extend(l); size += n
    # ---- 63 = empty run: first pixel 7, last pixel 7 does not occur in halves (its mask is empty)
    for i, r in enumerate(NARROW): names[r] = f'mark{i}'; add(f'mark{i}', [ellipse(r, a, b) for a, b in grid], 5)
    for i, r in enumerate(WIDE):
        names[r] = f'markW{i}'
        full = [ellipse(r, a, b) for a, b in grid]
        cut = lambda rows, lo, hi: [(max(x0, lo), min(x1, hi)) if max(x0, lo) <= min(x1, hi) else None for x0, x1 in rows]
        add(f'markW{i}', [cut(f, -7, -1) for f in full], 5)
        add(f'markW{i}r', [cut(f, 0, 7) for f in full], 5)
    lines = []
    for dy in range(7):
        for dx in range(7):
            pts = [(round(dx * t / max(dx, dy, 1)), round(dy * t / max(dx, dy, 1))) for t in range(max(dx, dy) + 1)]
            lines.append([(min(x for x, y in pts if y == j), max(x for x, y in pts if y == j)) for j in range(dy + 1)])
    add('markLines', lines, 7)
    page = lambda n: o.extend([f'        IF (low $) > {256 - n}', '        ALIGN 256', '        ENDIF'])
    page(18 * 7)
    for k, l in USE.items(): o.append(f'mk{k}: DW ' + ','.join(names[r] for r in l))
    for k in ('iris', 'port'): o.append(f'mk{k}2: DW ' + ','.join(names[r] + 'r' if r in WIDE else '0' for r in USE[k]))
    o.append('        ASSERT high mksocket == high ($-1)')
    page(16 * 9 + 9 + 17 + 9)
    o.append('markGrid:                   ; |distance from the centre| 0..15 -> place 0..4, for each size of ball')
    for R in SIZES: o.append('        DB ' + ','.join(str(sum(d / R > l for l in LIMIT)) for d in range(16)))
    o += ['markR:  DB ' + ','.join(map(str, SIZES)), 'markNo: DB ' + ','.join(str(min(range(9), key=lambda i: (abs(SIZES[i] - r), i))) for r in range(17)), 'jawR:   DB ' + ','.join(str(round(R * .64)) for R in SIZES)]
    o.append('        ASSERT high markGrid == high ($-1)')
    open(os.path.join(OUT, 'marks.inc'), 'w').write('\n'.join(o) + '\n')
    # ---- run -> two bytes for AND, shifted by 0..7 pixels: 2 x 2 pages
    t = [bytearray(256) for _ in range(4)]
    for s in range(8):
        for a in range(8):
            for b in range(8):
                m = 0 if (a == 7 and b == 7) or b < a else sum(0x8000 >> (s + x) for x in range(a, b + 1))
                t[(s >> 2) * 2][(s & 3) * 64 + a * 8 + b] = ~(m >> 8) & 255; t[(s >> 2) * 2 + 1][(s & 3) * 64 + a * 8 + b] = ~m & 255
    open(os.path.join(OUT, 'runs.bin'), 'wb').write(b''.join(map(bytes, t)))
    print(f'marks: {size} bytes')


main()
