"""zp_use.py - which zero page bytes the music interrupt writes and which ones the main program uses: they must not share any.
Runs musicTick alone and complete pictures of the snapshots in the interpreter"""
import glob, collections
import same_picture as S
L, banks, res = S.load(S.R); old = S.load(S.R + 'build/before/')
use = set(); st = S.M.step; wr = S.M.wr; W = set()
def w(self, a, v):
    if a < 256: W.add(a)
    wr(self, a, v)
S.M.wr = w
for f in sorted(glob.glob(S.R + 'build/snaps/*.bin'))[::9]: S.picture((L, banks, res), old, open(f, 'rb').read(), 1)
main = set(W); W.clear()
s = open(glob.glob(S.R + 'build/snaps/02_c1.bin')[0], 'rb').read()
m, _ = S.picture((L, banks, res), old, s, 1); W.clear()
c = S.M(m, [bytearray(b) for b in banks])
for i in range(400):
    c.s = 0xFD; c.m[0x1FE] = c.m[0x1FF] = 255; c.wr(0xD301, 8 << 2); c.pc = L['musicTick']
    if i % 40 == 0: c.m[L['sfxReq']] = 1 + i // 40 % 8
    n = 0
    while c.pc: c.step(); n += 1; assert n < 90000
mus = set(W)
print('interrupt', ' '.join('%02X' % x for x in sorted(mus))); print('shared', ['%02X' % x for x in sorted(mus & main)])
