"""bench.py [profile] - fights in several systems, enemies near: pictures per second (counted from 'flips'), and the share of each routine.
UMBRA_EMU chooses the emulator; every emulator takes another star"""
import sys, os, collections
from run import *
from play import play
from prof import report
star = {'': 2, '2': 5, '3': 9, '4': 24}[os.environ.get('UMBRA_EMU', '')]
with connect() as a:
    L = LAB
    play(a, 'boot fire 10 none 250'.split())
    a.poke(L['course'], star); a.poke(L['fuel'], 70); a.poke(L['leave'], L['LV_HYPER']); a.frame(560)
    n = f = 0; old = a.peek(L['shown_view'])[0]; prof = 'profile' in sys.argv; hot = collections.defaultdict(lambda: [0, 0]); tot = 0
    for i in range(700 if not prof else 300):
        if i % 50 == 0: a.poke(L['shield'], 100); a.poke(L['hull'], 100); a.joy(0, ('left', 'up', 'right', 'down')[i // 50 % 4])
        if prof and i % 100 == 0:
            if i: a.profile_stop(); d = a.profile_dump(5000)
            a.profile_start('insns')
            if i:
                for x in d['hot']: h = hot[x['addr']]; h[0] += x['cycles']; h[1] += x['insns']
                tot += d['total_cycles']
        a.frame(1); f += 1; v = a.peek(L['shown_view'])[0]
        if v != old: n += 1; old = v
    print('star', star, 'pictures/s %.2f' % (n * 50 / f), 'cycles per picture', round(35568 * f / max(n, 1)))
    if prof:
        a.profile_stop(); report({'hot': [dict(addr=k, cycles=v[0], insns=v[1]) for k, v in hot.items()], 'total_cycles': tot}, 60)
