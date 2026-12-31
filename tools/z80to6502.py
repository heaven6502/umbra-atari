"""z80to6502.py - translates the game logic of zx-umbra from Z80 to 6502 (MADS syntax).

Input is the listing that sjasmplus makes of the source tree in ../z80: there all macros and DUPs are expanded and
all symbols are resolved.  Output: one MADS source per module, the equates and the call stubs between banks.

Conventions of the generated code
  A = Z80 A.  B C D E H L IX IY live in zero page (register pairs little endian, so they serve as pointers).
  X, Y are scratch; Y is tracked (known constants are not loaded again).
  Carry: the flags are analysed over the whole program as webs of definitions and uses.  A web that only comes from
  subtractions and compares is kept inverted (the 6502's borrow), all others are kept as the Z80 has them.
  Zero/sign: used straight from the 6502 when nothing in between disturbs them, otherwise the result is kept in ZF.
  Self-modified operands ("ld (label+1),a") become variables  label__imm.
"""
import re, sys, collections

# ------------------------------------------------------------------------------------------------ expressions
TOK = re.compile(r"\s*(?:(#[0-9A-Fa-f]+|\$[0-9A-Fa-f]+|%[01]+|\d+)|('(?:.)')|([.@]?[A-Za-z_][\w.]*)|(<<|>>|[-+*/&|^~()]))")
PREC = {'|': 1, '^': 2, '&': 3, '<<': 4, '>>': 4, '+': 5, '-': 5, '*': 6, '/': 6}


class Expr:
    """parses a sjasmplus expression and prints it for MADS, fully bracketed"""
    def __init__(self, text, resolve):
        self.toks, i, text = [], 0, text.strip()
        while i < len(text):
            m = TOK.match(text, i)
            if not m:
                raise SyntaxError("expression: " + text)
            self.toks.append(m.groups())
            i = m.end()
        self.p, self.resolve, self.names = 0, resolve, []
        self.out = self.binary(0)
        if self.p != len(self.toks):
            raise SyntaxError("rest of expression: " + text)

    def peek(self):
        return self.toks[self.p] if self.p < len(self.toks) else (None,) * 4

    def binary(self, prec):
        a = self.unary()
        while True:
            op = self.peek()[3]
            if op not in PREC or PREC[op] <= prec:
                return a
            self.p += 1
            b = self.binary(PREC[op])
            a = "[%s%s%s]" % (a, op, b)

    def unary(self):
        num, ch, name, op = self.peek()
        self.p += 1
        if num:
            return "$" + num[1:] if num[0] == '#' else num
        if ch:
            return str(ord(ch[1]))
        if name:
            if name.lower() == 'high':
                return "[>%s]" % self.unary()
            if name.lower() == 'low':
                return "[<%s]" % self.unary()
            if name.lower() == 'not':
                return "[~%s]" % self.unary()
            n = self.resolve(name)
            self.names.append(n)
            return mads(n)
        if op == '-':
            return "[0-%s]" % self.unary()
        if op == '+':
            return self.unary()
        if op == '~':
            return "[%s^$FFFF]" % self.unary()
        if op == '(':
            a = self.binary(0)
            assert self.peek()[3] == ')'
            self.p += 1
            return a
        raise SyntaxError("expression token %r" % (self.toks,))


def plus1(e):
    return e + "+1"


def mads(name):
    return name.replace('.', '__')


# ------------------------------------------------------------------------------------------------ the listing
REG8 = {'a', 'b', 'c', 'd', 'e', 'h', 'l', 'ixh', 'ixl', 'iyh', 'iyl'}
REG16 = {'bc', 'de', 'hl', 'ix', 'iy', 'af', 'sp'}
CONDS = {'z', 'nz', 'c', 'nc', 'p', 'm', 'pe', 'po'}
# macros that are translated as one operation instead of being expanded
MACROS = {'MUL16', 'MUL7', 'HIBYTE', 'CROSS', 'BANK', 'PAGEIN', 'LIGHT', 'SCALEP', 'SCALEN'}


class Ins:
    __slots__ = ("idx op args labels file text bank mod alt cs csi zs zsi fl fz cdef cuse zuse adef auze alive "
                 "code ynext polout polin zstore zdirect target ext succ").split()


def split_args(s):
    out, depth, cur, q = [], 0, '', None
    for ch in s:
        if q:
            cur += ch
            if ch == q:
                q = None
            continue
        if ch in "\"'":
            q = ch
        if ch == '(':
            depth += 1
        if ch == ')':
            depth -= 1
        if ch == ',' and depth == 0:
            out.append(cur.strip())
            cur = ''
        else:
            cur += ch
    if cur.strip():
        out.append(cur.strip())
    return out


def strip_comment(t):
    q = None
    for i, ch in enumerate(t):
        if q:
            if ch == q:
                q = None
        elif ch == '"' or (ch == "'" and i + 2 < len(t) and t[i + 2] == "'"):
            q = ch
        elif ch == ';':
            return t[:i]
    return t


