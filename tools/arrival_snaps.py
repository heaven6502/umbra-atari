"""arrival_snaps.py - snapshots (old build) of arrivals and flight in all systems for same_picture.py: planets and suns of every kind"""
import sys, re, os, run, play as P
L=run.LAB; L.clear()
for l in open(run.U + 'build/before/umbra.lab'):
    m = re.match(r'([0-9A-F]+)\s+([0-9A-F]+)\s+(\S+)', l)
    if m: L[m[3]] = int(m[2], 16)
P.U = run.U + 'build/before/'
q = {'': 0, '2': 1, '3': 2, '4': 3}[os.environ.get('UMBRA_EMU', '')]
with run.connect() as a:
    P.play(a, 'boot fire 10 none 250'.split())
    def snap(name):
        for _ in range(12):
            a.frame(1)
            if a.peek(L['flipReq'])[0]: break
        o = a.peek(L['cur_port'])[0]; a.hwpoke(0xD301, 0xFE); d = b''.join(a.peek(x, 0x1000) for x in range(0, 0xD000, 0x1000)) + bytes(0x800) + a.peek(0xD800, 0x800) + b''.join(a.peek(x, 0x1000) for x in (0xE000, 0xF000)); a.hwpoke(0xD301, o)
        open('../build/snaps/%02d_%s.bin' % (i, name), 'wb').write(d)
    for i in range(q, 32, 4):
        a.poke(L['course'], i); a.poke(L['shield'], 100); a.poke(L['fuel'], 70); a.poke(L['leave'], L['LV_HYPER'])
        a.frame(200); snap('a1'); a.frame(20); snap('a2'); a.frame(90); a.joy(0, ('left', 'right', 'up', 'down')[i // 4 % 4]); a.frame(12); snap('a3'); a.frame(20); snap('a4'); a.joy(0, 'centre'); a.frame(230)
