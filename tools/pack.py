"""pack.py - packs build/umbra_raw.xex (as MADS makes it) into umbra.xex: every 16K piece becomes an Exomizer 3 stream that is loaded to $8000
and unpacked straight into its bank by atari/loader.asm. Needs Exomizer 3 (it comes with MADS)"""
import os, pathlib, re, subprocess, sys, tempfile
R = pathlib.Path(__file__).resolve().parent.parent
EXOMIZER = os.environ.get('EXOMIZER', str(R.parent.parent / 'Mad-Assembler-2.1.6/examples/compression/exomizer/pc/exomizer.exe'))
PACKED = 0x8000
def segments(b):
    i = 0
    while i < len(b):
        if b[i] == b[i + 1] == 255: i += 2; continue
        s, e = b[i] | b[i + 1] << 8, b[i + 2] | b[i + 3] << 8; yield s, b[i + 4:i + 5 + e - s]; i += 5 + e - s
def pieces(path):
    """the program between two INIs: list of (address, bytes) with gaps filled by 0, and the last piece without INI"""
    out, now = [], []
    for s, d in segments(pathlib.Path(path).read_bytes()):
        if s in (0x2E0, 0x2E2): out.append((s, d[0] | d[1] << 8, now)); now = []
        else: now.append((s, d))
    return out
def join(p):
    a, e = min(s for s, d in p), max(s + len(d) for s, d in p); m = bytearray(e - a)
    for s, d in p: m[s - a:s - a + len(d)] = d
    return a, bytes(m)
def exomize(a, d):
    with tempfile.TemporaryDirectory() as t:
        open(t + '/raw', 'wb').write(b'\0\0' + d)       # Exomizer takes the first two bytes of a file as its address
        subprocess.run([EXOMIZER, 'mem', '-q', '-l', 'none', '-c', '-M256', '-o', t + '/packed', '%s/raw,%d' % (t, a)], check=True, capture_output=True); return open(t + '/packed', 'rb').read()
seg = lambda a, d: bytes([a & 255, a >> 8, a + len(d) - 1 & 255, a + len(d) - 1 >> 8]) + d
word = lambda v: bytes([v & 255, v >> 8])
if __name__ == '__main__':
    lab = {m[2].upper(): int(m[1], 16) for m in re.finditer(r'^\w+\s+(\w+)\s+(\S+)', open(R / 'build/umbra.lab').read(), re.M)}
    from concurrent.futures import ThreadPoolExecutor
    names = [n for n in sys.argv[1:] if n[0] != '-'] or ['build/umbra_raw.xex', 'umbra.xex']      # from, to
    parts = pieces(R / names[0])
    with ThreadPoolExecutor(4) as pool: packed = iter(list(pool.map(lambda p: exomize(*join(p[2])), parts[1:])))
    out = b'\xff\xff'; first = True; total = 0
    for kind, vector, p in parts:
        if first:
            for s, d in p: out += seg(s, d)
            out += seg(kind, word(vector)); first = False; continue
        a, d = join(p); q = next(packed); total += len(d); assert PACKED + len(q) <= 0xBC00, 'too long'
        print('  $%04X-$%04X %6d -> %5d' % (a, a + len(d) - 1, len(d), len(q)))
        if '--sizes' in sys.argv: out += q; continue
        out += seg(PACKED, q) + seg(lab['INPUT_POINTER'], word(PACKED + len(q))) + seg(0x2E2, word(lab['UNPACK_BANK']))
        if kind == 0x2E0: out += seg(0x2E0, word(vector))
    print('  all %d -> %d' % (total, len(out)))
    if '--sizes' not in sys.argv: open(R / names[1], 'wb').write(out)
