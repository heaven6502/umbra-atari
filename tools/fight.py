"""fight.py - from the start to the first fight, always the same way; picture rate, profile, contact sheet"""
from run import *
from play import play, sheet
from rate import rate
from prof import report
S = U + 'build/'
with connect() as a:
    play(a, 'boot fire 10 none 250 start 185 none 560'.split())
    p = []
    for k in range(4):
        r, s = rate(a, 60); p.append(shot(a).crop((40,24,296,216)))
        print('fps %.1f' % r, s)
    a.profile_start('insns'); a.frame(60); a.profile_stop(); report(a.profile_dump(5000), 12)
    sheet(p, 2).save(S + 'fight.png')
