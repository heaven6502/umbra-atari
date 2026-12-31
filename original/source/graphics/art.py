"""Own font, cockpit panel, title logo and laser bolts -> data/*.bin (all drawn here, nothing from the ROM)."""
import os, sys
import numpy as np
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'data')
save = lambda n, d: open(os.path.join(OUT, n), 'wb').write(bytes(d))

# ---- font: ASCII 32..95, 8 bytes each
F = {' ': '00', 'A': '7CC6C6FEC6C6C6', 'B': 'FCC6C6FCC6C6FC', 'C': '7EC0C0C0C0C07E', 'D': 'FCC6C6C6C6C6FC', 'E': 'FEC0C0F8C0C0FE',
     'F': 'FEC0C0F8C0C0C0', 'G': '7EC0C0CEC6C67E', 'H': 'C6C6C6FEC6C6C6', 'I': '3C18181818183C', 'J': '1E06060606C67C', 'K': 'C6CCD8F0D8CCC6',
     'L': 'C0C0C0C0C0C0FE', 'M': 'C6EEFED6C6C6C6', 'N': 'C6E6F6DECEC6C6', 'O': '7CC6C6C6C6C67C', 'P': 'FCC6C6FCC0C0C0', 'Q': '7CC6C6C6D6CC76',
     'R': 'FCC6C6FCD8CCC6', 'S': '7EC0C07C0606FC', 'T': '7E181818181818', 'U': 'C6C6C6C6C6C67C', 'V': 'C6C6C6C66C3810', 'W': 'C6C6C6D6FEEEC6',
     'X': 'C66C3838386CC6', 'Y': 'C6C66C38181818', 'Z': 'FE060C3860C0FE', '0': '7CC6CED6E6C67C', '1': '1838781818187E', '2': 'FC06067CC0C0FE',
     '3': 'FC06063C0606FC', '4': 'C6C6C6FE060606', '5': 'FEC0C0FC0606FC', '6': '7CC0C0FCC6C67C', '7': 'FE060C18303030', '8': '7CC6C67CC6C67C',
     '9': '7CC6C67E06067C', '.': '00000000001818', ',': '00000000181830', '!': '18181818180018', '?': '7CC6061C180018', '-': '0000007E000000',
     '+': '0018187E181800', ':': '00181800181800', '/': '02060C183060C0', '>': 'C0F03C0E3CF0C0', '<': '061E78E0781E06', '(': '1C30606060301C',
     ')': '70180C0C0C1870', '%': 'C6CC183066C600', "'": '18183000000000', '*': '105438FE385410', '$': '107ED07C16FC10', '=': '00007E007E0000',
     '#': '183C7E7E7E3C24',      # missile
     '"': '6C6C0000000000', '&': '78CCD870DECC76', ';': '00181800181830', '@': '3C4299A1A199423C', '[': 'FE8282828282FE', ']': 'FEFEFEFEFEFEFE',
     '\\': '00',               # behind a message: no letter, the edge of the console goes on
     '^': '10387CFE383838', '_': '000000000000FE'}
font = bytearray()
for c in range(32, 96):
    b = bytes.fromhex(F[chr(c)])
    font += (b + bytes(8))[:8]
save('font.bin', font)


def glyph(c): return np.unpackbits(np.frombuffer(bytes(font[(ord(c) - 32) * 8:(ord(c) - 32) * 8 + 8]), np.uint8)).reshape(8, 8)


