; the first cell of a ball that lies in front of something: prepare corner (corner.asm)
cornerSet:
        push hl
        push de
        ld hl,10
        add hl,sp
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (corner.mask+1),hl
        ld a,(cells.kind+1)
        or a
        ld a,#D6                ; SUB n
        jr z,.glow
        ld a,#C6                ; ADD A,n
.glow:  ld (corner.empty),a
        ld a,(ball.st2+1)       ; lines of the picture
        ld (corner.step+1),a
        srl a
        ld e,a
        ld a,(pbRow)
        add a,a
        add a,a
        add a,a
        add a,(ix+2)
        cp #C0
        jr c,.in
        xor a                   ; the centre is above the view
.in:    ld (corner.mid+1),a
        sub e
        jr nc,.top
        xor a                   ; its first line is
.top:   ld (corner.top+1),a
        ld a,1
        ld (corner.ready+1),a
        pop de
        pop hl
        ret

; A glow meets a cell with something in it: C = its colours, HL -> cell, D = page of its first line, E = the
; glow's colour. Carry = there is a ship or a fire in this cell (or open sky, which gets the glow's colour
; here): the glow only adds light in the colour that is there. Without that it would cut a square into it
litCell:
        ld a,c
        sub #40                 ; ships and fires: a bright colour on black
        cp 8
        ret nc
        push hl
        ld l,a
        ld h,high BITS
        ld a,(litSet)
        and (hl)
        pop hl
        ret z
        ld a,c
        cp SKY
        ret c
.white: push hl                 ; white: open sky has no pixels yet
        ld h,d
        xor a
        ld b,8
.w:     or (hl)
        inc h
        djnz .w
        pop hl
        or a
        scf
        ret nz
        ld (hl),e
        ret
