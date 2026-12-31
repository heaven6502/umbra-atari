; ============================================================================
;  Material-cell renderer
;
;  Planets, suns, nebulae and fireballs are 64x64 maps of one-byte materials
;  (light level * 8 + gradient direction). Every 8x8 character cell takes ONE
;  sample; a lookup table turns it into a dither tile and an ink/paper pair, so
;  a cell always sits exactly between two neighbouring tones of the ramp.
;  Any scale, any roll, no attribute clash inside the object, and discs get a
;  pixel-exact limb.
;
;  Uses SP as a data pointer. That is safe with interrupts on: the return address
;  an interrupt pushes can only damage bytes that were just read (or lie in front of
;  a table), and the interrupt routine puts them back from a second copy.
; ============================================================================

; object block, IX based
SO_CX       EQU 0               ; centre x, signed pixels
SO_CY       EQU 2               ; centre y
SO_R        EQU 4               ; radius in pixels, 0 = not visible
SO_FLAGS    EQU 5               ; bit 0: disc with a limb; bit 1: its limb cells have the same colours;
                                ; bit 3: its limb table begins at 0, not in the middle of the page; the
                                ; scale of its map is fixed; bits 4..7: so many times 2 levels darker (clouds)
SO_BANK     EQU 6               ; bank of the map
SO_MAP      EQU 7               ; address of the map's centre entry
SO_LUT      EQU 9               ; first page of its lookup table
SO_DUX      EQU 10              ; map step for one cell to the right, 8.8
SO_DVX      EQU 12
SO_EXT      EQU 14              ; page of its limb table
SO_EXTR     EQU 15              ; radius that table was built for
SO_SIZE     EQU 16

; ---------------------------------------------------------------- draw one object (IX)
drawSky:
        ld a,(ix+SO_R)
        or a
        ret z
        ld (skySP),sp
        inc a
        srl a
        ld c,a                  ; C = R/2, rounded up
        ; --- horizontal: columns the object can touch
        ld l,(ix+SO_CX)
        ld h,(ix+SO_CX+1)
        ld de,128
        add hl,de
        ld a,h
        cp 2
        ret nc
        ld a,l
        and 1
        srl h
        rr l
        ld e,l                  ; E = (cx+128)/2, rounded down
        add a,l
        ret c
        ld d,a                  ; D = the same, rounded up
        ld a,e                  ; the limb table is biased by 16 (8 after halving)
        add a,8
        ld (.x1+1),a
        sub 16
        ld (.x4+1),a
        ld a,d
        sub 8
        ld (.x2+1),a
        add a,16
        ld (.x3+1),a
        ld h,high DIVS
        ld a,e
        sub c
        ret c
        ld l,a
        ld b,(hl)               ; B = first column
        inc h
        ld a,d
        add a,c
        ret c
        ld l,a
        ld a,(hl)               ; last column + 1
        ld (colend),a
        sub b
        ret z
        ld (.ncol+1),a
        ; --- vertical: rows
        ld l,(ix+SO_CY)
        ld h,(ix+SO_CY+1)
        ld de,128
        add hl,de
        ld a,h
        cp 2
        ret nc
        ld a,l
        and 1
        srl h
        rr l
        ld e,l
        add a,l
        ret c
        ld d,a
        ld h,high DIVS
        ld a,e
        sub c
        ret c
        ld l,a
        ld b,(hl)               ; B = first row
        inc h
        ld a,d
        add a,c
        ret c
        ld l,a
        ld a,(hl)
        cp VROWS+1
        jr c,.vb
        ld a,VROWS
.vb:    ld c,a                  ; C = last row + 1
        sub b
        ret z
        ret c
        ld (rowcnt),a
        ld (rows),bc

        ; --- limb table
        ld d,(ix+SO_EXT)
        ld a,d
        ld (.yp+2),a
        ld (.yg+2),a
        ld (.el+2),a
        ld (.er+2),a
        ld a,(ix+SO_FLAGS)
        cpl
        and 8
        add a,a
        add a,a
        add a,a
        add a,a
        ld (.base+1),a
        ld e,a
        ld a,(ix+SO_R)
        cp (ix+SO_EXTR)
        ld (ix+SO_EXTR),a
        push bc
        call nz,buildExt
        pop bc

        ; --- paging values, lookup pages, screen pointers
        ld a,(dispbit)
        or P_ROM
        or (ix+SO_BANK)
        ld (.pmap+1),a
        ld a,(scrport)
        ld (.pscr+1),a
        ld a,(ix+SO_LUT)
        ld (skyFull.lut+1),a
        bit 1,(ix+SO_FLAGS)
        jr nz,.lim
        add a,3
