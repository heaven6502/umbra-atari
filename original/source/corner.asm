; ============================================================================
;  Which cells does a ball or a glow touch? (part of balls.asm and poly.asm; lies in a gap
;  behind the sky objects). In front of a planet, a sun or a cloud the other cells of its box stay
;  as they are, or it would have black corners.
;  A cell is touched when the widest line inside it is: the one next to the ball's centre
; ============================================================================
; HL -> cell, D = page of its first line, B = columns left, C' = columns; stack: way back of
; cells, picture. NZ = not touched. ~230 T, ~350 T more for the first cell of a ball
corner:
.ready: ld a,0
        or a
        call z,cornerSet
        push hl
        push de
        ld a,l
        and #E0
        rrca
        rrca
        ld e,a
        ld a,d
        and #18
        add a,a
        add a,a
        add a,a
        or e                    ; A = first line of the cell
.mid:   ld e,0                  ; line of the centre
        cp e
        jr nc,.line
        add a,7
        cp e
        jr c,.line
        ld a,e
.line:
.top:   sub 0                   ; first line of the picture
        ld l,a
        ld h,0
.mask:  ld de,0
        add hl,de
        exx
        ld a,c
        exx
        sub b                   ; A = columns to the left of it
        jr z,.look
.step:  ld de,0
.mul:   add hl,de
        dec a
        jr nz,.mul
.look:  ld a,(hl)
.empty: add a,1                 ; mask: #FF -> NZ; glow: sub 1, 0 -> NZ
        sbc a,a
        pop de
        pop hl
        ret

; polyBlit found a row with a single cell. If there is only a lamp in it and a planet, a sun
; or a cloud behind, it is left out: it would cut a black cell into that.
; C = line, D = column in the buffer, B = 1
oneCell:
        ld a,(polyBlit.off+1)
        add a,d
        ld l,a
        exx
        ld a,d
        exx
        ld h,a
        ld a,(hl)
        cp SKY
        jr z,.draw
        and #3F                 ; black: an old picture or the night side
        jr z,.draw
        ld l,c
        ld h,d
        ld e,8
        ld b,3
.l:     ld a,(hl)
        inc l
        or a
        jr z,.n
        dec b
        jr z,.more              ; three lines: more than a lamp
.n:     dec e
        jr nz,.l
        ld b,1
        jp polyBlit.hide
.more:  inc b
.draw:  jp polyBlit.sel
