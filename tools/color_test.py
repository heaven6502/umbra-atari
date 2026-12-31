"""color_test.py <out.png> - title, cockpit, docking, station, game over with the colours of the players"""
import sys
from run import *
from play import play, sheet
with connect() as a:
    p = play(a, 'boot shot fire 10 none 250 shot start 185 none 400 shot'.split())
    a.poke(LAB['leave'], LAB['LV_DOCK'])
    p += play(a, '1200 shot 400 shot fire 5 none 100 shot 300 shot'.split())
    a.poke(LAB['leave'], LAB['LV_DEAD'])
    p += play(a, '60 shot 400 shot'.split())
    sheet(p).save(sys.argv[1])
    print(a.regs()['PC'], a.peek(LAB['cur_port'])[0])
