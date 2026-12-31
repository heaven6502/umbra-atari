"""soak.py <seconds> <seed> [godmode] - plays at random; reports a hang (no new picture for 6 s), odd bank or stack, and where the game has been"""
import sys, time, random, collections
from run import *
from play import sheet
S = U + 'build/'
random.seed(int(sys.argv[2])); god = len(sys.argv) > 3
with connect() as a:
    a.config('memory', '320K'); a.boot(U + 'umbra.xex'); a.frame(590)
    t0 = time.time(); fr = 400; same = 0; old = None; seen = collections.Counter(); pics = []; lows = 255
    sf = {LAB[k]: k for k in LAB if k.startswith('st') and k in ('stFlight', 'stDead', 'stDocking', 'stTitle', 'stDocked')}
    while time.time() - t0 < float(sys.argv[1]):
        a.joy(0, random.choice(['centre', 'centre', 'up', 'down', 'left', 'right', 'upleft', 'downright']), random.random() < .45)
        r = random.random()
        a.consol(start=r < .05, select=.05 < r < .1, option=.1 < r < .15)
        if god: a.poke(LAB['shield'], 100); a.poke(LAB['hull'], 100); a.poke(LAB['fuel'], 70)
        n = random.randint(4, 40); a.frame(n); fr += n
        v = shot(a).tobytes() if n > 30 else None
        s = sf.get(a.peek16(LAB['state']), '?'); seen[s] += n
        lows = min(lows, int(a.regs()['S'][1:], 16))
        if v is not None:
            if v == old: same += 1
            else: same = 0
            old = v
            if same > 12: print('HANG at', fr, a.regs(), 'port', a.peek(LAB['cur_port'])[0], s); shot(a).save(S + 'hang.png'); break
        if random.random() < .02 and len(pics) < 12: pics.append(shot(a).crop((40, 24, 296, 216)))
    print('frames', fr, dict(seen), 'lowest stack seen', hex(lows), 'kills', a.peek16(LAB['kills']), 'system', a.peek(LAB['sysNo'])[0], 'cash', a.peek16(LAB['credits']))
    if pics: sheet(pics, 4, 1).save(S + 'soak.png')
