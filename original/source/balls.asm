; ============================================================================
;  Pre-rendered balls and glows
;
;  They go straight onto the screen, over the polygons of their ship. The pictures
;  lie in bank 7 behind the second screen, so while that bank is paged in, both
;  screens can be reached: at #4000 and at #C000.
;
;  A column of up to 40 lines is one long piece of code that also knows how to get
;  from one character row to the next. It is entered at the line inside the row and
;  left by a RET that is written into it for this ball.
; ============================================================================
; list of this ship (SPRLIST): kind, x, y in the buffer, radius; for marks: kind, left column,
; first line, lines and one run per line (first pixel * 8 + last pixel); 255 = end
BK_TANK     EQU 0
BK_BONE     EQU 1               ; brighter
BK_SHINE    EQU 3               ; glow: only adds light
BK_HOLE     EQU 4               ; black mark
BK_SPOT     EQU 5               ; bright mark
BK_SKULL    EQU 8               ; (in the models only: marks.asm)
BK_EYE      EQU 9
BK_HUB      EQU 10
CHROW       EQU 10              ; bytes of the step to the next character row

; A = colour of a ship or a fire: polyBlit and the balls draw in it, and glows in front of it know it
    MACRO LITON
        ld (polyBlit.attr+1),a
        and 7
        ld l,a
        ld h,high BITS
        ld a,(litSet)
        or (hl)
        ld (litSet),a
    ENDM
    MACRO NEXTROW
        ld a,l
        add a,32
        ld l,a
        jr c,$+6                ; into the next third: H is right already
        ld a,h
        sub 8
        ld h,a
    ENDM

shipOut:
        call polyBlit
drawBalls:
        ld ix,SPRLIST
        ld a,(ix+0)
        inc a
        ret z
        ld a,(dispbit)          ; bank 7, whichever screen is the hidden one
        or P_ROM|7
        PAGEIN
        ld a,(sprBase)          ; pages of that screen and its colours
        and #C0
        ld (ball.page+1),a
        ld (cells.page+1),a
        or #18
        ld (ball.attr+1),a
.next:  ld a,(ix+0)
        cp BK_HOLE
        jr nc,.mark
        call ball
        ld bc,4
        add ix,bc
        jr .next
.mark:  inc a
        ret z
        call stamp
        ld a,(ix+3)
        add a,4
        ld c,a
        ld b,0
        add ix,bc
        jr .next

; places in the two pieces of code below by number of lines; both tables lie in one page
ballAt:
bl_=0
        DUP 41
        DW ballChain+bl_*9+(bl_/8)*CHROW
bl_=bl_+1
        EDUP
glowAt:
bl_=0
        DUP 25
        DW glowChain+bl_*5+(bl_/8)*CHROW
bl_=bl_+1
        EDUP
        ASSERT high ballAt == high $

; IX -> ball
ball:   ld h,high ballSize
        ld a,(ix+0)
        cp BK_SHINE
        ld a,(ix+3)             ; radius -> number of the picture
        jr z,.glow
        ld l,a
        ld a,cells.solid-cells.kind-2
        ld (cells.kind+1),a     ; a ball gets black surroundings
        ld a,low ballAt
        jr .num
.glow:  add a,17
        ld l,a
        xor a
        ld (cells.kind+1),a
        ld a,low glowAt