class Program:
    def __init__(self, lst, sym, modules, natives, returns_carry=(), roots=()):
        """modules: {file: (bank, register prefix)}, natives: names that exist as 6502 code (name -> bank)"""
        self.sym = {}
        for l in open(sym):
            m = re.match(r"(\S+): EQU 0x([0-9A-F]+)", l)
            if m:
                self.sym[m[1]] = int(m[2], 16)
        self.modules, self.natives = modules, natives
        self.returns_carry, self.roots = set(returns_carry), set(roots)
        self.items = []                       # Ins or ('data', text, labels, mod)
        self.defined = {}                     # label -> module
        self.errors = []
        self.parse(lst)

    # ---- one row of the listing: address, macro level, text
    ROW = re.compile(r"^\s*(\d+)(\++\s*|\s+)([0-9A-F]{4}) ")

    def parse(self, lst):
        files, scope, skip, in_path = [], '', None, False
        in_macro = False
        pend, tmp_defs, tmp_uses = [], [], []
        for line in open(lst, encoding='latin1'):
            line = line.rstrip('\n')
            m = re.match(r"# file (opened|closed): (.*)", line)
            if m:
                name = m[2].strip()
                if m[1] == 'opened':
                    files.append(name)
                else:
                    files.pop()
                continue
            m = self.ROW.match(line)
            if not m or line[m.end():m.end() + 1] == '~':       # (~ = left out by IF, or the body of a macro)
                continue
            addr = int(m[3], 16)
            text = line[m.end() + 12:]
            level = 1 if text.startswith('>') else 0
            text = text[1:]
            if skip and level:
                if skip != line[:9]:
                    pass
                continue
            skip = None
            text = strip_comment(text).rstrip()
            if not text or (in_macro and text.strip().upper() != 'ENDM'):
                continue
            fn = files[-1]
            if not text[0].isspace():
                m = re.match(r"([A-Za-z]\w*):", text)
                in_path = m[1].endswith('_path') if m else in_path
            if fn in ('models.asm', 'marks.inc') and in_path:
                fn = 'paths'
            here = fn in self.modules
            # ---- label
            if not text[0].isspace():
                m = re.match(r"([.@]?[\w.]+):?\s*(.*)", text)
                lab, text = m[1], m[2]
                if text[:1] == '=' or lab.upper() in ('DUP', 'EDUP'):
                    continue
                equ = text[:3].upper() == 'EQU'
                if lab[0].isdigit():
                    if here:
                        t = "tmp_%s_%d" % (lab, len(tmp_defs))
                        tmp_defs.append((lab, len(self.items), t))
                        pend.append(t)
                else:
                    if lab[0] == '.':
                        full = scope + lab
                    else:
                        full = lab
                        if '.' not in lab:
                            scope = lab
                    if equ:
                        continue
                    if here:
                        pend.append(full)
                        self.defined[full] = fn
                if equ:
                    continue
            text = text.strip()
            if not text or not here:
                if not here:
                    pend = []
                continue
            parts = text.split(None, 1)
            op, rest = parts[0], parts[1] if len(parts) > 1 else ''
            up = op.upper()
            if up == 'MACRO' and not level:
                in_macro = True
            if up == 'ENDM':
                in_macro = False
            if in_macro:
                continue
            if up in ('ASSERT', 'INCLUDE', 'DUP', 'EDUP', 'IF', 'ELSE', 'ENDIF', 'ORG', 'PAGE', 'SLOT', 'MACRO', 'ENDM',
                      'DISP', 'ENT', 'DISPLAY'):
                if up == 'ORG':
                    pend = []
                continue
            if up in ('DB', 'DW', 'DS', 'INCBIN', 'ALIGN'):
                self.items.append(('data', up, split_args(rest), pend, fn, scope))
                pend = []
                continue
            if op in MACROS:
                if level:
                    self.errors.append("macro %s inside another expansion in %s" % (op, fn))
                skip = True
                args = split_args(rest)
                if op in ('BANK', 'PAGEIN'):
                    if op == 'BANK':
                        self.push('nop', [], pend, fn, scope, text)
                        pend = []
                    continue
                self.push(op, args, pend, fn, scope, text)
                pend = []
                continue
            if re.fullmatch(r"[A-Z][A-Z0-9]+", op) and op.lower() not in OPS:
                continue                       # another macro: its expansion follows
            self.push(op.lower(), split_args(rest), pend, fn, scope, text)
            pend = []
            for j, a in enumerate(self.items[-1].args):
                if re.fullmatch(r"\d+[FB]", a):
                    tmp_uses.append((len(self.items) - 1, j, a))
        for pos, j, a in tmp_uses:
            n, d = a[:-1], a[-1]
            c = [t for lab, p, t in tmp_defs if lab == n and (p > pos if d == 'F' else p <= pos)]
            self.items[pos].args[j] = c[0] if d == 'F' else c[-1]
            self.defined[self.items[pos].args[j]] = 'tmp'

    def push(self, op, args, labels, fn, scope, text):
        i = Ins()
        i.op, i.args, i.labels, i.file, i.text, i.mod = op, [a for a in args], labels, fn, text.strip(), scope
        i.bank = self.modules[fn][0]
        i.ext = None
        self.items.append(i)

    # ---- names
    def resolver(self, scope):
        def f(n):
            if n[0] == '.':
                c = scope + n
                if c in self.sym or c in self.defined:
                    return c
                raise KeyError("local label %s in %s" % (n, scope))
            if n in self.sym or n in self.defined or n.startswith('tmp_') or n in self.natives:
                return n
            c = scope + '.' + n
            if c in self.sym:
                return c
            raise KeyError("unknown symbol %s (in %s)" % (n, scope))
        return f

    def expr(self, text, scope):
        e = Expr(text, self.resolver(scope))
        return e.out, e.names


# ------------------------------------------------------------------------------------------------ flag effects
#      op: (uses C, defines C as, defines Z)      C kinds: 'n' as Z80, 's' inverted (subtraction), '0'/'1' free constants
OPS = {'ld': 0, 'push': 0, 'pop': 0, 'ex': 0, 'exx': 0, 'ldi': 0, 'ldir': 0, 'add': 1, 'adc': 1, 'sub': 1, 'sbc': 1, 'cp': 1,
       'and': 1, 'or': 1, 'xor': 1, 'inc': 1, 'dec': 1, 'neg': 1, 'cpl': 0, 'rla': 1, 'rra': 1, 'rlca': 1, 'rrca': 1, 'rl': 1,
       'rr': 1, 'rlc': 1, 'rrc': 1, 'sla': 1, 'sra': 1, 'srl': 1, 'bit': 1, 'set': 0, 'res': 0, 'scf': 1, 'ccf': 1, 'jp': 0,
       'jr': 0, 'djnz': 0, 'call': 0, 'ret': 0, 'nop': 0, 'halt': 0, 'di': 0, 'ei': 0}


def effects(i):
    """-> (uses C, C kind defined or None, defines Z, uses Z/S as list of 'z','s')"""
    op, a = i.op, i.args
    r16 = a and a[0].lower() in ('hl', 'ix', 'iy', 'bc', 'de', 'sp')
    if op in ('add',):
        return (False, 'n', not r16, [])
    if op == 'adc':
        return (True, 'n', True, [])
    if op in ('sub', 'cp'):
        return (False, 's', True, [])
    if op == 'neg':
        return (False, 's', True, [])
    if op == 'sbc':
        return (True, 's', True, [])
    if op in ('and', 'or', 'xor'):
        return (False, '0', True, [])
    if op in ('inc', 'dec'):
        return (False, None, a[0].lower() not in REG16, [])
    if op in ('rla', 'rra'):
        return (True, 'n', False, [])
    if op in ('rlca', 'rrca'):
        return (False, 'n', False, [])
    if op in ('rl', 'rr'):
        return (True, 'n', True, [])
    if op in ('sla', 'sra', 'srl', 'rlc', 'rrc'):
        return (False, 'n', True, [])
    if op == 'bit':
        return (False, None, True, [])
    if op == 'scf':
        return (False, '1', False, [])
    if op == 'ccf':
        return (True, 'f', False, [])
    if op in ('jp', 'jr', 'call', 'ret') and a and a[0].lower() in CONDS:
        c = a[0].lower()
        if c in ('c', 'nc'):
            return (True, None, False, [])
        return (False, None, False, ['z' if c in ('z', 'nz') else 's'])
    if op in ('MUL16', 'MULP', 'MULN', 'MUL7', 'LIGHT', 'SCALEP', 'SCALEN', 'HIBYTE', 'CROSS'):
        return (False, 'n', True, [])
    return (False, None, False, [])


def a_effect(i):
    """-> (uses A, defines A)"""
    op, a = i.op, [x.lower() for x in i.args]
    if op == 'ld':
        return (a[1] == 'a', a[0] == 'a')
    if op in ('add', 'adc', 'sbc'):
        if a[0] == 'a':
            if op == 'sbc' and a[1] == 'a':
                return (False, True)
            return (True, True)
        return (False, False)
    if op == 'cp':
        return (True, False)
    if op == 'xor' and a[0] == 'a':
        return (False, True)
    if op in ('sub', 'and', 'or', 'xor', 'neg', 'cpl', 'rla', 'rra', 'rlca', 'rrca'):
        return (True, True)
    if op in ('inc', 'dec', 'sla', 'sra', 'srl', 'rl', 'rr') and a[0] == 'a':
        return (True, True)
    if op in ('set', 'res', 'bit') and a[1] == 'a':
        return (True, op != 'bit')
    if op == 'push':
        return (a[0] == 'af', False)
    if op == 'pop':
        return (False, a[0] == 'af')
    if op == 'ex' and a[0] == 'af':
        return (True, True)
    if op in ('MUL16', 'MULP', 'MULN', 'SHR', 'SHL'):
        return (True, True)
    if op == 'MUL7':
        return (True, True)
    if op in ('LIGHT', 'SCALEP', 'SCALEN', 'HIBYTE', 'CROSS'):
        return (False, True)
    return (False, False)


