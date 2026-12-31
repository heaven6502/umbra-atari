"""prof.py <frames> [top] - cycles per routine now. The profiler does not know the banks: an address in $4000-$7FFF belongs
to the bank that has an instruction starting there; when several have one, to the bank with most certain hits around it"""
import sys, bisect, collections
from run import *
BANKS = ['ship', 'maps_a', 'maps_b', 'logic', 'game1', 'game2', 'balls', 'hud', 'sound', 'art', 'image', 'main']
OPS = set('adc and asl bcc bcs beq bit bmi bne bpl brk bvc bvs clc cld cli clv cmp cpx cpy dec dex dey eor inc inx iny jmp jsr lda ldx ldy lsr nop ora pha php pla plp rol ror rti rts sbc sec sed sei sta stx sty tax tay tsx txa txs tya jeq jne jcc jcs jpl jmi dta ins icl org ert ini run opt mva mwa'.split())
def listing():
    bank = 0; code = collections.defaultdict(dict); names = collections.defaultdict(list); lo = False
    on = False
    for l in open(U + 'build/umbra.lst', errors='replace'):
        l = l.rstrip('\n')
        if l.startswith('Source:'): on = on or 'polygons' in l; continue
        if not on: continue
        if 'ini store_bank' in l: bank += 1; continue
        m = re.match(r'\s*\d+ (?:[0-9A-F]+,)?([0-9A-F]{4})((?: [0-9A-F]{2})*)( \+)?[ ]?\t*(.*)$', l)
        if not m: continue
        ad = int(m[1], 16); src = m[4]; b = min(bank, 11)
        if m[2] and not m[3] and len(m[2]) <= 9: code[b].setdefault(ad, src)
        t = re.match(r'([A-Za-z_]\w*):?(\s|$)', src)
        if t and t[1] not in OPS: names[b].append((ad, t[1]))
    for b in names: names[b].sort()
    return code, names
def report(d, top=45, minlen=0):
    code, names = listing(); hot = [(int(x['addr'][1:], 16), x['cycles'], x['insns']) for x in d['hot']]
    sure = collections.defaultdict(collections.Counter); own = {}
    for a, c, n in hot:
        bs = [11] if not 0x4000 <= a < 0x8000 else [b for b in range(11) if a in code[b]]
        own[a] = bs
        if len(bs) == 1: sure[a >> 5][bs[0]] += 1
    tot = collections.Counter(); bt = collections.Counter(); T = sum(c for _, c, _ in hot)
    for a, c, n in hot:
        bs = own[a]
        if not bs: tot[('?', '%04x' % (a & 0xff00))] += c; continue
        b = max(bs, key=lambda b: sum(sure[(a >> 5) + k][b] * (3 if k == 0 else 1) for k in (-1, 0, 1)))
        bt[BANKS[b]] += c; i = bisect.bisect_right(names[b], (a, '~')) - 1
        tot[(BANKS[b], names[b][i][1] if i >= 0 else '?')] += c
    print('total', d['total_cycles'], 'seen', T, ' '.join('%s %.1f%%' % (k, 100 * v / T) for k, v in bt.most_common()))
    big = 'nmi_handler far_enter z_ldi rnd readInput invertKey flightFrame next_view hide_old sweep clear_cell hide_cross draw_stars erase_stars note_star plot note_cell crosshair brackets draw_cells draw_dust draw_sky limb_cell mul_step build_limb x_worldLogic list_grows moveStars rotVec project mulS setTurn drawEdges visible_edge steep_edge shallow_edge long_step drawDots winding shipOut blit blit_one_row clear_columns row_colours column_test0 blit_column0 clear_column0 drawBalls stamp sunlit'.split()
    P = {b: sorted((a, n) for a, n in names[b] if n in big or (b in (3, 4, 5, 7) and '__' not in n and not re.match(r'[a-z]{2}\d+[a-z]?$|turn_|.*imm$|[a-z]{2}_', n))) for b in names}; g = collections.Counter()
    for a, c, n in hot:
        bs = own[a]
        if not bs: continue
        b = max(bs, key=lambda b: sum(sure[(a >> 5) + k][b] * (3 if k == 0 else 1) for k in (-1, 0, 1)))
        i = bisect.bisect_right(P[b], (a, '~')) - 1
        g[BANKS[b] + ':' + (P[b][i][1] if i >= 0 else '-')] += c
    print('GROUPS ' + ' | '.join('%s %.1f' % (k, 100 * v / T) for k, v in g.most_common(40)))
    print(' | '.join('%s:%s %.1f' % (k[0], k[1], 100 * v / T) for k, v in tot.most_common(top)))
if __name__ == '__main__':
    with connect() as a:
        a.profile_start('insns'); a.frame(int(sys.argv[1])); a.profile_stop()
        report(a.profile_dump(5000), int(sys.argv[2]) if len(sys.argv) > 2 else 45)