.num:   ld (.tab+1),a
        ld a,(hl)
        ld e,a
        add a,low ballInfo
        ld l,a
        ld b,(hl)               ; B = radius of the picture
        ld a,(ix+1)
        sub b
        ld d,a                  ; D = first pixel in the buffer, signed
        and 7                   ; pictures for 8 positions inside a cell
        ld l,a
        add a,b
        add a,b
        rrca
        rrca
        rrca
        and 7
        inc a
        ld c,a                  ; C = columns that it touches there
        ld a,l
        add a,a
        ld l,a
        ld a,e
        add a,a
        add a,a
        add a,a
        add a,a
        add a,l
        ld l,a
        ld h,high ballPtr
        ld a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        push hl                 ; -> mask (or glow)
        ld a,b
        add a,a
        inc a
        ld e,a                  ; E = lines
        ld (.st2+1),a
        ld a,d
        sra a
        sra a
        sra a
        ld hl,pbCol
        add a,(hl)
        ld d,a                  ; D = first column, signed
        ; ---- the usual case: all of it is in the view
        cp 32
        jr nc,.clip
        add a,c
        cp 33
        jr nc,.clip
        ld a,(pbRow)
        ld l,a
        add a,15                ; (the sums below fit 8 bits)
        cp 31
        jr nc,.clip
        ld a,l
        add a,a
        add a,a
        add a,a
        add a,(ix+2)
        sub b
        ld l,a                  ; L = first line
        add a,e
        jr c,.clip
        cp VLINES+1
        jr nc,.clip
        xor a
        ld (.rest+1),a
        jp .draw

        ; ---- a part of it is outside. The first line, 16 bits signed
.none:  pop hl
        ret
.clip:  ld a,(ix+2)
        sub b
        ld l,a
        rla
        sbc a,a
        ld h,a
        ld a,(pbRow)
        add a,a
        add a,a
        add a,a
        push de
        ld e,a
        rla
        sbc a,a
        ld d,a
        add hl,de
        pop de
        ld b,0                  ; B = lines above the view
        ld a,h
        rla
        jr nc,.top
        xor a
        sub l
        cp e
        jr nc,.none
        ld b,a
        ld a,e
        sub b
        ld e,a
        ld hl,0
.top:   ld a,h
        or a
        jr nz,.none
        ld a,l
        cp VLINES
        jr nc,.none
        add a,e
        cp VLINES+1
        jr c,.fits
        ld a,VLINES
        sub l
        ld e,a
.fits:  ld a,(.st2+1)
        sub e
        ld (.rest+1),a          ; bytes between two columns
        ld a,b                  ; first the lines above
        ex (sp),hl              ; HL -> picture, stack: line
        add a,l
        ld l,a
        jr nc,.s1
        inc h
.s1:    ld a,d                  ; ---- cut off on the left?
        or a
        jp p,.left
        neg
        cp c
        jr nc,.none
        ld b,a                  ; so many columns
        ld a,c
        sub b
        ld c,a
        push de
.st2:   ld de,0
.lc:    add hl,de
        djnz .lc
        pop de
        ld d,b
.left:  ld a,32                 ; ---- on the right?
        sub d
        jr c,.none
        jr z,.none
        cp c
        jr nc,.right
        ld c,a
.right: ex (sp),hl

        ; ---- L = first line, E = lines to draw, D = column, C = columns; stack: picture
.draw:  ld a,c
        ld iyl,a
        exx
        ld c,a                  ; C' = columns
        ld hl,(dlist)           ; HL' -> list of cells to hide
        exx
        ld a,l
        and #38
        add a,a
        add a,a
        or d
        ld c,a                  ; C = low byte of the addresses
        ld a,l
        and 7
        ld d,a                  ; D = line inside the first row
        ld a,l
        rlca
        rlca
        and 3
        ld b,a                  ; B = third of the screen
        add a,a
        add a,a
        add a,a
        or d
.page:  or #C0
        ld h,a
        ld l,c
        ld (.scr+1),hl          ; first byte of the picture
        ld a,b
.attr:  or #D8
        ld b,a                  ; BC -> first cell
        ; ---- the code for one column: from line D on, it has to stop after E
        ld a,d
        add a,e
        ld e,a
.tab:   ld a,0
        ld l,a
        add a,d
        add a,d
        ld (.from+1),a
        ld a,l
        add a,e
        add a,e
        ld l,a
        ld h,high ballAt        ; (both tables are in this page)
        ld a,(hl)
        inc l
        ld h,(hl)
        ld l,a
        ld (.back+1),hl
        ld a,(hl)
        ld (.op+1),a
        ld (hl),#C9
