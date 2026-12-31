"""planet_steady.py - docked: do still pictures stay still (timing of docked_colors)? How long is the planet white, how many pictures per second?"""
from run import *
from planet_test import dock, to_map
import play as P
with connect() as a:
    dock(a); a.frame(30)
    def rate(k=200):
        n = 0; v = a.peek(LAB['shown_view'])[0]
        for i in range(k):
            a.frame(1); w = a.peek(LAB['shown_view'])[0]; n += w != v; v = w
        return n * 50 / k
    def still(k, box):
        first = shot(a).crop(box).tobytes(); return sum((a.frame(1), shot(a).crop(box).tobytes() != first)[1] for i in range(k))
    print('station pictures/s', rate(), 'restless frames of the planet', still(150, (175, 20, 280, 118)))
    to_map(a); print('map pictures/s', rate(100), 'restless frames', still(150, (110, 36, 226, 140)))
    P.play(a, 'down 8 none 30'.split()); print('next planet, restless frames', still(100, (110, 36, 226, 140)))
