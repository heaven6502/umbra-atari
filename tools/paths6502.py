"""paths6502.py - the vertex paths of the models (straight Z80 code of 16 bit additions) as short 6502 code.
HL is kept in A/rH (high) and X (low); a pair that was loaded from a variable is not copied, the variable is added itself"""
import re, pathlib
def paths(text):
    out, name = [], None
    def lab(m): return m if '+' not in m else "%s+%s" % tuple(x.strip() for x in m.split('+'))
    for l in text.split("\n"):
        l = l.split(";")[0].rstrip()
        m = re.match(r"(\w+):", l)
        if m:
            name = m[1] if m[1].endswith("_path") else None
            if name:
                out += [name]; pair = {'de': None, 'bc': None}; a_is_h = False; free = 0
            l = l[m.end():]
        i = l.strip()
        if not name or not i: continue
        o = out.append
        def store():                                    # HL into real registers: nobody needs them after a path
            pass
        if m := re.fullmatch(r"ld hl,\((.+)\)", i):
            o("\tldx " + lab(m[1])); o("\tlda %s+1" % lab(m[1])); o("\tsta rH"); a_is_h = True
        elif m := re.fullmatch(r"ld (de|bc),\((.+)\)", i): pair[m[1]] = lab(m[2])
        elif i == "ld d,h":
            if not a_is_h: o("\tlda rH"); a_is_h = True
            o("\tsta rD"); half = True
        elif i == "ld e,l": assert half; o("\tstx rE"); half = False; pair['de'] = 'rE'
        elif i == "or a": pass
        elif i == "add hl,hl": o("\ttxa"); o("\tasl @"); o("\ttax"); o("\trol rH"); a_is_h = False
        elif m := re.fullmatch(r"(add|sbc) hl,(de|bc)", i):
            v = pair[m[2]]; hi = 'rD' if v == 'rE' else v + "+1"
            c, op = ("clc", "adc") if m[1] == "add" else ("sec", "sbc")
            o("\ttxa"); o("\t" + c); o("\t%s %s" % (op, v)); o("\ttax"); o("\tlda rH"); o("\t%s %s" % (op, hi)); o("\tsta rH"); a_is_h = True
        elif m := re.fullmatch(r"ld \((ax.+)\),hl", i):
            v = lab(m[1])
            for k in pair:                               # a pair that stands for the old value of this variable
                if pair[k] == v: pair[k] = None
            o("\tstx " + v)
            if not a_is_h: o("\tlda rH"); a_is_h = True
            o("\tsta %s+1" % v)
        elif m := re.fullmatch(r"ld \(ix\+(\d+)\),h", i):
            if not a_is_h: o("\tlda rH"); a_is_h = True
            o("\tldy #" + m[1]); o("\tsta (rIXL),y")
        elif m := re.fullmatch(r"ld a,\((\w+)\)", i): o("\tlda " + m[1]); a_is_h = False
        elif i == "ret nz": o("\tbeq *+3"); o("\trts")
        elif m := re.fullmatch(r"cp (\w+)", i): o("\tcmp #" + m[1])
        elif i == "ret c": o("\tbcs *+3"); o("\trts")
        elif i == "ret": o("\trts")
        else: raise SystemExit("paths6502: " + name + ": " + i)
    return out
