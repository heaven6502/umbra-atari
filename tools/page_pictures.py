"""page_pictures.py title|fight|station|space - records the pictures and GIFs of the project page into ../media (every 2nd frame, true speed)"""
import sys, os, struct
from run import *; import play as P
M = U + 'media/'; os.makedirs(M, exist_ok=True); L = LAB; what = sys.argv[1]
def pic(a): return shot(a).crop((40, 24, 296, 216))
def png(a, n): pic(a).resize((768, 576), 0).save(M + n + '.png', optimize=True)
def gif(a, n, frames, each=None):
    f = []
    for i in range(frames // 2):
        if each: each(i)
        a.frame(2); f.append(pic(a).resize((512, 384), 0))
    pal = Image.new('RGB', (512, 384 * 4)); [pal.paste(f[i * (len(f) - 1) // 3], (0, 384 * i)) for i in range(4)]; pal = pal.quantize(48, dither=0)
    f = [p.quantize(palette=pal, dither=0) for p in f]; f[0].save(M + n + '.gif', save_all=True, append_images=f[1:], duration=40, loop=0, optimize=True, disposal=1); print(n, os.path.getsize(M + n + '.gif'))
def jump(star): a.poke(L['course'], star); a.poke(L['fuel'], 70); a.poke(L['leave'], L['LV_HYPER'])
with connect() as a:
    P.play(a, ['boot'])
    if what == 'title': a.frame(200); png(a, 'title'); gif(a, 'title', 400); raise SystemExit
    P.play(a, 'fire 10 none'.split())
    if what == 'space':
        gif(a, 'launch', 160); a.frame(200); jump(9); a.frame(30); gif(a, 'hyperspace', 140)
    if what == 'station':
        a.frame(500); a.poke(L['leave'], L['LV_DOCK']); a.frame(1800); png(a, 'station')
        P.play(a, 'down 6 none 20 down 6 none 20 down 6 none 20 fire 6 none 250'.split()); png(a, 'star-map')
    if what == 'fight':
        a.frame(250); jump(5); a.frame(560)
        for w in range(1500):
            o = a.peek(L['OBJS'], 512)
            if any(o[k] == 1 and o[k + 1] != 12 for k in range(0, 512, 64)): break
            a.frame(5)
        def keep(i):                                                   # the ships begin in front of us, then they fly as they like
            o = a.peek(L['OBJS'], 512); j = 0
            for k in range(64, 512, 64):
                if o[k] == 1 and j < 2:
                    if i == 0: a.memload(L['OBJS'] + k + L['O_POS'], struct.pack('<3h', *[(-300, 100, 2300), (900, -500, 4200)][j]))
                    j += 1
            if i % 10 == 0: a.poke(L['shield'], 44); a.poke(L['heat'], 5)
            a.joy(0, ('left', 'centre', 'right', 'centre')[i // 12 % 4], i % 30 > 14)
            if i == 37: png(a, 'fight')
        gif(a, 'fight', 150, keep)