.lim:   ld (.lutl+1),a
        ld (.lutr+1),a
        ld a,(ix+SO_FLAGS)
        and #F0
        add a,8
        ld (skyFull.dim+1),a
        ld a,(ix+SO_CX)         ; covered pixels of a cell: left  = hw + 8*col+8-cx
        sub 16
        ld (.kr+1),a            ;                           right = hw + cx-8*col
        neg
        sub 24
        ld (.kl+1),a

        ; --- column table: map offset of every column, written downwards
        ld a,(colend)
        ld l,a
        add a,a
        ld (.ctp+1),a
        ld a,l
        dec a
        add a,a
        add a,a
        add a,a
        add a,4
        sub (ix+SO_CX)          ; pixels from the centre to the last column's middle
        push af
        ld e,(ix+SO_DVX)
        ld d,(ix+SO_DVX+1)
        call mulstep
        ld b,h
        ld c,l                  ; v
        pop af
        push bc
        ld e,(ix+SO_DUX)
        ld d,(ix+SO_DUX+1)
        call mulstep
        ld de,128               ; rounding
        add hl,de
        ex de,hl                ; DE = u
        ld c,(ix+SO_DUX)
        ld b,(ix+SO_DUX+1)
        xor a
        ld h,a
        ld l,a
        sbc hl,bc
        ex de,hl                ; HL = u, DE = -du
        exx
        ld e,(ix+SO_DVX)
        ld d,(ix+SO_DVX+1)
        xor a
        ld h,a
        ld l,a
        sbc hl,de
        ex de,hl                ; DE' = -dv
        pop hl                  ; HL' = v
        exx
.ctp:   ld sp,COLTAB
.ncol:  ld b,0
.col:   ld a,h                  ; 81 T per column
        add hl,de
        exx
        ld c,a
        rla
        ld a,h
        sbc a,0                 ; a negative u borrows from the row
        ld b,a
        push bc
        add hl,de
        exx
        djnz .col
        ld hl,0
        add hl,sp
        ld sp,(skySP)
        ld d,h                  ; second copy for the interrupt routine
        ld e,l
        set 6,e
        ld a,(.ncol+1)
        add a,a
        ld c,a
        ld b,0
        ldir

        ; --- row table: map address of every row, u step = -dv, v step = du
        ld a,(rows)             ; last row + 1
        dec a
        add a,a
        add a,a
        add a,a
        add a,4
        sub (ix+SO_CY)
        push af
        ld e,(ix+SO_DUX)
        ld d,(ix+SO_DUX+1)
        call mulstep
        ld de,128
        add hl,de               ; v
        ld a,h                  ; add the map's page here already
        add a,(ix+SO_MAP+1)
        ld h,a
        ld b,h
        ld c,l
        pop af
        push bc
        ld e,(ix+SO_DVX)
        ld d,(ix+SO_DVX+1)
        call mulstep
        ex de,hl
        ld hl,0
        or a
        sbc hl,de               ; u
        ld a,(ix+SO_MAP)
        ld (.mlo+1),a
        ld e,(ix+SO_DVX)        ; going up: u += dv, v -= du
        ld d,(ix+SO_DVX+1)
        exx
        ld e,(ix+SO_DUX)
        ld d,(ix+SO_DUX+1)
        xor a
        ld h,a
        ld l,a
        sbc hl,de
        ex de,hl
        pop hl
        exx
        ld a,(rowcnt)
        ld b,a
        ld sp,ROWTAB+VROWS*2
.rw:    ld a,h
        add hl,de
        exx
        ld c,a
        rla
        ld a,h
        sbc a,0
        ld b,a
        ld a,c
.mlo:   add a,0                 ; column of the map's centre entry
        ld c,a
        jr nc,.nc
        inc b
