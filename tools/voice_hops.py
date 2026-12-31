"""voice_hops.py [seconds] - runs the four AY songs in a 6502 interpreter and checks pokey.asm: how often does a voice that goes on sounding move to
another POKEY channel (every move is a small click), are voices lost or an octave off, and how exact is the pitch"""
import os, sys, math
sys.path.insert(0, os.environ.get('CPU6502', os.path.dirname(os.path.abspath(__file__)) + '/../../rof/koronis'))
from cpu6502 import CPU
from run import U, LAB as L
from pack import pieces, join
def machine(raw=U + 'build/umbra_raw.xex'):
    p = [join(q) for k, v, q in pieces(raw)[1:]]; m = bytearray(65536)
    m[0x200:0x200 + len(p[-1][1])] = p[-1][1]; s, d = p[L['bank_sound']]; m[s:s + len(d)] = d; return m
def play(m, song, frames):
    """per frame: AY registers, POKEY registers, channel of each voice (12 = channels 1+2)"""
    c = CPU(m); m[L['musReq']] = song; out = []
    for f in range(frames):
        c.s = 0xFD; m[0x1FE], m[0x1FF] = 0xFF, 0x0F; c.pc = L['musicTick']
        while c.pc != 0x1000: c.step()
        m[L['ticks']] = (m[L['ticks']] + 1) & 255; b = m[L['bass_voice']]
        out.append((bytes(m[L['AYB']:L['AYB'] + 14]), bytes(m[0xD200:0xD208]), [12 if v == b else 3 + m[L['voice_channel'] + v] // 2 for v in range(3)]))
    return out
def cents(ay, pokey, channel):
    """pitch error of every voice"""
    for v, per in periods(ay).items():
        if per: yield abs(1200 * math.log2((1773447 / 2 / (pokey[0] + 256 * pokey[2] + 7) if channel[v] == 12 else 1773447 / 56 / (pokey[2 * channel[v] - 2] + 1)) / (1773447 / 16 / per)))
def periods(ay): return {v: ay[2 * v] | (ay[2 * v + 1] & 15) << 8 for v in range(3) if ay[8 + v] and not ay[7] >> v & 1 and ay[7] >> v & 8}
if __name__ == '__main__':
    sec = int(sys.argv[1]) if len(sys.argv) > 1 else 60
    for name in ('MUS_WALTZ', 'MUS_SPACE', 'MUS_FIGHT', 'MUS_OVER'):
        o = play(machine(), L[name], sec * 50); quiet = masked = octave = clash = noise = sounding = 0
        for i in range(1, len(o)):
            (a0, _, c0), (a1, p, c1) = o[i - 1], o[i]; v0, v1 = periods(a0), periods(a1); new = any(a1[8 + v] > a0[8 + v] for v in range(3))
            hop = any(c0[v] != c1[v] and v in v0 and v in v1 and a1[8 + v] <= a0[8 + v] for v in range(3))
            quiet += hop and not new; masked += hop and new; octave += any(v1[v] >= 900 and c1[v] != 12 for v in v1); clash += len(set(c1)) != 3; sounding += bool(v1)
            noise += any(a1[8 + v] and not a1[7] >> v & 8 and c1[v] == 12 for v in range(3))
        print('%-10s %d s: moves of a sounding voice %d, at the start of another note %d; frames of %d: octave wrong %d, two voices on a channel %d, noise lost %d' % (name, sec, quiet, masked, sounding, octave, clash, noise), flush=True)
        e = sorted(x for r in o for x in cents(*r)); print('           pitch error in cents: median %.0f, 90 %% %.0f, 99 %% %.0f, largest %.0f' % (*(e[len(e) * k // 100] for k in (50, 90, 99)), e[-1]), flush=True)
