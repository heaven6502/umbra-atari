"""optimize.py - optimizer for the 6502 code of z80to6502.py. Works on straight code only: labels, jumps and calls are borders
where every register and flag counts as needed. Removes loads whose value is in the register already, register saves that nobody
needs and stores that are overwritten unseen"""
import re
SETNZ = set('lda ldx ldy tax tay txa tya pla and ora eor adc sbc cmp cpx cpy inc dec inx iny dex dey asl lsr rol ror bit'.split())
READA = set('sta pha tax tay and ora eor adc sbc cmp bit'.split())
SETA = set('lda txa tya pla'.split())
PAIR = {'rL': 'rH', 'rE': 'rD', 'rC': 'rB', 'rIXL': 'rIXH', 'rIYL': 'rIYH', 'rL2': 'rH2', 'rE2': 'rD2', 'rC2': 'rB2'}
REGS = set(PAIR) | set(PAIR.values()) | {'rA2', 'tA'}
REGS |= {'m_' + r for r in REGS}
def pair_of(p): return ('m_' + PAIR[p[2:]]) if p.startswith('m_') else PAIR.get(p)

class I:
    __slots__ = ('text', 'op', 'arg', 'border', 'frozen')
    def __init__(s, line):
        s.text = line; p = line.strip().split(None, 1); s.frozen = False
        s.op = p[0] if p else ''; s.arg = p[1].strip() if len(p) > 1 else ''
        s.border = not line.startswith('\t') or s.op[0] in 'j.:' or s.op in ('rts', 'dta', 'ins', 'php', 'plp', 'ert') or (s.op[0] == 'b' and s.op != 'bit') or s.op[:1] == ':'
def plain(a): return a and a[0] not in '#(' and ',' not in a and a != '@'
def indirect(a):
    m = re.match(r'\((\w+)[,)]', a); return (m[1], pair_of(m[1])) if m else ()
def reads(i, r):                         # does i read the zero page register r?
    if r in indirect(i.arg): return True
    return i.arg == r and i.op not in ('sta', 'stx', 'sty')

