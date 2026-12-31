"""close_fight.py old|new - pictures per second in a FIXED close fight, the same for both builds: every frame the first two ships are put
back to the same places in front of us (they still turn, aim and shoot), the stick swings the view. UMBRA_EMU chooses the emulator and the star"""
import sys, os, re, struct
import run, play as P
which = sys.argv[1]; L = run.LAB
if which == 'old':
    L.clear()
    for l in open(run.U + 'build/before/umbra.lab'):
        m = re.match(r'([0-9A-F]+)\s+([0-9A-F]+)\s+(\S+)', l)
        if m: L[m[3]] = int(m[2], 16)
    P.U = run.U + 'build/before/'                    # (play has its own copy of the name)
star = {'': 2, '2': 5, '3': 9, '4': 24}[os.environ.get('UMBRA_EMU', '')]
def snap(k):                                         # (as in snapshots.py; needs the old build)
    for _ in range(12):
        a.frame(1)
        if a.peek(L['flipReq'])[0]: break
    o = a.peek(L['cur_port'])[0]; a.hwpoke(0xD301, 0xFE); d = b''.join(a.peek(x, 0x1000) for x in range(0, 0xD000, 0x1000)) + bytes(0x800) + a.peek(0xD800, 0x800) + b''.join(a.peek(x, 0x1000) for x in (0xE000, 0xF000)); a.hwpoke(0xD301, o)
    open(run.U + 'build/snaps/%02d_c%d.bin' % (star, k), 'wb').write(d)
PLACES = [(-500, 200, 2600), (900, -500, 4200)]
with run.connect() as a:
    P.play(a, 'boot fire 10 none 250'.split())
    same = a.peek(0x0300, 0x100) + a.peek(0x0800, 0x100)
    a.poke(L['course'], star); a.poke(L['fuel'], 70); a.poke(L['leave'], L['LV_HYPER']); a.frame(560)
    for w in range(1500):                            # until ships are there
        o = a.peek(L['OBJS'], 512)
        if sum(o[k] == 1 and o[k+1] != 12 for k in range(0, 512, 64)) >= 1: break
        a.frame(5)
    n = f = 0; old = a.peek(L['shown_view'])[0]; sizes = []; out = []
    for i in range(300):
        if 'snaps' in sys.argv and i % 38 == 37: snap(i // 38)
        o = a.peek(L['OBJS'], 512); j = 0
        for k in range(0, 512, 64):
            if o[k] == 1 and o[k+1] != 12 and j < 2:
                a.memload(L['OBJS'] + k + L['O_POS'], struct.pack('<3h', *PLACES[j])); a.poke(L['OBJS'] + k + L['O_HULL'], 100); j += 1
        if i % 20 == 0: a.poke(L['shield'], 100); a.poke(L['hull'], 100); a.joy(0, ('left', 'up', 'right', 'down')[i // 20 % 4])
        a.frame(1); f += 1; v = a.peek(L['shown_view'])[0]
        if v != old: n += 1; old = v
        if i % 60 == 59: sizes.append('/'.join('%d:%d' % (o[k+1], o[k+L['O_SCALE']]) for k in range(0, 512, 64) if o[k] == 1))
        if 'shots' in sys.argv and i % 60 == 59: run.shot(a).crop((40, 24, 296, 216)).save('../build/fight_%s_%d_%d.png' % (which, star, i // 60))
    print('%-3s star %2d pictures/s %.2f' % (which, star, n * 50 / f), 'model:size', sizes, 'code', hex(sum(same)))
