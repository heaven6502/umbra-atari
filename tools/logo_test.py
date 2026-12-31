"""logo_test.py <out.png> - every lit pixel of the logo must have a colour, and all of a line the same one (timing of title_colors)"""
import sys
from run import *; import play as P
with connect() as a:
    P.play(a,['boot'])
    grey, mixed = {}, {}
    for i in range(20):
        a.frame(3); im = shot(a)
        for y in range(156, 201):
            lit = [(x, im.getpixel((x, y))) for x in range(40, 296) if sum(im.getpixel((x, y))) > 230]
            for x, q in lit:
                if max(q) - min(q) < 12: grey[x - 40, y - 153] = grey.get((x - 40, y - 153), 0) + 1
            if len({q for x, q in lit}) > 1: mixed[y - 153] = mixed.get(y - 153, 0) + 1
    print("pixels without colour", grey, "lines with two colours", mixed)
    im.crop((40, 150, 296, 216)).resize((1536, 396), 0).save(sys.argv[1])
