"""run.py - starts umbra.xex in the bridge and takes pictures:  python run.py <out.png> <frames,frames,...> [keys]
each entry: number of frames, or up/down/left/right/fire/none, or key names  k:M"""
import sys, glob, io, re, os
U = os.path.dirname(os.path.dirname(os.path.abspath(__file__))).replace('\\', '/') + '/'
B = os.environ.get('ALTIRRA_BRIDGE', U + '../AltirraBridge-nightly-windows-x86_64') + '/'
sys.path.insert(0, B + 'sdk/python')
from altirra_bridge import AltirraBridge
from PIL import Image
LAB = {}
for l in open(U + 'build/umbra.lab'):
    m = re.match(r'([0-9A-F]+)\s+([0-9A-F]+)\s+(\S+)', l)
    if m: LAB[m[3]] = int(m[2], 16)
def connect():
    n = os.environ.get('UMBRA_EMU', '')          # several emulators at once: srv_ap.err, srv_ap2.err, ...
    tok = re.findall(r'token-file: (.*\S)', open(B + 'srv_ap%s.err' % n).read())[-1]
    return AltirraBridge.from_token_file(tok)
def shot(a): return Image.open(io.BytesIO(a.screenshot())).convert('RGB')
def start(a, maxframes=2500):
    a.boot(U + 'umbra.xex')
    for n in range(maxframes // 10):
        a.frame(10)
        if a.peek(0xD40E - 0xD40E + LAB['cur_port'])[0] and a.peek(LAB['ticks'])[0] and a.regs()['PC'] != 0 and a.peek(0xFFFB)[0] < 0x20: return n * 10
    return -1