.from:  ld hl,(ballAt)
        ld (.go+1),hl
        ld (.go2+1),hl
        xor a
        ld (corner.ready+1),a
        ld h,b
        ld l,c
        ld a,e
        add a,7
        rrca
        rrca
        rrca
        and 31
        call cells
        ld a,(cells.kind+1)
        or a
        jr z,.shine
        ; ---- where the picture lies relative to its mask
        ld a,(ix+0)
        add a,a
        add a,low ballKind
        ld l,a
        ld h,high ballKind
        ld e,(hl)
        inc l
        ld d,(hl)
        pop bc                  ; BC -> mask
        ld h,b
        ld l,c
        add hl,de
        ex de,hl                ; DE -> picture
.scr:   ld hl,0
.col:   push hl
.go:    call 0
.rest:  ld a,0
        ld l,a
        add a,c
        ld c,a
        jr nc,.r1
        inc b
.r1:    ld a,l
        add a,e
        ld e,a
        jr nc,.r2
        inc d
.r2:    pop hl
        inc l
        dec iyl
        jr nz,.col
.back:  ld hl,0                 ; the code gets its instruction back
.op:    ld (hl),0
        ret
.shine: pop de
        ld hl,(.scr+1)
        ld bc,(.rest+1)         ; (C)
        ld b,iyl
.gcol:  push hl
.go2:   call 0
        ld a,c
        add a,e
        ld e,a
        jr nc,.g1
        inc d
.g1:    pop hl
        inc l
        djnz .gcol
        jr .back

; the cells of a ball: noted for hideOld, coloured, and cleared where something else was.
; HL -> first cell, A = rows, C' = columns, HL' -> list
cells:  ld c,a                  ; C = rows left
        ld a,(polyBlit.attr+1)
        ld e,a                  ; E = colour of the ship
.row:   ld a,h
        or #80
        exx
        ld (hl),a
        inc hl
        exx
        ld a,l
        exx
        ld (hl),a
        inc hl
        ld (hl),c
        inc hl
        ld a,c
        exx
        ld b,a
        ld a,h
        and 3
        add a,a
        add a,a
        add a,a
.page:  or #C0
        ld d,a                  ; D = page of the row's first line
.cell:  ld a,(hl)
        cp e                    ; part of the ship already
        jr z,.next
        cp DIRTY
        jr z,.blank
.kind:  jr .solid               ; (glows go on here)
.sky:   cp SKY
        jr nz,.onsky
        ld a,(litSet)           ; open sky is empty, but it looks like something white
        rrca
        jr c,.onsky
        ld (hl),e
.next:  inc l
        djnz .cell
.end:   ld a,l
        exx
        sub c
        exx
        add a,32
        ld l,a
        jr nc,.same
        inc h
.same:  dec c
        jp nz,.row
        exx
        ld (dlist),hl
        exx
        ret
.leave: pop bc                  ; (the middle of a sun leaves such a cell as it is)
        jr .next
.black: pop bc
        jr .blank
.solid: cp SKY                  ; in front of a planet, a sun or a cloud: a corner of the box that
        call nz,corner          ; the ball does not touch stays as it is
        jr nz,.next
.blank: ld (hl),e
.clear: ld a,h
        ld h,d
        ex af,af'
        xor a
        DUP 7
        ld (hl),a
        inc h
        EDUP
        ld (hl),a
        ex af,af'
        ld h,a
        inc l
        djnz .cell
        jr .end
        ; ---- a glow does not cut a black hole into a planet or a fireball: the cell gets flat,
        ; in the colour that was the strongest there
.onsky: or a                    ; nothing there
        jr z,.blank
        call corner
        jr nz,.next
        push bc
        ld c,(hl)               ; C = old colours
        call litCell
        jr c,.leave             ; in front of a ship or an explosion it is light in light
        ld a,c
        xor e
        and #47
        jr z,.leave             ; another glow was here
        ld a,c
        and #38
        jr nz,.pap              ; the paper
        push hl
        ld h,d
        ld b,4
