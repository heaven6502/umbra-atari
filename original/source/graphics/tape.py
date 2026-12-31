"""umbra.sna + graphics/loading.scr -> umbra.tap (BASIC, loader, picture, eight packed blocks)
The packer looks for the cheapest way through all possible matches. See loader.asm for the format."""
import os, re, subprocess, sys
import numpy as np
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')                 # the folder with main.asm
SJ = os.environ.get('SJASMPLUS', 'sjasmplus')
gb = lambda v: 2 * int(v).bit_length() - 1                  # bits of an Elias gamma code
GB = np.array([0] + [gb(v) for v in range(1, 16385)])


def pack(d):
    n = len(d); a = np.frombuffer(bytes(d), np.uint8)
    cost = np.zeros(n + 1, np.int64); step = [None] * n
    run = np.zeros(n + 1, np.int32)                         # run[k] = length of the match at distance k
    # distances fall into classes of equal price
    cls = [(1, 128, 8)] + [(128 * 2 ** e + 1, 128 * 2 ** (e + 1), 9 + 2 * e) for e in range(7)]
    for i in range(n - 1, 0, -1):
        same = a[i - 1::-1] == a[i]                         # a[i-1], a[i-2] .. = distances 1, 2 ..
        r = np.where(same, run[1:i + 1] + 1, 0); run[1:i + 1] = r; run[i + 1:] = 0
        best, how = cost[i + 1] + 9, (1, 0)
        for lo, hi, price in cls:
            if lo > i: break
            v = r[lo - 1:hi]; k = int(v.argmax()); m = min(int(v[k]), n - i)
            if m < 2: continue
            c = cost[i + 2:i + m + 1] + GB[1:m] + 1 + price
            j = int(c.argmin())
            if c[j] < best: best, how = int(c[j]), (j + 2, lo + int((v >= j + 2).argmax()))
        cost[i] = best; step[i] = how
    out, bits = bytearray(), []                             # bits = [place, count]
    pos = [None, 0]

    def bit(b):
        if pos[1] == 0: pos[0] = len(out); out.append(0); pos[1] = 8
        pos[1] -= 1; out[pos[0]] |= b << pos[1]

    def gamma(v):
        for k in range(v.bit_length() - 2, -1, -1): bit(0); bit(v >> k & 1)
        bit(1)
    out.append(d[0]); i = 1
    while i < n:
        l, off = step[i]
        if not off: bit(0); out.append(d[i])
        else:
            bit(1); gamma(l - 1); o = off - 1
            if o < 128: out.append(o)
            else: out.append(128 | o & 127); gamma(o >> 7)
        i += l
    bit(1)
    for _ in range(16): bit(0); bit(0)
    return bytes(out)


def unpack(p):
    o, i, acc, left = bytearray([p[0]]), 1, 0, 0

    def bit():
        nonlocal i, acc, left
        if not left: acc = p[i]; i += 1; left = 8
        left -= 1; return acc >> left & 1

    def gamma():
        v = 1
        while not bit():
            v = v * 2 + bit()
            if v > 65535: return 0
        return v
    while 1:
        if not bit(): o.append(p[i]); i += 1; continue
        l = gamma()
        if not l: return bytes(o)
        b = p[i]; i += 1; off = b if b < 128 else gamma() * 128 + (b & 127)
        for _ in range(l + 1): o.append(o[-off - 1])


def block(flag, data):
    b = bytes([flag]) + data; c = 0
    for x in b: c ^= x
    b += bytes([c]); return len(b).to_bytes(2, 'little') + b


def head(kind, name, size, p1, p2): return block(0, bytes([kind]) + name.ljust(10).encode() + b''.join(v.to_bytes(2, 'little') for v in (size, p1, p2)))


def main():
    s = open(os.path.join(R, 'umbra.sna'), 'rb').read(); sym = open(os.path.join(R, 'umbra.sym')).read()
    start = int(re.search(r'^start: EQU 0x(\w+)', sym, re.M)[1], 16)
    cur = s[49181] & 7; b = {5: s[27:16411], 2: s[16411:32795], cur: s[32795:49179]}; o = 49183
    for q in range(8):
        if q not in b: b[q] = s[o:o + 16384]; o += 16384
    parts = [(q, 0x8000, 0xC000, b[q]) for q in (0, 1, 3, 4, 6)]
    parts += [(7, 0x8000, 0xC000, b[7]), (0, 0x8000, 0x5B00, b[5][0x1B00:]), (7, 0xC000, 0x8000, b[2][:0x3E00])]     # the last one waits behind the second screen
    inc, tape, total = '', b'', 0
    for q, at, to, d in parts:
        end = len(d.rstrip(b'\0')); d = d[:max(end, 2)] if to != 0xC000 or q != 7 else d
        p = pack(d); assert unpack(p) == d; total += len(p)
        assert at == 0x8000 or len(p) <= 6912, len(p)
        print(f'bank {q} -> {to:04X}: {len(d)} -> {len(p)}')
        inc += f'        DB #1{q}\n        DW {at},{len(p)},{to}\n'; tape += block(255, p)
    open(os.path.join(R, 'data/tapelist.inc'), 'w').write(inc)
    subprocess.run([SJ, '--nologo', '--msg=war', f'-DSTART={start}', '--raw=loader.bin', 'loader.asm'], cwd=R, check=True)
    ldr = open(os.path.join(R, 'loader.bin'), 'rb').read()
    num = lambda v: b'\xb0"' + str(v).encode() + b'"'       # VAL "n"
    line = b'\xfd' + num(32767) + b':\xe7' + num(0) + b':\xda' + num(0) + b':\xd9' + num(0) + b':\xfb:\xef""\xaf:\xf9\xc0' + num(32768) + b'\r'
    basic = (10).to_bytes(2, 'big') + len(line).to_bytes(2, 'little') + line
    scr = open(os.path.join(R, 'graphics/loading.scr'), 'rb').read(); assert len(scr) == 6912
    tap = head(0, 'UMBRA', len(basic), 10, len(basic)) + block(255, basic) + head(3, 'LOADER', len(ldr), 0x8000, 0x8000) + block(255, ldr) + block(255, scr) + tape
    open(os.path.join(R, 'umbra.tap'), 'wb').write(tap)
    n = len(tap); print(f'umbra.tap: {n} bytes, packed parts {total}, about {n * 8 / 1500 / 60 + .7:.1f} minutes on a real tape')


main()