def one_pass(L):
    n = len(L); dead = [False] * n
    # code that a "*+n" branch jumps over must keep its length
    for k, i in enumerate(L):
        if '*+' in i.arg:
            c = 1 if i.arg == '*+4' and k + 1 < n and L[k+1].op in ('inc', 'dec') else 5
            for j in range(k + 1, min(n, k + 1 + c)): L[j].frozen = True
    def nxt(k):
        k += 1
        while k < n and dead[k]: k += 1
        return k
    def inc16(k):                        # bne *+4 / inc hi: no border
        j = nxt(k); return L[k].op == 'bne' and L[k].arg == '*+4' and j < n and L[j].op in ('inc', 'dec')
    def flags_dead(k):
        while (k := nxt(k)) < n:
            i = L[k]
            if i.border: return False
            if i.op in SETNZ: return True
        return False
    def a_dead(k):
        while (k := nxt(k)) < n:
            i = L[k]
            if i.op in SETA: return True
            if i.border:
                if inc16(k): continue
                return False
            if i.op in READA or i.arg == '@': return False
        return False
    def x_dead(k):
        while (k := nxt(k)) < n:
            i = L[k]
            if i.op in ('ldx', 'tax'): return True
            if i.border:
                if inc16(k): continue
                return False
            if i.op in ('stx', 'txa', 'inx', 'dex', 'cpx', 'txs') or i.arg.endswith(',x') or i.arg.endswith(',x)'): return False
        return False
    changed = 0; val = {'A': set(), 'X': set(), 'Y': set()}
    def clobber(name):
        for s in val.values(): s.discard(name)
    k = -1
    while (k := nxt(k)) < n:
        i = L[k]; j = nxt(k); f = L[j] if j < n else None; op, a = i.op, i.arg
        if i.border:
            if inc16(k): continue
            for s in val.values(): s.clear()
            continue
        # ---- txa / tax with A not needed afterwards
        if op == 'txa' and not i.frozen and f and f.op == 'tax' and not f.frozen and a_dead(j) and flags_dead(j):
            dead[k] = dead[j] = True; changed += 1; val['A'] = set(); continue
        # ---- a saved A that is never looked at
        if op == 'txa' and not i.frozen and a_dead(k) and flags_dead(k): dead[k] = True; changed += 1; continue
        if op == 'tax' and not i.frozen and x_dead(k) and flags_dead(k): dead[k] = True; changed += 1; continue
        r = {'lda': 'A', 'ldx': 'X', 'ldy': 'Y'}.get(op)
        if r:
            if not i.frozen and (plain(a) or a[0] == '#'):
                if a in val[r] and flags_dead(k): dead[k] = True; changed += 1; continue
                # ---- ldx M / stx N while A holds M
                if r == 'X' and f and f.op == 'stx' and not f.frozen and a in val['A'] and x_dead(j) and flags_dead(k):
                    dead[k] = True; L[j] = I(f.text.replace('stx', 'sta', 1)); changed += 1; continue
                if r == 'A' and flags_dead(k) and a in val['X'] and not a.startswith('#'):
                    L[k] = I('\ttxa'); changed += 1; val['A'] = set(val['X']); continue
            val[r] = {a} if plain(a) or a[0] == '#' else set()
            continue
        r = {'sta': 'A', 'stx': 'X', 'sty': 'Y'}.get(op)
        if r:
            if plain(a):
                if a in REGS and not i.frozen:               # ---- overwritten before anybody reads it?
                    q = k; gone = a in val[r]
                    while not gone and (q := nxt(q)) < n:
                        z = L[q]
                        if z.border and not inc16(q): break
                        if z.op in ('sta', 'stx', 'sty') and z.arg == a and not z.frozen: gone = True; break
                        if reads(z, a): break
                    if gone: dead[k] = True; changed += 1; continue
                clobber(a); val[r].add(a)
            else:
                for s in val.values(): s.intersection_update({x for x in s if x in REGS or x[0] == '#'})
            continue
        if op == 'tax': val['X'] = set(val['A'])
        elif op == 'txa': val['A'] = set(val['X'])
        elif op == 'tay': val['Y'] = set(val['A'])
        elif op == 'tya': val['A'] = set(val['Y'])
        elif op in ('inc', 'dec', 'asl', 'lsr', 'rol', 'ror') and a != '@':
            if plain(a): clobber(a)
            else:
                for s in val.values(): s.intersection_update({x for x in s if x in REGS or x[0] == '#'})
        elif op in ('and', 'ora', 'eor', 'adc', 'sbc', 'pla') or a == '@': val['A'] = set()
        elif op in ('inx', 'dex', 'tsx'): val['X'] = set()
        elif op in ('iny', 'dey'): val['Y'] = set()
    return [i for i, d in zip(L, dead) if not d], changed

def optimize(lines):
    """comments stay where they are: they are tied to the next instruction that is left"""
    code, notes, pend = [], {}, []
    for l in lines:
        if l.startswith(';') or not l.strip(): pend.append(l)
        else: i = I(l); notes[id(i)] = pend; pend = []; code.append(i)
    keep = {id(i): i for i in code}; order = list(code); total = 0
    while True:
        new, c = one_pass(code); total += c; code = new
        for i in code: i.frozen = False
        if not c: break
    out = []; left = {id(i) for i in code}; it = iter(code); cur = next(it, None)
    # changed instructions are new objects: walk both lists and put the notes in front
    pos = 0; tail = []
    for i in order:
        tail += notes[id(i)]
        if cur is not None and (cur is i or (id(cur) not in keep and cur.op in ('sta', 'txa') and i.op in ('stx', 'lda') and id(i) not in left and (cur.op == 'txa' or cur.arg == i.arg))):
            out += tail + [cur.text]; tail = []; cur = next(it, None)
    assert cur is None, cur.text
    return out + tail + pend, total
