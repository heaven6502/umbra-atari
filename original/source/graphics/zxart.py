"""Shared colour / dither maths for the asset generators. Everything here obeys the ULA:
1 bit per pixel, one ink + one paper + one bright bit per 8x8 cell."""
import numpy as np

K, B, R, M, G, C, Y, W = range(8)
N_, B_ = 205, 255
PAL = np.array([[(v if c & 2 else 0, v if c & 4 else 0, v if c & 1 else 0) for c in range(8)] for v in (N_, B_)], float)
WGT = np.array([0.55, 0.75, 0.45])          # perceptual weights used when matching tones
BAYER4 = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]])
THR = (np.tile(BAYER4, (2, 2)) + 0.5) / 16


def attr(ink, paper, bright):
    return (bright << 6) | (paper << 3) | ink


def tone(nodes, t):
    """nodes: [(colour, bright)...]; t: 0..len-1 -> weighted RGB"""
    pts = np.array([PAL[b][c] for c, b in nodes]) * WGT
    n = len(pts) - 1
    t = np.clip(np.asarray(t, float), 0, n)
    i = np.minimum(t.astype(int), n - 1)
    f = (t - i)[..., None]
    return pts[i] * (1 - f) + pts[i + 1] * f


def ramp(nodes, limb=False, levels=32, brights=(0, 1)):
    """For each of 32 light levels: (attr, density 0..16). limb=True keeps the paper black."""
    n = len(nodes) - 1
    if limb:
        cand = [(K, c, b) for c, _ in nodes[1:] for b in brights]
    else:
        cand = [(nodes[a][0], nodes[a + 1][0], b) for a in range(n) for b in brights]
    out = []
    for l in range(levels):
        t = tone(nodes, l / (levels - 1) * n)
        best = None
        for p, q, b in cand:
            P, I = PAL[b][p] * WGT, PAL[b][q] * WGT
            D = I - P
            d = float(np.clip(((t - P) @ D) / (D @ D), 0, 1))
            dq = round(d * 16) / 16
            e = ((P + dq * D - t) ** 2).sum()
            if best is None or e < best[0] - 1e-9:
                best = (e, attr(q, p, b), int(round(d * 16)))
        out.append(best[1:])
    return out


def tiles(mag=0.27):
    """17 densities x 8 gradient directions, 8 bytes each"""
    yy, xx = np.mgrid[0:8, 0:8] - 3.5
    o = bytearray()
    for d in range(17):
        for k in range(8):
            a = k * np.pi / 4
            v = d / 16 + mag * (xx * np.cos(a) + yy * np.sin(a)) / 8
            if d == 0:
                v = v * 0
            if d == 16:
                v = v * 0 + 1
            bits = (v > THR).astype(int)
            o += bytes(int(''.join(map(str, r)), 2) for r in bits)
    return bytes(o)


# ---- noise -----------------------------------------------------------------
def _noise(shape, cells, seed):
    r = np.random.default_rng(seed)
    gh, gw = cells
    g = r.random((gh + 1, gw))
    h, w = shape
    y = np.linspace(0, gh, h, endpoint=False)
    x = np.linspace(0, gw, w, endpoint=False)
    yi, xi = y.astype(int), x.astype(int)
    fy, fx = (y - yi)[:, None], (x - xi)[None, :]
    fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    a, b = g[yi][:, xi], g[yi][:, (xi + 1) % gw]
    c, d = g[yi + 1][:, xi], g[yi + 1][:, (xi + 1) % gw]
    return (a * (1 - fx) + b * fx) * (1 - fy) + (c * (1 - fx) + d * fx) * fy


def fbm(shape, seed, base=(3, 6), octv=4):
    t = np.zeros(shape)
    a, s = 1.0, 0
    for o in range(octv):
        t += a * _noise(shape, (base[0] << o, base[1] << o), seed + o)
        s += a
        a *= .5
    return t / s