class Translator:
    def __init__(self, prog):
        self.p = prog
        self.ins = [i for i in prog.items if isinstance(i, Ins)]
        self.fuse()
        self.ins = [i for i in prog.items if isinstance(i, Ins)]
        for k, i in enumerate(self.ins):
            i.idx = k
        self.label_at = {}
        order = [x for x in prog.items]
        k = 0
        for x in order:
            if isinstance(x, Ins):
                for l in x.labels:
                    self.label_at[l] = k
                k += 1
        self.imm_vars = {}
        self.find_modified()
        self.exx_state()
        self.graph()
        self.flags()
        self.a_live()
        self.stubs = {}
        self.emit_all()

    # ---- idioms that are one operation here
    def fuse(self):
        out, src, k = [], self.p.items, 0

        def isop(n, op, *args):
            if n >= len(src) or not isinstance(src[n], Ins) or src[n].labels:
                return False
            return src[n].op == op and [x.lower() for x in src[n].args] == list(args)
        while k < len(src):
            x = src[k]
            if isinstance(x, Ins) and x.op == 'MUL16':
                if isop(k + 1, 'ex', 'de', 'hl') and isop(k + 2, 'or', 'a') and isop(k + 3, 'sbc', 'hl', 'de'):
                    x.op = 'MULP'
                    out.append(x)
                    k += 4
                    continue
                if isop(k + 1, 'or', 'a') and isop(k + 2, 'sbc', 'hl', 'de'):
                    x.op = 'MULN'
                    out.append(x)
                    k += 3
                    continue
            if isinstance(x, Ins) and x.op in ('rrca', 'rlca'):
                n = 1
                while isop(k + n, x.op):
                    n += 1
                y = src[k + n] if k + n < len(src) else None
                if isinstance(y, Ins) and y.op == 'and' and not y.labels and re.fullmatch(r"#?[0-9A-Fa-f]+", y.args[0]):
                    s = y.args[0]
                    mask = int(s[1:], 16) if s[0] == '#' else int(s) if s.isdigit() else None
                    full = (255 >> n) if x.op == 'rrca' else (255 << n) & 255
                    if mask is not None and mask & ~full == 0:
                        x.op = 'SHR' if x.op == 'rrca' else 'SHL'
                        x.args = [str(n)]
                        out.append(x)
                        out.append(y)
                        k += n + 1
                        continue
            out.append(x)
            k += 1
        self.p.items = out

    # ---- operands that the program changes
    def find_modified(self):
        for i in self.ins:
            for a in i.args:
                for m in re.finditer(r"([.\w]+)\s*\+\s*([12])\b", a):
                    if m[1][0].isdigit() or m[1].lower() in REG16:
                        continue
                    try:
                        n = self.p.resolver(i.mod)(m[1])
                    except KeyError:
                        continue
                    if n in self.label_at:
                        t = self.ins[self.label_at[n]]
                        if t.op in ('ld', 'add', 'adc', 'sub', 'sbc', 'cp', 'and', 'or', 'xor', 'jp', 'call'):
                            self.imm_vars[n] = t
        for n, t in self.imm_vars.items():
            t.target = n

    def is_mod(self, i):
        try:
            return i.target if i.target in self.imm_vars else None
        except AttributeError:
            return None

    # ---- which register set is in use (exx is static in this program)
    def exx_state(self):
        st = 0
        for i in self.ins:
            i.alt = st
            if i.op == 'exx':
                st ^= 1
            if i.op == 'ret' and not i.args:
                st = 0
        want = {}
        for i in self.ins:                     # jumps must agree
            if i.op in ('jr', 'jp', 'djnz') and i.args:
                l = i.args[-1]
                try:
                    n = self.p.resolver(i.mod)(l)
                except (KeyError, SyntaxError, TypeError):
                    continue
                if n in self.label_at and self.ins[self.label_at[n]].alt != i.alt:
                    self.p.errors.append("exx mismatch: %s -> %s in %s" % (i.text, n, i.file))

    # ---- control flow, over calls and returns as well
    def graph(self):
        n = len(self.ins)
        self.follow = {}
        k = 0
        prev = None
        last_real = {}
        items = self.p.items
        nxt = [None] * n
        k = 0
        idx = -1
        for x in items:
            if isinstance(x, Ins):
                if prev is not None:
                    nxt[prev] = x.idx
                prev = x.idx
            else:
                prev = None
        self.nxt = nxt
        self.succ = [[] for _ in range(n)]
        self.calls = collections.defaultdict(list)      # entry -> return sites
        self.unknown_calls = []
        for i in self.ins:
            i.target = getattr(i, 'target', None) if hasattr(i, 'target') else None
            i.ext = None
            if i.op in ('jr', 'jp', 'djnz', 'call'):
                l = i.args[-1]
                if l.startswith('('):
                    i.ext = 'indirect'
                    continue
                if i.op == 'call' and self.is_mod(i):
                    i.ext = 'modified'
                    continue
                name = self.p.resolver(i.mod)(l) if not l.startswith('$') else None
                if name is None:
                    raise SyntaxError("relative jump " + i.text)
                if name in self.label_at:
                    i.succ = self.label_at[name]
                else:
                    if name not in self.p.natives:
                        self.p.errors.append("no code for %s (%s: %s)" % (name, i.file, i.text))
                    i.ext = name
        for i in self.ins:
            k = i.idx
            cond = i.args and i.args[0].lower() in CONDS and i.op in ('jr', 'jp', 'call', 'ret')
            if i.op in ('jr', 'jp'):
                if i.ext is None:
                    self.succ[k].append(i.succ)
                if cond and nxt[k] is not None:
                    self.succ[k].append(nxt[k])
            elif i.op == 'djnz':
                self.succ[k] += [i.succ, nxt[k]]
            elif i.op == 'call':
                if i.ext is None:
                    self.succ[k].append(i.succ)
                    self.calls[i.succ].append(nxt[k])
                    if cond:
                        self.succ[k].append(nxt[k])
                else:
                    self.succ[k].append(nxt[k])
            elif i.op == 'ret':
                if cond:
                    self.succ[k].append(nxt[k])
            elif nxt[k] is not None:
                self.succ[k].append(nxt[k])
            else:
                self.p.errors.append("runs into data: %s %s" % (i.file, i.text))
        # returns
        self.rets_of = {}
        self.ret_external = set()
        entries = set(self.calls)
        for r in self.p.roots | self.p.returns_carry:
            if r in self.label_at:
                entries.add(self.label_at[r])
        for e in entries:
            seen, todo, rets = set(), [e], []
            while todo:
                k = todo.pop()
                if k in seen or k is None:
                    continue
                seen.add(k)
                i = self.ins[k]
                if i.op == 'ret':
                    rets.append(k)
                if i.op == 'call':
                    todo.append(nxt[k])
                elif i.op in ('jr', 'jp', 'djnz') and i.ext is not None:
                    rets.append(k)                      # tail call of native code
                    if nxt[k] is not None and i.args[0].lower() in CONDS:
                        todo.append(nxt[k])
                else:
                    for s in self.succ[k]:
                        todo.append(s)
            self.rets_of[e] = rets
        self.intra = [list(s) for s in self.succ]
        for i in self.ins:
            if i.op == 'call' and i.ext is None:
                self.intra[i.idx] = [nxt[i.idx]]
        for e, rets in self.rets_of.items():
            for r in rets:
                for s in self.calls.get(e, []):
                    if s is not None and s not in self.succ[r]:
                        self.succ[r].append(s)
            for l in self.ins[e].labels:
                if l in self.p.returns_carry:
                    self.ret_external |= set(rets)
        self.pred = [[] for _ in range(n)]
        for k in range(n):
            for s in self.succ[k]:
                self.pred[s].append(k)

    # ---- webs of the carry; liveness of carry and zero/sign
    def flags(self):
        n = len(self.ins)
        eff = [effects(i) for i in self.ins]
        self.eff = eff
        pushaf = [i.op == 'push' and i.args[0].lower() == 'af' for i in self.ins]
        popaf = [i.op == 'pop' and i.args[0].lower() == 'af' for i in self.ins]
        extc = [i.op in ('call', 'jp', 'jr') and i.ext is not None for i in self.ins]

        def live(use, deff):
            liv = [False] * n                  # live before k
            work = [k for k in range(n) if use(k)]
            for k in work:
                liv[k] = True
            while work:
                k = work.pop()
                for q in self.pred[k]:
                    if not liv[q] and not deff(q):
                        liv[q] = True
                        work.append(q)
            return liv
        self.use_c = lambda k: eff[k][0] or (k in self.ret_external and not extc[k])
        cond = [i.args and i.args[0].lower() in CONDS for i in self.ins]
        defc = lambda k: eff[k][1] is not None or popaf[k] or (extc[k] and not cond[k])
        defz = lambda k: eff[k][2] or popaf[k] or (extc[k] and not cond[k])
        # pop af gives flags that somebody wants: then all push af of that routine keep them
        lc = live(self.use_c, defc)
        lz = live(lambda k: bool(eff[k][3]), defz)
        out = lambda l, k: any(l[s] for s in self.succ[k])
        self.full_af = set()
        for k in range(n):
            if popaf[k] and (out(lc, k) or out(lz, k)):
                self.full_af.add(self.ins[k].mod)
        full = lambda k: self.ins[k].mod in self.full_af
        self.use_c = lambda k, u=self.use_c: u(k) or (pushaf[k] and full(k))
        lc = live(self.use_c, defc)
        lz = live(lambda k: bool(eff[k][3]) or (pushaf[k] and full(k)), defz)
        self.c_out = [out(lc, k) for k in range(n)]
        self.z_out = [out(lz, k) for k in range(n)]
        ls = live(lambda k: 's' in eff[k][3], defz)
        self.s_out = [out(ls, k) for k in range(n)]
        # reaching definitions of the carry
        defs = [k for k in range(n) if defc(k) and self.c_out[k]]
        parent = {}

        def find(x):
            while parent.setdefault(x, x) != x:
                parent[x] = parent[parent[x]]
                x = parent[x]
            return x
        self.web_at_use = {}
        reach = [0] * n
        bit = {d: 1 << j for j, d in enumerate(defs)}
        work = collections.deque()
        for d in defs:
            for s in self.succ[d]:
                if reach[s] | bit[d] != reach[s]:
                    reach[s] |= bit[d]
                    work.append(s)
        while work:
            k = work.popleft()
            if defc(k) or not self.c_out[k]:
                continue
            for s in self.succ[k]:
                r = reach[s] | reach[k]
                if r != reach[s]:
                    reach[s] = r
                    work.append(s)
        for k in range(n):
            if self.use_c(k):
                first = None
                r = reach[k]
                j = 0
                while r:
                    if r & 1:
                        if first is None:
                            first = ('d', defs[j])
                        else:
                            parent[find(('d', defs[j]))] = find(first)
                    r >>= 1
                    j += 1
                if first is None:
                    self.p.errors.append("carry from nowhere: %s %s (%s)" % (self.ins[k].file, self.ins[k].text, self.ins[k].mod))
                    first = ('d', -1 - k)
                    find(first)
                self.web_at_use[k] = first
        kinds, usekinds = collections.defaultdict(set), collections.defaultdict(set)
        for d in defs:
            w = find(('d', d))
            if extc[d] or popaf[d]:
                kinds[w].add('x')
            else:
                kinds[w].add(eff[d][1])
        for k, w in self.web_at_use.items():
            w = find(w)
            if pushaf[k] or k in self.ret_external:
                kinds[w].add('x')
            usekinds[w].add('s' if self.ins[k].op == 'sbc' else 'n')
        self.pol = {}
        for w in {find(('d', d)) for d in defs} | {find(w) for w in self.web_at_use.values()}:
            kk = kinds[w]
            if 'x' in kk or 'n' in kk:
                self.pol[w] = 'n'
            elif 's' in kk:
                self.pol[w] = 'i'
            else:
                self.pol[w] = 'i' if usekinds[w] == {'s'} else 'n'
        for i in self.ins:
            k = i.idx
            i.polout = self.pol.get(find(('d', k))) if defc(k) and self.c_out[k] else None
            i.polin = self.pol[find(self.web_at_use[k])] if k in self.web_at_use else None

    def a_live(self):
        n = len(self.ins)
        ae = [a_effect(i) for i in self.ins]
        use = [ae[k][0] or (self.ins[k].ext is not None) or
               (self.ins[k].op == 'ret' and not self.succ[k]) for k in range(n)]
        liv = [False] * n
        work = [k for k in range(n) if use[k]]
        for k in work:
            liv[k] = True
        ext = [self.ins[k].op == 'call' and self.ins[k].ext is not None and len(self.ins[k].args) == 1 for k in range(n)]
        while work:
            k = work.pop()
            for q in self.pred[k]:
                if not liv[q] and not ae[q][1] and not ext[q]:
                    liv[q] = True
                    work.append(q)
        self.a_after = [any(liv[s] for s in self.succ[k]) for k in range(n)]

    # -------------------------------------------------------------------------------------------- code
    def reg(self, i, r):
        """zero page name of a register"""
        pre = self.p.modules[i.file][1]
        r = r.lower()
        if r in ('b', 'c', 'd', 'e', 'h', 'l') and i.alt:
            return pre + 'r' + r.upper() + '2'
        return pre + 'r' + r.upper()

    def pair(self, i, r):
        r = r.lower()
        if r in ('ix', 'iy'):
            return self.reg(i, r + 'l'), self.reg(i, r + 'h')
        return self.reg(i, r[1]), self.reg(i, r[0])

    def emit_all(self):
        n = len(self.ins)
        self.zneed = [False] * n               # this definition has to store ZF
        # Y: constants known at the start of each instruction, forward to a fixed point
        TOP = '?'
        yin = [TOP] * n
        entry = set(self.calls) | {self.label_at[r] for r in self.p.roots if r in self.label_at}
        addr_taken = set()
        for i in self.ins:
            if i.op == 'ld':
                for a in i.args:
                    if re.fullmatch(r"[.\w]+", a) and a.lower() not in REG8 | REG16:
                        try:
                            nme = self.p.resolver(i.mod)(a)
                        except KeyError:
                            continue
                        if nme in self.label_at:
                            addr_taken.add(self.label_at[nme])
        for x in self.p.items:
            if not isinstance(x, Ins) and x[1] == 'DW':
                for a in x[2]:
                    for m in re.finditer(r"[.\w]+", a):
                        try:
                            nme = self.p.resolver(x[5])(m[0])
                        except KeyError:
                            continue
                        if nme in self.label_at:
                            addr_taken.add(self.label_at[nme])
        self.addr_taken = addr_taken
        starts = entry | addr_taken | {k for k in range(n) if not self.pred[k]}
        for k in starts:
            yin[k] = None
        work = collections.deque(starts)
        # everything must be reached at least once
        self.yin = yin
        inq = set(work)
        while work:
            k = work.popleft()
            inq.discard(k)
            i = self.ins[k]
            self.y = yin[k]
            self.gen(i)
            yo = self.y
            for s in self.intra[k]:
                if s is None:
                    continue
                new = yo if yin[s] == TOP else (yin[s] if yin[s] == yo else None)
                if new != yin[s]:
                    yin[s] = new
                    if s not in inq:
                        inq.add(s)
                        work.append(s)
        for k in range(n):
            if yin[k] == TOP:
                yin[k] = None
        # validity of the 6502's N/Z
        for rnd in range(4):
            nzk = []
            for i in self.ins:
                self.y = yin[i.idx]
                self.restore = False
                self.gen(i)
                nzk.append(self.nz)
            valid = [True] * n
            for k in starts:
                valid[k] = False if not self.calls.get(k) else valid[k]
            changed = True
            order = range(n)
            work = collections.deque(range(n))
            while work:
                k = work.popleft()
                v = valid[k]
                if nzk[k] == 'junk':
                    v = False
                elif nzk[k] == 'val':
                    v = True
                if self.eff[k][3]:
                    v = True                   # restored for the use
                if not v:
                    for s in self.succ[k]:
                        if valid[s]:
                            valid[s] = False
                            work.append(s)
            self.valid = valid
            # uses that need ZF -> all definitions that reach them store it
            need = [False] * n
            work = []
            for k in range(n):
                i = self.ins[k]
                u = self.eff[k][3] or (i.op == 'push' and i.args[0].lower() == 'af' and i.mod in self.full_af)
                if u and not valid[k]:
                    work.append(k)
            seen = set(work)
            while work:
                k = work.pop()
                for q in self.pred[k]:
                    if self.eff[q][2] or (self.ins[q].ext is not None):
                        need[q] = True
                        if not self.eff[q][2] and len(self.ins[q].args) == 2 and q not in seen:
                            seen.add(q)
                            work.append(q)
                    elif q not in seen:
                        seen.add(q)
                        work.append(q)
            if need == self.zneed:
                break
            self.zneed = need
        for i in self.ins:
            self.y = yin[i.idx]
            self.gen(i)
            i.code = self.out

    # ---- small emitters
    def o(self, *lines):
        self.out += lines

    def sety(self, d):
        """Y := constant (text)"""
        if self.y != d:
            self.o("ldy #%s" % d)
            self.y = d
            return True
        return False

    def lab(self, i, l):
        name = self.p.resolver(i.mod)(l)
        return self.far(i, name)

    def bank_of(self, name):
        if name in self.p.defined and self.p.defined[name] != 'tmp':
            return self.p.modules[self.p.defined[name]][0]
        return self.p.natives.get(name, 'main')

    def far(self, i, name):
        """label to jump to from here: a stub when it lies in another bank"""
        if name.startswith('tmp_'):
            return name
        b = self.bank_of(name)
        if b == 'main' or b == i.bank:
            return mads(name)
        self.stubs[name] = b
        return "x_" + mads(name)

    def data_expr(self, i, text):
        """an expression as MADS text; checks that data of other banks is not touched"""
        for m in re.finditer(r"([.\w]+)\s*\+\s*([12])\b", text):
            try:
                n = self.p.resolver(i.mod)(m[1])
            except (KeyError, IndexError):
                continue
            if n in self.imm_vars:
                v = mads(n) + "__imm"
                return v if m[2] == '1' else v + "+1"
        out, names = self.p.expr(text, i.mod)
        for n in names:
            if n in self.p.defined and self.p.defined[n] != 'tmp':
                b = self.p.modules[self.p.defined[n]][0]
                if b == 'common' and i.bank in ('game1', 'game2'):
                    continue
                if b != 'main' and b != i.bank:
                    if n in self.label_at and out == mads(n):
                        self.stubs[n] = b
                        return "x_" + mads(n)
                    self.p.errors.append("%s (%s) uses %s in bank %s" % (i.file, i.text, n, b))
        return out

    def src8(self, i, a):
        """operand text of an 8 bit source; may set Y"""
        al = a.lower()
        if al in REG8:
            return self.reg(i, al)
        if al in ('(hl)', '(bc)', '(de)'):
            self.sety('0')
            return "(%s),y" % self.pair(i, al[1:3])[0]
        m = re.fullmatch(r"\((ix|iy)\s*([+-].*)?\)", al)
        if m:
            m = re.fullmatch(r"\((..)\s*([+-].*)?\)", a)
            d = self.data_expr(i, "0" + m[2]) if m[2] else '0'
            d = {'[0+0]': '0'}.get(d, d)
            self.sety(d)
            return "(%s),y" % self.pair(i, al[1:3])[0]
        if a[0] == '(' and a[-1] == ')' and self.closes(a):
            return self.data_expr(i, a[1:-1])
        v = self.is_mod(i)
        if v:
            return mads(v) + "__imm"
        e = self.data_expr(i, a)
        return "#<%s" % e

    @staticmethod
    def closes(a):
        d = 0
        for k, ch in enumerate(a):
            d += (ch == '(') - (ch == ')')
            if d == 0:
                return k == len(a) - 1

    def carry_in(self, i, want):
        """6502 carry as wanted ('n' or 'i') for an instruction that uses it"""
        if i.polin != want:
            self.o("jsr flip_carry")               # (changes nothing but the carry)

    def carry_const(self, i, value):
        if i.polout:
            self.o("sec" if (value == 1) == (i.polout == 'n') else "clc")

    def carry_out(self, i, kind):
        """after an operation that leaves the carry as kind"""
        if i.polout and i.polout != kind:
            self.o("jsr flip_carry")

    def zstore(self, i, what='sta'):
        if self.zneed[i.idx]:
            self.o("%s %sZF" % (what, self.p.modules[i.file][1]))

    def gen(self, i):
        self.out, self.nz, self.akeep = [], 'keep', False
        live = self.a_after[i.idx]
        op, a = i.op, i.args
        al = [x.lower() for x in a]
        k = i.idx
        R = lambda r: self.reg(i, r)
        pre = self.p.modules[i.file][1]
        tA = pre + 'tA'

        def saved(fn, use_x=False):
            """runs fn, which needs A; keeps the Z80's A when somebody wants it"""
            if live:
                self.o("sta " + tA if use_x else "tax")
            fn()
            if live:
                self.o("lda " + tA if use_x else "txa")
            self.nz = 'junk'

        if op == 'nop' or op in ('di', 'ei'):
            return
        if op == 'halt':
            self.o("jsr wait_frame")
            self.nz, self.y = 'junk', None
            return
        # ------------------------------------------------ loads
        if op == 'ld':
            d, s = al
            if d == 'a':
                self.o("lda " + self.src8(i, a[1]))
                self.nz = 'junk'
                return
            if s == 'a':
                n = len(self.out)
                t = self.src8(i, a[0])
                self.nz = 'junk' if len(self.out) > n else 'keep'
                self.o("sta " + t)
                return
            if d in REG16:
                if d == 'sp':
                    self.o("jsr reset_stack")
                    self.nz, self.y = 'junk', None
                    return
                lo, hi = self.pair(i, d)
                if a[1][0] == '(' and self.closes(a[1]):
                    e = self.data_expr(i, a[1][1:-1])
                    self.o("ldx " + e, "stx " + lo, "ldx " + plus1(e), "stx " + hi)
                else:
                    v = self.is_mod(i)
                    if v:
                        e = mads(v) + "__imm"
                        self.o("ldx " + e, "stx " + lo, "ldx " + plus1(e), "stx " + hi)
                    else:
                        e = self.data_expr(i, a[1])
                        if e == '0':
                            self.o("ldx #0", "stx " + lo, "stx " + hi)
                        else:
                            self.o("ldx #<%s" % e, "stx " + lo, "ldx #>%s" % e, "stx " + hi)
                self.nz = 'junk'
                return
            if s in REG16:
                lo, hi = self.pair(i, s)
                e = self.data_expr(i, a[0][1:-1])
                self.o("ldx " + lo, "stx " + e, "ldx " + hi, "stx " + plus1(e))
                self.nz = 'junk'
                return
            if d in REG8:
                if s in REG8:
                    if d != s:
                        self.o("ldx " + R(s), "stx " + R(d))
                        self.nz = 'junk'
                    return
                if s[0] != '(' or (not s.startswith('(hl') and not s.startswith('(i') and not s.startswith('(b')
                                   and not s.startswith('(d')):
                    self.o("ldx " + self.src8(i, a[1]), "stx " + R(d))
                    self.nz = 'junk'
                    return
                saved(lambda: self.o("lda " + self.src8(i, a[1]), "sta " + R(d)))
                # (src8 must run first: it may set Y)
                self.fix_order()
                return
            # memory := register or constant
            def st():
                src = self.src8(i, a[1]) if s not in REG8 else R(s)
                self.o("lda " + src)
                t = self.src8(i, a[0])
                self.o("sta " + t)
            saved(st)
            return
        # ------------------------------------------------ stack
        if op == 'push':
            r = al[0]
            if r == 'af':
                if i.mod in self.full_af:
                    if not self.valid_nz(k):
                        self.o("ldx %sZF" % pre)
                    self.o("php", "pha")
                else:
                    self.o("pha", "pha")
                return
            lo, hi = self.pair(i, r)
            saved(lambda: self.o("lda " + hi, "pha", "lda " + lo, "pha"))
            return
        if op == 'pop':
            r = al[0]
            if r == 'af':
                if i.mod in self.full_af:
                    # stack: A on top, flags below
                    self.o("pla", "sta " + tA, "pla", "tax", "lda " + tA, "sta " + tA, "txa", "pha", "lda " + tA, "plp")
                    self.nz = 'val'
                    if self.zneed[k]:
                        self.p.errors.append("pop af with flags needed later: " + i.mod)
                else:
                    self.o("pla", "pla")
                    self.nz = 'junk'
                return
            lo, hi = self.pair(i, r)
            saved(lambda: self.o("pla", "sta " + lo, "pla", "sta " + hi))
            return
        if op == 'ex':
            if al[0] == 'af':
                self.o("ldx %srA2" % pre, "sta %srA2" % pre, "txa")
                self.nz = 'junk'
                return
            assert al == ['de', 'hl'], i.text
            for x, y in zip(self.pair(i, 'de'), self.pair(i, 'hl')):
                self.o("ldx " + x, "ldy " + y, "stx " + y, "sty " + x)
            self.y, self.nz = None, 'junk'
            return
        if op == 'exx':
            return
        if op in ('ldi', 'ldir'):
            if self.c_out[k]:
                self.o("php")
            self.o("jsr z_" + op)
            if self.c_out[k]:
                self.o("plp")
            if pre:
                self.p.errors.append("ldir in " + i.file)
            self.nz, self.y = 'junk', None
            return
        # ------------------------------------------------ 16 bit arithmetic
        if op in ('add', 'adc', 'sbc') and al[0] in REG16:
            dl, dh = self.pair(i, al[0])
            sl, sh = self.pair(i, al[1])
            ins = 'sbc' if op == 'sbc' else 'adc'
            if op == 'add':
                pass
            if op == 'add' and dl == sl:                 # HL + HL: a shift, A is not touched
                self.o("asl " + dl, "rol " + dh)
                self.nz = 'junk'
                if self.c_flip(i, 'n'):
                    self.o("jsr flip_carry")
                return
            def arith():
                if op == 'add':
                    self.o("clc")
                else:
                    want = 'i' if op == 'sbc' else 'n'
                    if i.polin != want:
                        self.o("jsr flip_carry")
                self.o("lda " + dl, "%s %s" % (ins, sl), "sta " + dl, "lda " + dh, "%s %s" % (ins, sh), "sta " + dh)
                if op != 'add' and self.z_out[k]:
                    # sign from the high byte, zero from both
                    if self.zneed[k] or live or self.c_flip(i, 's' if op == 'sbc' else 'n'):
                        if self.s_out[k]:
                            self.o("bne *+8", "lda " + dl, "beq *+4", "lda #1")
                        else:
                            self.o("ora " + dl)
                        self.o("sta %sZF" % pre)
                    elif self.s_out[k]:
                        self.o("bne *+8", "lda " + dl, "beq *+4", "lda #1")
                    else:
                        self.o("ora " + dl)
            saved(arith, use_x=False)
            if op != 'add' and self.z_out[k]:
                if not live and not self.c_flip(i, 's' if op == 'sbc' else 'n'):
                    self.nz = 'val'
                else:
                    self.o("ldx %sZF" % pre)
                    self.nz = 'val'
            if self.c_flip(i, 's' if op == 'sbc' else 'n'):
                self.o("jsr flip_carry")
            return
        if op in ('inc', 'dec') and al[0] in REG16:
            lo, hi = self.pair(i, al[0])
            if op == 'inc':
                self.o("inc " + lo, "bne *+4", "inc " + hi)
            else:
                self.o("ldx " + lo, "bne *+4", "dec " + hi, "dec " + lo)
            self.nz = 'junk'
            return
        # ------------------------------------------------ 8 bit arithmetic with A
        if op in ('add', 'adc', 'sub', 'sbc', 'cp', 'and', 'or', 'xor'):
            s = a[-1]
            if op == 'sbc' and al == ['a', 'a']:       # A := carry ? 255 : 0
                if i.polin == 'n':
                    self.o("lda #0", "adc #$FF", "eor #$FF")       # C=1 -> 0 -> FF ; C=0 -> FF -> 0
                else:
                    self.o("lda #0", "sbc #0")                      # borrow -> FF
                # the 6502's carry still is what it was before
                if i.polout and i.polout != i.polin:
                    self.o("jsr flip_carry")
                self.nz = 'val'
                self.zstore(i)
                return
            if op in ('and', 'or') and s.lower() == 'a':
                if self.z_out[k]:
                    self.o("tax")
                    self.nz = 'val'
                    self.zstore(i)
                self.carry_const(i, 0)
                return
            if op == 'xor' and s.lower() == 'a':
                self.o("lda #0")
                self.nz = 'val'
                self.zstore(i)
                self.carry_const(i, 0)
                return
            if op == 'sub' and s.lower() == 'a':
                raise SyntaxError(i.text)
            if s.lower() == 'a':
                if op == 'add':
                    self.o("asl @")
                    self.nz = 'val'
                    self.zstore(i)
                    self.carry_out(i, 'n')
                    return
                raise SyntaxError(i.text)
            t = self.src8(i, s)
            if op == 'add':
                self.o("clc", "adc " + t)
            elif op == 'adc':
                self.akeep = True
                self.carry_in(i, 'n')
                self.o("adc " + t)
            elif op == 'sub':
                self.o("sec", "sbc " + t)
            elif op == 'sbc':
                self.akeep = True
                self.carry_in(i, 'i')
                self.o("sbc " + t)
            elif op == 'cp':
                if self.zneed[k]:
                    self.o("sta " + tA, "sec", "sbc " + t, "sta %sZF" % pre, "lda " + tA)
                    self.carry_out(i, 'i')
                    self.nz = 'junk'
                    return
                self.o("cmp " + t)
                self.nz = 'val'
                if i.polout and i.polout != 'i':
                    self.o("jsr flip_carry")
                return
            else:
                self.o({'and': 'and ', 'or': 'ora ', 'xor': 'eor '}[op] + t)
                self.nz = 'val'
                self.zstore(i)
                self.carry_const(i, 0)
                return
            self.nz = 'val'
            self.zstore(i)
            self.carry_out(i, 'i' if op in ('sub', 'sbc') else 'n')
            return
        if op == 'neg':
            self.o("eor #$FF", "clc", "adc #1")
            self.nz = 'val'
            self.zstore(i)
            self.carry_out(i, 'i')
            return
        if op == 'cpl':
            self.o("eor #$FF")
            self.nz = 'junk'
            return
        if op == 'SHR':
            self.o(*["lsr @"] * int(a[0]))
            self.nz = 'junk'
            return
        if op == 'SHL':
            self.o(*["asl @"] * int(a[0]))
            self.nz = 'junk'
            return
        if op in ('scf',):
            self.carry_const(i, 1)
            return
        if op == 'ccf':
            if i.polout and i.polout == i.polin:
                self.o("jsr flip_carry")
            return
        if op in ('inc', 'dec'):
            r = al[0]
            if r == 'a':
                if self.c_out[k]:
                    self.o("tax", "inx" if op == 'inc' else "dex", "txa")
                else:
                    self.o("clc", "adc #1") if op == 'inc' else self.o("sec", "sbc #1")
                self.nz = 'val'
                self.zstore(i)
                return
            if r in REG8:
                self.o("%s %s" % (op, R(r)))
                self.nz = 'val'
                if self.zneed[k]:
                    self.o("ldx " + R(r), "stx %sZF" % pre)
                return
            t = None
            def mem():
                nonlocal t
                t = self.src8(i, a[0])
                self.o("lda " + t)
                if self.c_out[k]:
                    self.o("php")
                self.o(*(["clc", "adc #1"] if op == 'inc' else ["sec", "sbc #1"]))
                self.o("sta " + t)
                if self.z_out[k]:
                    self.o("sta %sZF" % pre)
                if self.c_out[k]:
                    self.o("plp")
            saved(mem)
            if self.z_out[k]:
                if live or self.c_out[k]:
                    self.o("ldx %sZF" % pre)
                self.nz = 'val'
            return
        # ------------------------------------------------ shifts
        if op in ('rla', 'rra', 'rlca', 'rrca'):
            if op in ('rla', 'rra'):
                self.akeep = True
                self.carry_in(i, 'n')
                self.o("rol @" if op == 'rla' else "ror @")
            elif op == 'rlca':
                self.o("cmp #$80", "rol @")
            else:
                self.o("lsr @", "bcc *+4", "ora #$80")
            self.carry_out(i, 'n')
            self.nz = 'junk'
            return
        if op in ('rl', 'rr', 'sla', 'sra', 'srl', 'rrc', 'rlc'):
            r = al[0]
            if r == 'a':
                if op in ('rl', 'rr'):
                    self.akeep = True
                    self.carry_in(i, 'n')
                self.o(*{'rl': ["rol @"], 'rr': ["ror @"], 'sla': ["asl @"], 'srl': ["lsr @"], 'sra': ["cmp #$80", "ror @"]}[op])
                self.nz = 'val'
                self.zstore(i)
                self.carry_out(i, 'n')
                return
            if r in REG8:
                if op in ('rl', 'rr') and i.polin != 'n':
                    self.o("jsr flip_carry")
                z = R(r)
                self.o(*{'rl': ["rol " + z], 'rr': ["ror " + z], 'sla': ["asl " + z], 'srl': ["lsr " + z],
                         'sra': ["ldx " + z, "cpx #$80", "ror " + z],
                         'rrc': ["ldx " + z, "stx " + tA, "lsr " + tA, "ror " + z],
                         'rlc': ["ldx " + z, "stx " + tA, "asl " + tA, "rol " + z]}[op])
                self.nz = 'val'
                if self.zneed[k]:
                    self.o("ldx " + z, "stx %sZF" % pre)
                self.carry_out(i, 'n')
                return
            def mem():
                n = len(self.out)
                t = self.src8(i, a[0])
                if op in ('rl', 'rr') and i.polin != 'n':
                    self.o("jsr flip_carry")
                self.o("lda " + t)
                self.o(*{'rl': ["rol @"], 'rr': ["ror @"], 'sla': ["asl @"], 'srl': ["lsr @"], 'sra': ["cmp #$80", "ror @"]}[op])
                self.o("sta " + t)
            saved(mem)
            self.carry_out(i, 'n')
            if self.z_out[k]:
                self.p.errors.append("zero flag of a shift in memory: " + i.text)
            return
        if op == 'bit':
            n = int(self.sym_int(i, a[0]))
            m = "#%d" % (1 << n)
            if al[1] == 'a':
                self.o("sta " + tA, "lda " + m, "and " + tA)
                self.o("sta %sZF" % pre)
                self.o("lda " + tA) if live else None
                if live:
                    self.o("ldx %sZF" % pre)
                self.nz = 'val'
                return
            def tb():
                t = self.src8(i, a[1])
                self.o("lda " + t, "and " + m, "sta %sZF" % pre)
            saved(tb)
            if live:
                self.o("ldx %sZF" % pre)
            self.nz = 'val'
            return
        if op in ('set', 'res'):
            n = int(self.sym_int(i, a[0]))
            c = "ora #%d" % (1 << n) if op == 'set' else "and #%d" % (255 ^ (1 << n))
            if al[1] == 'a':
                self.o(c)
                self.nz = 'junk'
                return
            def sr():
                t = self.src8(i, a[1])
                self.o("lda " + t, c, "sta " + t)
            saved(sr)
            return
        # ------------------------------------------------ flow
        if op in ('jp', 'jr', 'call', 'ret'):
            cond = al[0] if al and al[0] in CONDS else None
            if op != 'ret':
                if i.ext == 'indirect':
                    self.o("jmp (%s)" % self.pair(i, al[-1][1:-1])[0])
                    self.y = None
                    return
                if i.ext == 'modified':
                    self.o("jsr call_" + mads(self.is_mod(i)))
                    self.y, self.nz = None, 'junk'
                    return
                t = self.lab(i, a[-1])
            if cond:
                if cond in ('z', 'nz', 'p', 'm'):
                    if not self.valid_nz(k):
                        self.o("ldx %sZF" % pre)
                    br = {'z': 'eq', 'nz': 'ne', 'p': 'pl', 'm': 'mi'}[cond]
                else:
                    if (cond == 'c') == (i.polin == 'n'):
                        br = 'cs'
                    else:
                        br = 'cc'
                inv = {'eq': 'ne', 'ne': 'eq', 'pl': 'mi', 'mi': 'pl', 'cs': 'cc', 'cc': 'cs'}[br]
                if op == 'ret':
                    if k in self.ret_external and i.polin == 'i':
                        self.p.errors.append("return with inverted carry: " + i.mod)
                    self.o("b%s *+3" % inv, "rts")
                elif op == 'call':
                    self.o("b%s *+5" % inv, "jsr " + t)
                    self.y, self.nz = None, 'keep'
                    if i.ext is not None:
                        self.nz = 'val' if False else 'junk'
                else:
                    self.o("j%s %s" % (br, t))
                return
            if op == 'ret':
                if (self.succ[k] and any(self.lz_in(s) for s in self.succ[k])) and not self.valid_nz(k):
                    self.o("ldx %sZF" % pre)
                    self.nz = 'val'
                self.o("rts")
            elif op == 'call':
                self.o("jsr " + t)
                self.y = None
                if i.ext is not None:
                    self.nz = 'val'
                    if self.zneed[k]:
                        self.o("jsr store_zf")
            else:
                self.o("jmp " + t)
            return
        if op == 'djnz':
            self.o("dec " + R('b'), "jne " + self.lab(i, a[0]))
            self.nz = 'junk'
            return
        # ------------------------------------------------ the macros of the original
        if op in ('MULP', 'MULN', 'MUL16'):
            if pre:
                self.p.errors.append("MUL16 in music")
            if i.alt:
                self.o("jsr z_%s_alt" % op.lower())
            else:
                self.o("jsr z_" + op.lower())
            self.nz, self.y = 'junk', None
            if self.c_out[k]:
                self.p.errors.append("carry of MUL16 used: " + i.mod)
            return
        if op == 'MUL7':
            self.o("jsr z_mul7_alt" if i.alt else "jsr z_mul7")
            self.nz, self.y = 'val', None
            self.zstore(i)
            return
        if op == 'HIBYTE':
            self.o("jsr z_hibyte", "sta " + self.data_expr(i, a[0]))
            self.nz, self.y = 'junk', None
            return
        if op in ('CROSS',):
            def load(x):
                x = x.strip()
                return self.src8(i, "(%s)" % x)
            # dest = (m1*m2 - m3*m4) / 64
            for x, r in ((a[3], 'mulA'), (a[4], 'mulB'), (a[1], 'mulC'), (a[2], 'mulD')):
                t = load(x)
                self.o("lda " + t, "sta " + r)
            self.o("jsr z_cross", "sta " + self.data_expr(i, a[0]))
            self.nz, self.y = 'junk', None
            return
        if op == 'LIGHT':
            for x, r in zip(a, ('mulA', 'mulB', 'mulC')):
                self.o("lda " + self.data_expr(i, x), "sta " + r)
            self.o("jsr z_light")
            self.nz, self.y = 'junk', None
            return
        if op in ('SCALEP', 'SCALEN'):
            e = self.data_expr(i, a[1])
            self.o("lda " + self.data_expr(i, a[0]), "jsr z_" + ('mulp' if op == 'SCALEP' else 'muln'),
                   "ldx rL", "stx " + e, "ldx rH", "stx " + plus1(e))
            self.nz, self.y = 'junk', None
            return
        raise SyntaxError("%s: %s" % (i.file, i.text))

    def fix_order(self):
        """'lda src' was built with src8 called inside o(): Y loads come out in the right order already"""

    def sym_int(self, i, t):
        e = Expr(t, self.p.resolver(i.mod))
        return eval(e.out.replace('[', '(').replace(']', ')').replace('$', '0x'), {n: v for n, v in self.p.sym.items()})

    def lz_in(self, s):
        """is zero/sign wanted before instruction s?"""
        return bool(self.eff[s][3]) or (not self.eff[s][2] and self.z_out[s])

    def valid_nz(self, k):
        return getattr(self, 'valid', None) is not None and self.valid[k]

    def c_flip(self, i, kind):
        k = 'i' if kind == 's' else 'n'
        return i.polout is not None and i.polout != k

    # -------------------------------------------------------------------------------------------- output
    def module(self, fn):
        out = []
        for x in self.p.items:
            f = x.file if isinstance(x, Ins) else x[4]
            if f != fn:
                continue
            if isinstance(x, Ins):
                for l in x.labels:
                    out.append(mads(l))
                out.append("; " + x.text)
                out += ["\t" + re.sub(r"^(\w{3}) \[", r"\1 0+[", c) for c in x.code]
            else:
                _, up, args, labels, _, scope = x
                for l in labels:
                    out.append(mads(l))
                if up == 'ALIGN':
                    out.append("\t.align %s,0" % (args[0] if args else '4'))
                elif up == 'DS':
                    out.append("\t:[%s] dta 0" % self.p.expr(args[0], scope)[0])
                elif up == 'INCBIN':
                    out.append("\tins '../z80/%s'" % ("data/" + args[0].strip('"').split('/')[-1]))
                else:
                    vals = []
                    for a in args:
                        if a[0] == '"':
                            vals += [str(ord(c)) for c in a[1:-1]]
                        else:
                            e = Expr(a, self.p.resolver(scope))
                            t = e.out
                            if up == 'DW' and e.names:
                                n = e.names[0]
                                if n in self.label_at and self.bank_of(n) not in ('main', self.p.modules[fn][0]):
                                    self.stubs[n] = self.bank_of(n)
                                    t = "x_" + mads(n)
                            vals.append("a(%s)" % t if up == 'DW' else "<[%s]" % t)
                    for q in range(0, len(vals), 16):
                        out.append("\tdta " + ",".join(vals[q:q + 16]))
        return peephole(out)

    def variables(self):
        out = []
        for n, t in sorted(self.imm_vars.items()):
            a = t.args[-1]
            e, _ = self.p.expr(a, t.mod)
            wide = (t.op in ('ld', 'jp', 'call') and (t.op != 'ld' or t.args[0].lower() in REG16))
            out.append("%s__imm\tdta %s" % (mads(n), "a(%s)" % e if wide else "<[%s]" % e))
        return out


def peephole(lines):
    """sta x / lda x, and loads whose value is there already"""
    out, last = [], None
    for l in lines:
        if l.startswith(';'):
            out.append(l)
            continue
        if last and l.startswith('\tlda ') and last == '\tsta ' + l[5:]:
            nxt_ok = True
            out.append('\tora #0' if False else l.replace('\tlda', ';;lda'))
            last = None
            continue
        out.append(l)
        last = l
    return out
