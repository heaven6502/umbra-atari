import sys, re, run, play as P
L=run.LAB; which=sys.argv[1]
if which=='old':
    L.clear()
    for l in open(run.U + 'build/before/umbra.lab'):
        m = re.match(r'([0-9A-F]+)\s+([0-9A-F]+)\s+(\S+)', l)
        if m: L[m[3]] = int(m[2], 16)
    P.U = run.U + 'build/before/'
with run.connect() as a:
    P.play(a, 'boot fire 10 none 250'.split())
    for i in (24,25):
        a.poke(L['course'], i); a.poke(L['shield'], 100); a.poke(L['fuel'], 70); a.poke(L['leave'], L['LV_HYPER'])
        if i==24: a.frame(320); a.joy(0,'left'); a.frame(70); a.joy(0,'centre'); a.frame(120); a.poke(L['shield'], 100); a.poke(L['hull'], 100); a.frame(120)
        else:
            for k in range(32):
                a.frame(10); b=a.peek(L['SB_PLANET'],32)
                if k>18: print(which, k, b.hex(' '), 'sun', a.peek(L['sunDir'],6).hex(' '), 'ext', a.peek(b[L['SO_EXT']]<<8,4).hex(), a.peek((b[L['SO_EXT']]<<8)+124,8).hex())
