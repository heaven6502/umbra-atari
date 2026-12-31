"""planet_test.py <out.png> - the planet beside the station and in the star map, then one of every type"""
import sys
from run import *; import play as P
def dock(a):
    P.play(a, 'boot fire 10 none 250'.split()); a.poke(LAB['leave'], LAB['LV_DOCK'])
    for i in range(3000):
        a.frame(1)
        if a.peek(LAB['planet_next'])[0]: return
def to_map(a):
    for i in range(3): P.play(a, 'down 8 none 14'.split())
    P.play(a, 'fire 8 none 40'.split())
if __name__ == '__main__':
    with connect() as a:
        dock(a); a.frame(30); p = P.play(a, ['shot']); to_map(a)
        for i in range(5): p += P.play(a, 'shot down 8 none 16'.split())
        for k in range(9):                                      # other types on the map of the last system
            a.poke(LAB['planetPal'], k); a.poke(LAB['planet_wanted'], 2); a.frame(20); p += P.play(a, ['shot'])
        P.sheet(p).save(sys.argv[1]); print(a.regs()['PC'])
