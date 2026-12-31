"""pilot.py <seconds> <seed> [mortal] - an autopilot: chases targets, shoots, flies to the station, trades, jumps. Finds hangs"""
import sys, time, random, collections, os
from run import *
from play import sheet
S = U + 'build/'
random.seed(int(sys.argv[2])); god = 'mortal' not in sys.argv
s16 = lambda b, o: int.from_bytes(b[o:o+2], 'little', signed=True)
with connect() as a:
    L = LAB; a.config('memory', '320K'); a.boot(U + 'umbra.xex'); a.frame(590)
    st = {L[p + k]: k for k in ('stFlight', 'stDead', 'stDocking', 'stTitle', 'stDocked') for p in ('', 'x_') if p + k in L}; stuck = 0
    t0 = time.time(); fr = 400; log = []; pics = []; seen = collections.Counter(); fl = 0; old = a.peek(L['shown_view'])[0]; ticks = 0; lastflip = 0; sysn = set(); step = 0
    lastk = 0; fps = []
    def ev(t): log.append('%d %s' % (fr, t)); pics.append(shot(a).crop((40, 24, 296, 216)))
    prev = None
    class Memory:                                    # one read per step: $9800-$9DFF, $BC00-$BCBF
        def load(self): self.v = a.peek(0x9800, 0x600); self.g = a.peek(0xBC00, 0xC0)
        def peek(self, x, n=1): return self.v[x-0x9800:x-0x9800+n] if x < 0xA000 else self.g[x-0xBC00:x-0xBC00+n]
        def peek16(self, x): return int.from_bytes(self.peek(x, 2), 'little')
    m_ = Memory(); lastjoy = None; m_.load()
    while time.time() - t0 < float(sys.argv[1]):
        s = st.get(m_.peek16(L['state']), '%04x' % m_.peek16(L['state'])); seen[s] += 1; step += 1
        if s != prev: ev(s); prev = s
        fire = False; d = 'centre'; n = 6; start = False; sel = False; opt = False
        if s == 'stFlight':
            if god and step % 4 == 0: a.poke(L['shield'], 100); a.poke(L['hull'], 100)
            t = m_.peek(L['target'])[0]; o = m_.peek(L['OBJS'], 0x200)
            pos = None
            if t < 8 and o[t*64] == 1:
                b = t*64+4; pos = (s16(o, b), s16(o, b+2), s16(o, b+4)); foe = o[t*64+1] != L['MD_STATION']
            if pos is None:
                for i in range(8):
                    if o[i*64] == 1 and o[i*64+1] == L['MD_STATION']: b = i*64+4; pos = (s16(o, b), s16(o, b+2), s16(o, b+4)); foe = False
            if pos is None: w = m_.peek(L['wayDir'], 6); pos = (s16(w, 0), s16(w, 2), s16(w, 4)); foe = False; opt = True
            x, y, z = pos; m = max(abs(x), abs(y), abs(z), 1); x, y, z = x/m, y/m, z/m
            h = '' if abs(x) < .06 and z > 0 else 'right' if x > 0 else 'left'
            v = '' if abs(y) < .06 and z > 0 else 'UP' if y > 0 else 'DOWN'
            v = {'UP': 'down', 'DOWN': 'up', '': ''}[v]
            d = (v + h) or 'centre'; fire = foe and z > 0 and abs(x) < .2 and abs(y) < .2
            sel = fire and random.random() < .05
            start = m_.peek(L['course'])[0] != 255 and random.random() < .1
        elif s == 'stDocked':
            n = 5; r = step % 4
            if r == 0: d = random.choice(['down', 'down', 'up', 'right', 'left'])
            if r == 2: fire = random.random() < .7
        elif s in ('stTitle', 'stDead'): fire = step % 8 == 0
        j = (d, fire); c = (start, sel, opt)
        if lastjoy is None or j != lastjoy[0]: a.joy(0, d, fire)
        if lastjoy is None or c != lastjoy[1]: a.consol(start=start, select=sel, option=opt)
        lastjoy = (j, c)
        a.frame(n); fr += n; m_.load()
        q = m_.peek(L['sinceFlip'])[0]; stuck = stuck + n if q > 180 else 0
        if stuck > 400: print('HANG', a.antic(), a.peek(0xFFFA,2).hex(), a.peek(0x1E0,32).hex(' '), a.peek(L['ticks'],4).hex(), a.disasm(a.peek16(L['show_list'])and L['nmi_handler'],3), fr, a.regs(), a.peek(L['cur_port'])[0], s); shot(a).save(S + 'hang%s.png' % os.environ.get('UMBRA_EMU', '')); break
        k = m_.peek16(L['kills'])
        if k != lastk and k: ev('kill %d' % k)
        lastk = k; sysn.add(m_.peek(L['sysNo'])[0])
    print('frames', fr, dict(seen), 'systems', sorted(sysn), 'cash', a.peek16(L['credits']), 'fuel', a.peek(L['fuel'])[0]); print(' | '.join(log[-40:]))
    sheet(pics[-24:], 4, 1).save(S + 'pilot%s.png' % os.environ.get('UMBRA_EMU', ''))
