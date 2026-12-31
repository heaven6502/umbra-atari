"""Generates every lookup table, dither tile, colour ramp and material map into data/."""
import os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(__file__))
from zxart import *

OUT = os.path.join(os.path.dirname(__file__), '..', 'data')
os.makedirs(OUT, exist_ok=True)


def save(name, data):
    with open(os.path.join(OUT, name), 'wb') as f:
        f.write(bytes(data))


s8 = lambda i: i - 256 if i > 127 else i
# squares: n*n/8 in 16 bits gives a*b/2, n*n/128 in 8 bits gives a*b/32
q = [(s8(i) ** 2) // 8 for i in range(256)]
save('sqlo.bin', [v & 255 for v in q])
save('sqhi.bin', [v >> 8 for v in q])
save('sq8.bin', [min(127, int(s8(i) ** 2 / 128 + .5)) for i in range(256)])          # (-64 * -64 / 32 is 127, not -128)
# n covered pixels of a cell (signed n, clamped to 0..8) -> right / left aligned mask
clamp = lambda n: max(0, min(8, s8(n)))
save('maskl.bin', [(1 << clamp(n)) - 1 for n in range(256)])
save('maskr.bin', [0xFF ^ (0xFF >> clamp(n)) for n in range(256)])
# (x+128)/2 -> column of x clipped to 0..32, rounded down / up
save('divs.bin', [max(0, min(32, (i >> 2) - 16)) for i in range(256)])
save('dive.bin', [max(0, min(32, ((i + 3) >> 2) - 16)) for i in range(256)])
# x position inside a byte (top 3 bits) -> mask of the pixels from x to the right end
save('fmask.bin', [0xFF >> (x >> 5) for x in range(256)])
# y -> address of the screen line (screen paged at #C000), low / page / attribute page. The
# sky of the stars is as high as the view, 128 lines, so it simply wraps around
def yy(y): return y & 127
save('ylo.bin', [0 if yy(y) is None else (yy(y) & 0x38) << 2 for y in range(256)])
save('yhi.bin', [0 if yy(y) is None else 0xC0 | ((yy(y) & 0xC0) >> 3) | (yy(y) & 7) for y in range(256)])
save('yat.bin', [0 if yy(y) is None else 0xD8 | (yy(y) >> 6) for y in range(256)])
# projection: 24576/n for n = 128..255 (upper half of a page)
save('rcs.bin', [int(24576 / n + .5) for n in range(128, 256)])
# perspective inside an object: depth offset z+128 in pixels, eye at 192 -> 128*(192/(192+z)-1)
save('persp.bin', [max(-64, min(63, int(round(128 * (192 / (192 + (i - 128)) - 1))))) & 255 for i in range(256)])
# logarithm of |n| (18 steps per octave), decides which of two products is larger
save('logt.bin', [0 if i == 0 else int(round(18 * np.log2(abs(s8(i))) + 1)) for i in range(256)])
# polygon shades: 8 levels of a 4x2 dither, packed: left nibble = even lines, right = odd ones
SHADE = [0x00, 0x80, 0x82, 0xA1, 0xA5, 0xAD, 0xD7, 0xFF]
# light on a face: signed dot product (116 = full light) -> dither pattern
def shade(a, gain, amb):
    a = s8(a)
    v = amb + (7.4 - amb) * gain * a / 116 if a > 0 else amb + .5 * max(0, (-a - 58) / 58)
    return SHADE[int(min(7, max(1, round(v))))]
save('shadehull.bin', [shade(i, 1.25, .8) for i in range(256)])
save('shadedark.bin', [shade(i, .62, .6) for i in range(256)])
# signed sine, amplitude 63, 256 steps
# edges with 17..127 lines: 1024, 2048 or 4096 / lines
save('rcpt.bin', [0 if n < 17 else int((1024 if n < 33 else 2048 if n < 65 else 4096) / n + .5) for n in range(128)])
# planets: map step for one cell, 8.8, over 16128 (= 1.0): 8 * 26 / R; times 8 (R < 27: times 2)
save('rstep.bin', [min(255, int(round(8 * 26 * 256 * 256 / 16128 / max(r, 1) * (2 if r < 27 else 8)))) for r in range(128)])
save('normt.bin', [min(255, int(round(128 * np.sqrt(124 / max(i, 1))))) for i in range(128)])
# stars: offsets inside a group (y, x)
rs = np.random.default_rng(5)
save('starofs.bin', [int(v) for i in range(16) for k in range(4) for v in (rs.integers(0, 32) * 2 + 64 * (k & 1), rs.integers(0, 256))])
save('sin.bin', [int(round(63 * np.sin(i * 2 * np.pi / 256))) & 255 for i in range(256)])
# dx*32/lines for dx = -64..63 and up to 16 lines, signed, -128 = does not fit: goes into
# the upper half of 17 pages
sl = bytearray()
for n in range(17):
    for dx in range(-64, 64):
        v = 0 if n < 1 else int(abs(dx) * 32 / n + .5)
        sl.append(128 if v > 127 else (-v if dx < 0 else v) & 255)
save('slopes.bin', sl)
# packed dither pattern -> screen byte of the even lines, the odd lines, the even lines
even = [(v >> 4) * 17 for v in range(256)]
odd = [(v & 15) * 17 for v in range(256)]
save('expand.bin', even + odd + even)
save('tiles.bin', tiles())

# ---- colour ramps: 32 levels x (attr, density) for full cells, then for limb cells.
# Every planet has two: a small one spans its shades with fewer cells, so it uses one colour less
PLANETS = [
    ('ocean', [(K, 0), (B, 0), (C, 0), (W, 1)], [(K, 0), (B, 0), (C, 1)]),
    ('lava', [(K, 0), (R, 1), (Y, 1)], [(K, 0), (R, 0), (Y, 1)]),
    ('violet', [(K, 0), (B, 0), (M, 1), (W, 1)], [(K, 0), (B, 0), (M, 1)]),
    ('jungle', [(K, 0), (B, 0), (G, 1), (Y, 1)], [(K, 0), (B, 0), (G, 1)]),
    ('gold', [(K, 0), (R, 0), (Y, 1), (W, 1)], [(K, 0), (R, 0), (Y, 1)]),
    ('rose', [(K, 0), (R, 0), (M, 1), (W, 1)], [(K, 0), (R, 0), (M, 1)]),
    ('ice', [(K, 0), (B, 0), (C, 1), (W, 1)], [(K, 0), (B, 0), (C, 1)]),
    ('acid', [(K, 0), (G, 0), (Y, 1), (W, 1)], [(K, 0), (G, 0), (Y, 1)]),
    ('teal', [(K, 0), (C, 0), (W, 1)], [(K, 0), (C, 1)]),
]
pals = [(n, ramp(a) + ramp(a, True)) for n, a, _ in PLANETS] + [(n + '_s', ramp(b) + ramp(b, True)) for n, _, b in PLANETS]
# suns: levels 1..13 = halo, 14 = the disc (with paper of its own colour, see sunlit.asm), 15 = its middle; 16..30 = fire of the explosions in one colour
# (it is changed while they cool down), 31 is not used
FIRE = [(attr(Y, K, 1), int(round(12 * l / 15))) for l in range(1, 16)] + [(attr(W, Y, 1), 16)]
for n, halo, core, br in (('sun', Y, W, 1), ('redsun', R, Y, 1), ('bluesun', B, C, 1), ('icesun', C, W, 1)):
    pals.append((n, [(0, 0)] + [(attr(halo, K, br), int(round(16 * l / 14))) for l in range(1, 14)] + [(attr(halo, halo, br), 16), (attr(core, halo, br), 16)] + FIRE))
# nebulae: two clouds of different colour, never dense enough to show the cells. Their levels take turns
# (odd ones: first cloud, even ones: second), so both get darker when 2 levels are subtracted
for n, c1, b1, c2, b2 in (('neb1', B, 1, M, 0), ('neb2', B, 1, R, 1), ('neb3', M, 0, C, 0), ('neb4', R, 0, M, 1), ('neb5', B, 1, G, 0)):
    pals.append((n, [(0, 0)] + [q for l in range(1, 17) for q in ((attr(c1, K, b1), max(1, int(round(11 * l / 15)))), (attr(c2, K, b2), max(1, int(round(12 * l / 16)))))][:31]))
pb = bytearray()
with open(os.path.join(OUT, 'pals.inc'), 'w') as f:
    for i, (n, r) in enumerate(pals):
        f.write(f'PAL_{n.upper()} EQU {i}\n')
        assert len(pb) == i * 128
        for a, d in r: pb += bytes((a, d))
        if i < len(pals) - 1: pb += bytes(128 - 2 * len(r))
    f.write(f'PAL_SMALL EQU {len(PLANETS)}\n')
save('pals.bin', pb)

# ---- maps: four 64x64 maps side by side fill one bank (page = row)
def bank(maps):
    b = np.zeros((64, 256), np.uint8)
    for i, m in enumerate(maps):
        b[:, i * 64:i * 64 + 64] = m
    return b.tobytes()

def levels(parts, win):
    """[(light 0..1, first level, number of levels)...] -> the strongest one wins in every entry"""
    q = [quantise(v, win) for v, _, _ in parts]
    k = max(1, int(round(win * S / 2)))
    out = np.zeros((64, 64), np.uint8); best = np.zeros((64, 64))
    for (v, first, n), m in zip(parts, q):
        P = np.pad(v, k, mode='edge'); c = np.cumsum(np.cumsum(np.pad(P, ((1, 0), (1, 0))), 0), 1); w = 2 * k
        b = ((c[w:w + 256, w:w + 256] - c[:256, w:w + 256] - c[w:w + 256, :256] + c[:256, :256]) / (w * w))[2::4, 2::4]
        lv = np.clip(np.round(b * n), 0, n).astype(int)
        t = (lv > 0) & (b > best)
        out[t] = ((first - 1 + lv[t]) << 3) | (m[t] & 7); best = np.where(t, b, best)
    return out

Rn = 44                       # radius (pixels) the tile gradients are tuned for
win = 8 * 26 / Rn
planets = [
    ('ocean1', continents(3), (-1, 0, .22)),
    ('gas1', bands(8) * .92, (-1, 0, .30)),
    ('gas2', bands(21, nb=7) * .94, (-1, 0, .10)),
]
maps = [quantise(planet_light(t, l), win) for _, t, l in planets]
noi = fbm((256, 256), 3, (4, 4), 4)
fire = radial(lambda r, a, x, y: np.clip((1.02 - r) * 2.3, 0, 1) * np.clip(np.clip(.62 - r, 0, 1) * 4 + .30 + (noi - .3) * 2.0, .1, 1))
maps.append(levels([(fire, 16, 15)], 5))
save('maps_a.bin', bank(maps))
# suns: solid up to the cells around their white-hot middle (prepSun in boom.asm), then the glow
# (drawn with radius 36 like the clouds, so that they can share a limb table: the last 4 pixels stay empty)
SUNR, SOLID = 32, 17
halo = radial(lambda r, a, x, y: np.clip((1 - r * 36 / SUNR) / (1 - SOLID / SUNR), 0, 1) ** 1.35)
sun = levels([(halo, 1, 14)], 4)
def cloud(seed, lo, amp):
    n = fbm((256, 256), seed, (3, 3), 4)
    return radial(lambda r, a, x, y: np.clip((n - lo) * amp, 0, 1) * np.clip(1.25 - r * 1.25, 0, 1) ** .7)
grain = .55 + .8 * fbm((256, 256), 9, (4, 4), 3)
arms = radial(lambda r, a, x, y: np.clip((np.clip(np.cos(2 * (a - 1.6 * np.log(np.maximum(r, .03)))) * .9 + .3, 0, 1) * np.clip(1.1 - r, 0, 1)) * grain, 0, 1))
core = radial(lambda r, a, x, y: np.exp(-(r / .22) ** 2))
def clouds(a, b):
    m = levels([(a, 1, 15), (b, 16, 16)], 5); l = m >> 3
    return (np.where(l == 0, 0, np.where(l < 16, 2 * l - 1, 2 * np.minimum(l - 15, 15))) << 3 | m & 7).astype(np.uint8)
maps2 = [sun, clouds(cloud(17, .34, 2.6), cloud(41, .42, 3.0)), clouds(arms, core), quantise(planet_light(continents(12), (-1, 0, .3)), win)]
save('maps_b.bin', bank(maps2))
print('tables ok')
