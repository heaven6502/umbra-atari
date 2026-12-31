"""scene.py old|new - what is in the scene while bench.py measures: objects, their size, state, damage"""
import sys, os, re, collections
import run
from play import play
if sys.argv[1] == 'old':
    run.LAB.clear()
    for l in open(run.U + 'build/before/umbra.lab'):
        m = re.match(r'([0-9A-F]+)\s+([0-9A-F]+)\s+(\S+)', l)
        if m: run.LAB[m[3]] = int(m[2], 16)
    run.U += 'build/before/'
L = run.LAB; star = {'': 2, '2': 5, '3': 9, '4': 24}[os.environ.get('UMBRA_EMU', '')]
with run.connect() as a:
    play(a, 'boot fire 10 none 250'.split())
    a.poke(L['course'], star); a.poke(L['fuel'], 70); a.poke(L['leave'], L['LV_HYPER']); a.frame(560)
    n = f = 0; old = a.peek(L['shown_view'])[0]; rows = []
    for i in range(700):
        if i % 50 == 0: a.poke(L['shield'], 100); a.poke(L['hull'], 100); a.joy(0, ('left', 'up', 'right', 'down')[i // 50 % 4])
        a.frame(1); f += 1; v = a.peek(L['shown_view'])[0]
        if v != old: n += 1; old = v
        if i % 50 == 49:
            o = a.peek(L['OBJS'], 512); st = int.from_bytes(a.peek(L['state'], 2), 'little')
            rows.append('%d:%s' % (n, ','.join('%d/%d/%d' % (o[k], o[k+1], o[k+L['O_SCALE']]) for k in range(0, 512, 64) if o[k])) + ' st%04X' % st); n = 0
    print(sys.argv[1], 'star', star, ' | '.join(rows))
