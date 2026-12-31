"""snapshots.py - memory of real fights (old build in build/before) for same_picture.py; one star per emulator"""
import os, re
import run
from play import play
N = os.environ.get('UMBRA_EMU', ''); star = {'': 2, '2': 5, '3': 9, '4': 24}[N]
L = {}
for l in open(run.U + 'build/before/umbra.lab'):
    m = re.match(r'([0-9A-F]+)\s+([0-9A-F]+)\s+(\S+)', l)
    if m: L[m[3]] = int(m[2], 16)
with run.connect() as a:
    run.U = run.U + 'build/before/'
    a.config('memory', '320K'); a.boot(run.U + 'umbra.xex'); a.frame(520)
    k = 0
    def snap():
        global k
        for _ in range(12):
            a.frame(1)
            if a.peek(L['flipReq'])[0]: break
        o = a.peek(L['cur_port'])[0]; a.hwpoke(0xD301, 0xFE); d = b''.join(a.peek(x, 0x1000) for x in range(0, 0xD000, 0x1000)) + bytes(0x800) + a.peek(0xD800, 0x800) + b''.join(a.peek(x, 0x1000) for x in (0xE000, 0xF000)); a.hwpoke(0xD301, o)
        open('../build/snaps/%02d_%d.bin' % (star, k), 'wb').write(d); k += 1
    snap(); play(a, 'fire 10 none 250'.split()); snap()
    a.poke(L['course'], star); a.poke(L['fuel'], 70); a.poke(L['leave'], L['LV_HYPER']); a.frame(520); snap()
    for i in range(9):
        a.joy(0, ('left', 'up', 'right', 'down', 'centre')[i % 5], i % 3 == 0); a.poke(L['shield'], 100); a.poke(L['hull'], 100); a.frame(65); snap()