class Pic:
    def __init__(self, w, h, at=0x47):
        self.p = np.zeros((h * 8, w * 8), np.uint8); self.a = np.full((h, w), at, np.uint8)

    def text(self, x, y, s, at=None):
        for i, c in enumerate(s):
            self.p[y * 8:y * 8 + 8, (x + i) * 8:(x + i) * 8 + 8] = glyph(c)
            if at is not None: self.a[y, x + i] = at

    def bytes(self):
        """cell row by cell row: 8 lines of w bytes, then w attributes"""
        h, w = self.a.shape
        b = np.packbits(self.p, axis=1)
        o = bytearray()
        for r in range(h): o += b[r * 8:r * 8 + 8].tobytes() + self.a[r].tobytes()
        return o

    def rgb(self):
        h, w = self.a.shape
        o = np.zeros((h * 8, w * 8, 3), np.uint8)
        for y in range(h * 8):
            for x in range(w * 8):
                a = int(self.a[y // 8, x // 8]); c = a & 7 if self.p[y, x] else (a >> 3) & 7; v = 255 if a & 64 else 205
                o[y, x] = [v if c & 2 else 0, v if c & 4 else 0, v if c & 1 else 0]
        return o


BAY = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 + 1 / 32
dith = lambda v: (v > np.tile(BAY, (v.shape[0] // 4 + 1, v.shape[1] // 4 + 1))[:v.shape[0], :v.shape[1]]).astype(np.uint8)

# ---- tiny 3x5 letters for the engraved labels
T3 = dict(zip('ABCDEFGHIJKLMNOPQRSTUVWXYZ', (
    '25755 65656 34443 65556 74647 74644 34553 55755 72227 11152 55655 44447 57755 65555 25552 65644 25563 65655 34216 72222 55557 55552 55775 55255 55222 71247').split()))
def tiny(P, x, y, s):
    for c in s:
        if c in T3:
            for j, d in enumerate(T3[c]):
                for i in range(3): P[y + j, x + i] |= int(d) >> (2 - i) & 1
        x += 4

# ---- cockpit panel: the lower third, 32 x 8 cells. Row 0 = message line, then the instruments.
# Every instrument has one colour and its own cells, and the radar is black inside: a coloured
# blip changes nothing around it.
hud = Pic(32, 8, 0x05)
P = hud.p
hud.a[0, :] = 0x45
def hline(x0, x1, y): P[y, x0:x1] = 1
def slope(x, y, dx, n):                                         # diagonal, two pixels per line
    for k in range(n): P[y + k, min(x + dx * k, x + dx * k + dx):max(x + dx * k, x + dx * k + dx) + 1] = 1
# console edge: rises towards the middle, where the message display is (columns 4..27, the
# letters stand on lines 1..7)
hline(26, 230, 0); hline(0, 11, 7); hline(245, 256, 7)
for k in range(1, 8):
    P[k, 26 - 2 * k:28 - 2 * k] = 1; P[k, 228 + 2 * k:230 + 2 * k] = 1
# radar: 14 x 7 cells at column 9
ry, rx = np.mgrid[0:56, 0:112]
r = np.hypot((rx - 55.5) / 54.5, (ry - 28) / 26.5)
rad = np.zeros((56, 112), np.uint8)
def ring(R, dotted):
    n = 1400
    for i in range(n):
        t = 2 * np.pi * i / n
        x, y = int(round(55.5 + 54.5 * R * np.cos(t))), int(round(28 + 26.5 * R * np.sin(t)))
        if 0 <= x < 112 and 0 <= y < 56 and (not dotted or (x + y) % 2 == 0): rad[y, x] = 1
ring(.985, False); ring(.94, True); ring(.5, True)
for k in range(1, 26):                                          # field of view
    for sx in (-1, 1):
        x = int(round(55.5 + sx * k * 1.37)); y = 28 - k
        if r[y, x] < .92: rad[y, x] = 1
for x in range(6, 106, 4):
    if r[28, x] < .92: rad[28, x + 1] = 1
for y in range(30, 54, 4): rad[y, 55] = 1
rad[27:30, 54:57] = [[0, 1, 0], [1, 1, 1], [1, 0, 1]]           # our own ship
P[8:64, 72:184] = rad
hud.a[1:8, 9:23] = 0x04
# gauges: engraved label, frame of 48 x 7 pixels filled by the game
def gauge(cx, cy, label, at):
    y, x = cy * 8, (cx + 3) * 8
    tiny(P, cx * 8, y + 1, label)
    P[y, x + 2:x + 47] = 1; P[y + 6, x + 2:x + 47] = 1; P[y + 1:y + 6, x + 1] = 1; P[y + 1:y + 6, x + 47] = 1
    hud.a[cy, cx:cx + 3] = 0x05; hud.a[cy, cx + 3:cx + 9] = at
gauge(0, 1, 'SHIELD', 0x45); gauge(0, 2, 'HULL', 0x44); gauge(0, 3, 'HEAT', 0x42); gauge(0, 4, 'FUEL', 0x46)
def label(cx, cy, t): tiny(P, cx * 8, cy * 8 + 1, t); hud.a[cy, cx:cx + 3] = 0x05
gauge(23, 1, 'SPEED', 0x44)
label(23, 2, 'ROCKET'); label(23, 3, 'CASH'); label(23, 4, 'KILLS'); label(23, 5, 'CARGO')
hud.a[2, 26:32] = 0x46; hud.a[3, 26:32] = 0x46; hud.a[4, 26:32] = 0x47; hud.a[5, 26:32] = 0x47
label(0, 5, 'RANGE'); hud.a[5, 3:9] = 0x42; hud.a[6, 0:9] = 0x42; hud.a[7, 0:9] = 0x42
label(23, 6, 'JUMP'); hud.a[6, 26:32] = 0x46; hud.a[7, 23:32] = 0x46
save('hud.bin', hud.bytes())

# ---- title logo: UMBRA in wide slanted capitals, 26 x 6 cells
S = 8
def logo(word, w, h):
    W, H = w * 8 * S, h * 8 * S
    img = np.zeros((H, W), bool)
    Y, X = np.mgrid[0:H, 0:W] / S
    gh, th = 40, 9.5                                            # letter height, stroke
    lw, gap = 34, 6
    y0 = 4
    def poly(pts):
        m = np.ones((H, W), bool)
        c = np.mean(pts, 0)
        for (x1, y1), (x2, y2) in zip(pts, pts[1:] + pts[:1]):
            s = (X - x1) * (y2 - y1) - (Y - y1) * (x2 - x1); q = (c[0] - x1) * (y2 - y1) - (c[1] - y1) * (x2 - x1)
            m &= s * np.sign(q) >= 0
        return m
    x = 9.0
    sk = lambda y: (y0 + gh - y) * .22                          # slant
    def box(xa, ya, xb, yb): return poly([(xa + sk(ya), ya), (xb + sk(ya), ya), (xb + sk(yb), yb), (xa + sk(yb), yb)])
    for ch in word:
        a, b, t, m, e = x, x + lw, y0, y0 + gh / 2, y0 + gh
        if ch == 'U': g = box(a, t, a + th, e) | box(b - th, t, b, e) | box(a, e - 8, b, e)
        elif ch == 'M':
            b = a + lw + 8
            g = box(a, t, a + th, e) | box(b - th, t, b, e) | box(a + (b - a) / 2 - th / 2, t + 8, a + (b - a) / 2 + th / 2, e - 6) | box(a, t, b, t + 8)
        elif ch == 'B': g = box(a, t, a + th, e) | box(b - th, t, b, e) | box(a, t, b, t + 8) | box(a, m - 3.5, b, m + 3.5) | box(a, e - 8, b, e)
        elif ch == 'R': g = box(a, t, a + th, e) | box(b - th, t, b, m + 3) | box(a, t, b, t + 8) | box(a, m - 3.5, b, m + 3.5) | poly([(a + 12 + sk(m), m + 3), (a + 24 + sk(m), m + 3), (b + 2 + sk(e), e), (b - 10 + sk(e), e)])
        elif ch == 'A': g = box(a, t, a + th, e) | box(b - th, t, b, e) | box(a, t, b, t + 8) | box(a, m - .5, b, m + 6.5)
        # corners cut off
        if ch in 'BRAM': g &= ~poly([(b - 5 + sk(t), t - 1), (b + 12, t - 1), (b + 12, t + 6), (b + sk(t + 5), t + 5)])
        if ch in 'UB': g &= ~poly([(b - 6 + sk(e), e + 1), (b + 9, e + 1), (b + 9, e - 6), (b + sk(e - 6), e - 6)])
        if ch in 'U': g &= ~poly([(a + 6 + sk(e), e + 1), (a - 6, e + 1), (a - 6, e - 6), (a + sk(e - 6), e - 6)])
        img |= g
        x = b + gap
    return img.reshape(H // S, S, W // S, S).mean((1, 3)) > .5
L = logo('UMBRA', 30, 6)
lg = Pic(30, 6, 0x47)
yy, xx = np.mgrid[0:48, 0:240]
fill = dith(np.clip(1.3 - (yy - 4) / 44 * .75, 0, 1))          # bright on top, dissolving downwards
edge = L & ~(np.roll(L, 1, 0) & np.roll(L, -1, 0) & np.roll(L, 1, 1) & np.roll(L, -1, 1))
lg.p = np.where(edge, 1, np.where(L, fill, 0)).astype(np.uint8)
sh = np.roll(np.roll(L, 2, 0), 2, 1) & ~L
sh[:2] = 0
lg.p |= (sh & ((xx + yy) % 2 == 0)).astype(np.uint8)
for rr, at in enumerate((0x47, 0x46, 0x46, 0x42, 0x43, 0x43)): lg.a[rr] = at
save('logo.bin', lg.bytes())

# ---- laser bolts: 8 ages, both sides, as lists of cells: address (2), 8 bytes
cx, cy = 128, 64
ages = []
for age in range(8):
    k1 = 1 / (1 + age * .80); k0 = 1 / (1 + (age + .55) * .80)
    img = np.zeros((128, 256), np.uint8)
    for side in (-1, 1):
        n = 200
        for i in range(n + 1):
            k = k0 + (k1 - k0) * i / n
            x, y = cx + side * 112 * k, cy + 62 * k
            t = 2.1 * k + .35
            for yy_ in range(int(y - t), int(y + t) + 2):
                for xx_ in range(int(x - t * 1.3), int(x + t * 1.3) + 2):
                    if ((xx_ - x) / 1.3) ** 2 + (yy_ - y) ** 2 <= t * t and 0 <= yy_ < 128 and 0 <= xx_ < 256: img[yy_, xx_] = 1
    b = np.packbits(img, axis=1)
    cells = [(r_, c_) for r_ in range(16) for c_ in range(32) if b[r_ * 8:r_ * 8 + 8, c_].any()]
    ages.append((cells, b))
o, tab = bytearray(), []
for cells, b in ages:
    tab.append(len(o)); o.append(len(cells))
    for r_, c_ in cells:
        ad = 0xC000 | ((r_ & 0x18) << 8) | ((r_ & 7) << 5) | c_
        o += bytes((ad & 255, ad >> 8)) + bytes(b[r_ * 8:r_ * 8 + 8, c_].tolist())
save('bolts.bin', o)
open(os.path.join(OUT, 'bolts.inc'), 'w').write('boltTab: DW ' + ','.join(f'BOLTS+{t}' for t in tab) + '\n')
print('art ok: bolts', len(o), 'bytes, cells per age', [len(c) for c, _ in ages])

# ---- plasma balls: half widths by radius 0..10, eleven bytes each

# dust: 256 / depth
# dust: depth 0..127 -> magnification (16 = 1.0), n*n/32 for the products, and the depth at which a
# grain leaves the view by its x (|a| = 0..63) or its y
mag = [min(63, 1024 / (z + 8)) for z in range(128)]
save('dustk.bin', [int(round(v)) for v in mag] + [next((z for z in range(128) if a * mag[z] / 8 < 126), 127) for a in range(64)] + [next((z for z in range(128) if a * mag[z] / 8 < 62), 127) for a in range(64)])
save('dustsq.bin', [((i - 256 if i > 127 else i) ** 2 + 16) // 32 & 255 for i in range(256)])

if __name__ == '__main__' and len(sys.argv) > 1:
    from PIL import Image
    a, b_ = hud.rgb(), lg.rgb()
    t = Pic(32, 5, 0x46)
    t.text(0, 0, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'); t.text(0, 1, '0123456789 .,!?-+:/><()%*$=#^_"&'); t.text(0, 2, 'WELCOME COMMANDER, DOCK AT BAY 7'); t.text(0, 3, 'HOSTILE KESTREL CLOSING FAST!')
    im = np.zeros((48 + 64 + 40, 256, 3), np.uint8); im[:48, 8:248] = b_; im[48:88] = t.rgb(); im[88:] = a
    Image.fromarray(im).resize((256 * 4, im.shape[0] * 4), 0).save(sys.argv[1])
