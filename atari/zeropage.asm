; ============================================================================
;  Zero page. The operating system is switched off: all of it is ours
; ============================================================================
        .zpvar = $02
; ---- the registers of the Z80, as the translated code sees them
rC = $02
rB = $03
rE = $04
rD = $05
rL = $06
rH = $07
rC2 = $08
rB2 = $09
rE2 = $0A
rD2 = $0B
rL2 = $0C
rH2 = $0D
rIXL = $0E
rIXH = $0F
rIYL = $10
rIYH = $11
rA2 = $12
tA = $13                ; A for a moment
ZF = $14                ; result whose zero and sign flag are needed later
; ---- the same for the music, which runs in the interrupt
m_rC = $15
m_rB = $16
m_rE = $17
m_rD = $18
m_rL = $19
m_rH = $1A
m_rIXL = $1B
m_rIXH = $1C
m_ZF = $1D
m_tA = $1E
; ---- operands of the macros of the original
mulA = $1F
mulB = $20
mulC = $21
mulD = $22
; ---- kernel
far_a = $23             ; A on its way through a call into another bank
far_flags = $24         ; flags on the way back
cur_port = $25          ; what is in PORTB
view_page = $26         ; view being drawn: 0 = $C000, $20 = $E000
view_attr = $27         ; its cells: 0 = $F000, 2 = $F200
shown_view = $28        ; view that ANTIC shows: 0 or 1
key_code = $29
; ---- pointers and numbers of the native renderers
ptr1 = $30
ptr2 = $32
ptr3 = $34
ptr4 = $36
n0 = $38
n1 = $39
n2 = $3A
n3 = $3B
n4 = $3C
n5 = $3D
n6 = $3E
n7 = $3F
n8 = $40
n9 = $41
; ---- sky
sky_obj = $42           ; pointer to the body
sky_cx = $44
sky_cy = $46
sky_first_row = $48
sky_row_end = $49
sky_row = $4A
sky_first_col = $4B
sky_col_end = $4C
sky_x_down = $4D        ; (cx + 128) / 2, rounded down and up
sky_x_up = $4E
sky_flags = $4F
sky_dim = $50
cell_b = $51            ; one row: first cell, first full cell, end of the full cells, end
cell_d = $52
cell_c = $53
cell_e = $54
sky_u = $55
sky_v = $57
sky_lut = $59
sky_limb_lut = $5B
sky_cover = $5D         ; covered pixels of a limb cell, less the half width
sky_line = $5E          ; place of the row's first line in the limb table
row_low = $5F           ; low byte of the address of the row's first cell
sky_prod = $60              ; 24 bit product
sky_factor = $63
sky_count = $65
; ---- edges
edge_list = $66
edge_x = $68
edge_frac = $69
edge_int = $6A
edge_step = $6B
edge_end = $6C
edge_left = $6D         ; pattern left of the edge
edge_xor = $6E          ; difference of the patterns of both sides
edge_p = $70            ; pointers to the column of the edge and to the next one
edge_q = $72
edge_n = $74
edge_dx = $75
edge_even = $76
edge_odd = $77
; ---- blitter
blit_row = $78
blit_rows = $79
blit_line = $7A
blit_first = $7B
blit_last = $7C
blit_cols = $7D
blit_scr = $7E
blit_count = $80
blit_left = $81
blit_vis = $82
blit_page = $83
blit_dst = $84
; ---- balls
ball_x = $86
ball_y = $87
ball_lines = $88
ball_cols = $89
ball_col = $8A
ball_top = $8B
ball_size = $8C
ball_mask = $8D
ball_pic = $8F
ball_kind = $91
ball_h = $92
spr_index = $93
; ---- dust, dots
dot_line = $94
dot_col = $95
dot_bits = $96
dot_over = $97          ; 0: over an object the pixel is set, 255: left out
dust_a = $98
dust_b = $99
dust_k = $9A
; ---- music to POKEY
pk = $9C                 ; an array: see pokey.asm. The interrupt writes it at any time
; ---- block copies
copy_length = $B0
; $B2-$C9: axR, axU, axN, axO, axT (tools/translate.py)
; ---- the sky body that is being drawn: 16 bytes (SO_...)
body = $D0