.nc:    push bc
        add hl,de
        exx
        djnz .rw
        ld hl,0
        add hl,sp
        ld sp,(skySP)
        ld (.rt+2),hl

        ld bc,(rows)            ; B = first, C = last + 1
        ; --- row loop registers
        ld a,b
        add a,low DMG
        ld (.fix+1),a
        ld a,b
        add a,a
        add a,a
        add a,a
.base:  add a,128
        sub (ix+SO_CY)          ; limb table index of the first line
        ld (.yp+1),a
        ld (.yg+1),a
        ld a,b
        rrca
        rrca
        rrca
        and #E0
        ld (.rl+1),a
        ld a,b
        exx
        ld c,a
        rrca
        rrca
        rrca
        and 3
        or ATTRHI
        ld b,a                  ; B' = attribute page
        ld a,c
        and #18
        or high SCR
        ld c,a                  ; C' = page of the row's first line
        exx
        bit 0,(ix+SO_FLAGS)
        ld hl,.disc
        ld de,skyFull.dark-skyFull.jd-2
        jr nz,.kind
        xor a                   ; a glow has no limb
        ld (.nl+1),a
        ld (.nr+1),a
        ld hl,.glow
        ld de,(.nolimb-.limb-2)*256+skyFull.skydark-skyFull.jd-2
.kind:  ld (.again+1),hl
        ld a,e
        ld (skyFull.jd+1),a
        ld a,d
        ld (.limb+1),a
        jp (hl)

        ; ================================================= one row of a glow
.glow:
.yg:    ld hl,0                 ; cells whose centre is inside the circle
        ld a,l
        add a,8
        ld (.yg+1),a
        sub 4
        ld l,a
        ld a,(hl)
        add a,4
        srl a
        ld e,a
        ld a,(.x3+1)
        sub e
        ld l,a
        ld h,high DIVE
        ld b,(hl)               ; first
        ld a,(.x4+1)
        add a,e
        ld l,a
        dec h
        ld e,(hl)               ; end
        ld c,e
        ld d,b
        jr .counts

        ; ================================================= repair: only cells that were covered
.fix:   ld hl,DMG               ; first column of this row, 16 bytes on the last one + 1
        ld a,l
        inc a
        ld (.fix+1),a
        ld a,(hl)
        set 4,l
        ld h,(hl)
        ld l,a
        cp h
        jp nc,.empty
        ld a,b                  ; (no CALL in here: SP points to data)
        cp l
        jr nc,.f1
        ld b,l
.f1:    ld a,d
        cp l
        jr nc,.f2
        ld d,l
.f2:    ld a,c
        cp l
        jr nc,.f3
        ld c,l
.f3:    ld a,h
        cp d
        jr nc,.f4
        ld d,h
.f4:    cp c
        jr nc,.f5
        ld c,h
.f5:    cp e
        jr nc,.draw
        ld e,h
        jr .draw

        ; ================================================= one row of a disc
.mid:   cp d                    ; the centre is in this row: that is where it is widest
        jr nc,.m1
        ld d,a
.m1:    ld l,128
        ld e,(hl)
        jr .ord
.disc:
.yp:    ld hl,0                 ; half widths of its first and last line
        ld a,l
        ld (.el+1),a
        ld (.er+1),a
        ld e,(hl)
        add a,8
        ld (.yp+1),a
        dec a
        ld c,l
        ld l,a
        ld d,(hl)
        xor c
        add a,a
        ld a,e
        jr c,.mid
        cp d
        jr nc,.ord
        ld e,d
        ld d,a
.ord:   ld a,d
        cp 16
        jr nc,.in
        ld d,16                 ; a line outside of the disc counts as width 0
.in:    inc e
        srl e                   ; E = widest / 2
        srl d                   ; D = narrowest / 2
        ld h,high DIVS          ; the tables clip to the screen as well
.x1:    ld a,0
        sub e
        ld l,a
        ld b,(hl)               ; B = first cell
.x4:    ld a,0
        add a,d
        ld l,a
        ld c,(hl)               ; C = end of the full cells
        inc h
.x2:    ld a,0
        add a,e
        ld l,a
        ld e,(hl)               ; E = end
.x3:    ld a,0
        sub d
        ld l,a
        ld d,(hl)               ; D = first full cell
        ld a,c
        cp d
        jr nc,.counts
        ld c,d
.counts:
.mode:  jr .draw                ; or .fix
.draw:  ld a,c
        sub d
        ld (.nf+1),a
