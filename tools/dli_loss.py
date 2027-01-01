"""dli_loss.py [seconds] [other.xex] - a 6502 can lose a DLI when an IRQ begins in the same cycle (Altirra manual). Here the title loses each of its DLIs,
for one frame: one, two neighbours, all. The program must go on, with the music, and the picture must be right again afterwards"""
import sys, threading, os, time, itertools
from run import *
from title_stress import num, quiet, name
SEC = float(sys.argv[1]) if len(sys.argv) > 1 else 50
what = ['nothing yet']
def dead(why='hangs'):
    print('CRASH (%s) after losing' % why, what[0], flush=True)
    try:
        with connect() as b:
            r = b.regs(); print('PC', name(num(r['PC'])), 'S', r['S'])
    except Exception as e: print('no answer', e)
    os._exit(1)
def frames(a, n):
    t = threading.Timer(8, dead); t.start(); a.frame(n); t.cancel()
with connect() as a:
    quiet(a); a.bp_clear_all(); a.config('memory', '320K'); a.boot(sys.argv[2] if len(sys.argv) > 2 else U + 'umbra.xex'); frames(a, 700); L = LAB; ok = 0
    jump = 3 + 128 * 3                                  # above the logo: the jump at the end of both views; below: the last line; 12 beside the logo
    where = [[(L['view_list_a'] + jump, 0x81), (L['view_list_b'] + jump, 0x81)], [(L['cockpit_list'] + 192, 0x80)]] + [[(L['cockpit_list'] + 3 * k, 0xCF)] for k in range(3, 48, 4)]
    for w in where:
        for x, v in w: assert a.peek(x)[0] == v, '%04X' % x
    end = time.time() + SEC; k0 = a.peek(L['ticks'])[0]; n = 0
    groups = [(c, [y for w in c for y in where[w]]) for c in [(k,) for k in range(len(where))] + [(k, k + 1) for k in range(2, len(where) - 1)] + [tuple(range(len(where)))]]
    while time.time() < end:
        for c, g in groups:
            what[0] = c
            for x, v in g: a.poke(x, v & 0x7F)
            frames(a, 1)
            for x, v in g: a.poke(x, v)
            frames(a, 5 + n % 7); n += 1; s = num(a.regs()['S']); d = (a.peek(L['ticks'])[0] - k0) & 255; k0 = a.peek(L['ticks'])[0]
            if d != 1 + 5 + (n - 1) % 7: dead('%d frames instead of %d' % (d, 6 + (n - 1) % 7))
            if s < 0xC0: dead('stack at %02X' % s)
            if a.peek(L['color_interrupt'] + 1, 2) != bytes([L['title_colors'] & 255, L['title_colors'] >> 8]): dead('wrong handler stays')
    for i in range(20):                                 # the vertical blank itself, with everything else of one frame
        what[0] = 'a vertical blank'; a.hwpoke(0xD40E, 0); frames(a, 1); a.hwpoke(0xD40E, 0xC0); frames(a, 7); d = (a.peek(L['ticks'])[0] - k0) & 255; k0 = a.peek(L['ticks'])[0]; n += 1
        if d not in (7, 8): dead('%d frames instead of 7' % d)
    print('runs:', n, 'losses, music on', a.peek(L['title_music_is_on'])[0])
