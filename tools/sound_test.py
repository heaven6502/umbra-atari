"""sound_test.py - title music and game: AY registers against what POKEY really plays (error in cents), voices lost"""
import math
from run import *
from play import play
with connect() as a:
    play(a, ['boot']); r = []; lost = 0; n = 0; wrong = []
    a.frame(50); k0 = a.pokey(); print(k0)
    for i in range(400):
        a.frame(3); o_ = a.peek(LAB['cur_port'])[0]; a.hwpoke(0xD301, a.peek(LAB['bank_table'] + 8)[0]); y = a.peek(LAB['AYB'], 14); a.hwpoke(0xD301, o_); p = {k: int(str(v).strip('$'), 16) for k, v in a.pokey().items() if str(v).startswith('$')}
        out = []
        if p['AUDC2'] & 15: out.append(1773447 / 2 / (p['AUDF1'] + 256 * p['AUDF2'] + 7))
        for c in '34':
            if p['AUDC' + c] & 15 and p['AUDC' + c] >> 4 == 10: out.append(63337 / 2 / (p['AUDF' + c] + 1))
        for v in range(3):
            if y[8 + v] and not y[7] >> v & 1:
                per = y[2*v] | (y[2*v+1] & 15) << 8
                if not per: continue
                n += 1; f = 110840 / per
                if not out: lost += 1; continue
                e = min((1200 * math.log2(o / f) for o in out), key=abs); r.append(abs(e))
                if abs(e) > 60: wrong.append((round(f), [round(o) for o in out], v, y.hex()))
    r.sort(); print('voices', n, 'lost', lost, 'median error', round(r[len(r)//2], 1), 'cents, 90%', round(r[len(r)*9//10], 1), 'worse than 60:', len(wrong)); print(*wrong[:6], sep='\n')
