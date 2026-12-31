"""help_pages.py - text/help.txt -> atari/gen/help_pages.bin: 768 bytes (32 x 24 screen codes) per page, and the number of pages"""
import pathlib, sys
R = pathlib.Path(__file__).resolve().parent.parent
def codes(line, where):
    out, inv = [], 0
    for c in line:
        if c in '{}': inv = 128 if c == '{' else 0; continue
        assert 32 <= ord(c) < 96, '%s: no such letter %r' % (where, c); out.append(ord(c) - 32 | inv)
    assert len(out) <= 32 and not inv, '%s: too long or } missing: %s' % (where, line); return out + [0] * (32 - len(out))
pages = []
for n, l in enumerate((R / 'text/help.txt').read_text().split('\n'), 1):
    if l.startswith('#'): continue
    if l.startswith('= '): pages.append((l[2:], []))
    elif pages: pages[-1][1].append(codes(l, 'help.txt line %d' % n))
out = b''
for i, (t, p) in enumerate(pages, 1):
    while p and not any(p[-1]): p.pop()
    assert len(p) <= 22, 'page %s has %d lines, 22 are possible' % (t, len(p))
    p = [codes('{' + (' UMBRA - ' + t).ljust(27) + '%d/%d  }' % (i, len(pages)), t)] + p + [[0] * 32] * (22 - len(p)) + [codes('{ < > PAGE      FIRE, HELP: BACK }', t)]
    out += bytes(sum(p, []))
(R / 'atari/gen/help_pages.bin').write_bytes(out); (R / 'atari/gen/help_count.asm').write_text('HELP_PAGES = %d\n' % len(pages)); print('help pages', len(pages))
