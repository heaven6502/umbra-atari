"""xexinfo.py <file> - segments of an Atari executable"""
import sys
d = open(sys.argv[1], 'rb').read(); p = 0
while p < len(d):
    if d[p:p+2] == b'\xff\xff': p += 2
    a, b = d[p] | d[p+1] << 8, d[p+2] | d[p+3] << 8
    n = b - a + 1
    print('%06x  $%04X-$%04X' % (p, a, b), d[p+4:p+4+n].hex() if n <= 4 else ''); p += 4 + n