.dense: ld a,(hl)
        inc h
        or (hl)
        inc h
        inc a
        jr nz,.thin
        djnz .dense
.thin:  pop hl
        jr nz,.weak             ; a thin dither, or a ship: black
        ld a,c                  ; a dense one: the ink
        add a,a
        add a,a
        add a,a
        and #38
.pap:   ld b,a
        rrca
        rrca
        rrca
        xor e
        and 7
        jr z,.black             ; it would not be seen
        ld a,c
        and #40
        or b
        ld c,a
        ld a,e
        and 7
        or c
        ld (hl),a
        pop bc
        jp .clear
.weak:  ld a,(litSet)           ; (nothing but the sun so far: this is its white-hot middle)
        or a
        jr nz,.black
        jr .leave

; one column of a ball: BC -> mask, DE -> picture, HL -> screen             52 T per line
ballChain:
        DUP 5
        DUP 8
        ld a,(bc)
        and (hl)
        ex de,hl
        or (hl)
        ex de,hl
        ld (hl),a
        inc h
        inc bc
        inc de
        EDUP
        NEXTROW
        EDUP
.end:   ret
; one column of a glow: DE -> picture                                       31 T per line
glowChain:
        DUP 3
        DUP 8
        ld a,(de)
        or (hl)
        ld (hl),a
        inc h
        inc de
        EDUP
        NEXTROW
        EDUP
.end:   ret

; IX -> mark. Left out when it is not completely between the left and the right edge
stamp:  ld a,(ix+1)
        ld c,a
        rrca
        rrca
        rrca
        and 31
        ld hl,pbCol
        add a,(hl)
        cp 31
        ret nc
        ld e,a                  ; E = column
        ld a,c
        rrca
        rrca
        ld b,a
        and #C0
        ld (.sh+1),a            ; position inside the cell -> part of the table
        ld (.sh2+1),a
        ld a,b
        and 1
        add a,a
        add a,high RUNS
        ld h,a
        ld a,(pbRow)
        add a,a
        add a,a
        add a,a
        add a,(ix+2)
        ld d,a                  ; D = first line, 128..255 = outside
        ld b,(ix+3)
        ld a,ixl
        add a,4
        ld c,a                  ; -> runs
        ld a,d
        or a
        jp p,.top
        add a,b                 ; lines above the view
        ret m
        ret z
        ld l,a                  ; so many remain
        ld a,b
        sub l
        add a,c
        ld c,a
        ld b,l
        ld d,0
.top:   ld a,128                ; and below
        sub d
        cp b
        jr nc,.bot
        ld b,a
.bot:   ld iyl,b
        ld a,d
        and #38
        add a,a
        add a,a
        or e
        ld e,a
        ld a,d
        rrca
        rrca
        rrca
        and #18
        ld b,a
        ld a,d
        and 7
        or b
        or #C0
        ld d,a
        ld a,(sprBase)
        and d
        ld d,a                  ; DE -> screen
        ld b,ixh
        bit 0,(ix+0)
        jr nz,.spot
.l:     ld a,(bc)               ; 120 T per line
        inc c
.sh:    or 0
        ld l,a
        ld a,(de)
        and (hl)
        ld (de),a
        inc e
        inc h
        ld a,(de)
        and (hl)
        ld (de),a
        dec e
        dec h
        inc d
        ld a,d
        and 7
        call z,.row
        dec iyl
        jp nz,.l
        ret
.spot:  ld a,(bc)
        inc c
.sh2:   or 0
        ld l,a
        ld a,(de)
        cpl
        and (hl)
        cpl
        ld (de),a
        inc e
        inc h
        ld a,(de)
        cpl
        and (hl)
        cpl
        ld (de),a
        dec e
        dec h
        inc d
        ld a,d
        and 7
        call z,.row
        dec iyl
        jp nz,.spot
        ret
.row:   ld a,e
        add a,32
        ld e,a
        ret c
        ld a,d
        sub 8
        ld d,a
        ret
