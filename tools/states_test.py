"""states_test.py <which> - forces states of the game through 'leave' and takes pictures: dock, dead, fire"""
import sys
from run import *
from play import play, sheet
S = U + 'build/'
with connect() as a:
    which = sys.argv[1]
    def go(t): return play(a, t.split())
    go('boot fire 10 none 250')
    if which == 'dock':
        a.poke(LAB['leave'], LAB['LV_DOCK'])
        p = go('30 shot 60 shot 100 shot 100 shot 150 shot 100 shot 100 shot 100 shot 60 shot 100 shot 200 shot 200 shot')
    if which == 'dead':
        a.poke(LAB['leave'], LAB['LV_DEAD'])
        p = go('4 shot 6 shot 10 shot 10 shot 20 shot 30 shot 60 shot 100 shot 100 shot')
    if which == 'fire':
        go('start 185 none 400'); p = go('fire 20 shot 20 shot 20 shot 30 shot none select 10 shot 20 shot 20 shot 20 shot 20 shot')
    sheet(p).save(S + which + '.png'); print(a.regs()['PC'], a.peek(LAB['cur_port'])[0])
