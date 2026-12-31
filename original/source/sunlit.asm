; ============================================================================
;  Ships in front of the sun (bank 7, behind the balls; the last thing done to a picture)
;  A ship brings its cells with black paper, so before the bright disc it would sit in a black box. Here
;  the cells inside the disc get its colour as paper, and what has this colour itself turns black: a dark
;  figure before the sun. The cells that were touched are in the list from (skyEnd) on. The disc's own
;  ones among them must stay as they are: where it is solid they have coloured paper already
; , in the ring around that they are the ones with a dense dither
; ============================================================================
SUNROWS     EQU 5               ; so many rows of cells can the disc touch
; half of the width of its rows, in pairs of pixels, for a row whose middle is -19..20 pixels away from its centre
sunHalf: DB 0,3,4,5,5,6,6,7,7,8,8,8,8,9,9,9,9,9,9,9,9,9,9,9,9,9,8,8,8,8,7,7,6,6,5,5,4,3,0,0         ; less than 19 pixels from the centre to the middle of a cell: the disc
sunCore: DB 0,0,0,0,0,2,3,4,5,5,6,6,6,6,7,7,7,7,7,7,7,7,7,7,7,6,6,6,6,5,5,4,3,2,0,0,0,0,0,0         ; less than 15: solid
sunRows: DS SUNROWS*4           ; of this picture: first column of the solid part (255 = not worked out yet), how many
        ASSERT high sunHalf == high $                                   ; columns, the same of the whole disc
sunlit:
        ld a,(SB_SUN+SO_R)
        or a
        ret z
        ld hl,(SB_SUN+SO_CY)
        ld de,32
        add hl,de
        ld a,h
        or a
        ret nz
        ld a,l
        cpl
        and 7
        ld (.off+1),a           ; way from its centre to the middle of its first row, + 19
        ld a,l
        and #F8
        ld l,a
        add hl,hl
        add hl,hl
        ld de,#D800-6*32
        add hl,de               ; colours of this row
        ld a,l
        ld (.lo+1),a
        ld a,h
        ld (.hi+1),a
        ld hl,(SB_SUN+SO_CX)
        ld de,40
        add hl,de
        ld a,h
        cp 2
        ret nc
        srl h
        rr l
        ld a,l
        cp 190
        ret nc
        inc a
        ld (.mid+1),a           ; (its x + 40) / 2 + 1
        ld (.mid2+1),a
        ld a,9
        call .width
        ret z
        add a,c
        ld (.end+1),a           ; its columns
        ld a,c
        inc a
        ld (.first+1),a
        ld hl,sunRows
        ld de,4
        ld b,SUNROWS
.clr:   ld (hl),255
        add hl,de
        djnz .clr
        ld a,(sprBase)          ; where the hidden screen is now that bank 7 is here
        ld (.base+1),a
        ld (.base2+1),a
        ; ---- its colour
        ld a,(LUT_GLOW+#100+13*8)
        and 7
        ld (.ink+1),a
        add a,a
        add a,a
        add a,a
        or #40
        ld (.pap+1),a
        ; ---- all cells that something was drawn in
        ld hl,(skyEnd)
.run:   ld a,(hl)               ; page of the colours, 0 = end of the list
        or a
        ret z
        ld d,a
        inc hl
        ld e,(hl)
        inc hl
        ld b,(hl)               ; B = number of cells
        inc hl
        ld a,e
.lo:    sub 0
        ld c,a
        ld a,d
.hi:    sbc a,0
        jr nz,.run
        ld a,c                  ; bits 5-7: row of the disc
        cp SUNROWS*32
        jr nc,.run
        and 31
.end:   cp 0
        jr nc,.run
        add a,b
.first: cp 0
        jr c,.run
        push hl
        ld a,c
        and #E0
        rrca
        rrca
        rrca
        add a,low sunRows
        ld l,a
        ld h,high sunRows
        ld a,(hl)
        inc a
        call z,.new
        ld a,(hl)
        ld (.core+1),a
        inc l
        ld a,(hl)
        ld (.wide+1),a
        inc l
        ld c,(hl)
        inc l
        ld l,(hl)               ; L cells of the disc from column C on
        ld a,d
.base:  and 0
        ld d,a
        ld a,e
        and 31
        sub c                   ; what do they have in common with the run?
        jr nc,.start
        add a,b                 ; it begins A cells to the left of the disc
        jr nc,.nrun
        jr z,.nrun
        ld b,a                  ; so many remain
        ld a,e
        and #E0
        add a,c
        ld e,a
        xor a
.start: sub l                   ; -(cells of the disc from here on)
        jr nc,.nrun
        neg
        cp b
        jr nc,.cell
        ld b,a
.cell:  ld a,(de)
        ld c,a
        and #38                 ; the disc itself, its white-hot middle, a glow or a mark before it
        jr nz,.next
        ld a,c
        and 7
        jr z,.next
.ink:   cp 0
        jr z,.same
.pap:   or 0
        ld (de),a
.next:  inc e
        djnz .cell
.nrun:  pop hl
        jp .run
.same:  ld a,e                  ; its own colour: a ship, or in the ring the disc itself
        and 31
.core:  sub 0
.wide:  cp 0
        jr c,.black
        ld a,d
        add a,a
        add a,a
        add a,a
.base2: and 0
        ld h,a
        ld l,e                  ; its pixels
        DUP 4
        ld a,(hl)
        inc h
        or (hl)
        inc h
        inc a
        jr nz,.black            ; two lines with a gap in both of them: a ship
        EDUP
        jr .next
.black: xor a
        jr .pap
; a row of the disc: C = bits 5-7 its number, HL -> sunRows
.new:   push de
        push bc
        ex de,hl
        ld a,c
        and #E0
        rrca
        rrca
.off:   add a,0
        add a,low sunCore
        ld l,a
        ld h,high sunCore
        call .both
        ld a,l
        sub sunCore-sunHalf
        ld l,a
        call .both
        ex de,hl
        dec l
        dec l
        dec l
        dec l
        pop bc
        pop de
        ret
.both:  ld a,(hl)
        call .width
        ex de,hl
        ld (hl),c
        inc l
        ld (hl),a
        inc l
        ex de,hl
        ret
; half of a width A -> C = first column, A = number of columns (at the left border of the screen: only the visible ones),
; zero flag: none
.width: or a
        ret z
        ld c,a
.mid:   ld a,0
        sub c
        jr nc,.left
        xor a
.left:  rrca
        rrca
        and 63
        sub 5
        jr nc,.in
        xor a
.in:    ld b,a
.mid2:  ld a,0
        add a,c
        ld c,b
        inc a
        rrca
        rrca
        and 63
        sub 5
        jr c,.no
        sub c
        ret nc
.no:    xor a
        ret
