"""pulse_test.py [skip] [rounds] - rebuilds the wave of the lead from the real writes to POKEY: every half wave must have the length that was meant for it.
Also: how often a vertical blank comes in the middle of a music interrupt (then nothing plays until it is over)"""
import collections, sys, time
from run import *; import play as P
from sample_timing import num, quiet
L = LAB
def waves(h):
    """fire times of timer 2 and what it loads, from the writes to AUDF1/AUDF2"""
    at = {L[n + '_half_wave_' + p] + 2: r for n in ('load_first', 'load_second') for p, r in (('low', 0xD200), ('high', 0xD202))}
    for t in (L['title_second_half_wave'], L['title_finish_second']): at.update({t - 12: 0xD200, t - 6: 0xD202, t + 3: 0xD200, t + 9: 0xD202})   # title_kernel.asm does the same
    w = [(num(x['cycle']) + 3, at[num(x['pc'])], num(x['a'])) for x in h if num(x['pc']) in at]
    e = [num(x['cycle']) for x in h if num(x['pc']) == L['pulse_interrupt']]
    return w, e
if __name__ == '__main__':
    skip = int(sys.argv[1]) if len(sys.argv) > 1 else 0; rounds = int(sys.argv[2]) if len(sys.argv) > 2 else 14
    with connect() as a:
        quiet(a); P.play(a, ['boot'] + [str(skip)] * (skip > 0)); a.profile_start('insns'); tot = collections.Counter(); bad = collections.Counter(); late = collections.Counter(); what = []; twice = 0
        for r in range(rounds):
            a.frame(11); h = a.history(4096); end = num(h[-1]['cycle']); w, e = waves(h)
            if len(e) < 4: continue
            regs = {0xD200: None, 0xD202: None}; k = 0; seq = []
            # each interrupt loads the half wave after the next one; simulate the timer from the second interrupt on
            t = e[1] - 45; per = []
            while k < len(w) and w[k][0] <= t: regs[w[k][1]] = w[k][2]; k += 1
            if None in regs.values(): continue
            while t < end - 200:
                n = (regs[0xD200] | regs[0xD202] << 8) + 7; seq.append((t, n)); t += n
                while k < len(w) and w[k][0] <= t: regs[w[k][1]] = w[k][2]; k += 1
            pairs = [(w[i + 1][0], w[i][2] | w[i + 1][2] << 8) for i in range(len(w) - 1) if w[i][1] == 0xD200 and w[i + 1][1] == 0xD202]
            # the same value twice in a row is harmless: title_kernel came when the interrupt had just loaded it
            loads = [c for i, (c, v) in enumerate(pairs) if not (i and v == pairs[i - 1][1] and c - pairs[i - 1][0] < 300)]; twice += len(pairs) - len(loads)
            for (t0, n0), (t1, n1) in zip(seq[1:], seq[2:]):
                line = 248 - (end - t1) // 114; z = 'logo' if 156 <= line <= 206 else 'rest'; tot[z] += 1; k = [c for c in loads if t0 < c <= t1]; late[z] = max(late[z], (k[0] - t0) if k else 9999)
                if len(k) != 1: bad[z] += 1; what.append((line, n0, len(k), [round(c - t0) for c in loads if t0 < c < t1 + 900]))
        a.profile_stop(); print('skip', skip, 'half waves', dict(tot), 'without exactly one reload', dict(bad), 'latest reload after', dict(late), 'same value twice', twice, what[:7])
