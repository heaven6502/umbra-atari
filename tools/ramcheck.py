"""ramcheck.py - after a few jumps: which bytes of the resident part and of the banks differ from the file (variables and patched code excepted by eye)"""
import run, play as P, bisect
import same_picture as S
L, banks, res = S.load(S.R); inv = sorted((v, k) for k, v in L.items() if 0x200 <= v < 0x4000)
with run.connect() as a:
    P.play(a, 'boot fire 10 none 250'.split())
    for i in (24, 25):
        a.poke(L['course'], i); a.poke(L['shield'], 100); a.poke(L['fuel'], 70); a.poke(L['leave'], L['LV_HYPER']); a.frame(320)
        m = a.peek(0x200, 0x1000) + a.peek(0x1200, 0x1000) + a.peek(0x2200, 0x1000); d = {}
        for k in range(min(len(res), len(m))):
            if res[k] != m[k]: n = inv[bisect.bisect_right(inv, (k + 0x200, '~')) - 1][1]; d.setdefault(n, [0, hex(k + 0x200)]); d[n][0] += 1
        print(i, d, 'zp 9E..CB', a.peek(0x9E, 46).hex(' '))
