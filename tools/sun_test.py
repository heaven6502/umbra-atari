"""sun_test.py - puts an enemy in front of the sun and holds it there: dark figure before the disc"""
from run import *
from play import play, sheet
with connect() as a:
    play(a, 'boot fire 10 none 250'.split()); a.poke(LAB['course'], 5); a.poke(LAB['leave'], LAB['LV_HYPER']); a.frame(520); p = []
    O, sb = LAB['OBJS'], LAB['SB_SUN']
    for i in range(6):
        for k in range(40):
            b = a.peek(O, 512); q = [j for j in range(8) if b[j*64] == 1 and b[j*64+1] not in (LAB['MD_STATION'],)]
            if q:
                w = a.peek(sb, 32); cx, cy = (int.from_bytes(w[m:m+2], 'little', signed=True) for m in (0, 2)); z = 2600
                x, y = (cx - 128) * z // 256, (64 - cy) * z // 256; j = O + q[0]*64 + 4
                for m, v in enumerate((x, y, z)): a.poke16(j + 2*m, v & 0xFFFF)
            a.frame(3)
        p.append(shot(a).crop((40, 24, 296, 216)))
    sheet(p).save(U + 'build/sun.png'); print('sun r', a.peek(sb, 16).hex(' '))
