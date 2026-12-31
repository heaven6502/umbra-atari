"""play.py <out.png> <script>  - boots (or 'cont' first: goes on) and plays; script words: 30 = frames, fire/up/down/left/right/none,
key:X, shot = a picture for the contact sheet, start/select/option"""
import sys
from run import *
def play(a, words):
    pics = []; fire = False; d = 'centre'
    for w in words:
        if w.isdigit(): a.frame(int(w))
        elif w == 'boot':
            a.config('memory', '320K'); a.boot(U + 'umbra.xex'); a.frame(520)
        elif w == 'cont': pass
        elif w == 'shot': pics.append(shot(a).crop((40, 24, 296, 216)))
        elif w == 'fire': fire = True; a.joy(0, d, fire)
        elif w == 'none': fire = False; d = 'centre'; a.joy(0, d, fire)
        elif w in ('up', 'down', 'left', 'right', 'upleft', 'upright', 'downleft', 'downright'): d = w; a.joy(0, d, fire)
        elif w.startswith('key:'): a.key(w[4:])
        elif w in ('start', 'select', 'option'): a.consol(**{w: True}); a.frame(6); a.consol()
    return pics
def sheet(p, cols=3, z=2):
    s = Image.new('RGB', (cols * (256 * z + 8), (len(p) + cols - 1) // cols * (192 * z + 8)), (90, 0, 0))
    for i, q in enumerate(p): s.paste(q.resize((256 * z, 192 * z), 0), (i % cols * (256 * z + 8), i // cols * (192 * z + 8)))
    return s
if __name__ == '__main__':
    with connect() as a:
        p = play(a, sys.argv[2:])
        if p: sheet(p).save(sys.argv[1])
        print(a.regs()['PC'], 'bank', a.peek(LAB['cur_port'])[0])
