"""translate.py - runs sjasmplus over ../z80 and writes ../atari/gen/*.asm"""
import re, subprocess, sys, pathlib, os
from z80to6502 import *
R = pathlib.Path(__file__).resolve().parent.parent
SJASM = os.environ.get("SJASMPLUS", str(pathlib.Path(__file__).resolve().parents[3] / "zxspectrum/sjasmplus/sjasmplus.exe"))
(pathlib.Path(__file__).resolve().parent.parent / "ref").mkdir(exist_ok=True)
GEN = R / "atari" / "gen"
GEN.mkdir(parents=True, exist_ok=True)
r = subprocess.run([SJASM, "--nologo", "--msg=war", "--sym=%s" % (R / "ref/port.sym"), "--lst=%s" % (R / "ref/port.lst"), "main.asm"],
                   cwd=R / "z80", capture_output=True, text=True)
if r.returncode:
    sys.exit(r.stdout + r.stderr)
MODULES = {'ship.asm': ('ship', ''), 'marks.asm': ('ship', ''), 'models.asm': ('ship', ''), 'marks.inc': ('ship', ''),
           'paths': ('logic', ''), 'logic.asm': ('logic', ''),
           'game.asm': ('game1', ''), 'ai.asm': ('game1', ''), 'boom.asm': ('game1', ''),
           'states.asm': ('game2', ''), 'parade.asm': ('game2', ''), 'station.asm': ('game2', ''),
           'radar.asm': ('hud', ''), 'world.inc': ('common', ''), 'texts.asm': ('common', ''), 'bolts.inc': ('common', ''),
           'musictab.inc': ('sound', 'm_'), 'music.asm': ('sound', 'm_'), 'music.inc': ('sound', 'm_')}
natives = {m[1]: m[2] for m in re.finditer(r"^(\w+):\s+ret ; (\w+)", (R / "z80/natives.asm").read_text(), re.M)}
RETURNS_CARRY = ['keepSky', 'prepBoom', 'prepSun']
# translated routines that 6502 code calls through stubs
ROOTS = ['worldLogic', 'keepSky', 'prepBoom', 'prepSun', 'drawShip', 'drawShot', 'game', 'musicTick', 'radar']
p = Program(R / "ref/port.lst", R / "ref/port.sym", MODULES, natives, RETURNS_CARRY, ROOTS)
t = Translator(p)

from optimize import optimize
saved = 0
# variables of the Z80 program that live in the zero page here: the axes of a model, one coordinate at a time
ZERO_PAGE = {'axR': 0xB2, 'axU': 0xB4, 'axN': 0xB6, 'axO': 0xB8, 'axT': 0xBA, 'centreX': 0xCA, 'centreY': 0xCB}         # axT: 16 bytes


def join_ldi(lines):
    """several LDI in a row -> one call that copies all of them"""
    out, i = [], 0
    while i < len(lines):
        j, n = i, 0
        while j < len(lines) and (lines[j].strip() == "jsr z_ldi" or lines[j].startswith(";")):
            if not lines[j].startswith(";"): n += 1; last = j
            j += 1
        if n > 1 and not lines[i].startswith(";"):
            out += ["; %d * ldi" % n, "\tldy #%d" % n, "\tjsr z_ldi_n"]; i = last + 1
        else:
            out.append(lines[i]); i += 1
    return out


for n in ROOTS:
    if n != 'musicTick':
        t.stubs[n] = t.bank_of(n)
for n, b in natives.items():
    if b != 'main':
        t.stubs[n] = b
if __name__ == '__main__':
    for e in dict.fromkeys(p.errors):
        print("!", e)
    for f in MODULES:
        lines = join_ldi("\n".join(t.module(f)).split("\n"))
        if "--plain" not in sys.argv:
            lines, k = optimize(lines); saved += k
        (GEN / (f.replace('.', '_') + ".asm")).write_text("\n".join(["; written by tools/translate.py"] + lines) + "\n", encoding="utf8", newline="\n")
    from paths6502 import paths
    (GEN / "paths.asm").write_text("; written by tools/paths6502.py\n" + "\n".join(paths((R / "z80/data/models.asm").read_text(encoding="utf8"))) + "\n", newline="\n")
    (GEN / "vars.asm").write_text("\n".join(t.variables()) + "\n", newline="\n")
    S = []
    for n, b in sorted(t.stubs.items()):
        S.append(("x_%s\tsta far_a\n\tlda cur_port\n\tpha\n\tlda bank_table+bank_%s\n\tsta cur_port\n\tsta PORTB\n"
                  "\tlda far_a\n\tjsr %s\n\tjmp far_leave") % (mads(n), b, mads(n)))
    for n, x in sorted(t.imm_vars.items()):
        if x.op == 'call':
            S.append("call_%s\tjmp (%s__imm)\n\tert <%s__imm=$FF" % (mads(n), mads(n), mads(n)))
    (GEN / "stubs.asm").write_text("\n".join(S) + "\n", newline="\n")
    E = []
    skip = set(p.defined) | set(natives)
    for n, v in sorted(p.sym.items()):
        base = n.split('.')[0]
        if n in skip or n in ('sin6', 'insNone') or base in natives or n.startswith('_') or (base in p.defined and '.' in n):
            continue
        E.append("%s = %s" % (mads(n), "$%X" % (ZERO_PAGE.get(n) or v & 0xFFFF)))
    (GEN / "equates.asm").write_text("\n".join(E) + "\n", newline="\n")
    print("instructions", len(t.ins), " stubs", len(t.stubs), " errors", len(set(p.errors)), " optimized", saved)
