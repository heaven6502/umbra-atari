"""how many sky cells get the same 8 bytes again two pictures later; how many cells are hidden and then swept / drawn over"""
import glob, collections
import same_picture as S
from concurrent.futures import ProcessPoolExecutor
def one(f):
    b = S.load(S.R + 'build/before/'); s = open(f, 'rb').read(); m, t = S.picture(b, b, s, 2); c = collections.Counter()
    for v in (0, 1):
        for r in range(16):
            for x in range(32):
                a0, a1 = s[0xF000+v*0x200+r*32+x], m[0xF000+v*0x200+r*32+x]
                p = 0xC000 + v*0x2000 + (r >> 3)*0x800 + (r & 7)*32 + x
                q0, q1 = [s[p+i*256] for i in range(8)], [m[p+i*256] for i in range(8)]
                n = {0x47:'sky',0x78:'body',0x42:'ship',0x43:'lit',0:'night',0x40:'dirty'}
                c['%s>%s%s' % (n.get(a0, a0), n.get(a1, a1), ' SAME' if q0 == q1 else '')] += 1
    return c
if __name__ == '__main__':
    for w in ('_c', '_'):
        fs = [f for f in glob.glob(S.R + 'build/snaps/*.bin') if w in f.split('snaps')[1] and (w == '_c' or '_c' not in f) and not f.endswith(('_0.bin','_1.bin'))]
        with ProcessPoolExecutor(8) as p: r = sum(p.map(one, fs), collections.Counter())
        print(w, len(fs), {k: round(v / len(fs) / 2, 1) for k, v in r.most_common(16)})