def bands(seed, shape=(128, 256), nb=9):
    r = np.random.default_rng(seed)
    h, w = shape
    lat = np.linspace(0, 1, h)
    warp = fbm(shape, seed + 10, (4, 8), 4) - .5
    b = np.interp((lat[:, None] + warp * .10) * nb, np.arange(-1, nb + 2), np.where(np.arange(nb + 3) % 2, .62, .95) + r.random(nb + 3) * .16 - .08)
    return np.clip(b + warp * .2, 0.2, 1)


def continents(seed, shape=(128, 256), sea=.38, land=.72, clouds=True):
    f = fbm(shape, seed, (3, 6), 5)
    l = np.clip((f - .5) * 6 + .5, 0, 1)
    t = sea + (land - sea) * l
    if clouds:
        t = np.maximum(t, np.clip((fbm(shape, seed + 77, (5, 7), 5) - .55) * 5, 0, 1))
    return np.clip(t, 0, 1)


# ---- material maps ----------------------------------------------------------
S = 4  # supersampling


def planet_light(tex, light, rmap=26, n=64, limb=.22, gain=1.35, lon0=0., tilt=.35):
    """Sphere lit from `light`, radius rmap map entries, rim colours extended outwards."""
    H = n * S
    c = H / 2
    yy, xx = np.mgrid[0:H, 0:H] + .5
    dx, dy = (xx - c) / (rmap * S), (yy - c) / (rmap * S)
    r = np.hypot(dx, dy)
    k = np.minimum(1, .975 / np.maximum(r, 1e-6))
    x, y = dx * k, dy * k
    z = np.sqrt(np.clip(1 - x * x - y * y, 0, 1))
    l = np.array(light, float)
    l /= np.linalg.norm(l)
    d = x * l[0] + y * l[1] + z * l[2]
    lum = np.clip(d * gain, 0, 1)
    if tex is not None:
        ct, st = np.cos(tilt), np.sin(tilt)
        xr, yr = x * ct - y * st, x * st + y * ct
        lat, lon = np.arcsin(np.clip(yr, -1, 1)), np.arctan2(xr, z) + lon0
        th, tw = tex.shape
        lum = lum * tex[np.clip(((lat / np.pi + .5) * th).astype(int), 0, th - 1), ((lon / (2 * np.pi)) * tw).astype(int) % tw]
    lum = lum + limb * np.clip(1 - z, 0, 1) ** 3 * np.clip(d, 0, 1)
    lum = np.where(lum < .045, 0, lum)          # the night side costs nothing
    return np.clip(lum, 0, 1)


def quantise(L, win):
    """supersampled light 0..1 -> 64x64 bytes: level(5) | direction(3). win = cell size in map entries"""
    k = max(1, int(round(win * S / 2)))
    P = np.pad(L, k, mode='edge')
    c = np.cumsum(np.cumsum(np.pad(P, ((1, 0), (1, 0))), 0), 1)
    w, H = 2 * k, L.shape[0]
    box = (c[w:w + H, w:w + H] - c[:H, w:w + H] - c[w:w + H, :H] + c[:H, :H]) / (w * w)
    gy, gx = np.gradient(box)
    pick = np.arange(H // S) * S + S // 2
    l = np.clip(np.round(box[np.ix_(pick, pick)] * 31), 0, 31).astype(int)
    d = np.round(np.arctan2(gy[np.ix_(pick, pick)], gx[np.ix_(pick, pick)]) / (np.pi / 4)).astype(int) % 8
    m = (l << 3) | d
    m[l == 0] = 0
    return m.astype(np.uint8)


def radial(f, n=64):
    H = n * S
    yy, xx = np.mgrid[0:H, 0:H]
    q = 32 / 27                                 # r = 1 at 27 entries from the centre
    x, y = ((xx + .5) / H * 2 - 1) * q, ((yy + .5) / H * 2 - 1) * q
    r = np.hypot(x, y)
    v = np.clip(f(r, np.arctan2(y, x), x, y), 0, 1)
    v[r > .97] = 0
    return v
