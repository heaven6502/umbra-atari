"""title_stress.py phase|ram [seed] [seconds] - the title on a less friendly machine than the emulator.
phase: the timers of POKEY start again at random moments, so interrupts meet in every possible way. ram: unused memory is full of garbage at the start.
UMBRA_MACHINE="video=ntsc stereo=on rapidus=on" chooses another machine.
When the program crashes the emulator stops: the last instructions are shown"""
import sys, threading, os, time, random
from run import *
from sample_timing import num, quiet
mode = sys.argv[1] if len(sys.argv) > 1 else ''; random.seed(sys.argv[2] if len(sys.argv) > 2 else 1); SEC = float(sys.argv[3]) if len(sys.argv) > 3 else 60
names = sorted((v, k) for k, v in LAB.items() if 0x200 <= v < 0x4000)
def name(pc):
    b = [x for x in names if x[0] <= pc]; return '%s+%d' % (b[-1][1], pc - b[-1][0]) if b and pc < 0x4000 else '%04X' % pc
if __name__ == '__main__':
    where = set(); places = [LAB[n] for n in 'pulse_interrupt title_colors vertical_blank music_calculate_frame play_and_calculate calculate_next_frame samples_are_copied calculate_pulse_width pulse_is_calculated read_channel_3_frame end_of_sample_interrupt'.split()]
    state = {'n': 0, 'frames': 0}
    def dead():
        print(mode, 'CRASH after', state, flush=True)
        try:
            with connect() as b: 
                print({k: v for k, v in b.regs().items() if k in ('PC', 'S', 'P', 'A')}); h = b.history(400); last = None
                for x in h:
                    n = name(num(x['pc'])); k = n.split('+')[0]
                    if k != last: print(x['cycle'], n, x['s'], 'nmi' if x['nmi'] else '', 'irq' if x['irq'] else ''); last = k
        except Exception as e: print('no answer', e)
        os._exit(1)
    def frames(a, n):
        t = threading.Timer(8, dead); t.start(); a.frame(n); t.cancel(); state['frames'] += n
    with connect() as a:
        quiet(a); a.bp_clear_all(); a.config('memory', '320K'); [a.config(*c.split('=')) for c in os.environ.get('UMBRA_MACHINE', '').split()]; a.boot(U + 'umbra.xex')
        if mode == 'ram':
            a.bp_set(LAB['boot']); a.resume(); t = time.time()
            while num(a.regs()['PC']) != LAB['boot'] and time.time() - t < 30: time.sleep(.1)
            assert num(a.regs()['PC']) == LAB['boot']; a.bp_clear_all(); r = lambda n: bytes(random.randrange(256) for _ in range(n))
            a.memload(0x80, r(128)); a.memload(0x100, r(256))
            for lo in range(0xC000, 0x10000, 0x400):
                if not 0xD000 <= lo < 0xD800: a.memload(lo, r(0x400))
            print('garbage is in', flush=True); frames(a, 600)
        else: frames(a, 700)
        assert a.peek(LAB['title_music_is_on'])[0]; a.profile_start('insns') if 0 else None; end = time.time() + SEC
        while time.time() < end:
            if mode == 'phase':                                  # the emulator itself only stops at line 248: breakpoints for other places
                a.bp_set(random.choice(places)); a.resume(); t = time.time(); k = None
                while time.time() - t < 3:
                    q = a.regs()['PC']; time.sleep(.004)
                    if q == a.regs()['PC'] == k: break
                    k = q
                a.pause(); a.bp_clear_all(); where.add(num(a.regs()['PC']))
                if random.random() < .5: a.hwpoke(0xD20F, 0); a.hwpoke(0xD20F, 3)
                a.hwpoke(0xD209, 0); state['n'] += 1
            k = a.peek(LAB['ticks'])[0]; frames(a, random.choice((3, 11, 37)))
            if a.peek(LAB['ticks'])[0] == k: dead()
        print(mode, os.environ.get('UMBRA_MACHINE', ''), 'runs', state, 'stopped at', [name(x) for x in where])
