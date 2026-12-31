"""keys_test.py - runs readInput and invertKey (from the assembled file) in a 6502 interpreter with simulated key registers"""
import os, sys
sys.path.insert(0, os.environ.get('CPU6502', os.path.dirname(os.path.abspath(__file__)) + '/../../rof/koronis'))        # cpu6502.py, a 6502 interpreter (not in this repository)
from cpu6502 import CPU
from run import U, LAB
d = open(U + 'build/umbra_raw.xex', 'rb').read(); p = 0; last = {}
while p < len(d):                                            # the last piece at $4000 is the resident code, it runs at $0200
    if d[p:p+2] == b'\xff\xff': p += 2
    a, b = d[p] | d[p+1] << 8, d[p+2] | d[p+3] << 8; last[a] = d[p+4:p+5+b-a]; p += 5 + b - a
def call(name, code=None, porta=15, trig=1, consol=7, mem=None):
    m = mem or bytearray(65536)
    if not mem: m[0x200:0x200 + len(last[0x4000])] = last[0x4000]
    m[0xD300], m[0xD010], m[0xD01F] = porta, trig, consol; m[0xD20F] = 0xFB if code is not None else 0xFF; m[0xD209] = code or 0
    c = CPU(m); c.s = 0xFD; m[0x1FE], m[0x1FF] = 0xFF, 0x0F; c.pc = LAB[name]
    while c.pc != 0x1000: c.step()
    return m, c
KEYS = {'O': 8, 'P': 10, 'Q': 47, 'A': 63, 'SPACE': 33, 'LEFT(+)': 6, 'RIGHT(*)': 7, 'UP(-)': 14, 'DOWN(=)': 15, 'M': 37, 'B': 21, 'RETURN': 12, 'J': 1, 'H': 57, 'none': None}
s = lambda v: v - 256 if v > 127 else v
for k, v in KEYS.items():
    m, c = call('readInput', v); print('%-9s btn %02x  x %4d  y %4d' % (k, m[LAB['btn']], s(m[LAB['stX']]), s(m[LAB['stY']])))
for n, kw in (('stick up', dict(porta=14)), ('stick down', dict(porta=13)), ('stick left', dict(porta=11)), ('stick right', dict(porta=7)), ('fire', dict(trig=0)), ('START', dict(consol=6)), ('SELECT', dict(consol=5)), ('OPTION', dict(consol=3))):
    m, c = call('readInput', **kw); print('%-11s btn %02x  x %4d  y %4d' % (n, m[LAB['btn']], s(m[LAB['stX']]), s(m[LAB['stY']])))
m, c = call('readInput', 13); print('I pressed: key', m[LAB['key_code']], 'carry', call('invertKey', 13, mem=m)[1].c, 'held:', call('invertKey', 13, mem=m)[1].c)
for kw in (dict(code=0x11), dict(code=0x51), dict(code=33), dict()):                       # the key HELP (also with shift, control): seen by the vertical blank
    m, c = call('watch_help_key', **kw); print('watch_help_key', kw, 'wanted', m[LAB['help_wanted']])