.limb:  jr .nolimb              ; (0 for a disc)
        ld a,d
        sub b
        ld (.nl+1),a
        ld a,e
        sub c
        ld (.nr+1),a
        ld a,c                  ; mask constants of the first limb cells
        add a,a
        add a,a
        add a,a
        neg
.kr:    add a,0
        ld (.cr+1),a
        ld a,b
        add a,a
        add a,a
        add a,a
.kl:    add a,0
        ld (.cl+1),a
.nolimb:
        ld a,e
        sub b
        jp z,.empty
        jp c,.empty
        ld e,a
        ld hl,(dlist)           ; note the cells for hideOld
        inc hl
.rl:    ld a,0                  ; screen address of the first cell
        add a,b
        ld (hl),a
        dec hl
        exx
        ld l,a
        ld h,c
        ld a,b
        exx
        ld (hl),a
        inc hl
        inc hl
        ld (hl),e
        inc hl
        ld (dlist),hl
        ld a,e
        ld e,a                  ; entry of the unrolled sampler: 5 bytes per cell
        add a,a
        add a,a
        add a,e
        neg
        add a,low .smpend
        ld (.go+1),a
        ld l,b
        sla l
        ld h,high COLTAB
        ld sp,hl
        ; ---- sample the map, 39 T per cell
.pmap:  ld a,0
        PAGEIN
.rt:    ld bc,(ROWTAB)
        ld de,ROWBUF
.go:    jp .smp
        IF (low $) > 95         ; keep the block inside one page
        ALIGN 256
        ENDIF
.smp:   DUP 32
        pop hl
        add hl,bc
        ld a,(hl)
        ld (de),a
        inc e
        EDUP
.smpend:
        ; ---- draw
.pscr:  ld a,0
        PAGEIN
        ld de,ROWBUF
.nl:    ld a,0                  ; limb cells on the left
        or a
        jp z,.dfull
        ld b,a
.cl:    ld c,0
.lcell: ld a,(de)
        inc e
        sub 8
        jp c,.ldark
        ld l,a
.lutl:  ld h,0
        ld iyl,e
        ld e,(hl)
        inc h
        ld a,(hl)
        inc h
        ld h,(hl)
        ld l,e
        ld sp,hl
        exx
        ld h,b
        ld (hl),a
        ld h,c
        exx
.el:    ld hl,0                 ; half widths of the 8 lines
        ld d,high MASKL
        DUP 4
        ld a,(hl)               ; covered pixels -> mask
        add a,c
        ld e,a
        ld a,(de)
        inc l
        exx
        pop de
        and e
        ld (hl),a
        inc h
        exx
        ld a,(hl)
        add a,c
        ld e,a
        ld a,(de)
        inc l
        exx
        and d
        ld (hl),a
        inc h
        exx
        EDUP
        ld e,iyl
        ld d,high ROWBUF
.lnext: exx
        ld h,c
        inc l
        exx
        ld a,c
        add a,8
        ld c,a
        dec b
        jp nz,.lcell
        jp .dfull
.ldark: exx
        ld h,b
        ld (hl),0
        exx
        jp .lnext
.dfull:
.nf:    ld a,0                  ; full cells
        or a
        jr z,.dright
        ld b,a
        jp skyFull
.dright:
.nr:    ld a,0                  ; limb cells on the right
        or a
        jp z,.drawn
        ld b,a
.cr:    ld c,0
.rcell: ld a,(de)
        inc e
        sub 8
        jp c,.rdark
        ld l,a
.lutr:  ld h,0
        ld iyl,e
        ld e,(hl)
        inc h
        ld a,(hl)
        inc h
        ld h,(hl)
        ld l,e
        ld sp,hl
        exx
        ld h,b
        ld (hl),a
        ld h,c
        exx
.er:    ld hl,0
        ld d,high MASKR
        DUP 4
        ld a,(hl)
        add a,c
        ld e,a
        ld a,(de)
        inc l
        exx
        pop de
        and e
        ld (hl),a
        inc h
        exx
        ld a,(hl)
        add a,c
        ld e,a
        ld a,(de)
        inc l
        exx
        and d
        ld (hl),a
        inc h
        exx
        EDUP
        ld e,iyl
        ld d,high ROWBUF
