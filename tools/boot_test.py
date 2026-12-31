"""boot_test.py <out dir> <frames ...> - loads umbra.xex on a 320K machine and takes a picture after each number of frames"""
import sys
from run import *
out = sys.argv[1]
with connect() as a:
    a.config('memory', '320K')
    print({k: v for k, v in a.config().items() if k in ('memory', 'machine', 'video', 'basic')})
    a.boot(U + 'umbra.xex')
    t = 0
    for f in map(int, sys.argv[2:]):
        a.frame(f); t += f
        shot(a).save('%s/b%05d.png' % (out, t))
        r = a.regs()
        print(t, 'pc', r['PC'], 'sp', r.get('S'), 'ticks', a.peek(LAB['ticks'])[0], 'port', a.peek(LAB['cur_port'])[0], 'nmi vec', a.peek(0xFFFA, 2).hex())
