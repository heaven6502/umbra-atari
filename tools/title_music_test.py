"""title_music_test.py [frames] [skip] - every frame of the title music on the Atari against the tracker's own calculation"""
import json, subprocess, sys
from run import *
import play as P
from rate import rate
N = int(sys.argv[1]) if len(sys.argv) > 1 else 1500
SKIP = int(sys.argv[2]) if len(sys.argv) > 2 else 0
want = json.loads(subprocess.run(['node', U + 'tools/title_values.js', str(N + SKIP + 900)], capture_output=True, text=True).stdout)
L = LAB
def state(a):
    v = a.peek(L['pokey_values_next_frame'], 6); w = a.peek(L['next_half_waves'], 4); s = a.peek(L['sample_buffer_a'] & 0xFF00 | a.peek(L['next_sample_address_low'])[0], 39)
    return v[0] | v[2] << 8, v[3], v[4], v[5], None if w[1] == 255 else [w[0] | w[1] << 8, w[2] | w[3] << 8], list(s)
def tracker(q):
    p = q['p']
    if p and p[0] < 600: p = [600, sum(p) - 600]         # SHORTEST_HALF_WAVE; the tracker allows 256
    return q['n'], q['v'], q['f'], q['a'], p, q['c']
if __name__ == '__main__':
    with connect() as a:
        P.play(a, ['boot'] + [str(SKIP)] * (SKIP > 0)); first = state(a)
        starts = [i for i in range(SKIP, SKIP + 800) if tracker(want[i])[5] == first[5] and want[i]['n'] == first[0]]
        best = None; run = [first]
        for i in range(N): a.frame(1); run.append(state(a))
        for s in starts:
            bad = [k for k in range(N) if any(x != y for j, (x, y) in enumerate(zip(run[k], tracker(want[s + k]))) if not (j == 2 and not run[k][3] & 15))]
            if best is None or len(bad) < len(best[1]): best = s, bad
        print('starts at frame', best and best[0], 'of the song,', N, 'frames,', 'different:', best and len(best[1]))
        for k in (best[1][:3] if best else []): print(k, run[k][:5], tracker(want[best[0] + k])[:5], run[k][5] == want[best[0] + k]['c'])
        print('pictures/s', rate(a, 300)[0], 'POKEY', a.pokey())