.rnext: exx
        ld h,c
        inc l
        exx
        ld a,c
        sub 8
        ld c,a
        dec b
        jp nz,.rcell
        jr .drawn
.rdark: exx
        ld h,b
        ld (hl),0
        exx
        jp .rnext

.empty:
.drawn: ; ---- next row
        ld a,(.rl+1)
        add a,32
        ld (.rl+1),a
        jr nc,.third
        exx
        ld a,c
        add a,8
        ld c,a
        inc b
        exx
.third: ld hl,.rt+2             ; next entry of the row table (ED 4B lo hi)
        inc (hl)
        inc (hl)
        ld hl,rowcnt
        dec (hl)
.again: jp nz,.disc
        ld sp,(skySP)
        ret

; ---------------------------------------------------------------- B cells inside the object
; DE = materials, HL'/BC' = screen, attribute page, row page
; 239 T for a lit cell, 79 T for a dark one. Returns to drawSky.dright (SP is lost)
skyFull:
.cell:  ld a,(de)               ; 7
        inc e                   ; 4
.dim:   sub 8                   ; 7
.jd:    jr c,.dark              ; 7
        ld l,a                  ; 4
.lut:   ld h,0                  ; 7
        ld c,(hl)               ; 7  tile, low
        inc h                   ; 4
        ld a,(hl)               ; 7  colour pair
        inc h                   ; 4
        ld h,(hl)               ; 7  tile, high
        ld l,c                  ; 4
        ld sp,hl                ; 6  SP -> dither tile
        exx                     ; 4
        DUP 3
        pop de                  ; 32 per two lines
        ld (hl),e
        inc h
        ld (hl),d
        inc h
        EDUP
        pop de
        ld (hl),e
        inc h
        ld (hl),d
        ld h,b
        ld (hl),a
        ld h,c
        inc l
        exx
        djnz .cell
        jp drawSky.dright
.dark:  exx                     ; night side: black on black, pixels stay as they are
        ld h,b
        ld (hl),0
        ld h,c
        inc l
        exx
        djnz .cell
        jp drawSky.dright
.skydark:                       ; hole in a glow: whatever is behind stays
        exx
        inc l
        exx
        djnz .cell
        jp drawSky.dright

; ---------------------------------------------------------------- HL = A(signed, -72..72) * DE(signed 8.8) / 8
; split as (n>>3)*DE + ((n&7)*DE)/8
mulstep:
        ld c,a
        sra a
        sra a
        sra a                   ; whole cells, -9..9
        ld hl,0
        ld b,4
        add a,a
        add a,a
        add a,a
        add a,a                 ; carry = sign, which weighs -16
        jr nc,.bit
        or a
        sbc hl,de
.bit:   add hl,hl
        add a,a
        jr nc,.nb
        add hl,de
.nb:    djnz .bit
        ld a,c
        and 7
        ret z
        ld b,a
        push hl
        ld hl,0
.rem:   add hl,de
        djnz .rem
        sra h
        rr l
        sra h
        rr l
        sra h
        rr l
        pop de
        add hl,de
        ret

; ---------------------------------------------------------------- limb table
; table[E+y] = 16 + half width of the disc on line y (y=0 is the first line
; below the centre), 0 = line outside of the disc. A = radius (2..64), D = page, E = 128 or 0
; Pixel centres lie at 1/2: x*x-x + y*y+y <= R*R. The error term fits 8 bits because it
; stays below 2x.
buildExt:
        ld h,d
        ld b,d
        ld l,e                  ; HL -> line y, BC -> its mirror image
        ld c,e
        dec c
        ld e,a                  ; E = half width
        ld d,2                  ; D = 2y+2;  A = R*R - (y*y+y) - (x*x-x)
.line:  ex af,af'
        ld a,e
        add a,16
        ld (hl),a
        ld (bc),a
        ex af,af'
        inc l
        dec c
        sub d
        inc d
        inc d
        jr nc,.line
.dec:   dec e
        jr z,.end
        add a,e                 ; error += 2x
        jr c,.c1
        add a,e
        jr nc,.dec
        jr .line
.c1:    add a,e
        jr .line
.end:   xor a                   ; 10 lines outside at either end
        ld e,10
.z:     ld (hl),a
        ld (bc),a
        inc l
        dec c
        dec e
        jr nz,.z
        ret

