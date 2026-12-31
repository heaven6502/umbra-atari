"""tables.py - tables of the native 6502 renderers -> ../atari/gen/*.bin"""
import pathlib
R = pathlib.Path(__file__).resolve().parent.parent
D = R / "original/source/data"
G = R / "atari/gen"
def out(n, b): (G / n).write_bytes(bytes(v & 255 for v in b))

# ---- steep edges: byte left of the edge and byte right of it. Index: kind * 128 + nibble * 8 + pixel
L, Q = [], []
for kind in (0, 1):                             # 0: the pixel at the edge is inverted, 1: it is always set
    for nib in range(16):
        pat = nib * 17
        for px in range(8):
            m = 255 >> px
            v = m & ~((m >> 1) ^ pat) if kind == 0 else m & (~(m >> 1) | pat)
            L.append(v & 255); Q.append((v ^ pat) & 255)
out("edge_left.bin", L); out("edge_right.bin", Q)
# ---- step of an edge in 1/32 pixels per line (signed byte) -> whole pixels, 1/256 pixels
S = [i - 256 if i > 127 else i for i in range(256)]
out("step_int.bin", [s >> 5 for s in S]); out("step_frac.bin", [(s & 31) << 3 for s in S])
# ---- 65536 / lines
inv = [0, 0] + [min(65535, round(65536 / n)) for n in range(2, 129)]
out("inv_lo.bin", [v & 255 for v in inv[:128]]); out("inv_hi.bin", [v >> 8 for v in inv[:128]])
# ---- n*n/4 for unsigned products
q = [i * i // 4 for i in range(512)]
out("square_lo.bin", [v & 255 for v in q]); out("square_hi.bin", [v >> 8 for v in q])
q = [(i - 255) ** 2 // 4 for i in range(512)]
out("square_diff_lo.bin", [v & 255 for v in q]); out("square_diff_hi.bin", [v >> 8 for v in q])
# ---- x -> page of its column in the polygon buffer
out("column_page.bin", [0xA1 + min(x >> 3, 16) if x < 200 else 0xA1 for x in range(256)])
# ---- dither tiles, sorted by line: 8 tables of 17 densities * 8 directions
t = (D / "tiles.bin").read_bytes()
for l in range(8):
    pass
out("tile_lines.bin", [t[i * 8 + l] for l in range(8) for i in range(136)])
# ---- palettes: 27 * 64 levels -> density. The colours are gone, their brightness stays
LUM = [0, .16, .38, .5, .64, .78, .9, 1.0]
p = (D / "pals.bin").read_bytes(); p += p[-64:]        # (the last one has no second half)
P = []
for k in range(27):
    lev = []
    for i in range(64):
        c, d = p[k * 128 + i * 2], p[k * 128 + i * 2 + 1]
        ink, pap, br = LUM[c & 7], LUM[c >> 3 & 7], 1 if c & 64 else .86
        lev.append((pap + (ink - pap) * d / 16) * br)
    for h in (0, 32):
        part = lev[h:h + 32]
        top = max(part) or 1
        if k < 18: goal, g = 15.6, .9            # planets use the whole range
        elif k < 22: goal, g = 16, .8           # suns
        else: goal, g = 4.2, 1.0                # clouds stay dim
        if k >= 22: part, top = list(range(32)), 31     # (two colours take turns there: only the level counts)
        P += [min(16, max(0, round(goal * (v / top) ** g))) for v in part]
out("palettes.bin", P)
# ---- pictures: a cell whose paper is brighter than its ink is stored inverted
def mono(src, rows, cols):
    b, o, i = (D / src).read_bytes(), [], 0
    for r in range(rows):
        attr = b[i + 8 * cols:i + 9 * cols]
        for l in range(8):
            for c in range(cols):
                v, a = b[i + l * cols + c], attr[c]
                ink, pap = a & 7, a >> 3 & 7
                o.append(255 - v if LUM[pap] > LUM[ink] else 0 if a & 63 == 0 else v)
        i += 9 * cols
    return o
out("hud_mono.bin", mono("hud.bin", 8, 32)); out("logo_mono.bin", mono("logo.bin", 6, 30))
# ---- shapes of the players that colour the cockpit and the title (atari/colors.asm): 64 lines of missiles, player 0..3.
# One bit = one column of characters. Cells: set of (line, column, object); first column of every object below
def shapes(name, cells, first):
    o = [0] * 320
    for l, c, k in cells:
        if k < 4: o[64 + k * 64 + l] |= 128 >> c - first[k]
        else: o[l] |= {0: 2, 1: 1, 2: 8, 3: 4, 23: 32, 24: 16, 25: 128, 26: 64}[c]      # missile 4
    out(name, o)
hud, logo = [(G / n).read_bytes() for n in ("hud_mono.bin", "logo_mono.bin")]
cells = set()
def span(l, a, b):                              # from the first to the last column with something in it
    lit = [c for c in range(a, b) if hud[l * 32 + c]]
    return range(lit[0], lit[-1] + 1) if lit else ()
for l in range(8):                              # edge of the console
    for c in span(l, 0, 32): cells.add((l, c, 4 if c < 3 else 0 if c < 9 else 1 if c < 17 else 2 if c < 24 else 3))
for l in range(8, 64):
    r = l // 8
    for c in span(l, 9, 23): cells.add((l, c, 1 if c < 17 else 2))                      # radar
    if l % 8 == 7: continue                     # the colours change on this line
    for c in range(3):
        if r < 6: cells.add((l, c, 4))                                                  # names of the instruments
    for c in range(23, 26): cells.add((l, c, 4 if r < 7 or c == 23 else 3))
    for c in range(3, 9) if r < 6 else (): cells.add((l, c, 0))                         # gauges
    for c in range(26, 32): cells.add((l, c, 3))
shapes("pm_hud.bin", cells, (3, 9, 17, 24))
# name and hull of the target: player 0 begins in column 0 from row 6 on
b = bytearray((G / "pm_hud.bin").read_bytes())
for l in range(48, 64): b[64 + l] = 255 if l % 8 < 7 else 0
out("pm_hud.bin", b)
# The logo: one object per letter (players U M B R, missiles 0-2 A), one bit = 4 color clocks = 8 pixels. The letters lean,
# so the interrupt moves every object to its best place for each band of 4 lines. x here: color clocks from the left edge
lit = [[(logo[l * 30 + x // 8] << x % 8 | logo[l * 30 + (x + 1) // 8] << (x + 1) % 8) & 128 > 0 for x in range(0, 240, 2)] for l in range(48)]
TOP, BOTTOM = (29.5, 52.5, 72.5, 92.5), (24, 47.5, 67.5, 91.5)      # gaps between the letters in lines 4 and 40
def letters(l):                                 # set columns of every letter in this line
    cut = [0]
    for t, b in zip(TOP, BOTTOM):
        g = t + (b - t) * (l - 4) / 36
        cut.append(min((x for x in range(120) if not lit[l][x]), key=lambda x: abs(x - g)))
    cut.append(120)
    return [[x for x in range(cut[i], cut[i + 1]) if lit[l][x]] for i in range(5)]
o, place = [0] * 320, [[0] * 5 for k in range(12)]
for k in range(12):
    band = [letters(l) for l in range(k * 4, k * 4 + 4)]
    for i in range(5):
        xs = [x for l in band for x in l[i]]
        if not xs: continue
        size = 32 if i < 4 else 24
        old = place[k - 1][i] if k else 0       # one step to the left or none: the lean of the letter
        good = [p for p in ((old, old - 1) if old else range(120)) if p <= min(xs) and p + size > max(xs)]
        best = min(((sum(len({(x - p) // 4 for x in l[i]}) for l in band), -p) for p in good), default=None)
        assert best, ("letter too wide", k, i)
        p = -best[1]; place[k][i] = p
for i in range(5):                              # empty bands: where the next one is
    for k in range(10, -1, -1): place[k][i] = place[k][i] or place[k + 1][i]
    for k in range(1, 12): place[k][i] = place[k][i] or place[k - 1][i]
for l in range(4, 48):                          # next to a move the shape fits the old and the new place: room for the timing
    k = l // 4
    for i, xs in enumerate(letters(l)):
        for q in {place[k][i], place[max(1, k - (l % 4 == 0))][i], place[min(11, k + (l % 4 == 3))][i]}:
            for b in {(x - q) // 4 for x in xs}:
                if i < 4 and 0 <= b < 8: o[64 + i * 64 + l] |= 128 >> b
                if i == 4 and 0 <= b < 6: o[l] |= (2, 1, 8, 4, 32, 16)[b]
out("pm_title.bin", o)
(G / "title_places.asm").write_text("; written by tools/tables.py: places of the letters, bands 1..11\n" + "".join(
    "title_place_%s dta %s\n" % (n, ",".join(str(64 + 4 + r[i] + d) for r in place[1:])) for n, i, d in
    (("u", 0, 0), ("m", 1, 0), ("b", 2, 0), ("r", 3, 0), ("a0", 4, 0), ("a1", 4, 8), ("a2", 4, 16))))
# ---- the planet when docked: beside the station and in the star map. Left half players 0+1, right half 2+3, all fourfold and
# overlaid: colour 1, colour 2, both = colour 3. Every 2 lines the pairs move to the edge of the disc. For every bit of a
# pair: which 8x8 cell of the picture tells its colour (cells at the edge ask their full neighbour)
def planet(n, cx, cy, r):
    half = lambda y: max(0, (r + .3) ** 2 - (y - cy) ** 2) ** .5
    full, top = [], cy - r
    for row in range(16):
        for c in range(32):
            if sum((c * 8 + x + .5 - cx) ** 2 + (row * 8 + y + .5 - cy) ** 2 <= (r + .3) ** 2 for x in range(8) for y in range(8)) >= 60: full.append((c, row))
    left, right, ask, mask = [], [], [], [[], []]
    for b in range(r):
        y = top + 2 * b; w = half(y + 1); L, R = round((cx - w) / 2), round((cx + w) / 2) - 32
        k = -(-(cx // 2 - L) // 4)              # so many cells for the left pair
        left.append(L); right.append(R)
        cells = [L + 4 * i if i < k else None for i in range(8)] + [R + 4 * i if R + 4 * i > L + 4 * k - 4 else None for i in range(8)]
        for x in cells:
            xm = 0 if x is None else min(max(2 * x + 4, cx - r + 1), cx + r - 1)
            ask.append(0 if x is None else min(range(len(full)), key=lambda f: (full[f][0] * 8 + 4 - xm) ** 2 + (full[f][1] * 8 + 4 - y - 1) ** 2))
        for l in (y, y + 1):
            w = half(l + .5)
            for side in (0, 1):
                mask[side].append(sum(128 >> i for i in range(8) if cells[side * 8 + i] is not None and 2 * cells[side * 8 + i] + 7 >= cx - w and 2 * cells[side * 8 + i] + 1 <= cx + w))
    place = lambda t: [64 + t[min(max(0, v - top // 2), r - 1)] for v in range(64)]
    t = ["planet_cells_%d dta %d\n" % (n, len(full))]
    def row(name, v): t.append(name + "\n" + "".join("\tdta " + ",".join(map(str, v[i:i + 16])) + "\n" for i in range(0, len(v), 16)))
    row("cell_low_%d" % n, [(f[1] & 7) * 32 + f[0] for f in full]); row("cell_high_%d" % n, [0xC0 + (f[1] >> 3) * 8 for f in full])
    row("ask_%d" % n, ask); row("mask_left_%d" % n, mask[0]); row("mask_right_%d" % n, mask[1])
    return t, place(left), place(right)
a, l0, r0 = planet(0, 185, 44, 44); b, l1, r1 = planet(1, 128, 64, 46)
# brightness (lit pixels of a cell) from which the second and the third colour begin: where the original changed the ink
limits = [["planet_limit_%d dta " % (k + 2) + ",".join(str(P[p * 64 + i] * 4 - 2) for p in range(9)) + "\n"] for k, i in enumerate((12, 21))]
bits = ["lit_pixels\n"] + ["\tdta " + ",".join(str(bin(v + w).count("1")) for w in range(16)) + "\n" for v in range(0, 256, 16)]
(G / "planet_tables.asm").write_text("; written by tools/tables.py\n" + "".join(a + b + limits[0] + limits[1] + bits), newline="\n")
out("planet_places.bin", l0 + r0 + l1 + r1)
with open(G / "planet_steps.asm", "w", newline="\n") as f:                        # interrupt before line 2, 4, .. where a place changes
    for n, both in enumerate(((l0, r0), (l1, r1), ())):
        f.write("planet_steps_%d dta " % n + ",".join("$CF" if any(q[v] != q[v - 1] for q in both) else "$4F" for v in range(1, 64)) + "\n")
print("tables written")
import re
v = [int(x) for x in re.findall(r"ballPix\+(\d+)", (D / "sprites.inc").read_text())]
(G / "ball_ptr.asm").write_text("picture_low\n" + "\n".join("\tdta <[BALL_PICTURES+%d]" % x for x in v) + "\npicture_high\n" + "\n".join("\tdta >[BALL_PICTURES+%d]" % x for x in v) + "\n")
# ---- hyperspace and corridor: depth and direction of the gradient of every cell
import math
def cells(f):
    dep, way = [], []
    for r in range(16):
        for c in range(32):
            x, y = c - 15.5, r - 7.5
            d = f(x, y)
            gx, gy = f(x + .2, y) - f(x - .2, y), f(x, y + .2) - f(x, y - .2)
            dep.append(int(max(0, min(127, d))))
            way.append(int(round(math.atan2(gy, gx) / (math.pi / 4))) & 7)
    return dep, way
def whirl(x, y):
    a = math.atan2(y * 1.0, x)
    return (34 * math.log(max(.8, math.hypot(x, y * 1.15))) + 64 / (2 * math.pi) * a * 2) % 64 + 32
def whirl_s(x, y): return 34 * math.log(max(.8, math.hypot(x, y * 1.15)))
wd = [int(whirl(c - 15.5, r - 7.5)) for r in range(16) for c in range(32)]
ww = cells(whirl_s)[1]
def cor(x, y): return 127 - 150 / max(abs(x) * .55, abs(y), 1.18)
cd, cw = cells(cor)
def lines(n, v): return n + "\n" + "\n".join("\tdta " + ",".join(str(int(x)) for x in v[i:i + 16]) for i in range(0, len(v), 16)) + "\n"
o = lines("whirl_depth", wd) + lines("whirl_way", ww) + lines("corridor_depth", cd) + lines("corridor_way", cw)
o += lines("whirl_pattern", [max(0, min(15, 8 + 9 * math.sin(i * math.pi / 16) + 3 * math.sin(i * math.pi / 32))) for i in range(64)])
o += lines("corridor_pattern", [15 if i % 32 < 3 else 1 if i % 32 < 6 else 5 + (i % 32 > 18) * 4 for i in range(64)])
o += lines("far_dark", [max(0, 15 - i // 5) for i in range(128)])
o += lines("tunnel_letters", [t[(d * 8 + w) * 8 + l] for d in range(16) for w in range(8) for l in range(8)])
(G / "tunnel_tables.asm").write_text(o)
