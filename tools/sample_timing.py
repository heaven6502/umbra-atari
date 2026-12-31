"""sample_timing.py [start lines / 2] - when the samples of the title music reach POKEY beside the logo: delay against an even grid of 912 cycles.
With numbers: restarts the song with timer 4 at that VCOUNT, to compare the four possible positions"""
import collections, sys
from run import *; import play as P
def quiet(a):
    try: a.profile_stop()                # left on by a run that was stopped: everything would be slow
    except Exception: pass
num = lambda v: int(str(v).strip('$'), 16) if str(v).startswith('$') else int(v)
def bank(a, n): a.hwpoke(0xD301, a.peek(LAB['bank_table'] + n)[0])
def measure(a, rounds=16):
    pc = (LAB['sample_address'] + 2, LAB['title_sample_write']); d = collections.Counter(); lost = 0
    for i in range(rounds):
        a.frame(7); w = [num(x['cycle']) for x in a.history(4096) if num(x['pc']) in pc]
        d.update(t % 912 for t in w); lost += round((w[-1] - w[0]) / 912) + 1 - len(w)
    # the earliest dense position is the undisturbed one
    best = max(range(912), key=lambda s: sum(c for t, c in d.items() if (t - s) % 912 < 24)); n = sum(d.values())
    late = collections.Counter(); 
    for t, c in d.items(): late[min(((t - best + 456) % 912 - 456 + 12) // 25 * 25, 999)] += c
    return n, lost, sum(c for t, c in late.items() if abs(t) >= 50) / n * 100, sorted(late.items())
if __name__ == '__main__':
    with connect() as a:
        quiet(a); P.play(a, ['boot'])
        for v in [int(x) for x in sys.argv[1:]] or [None]:
            if v:
                p = a.peek(LAB['cur_port'])[0]; code = LAB['clear_pokey_loop']; bank(a, 11); m = a.peek(code, 60)
                i = m.index(b'\xcd\x0b\xd4') - 1; a.poke(code + i, v); bank(a, 0); a.hwpoke(0xD301, p)
                a.poke(LAB['title_music_is_on'], 0); a.poke(LAB['musReq'], 1); a.frame(500)
            a.profile_start('insns'); n, lost, bad, h = measure(a); a.profile_stop(); print(v, 'samples', n, 'missing', lost, '50 cycles off or more: %.1f %%' % bad, h, flush=True)
