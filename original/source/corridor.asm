; ============================================================================
;  In and out of a station: a corridor in true perspective, 25 pictures per second
;
;  Every picture is drawn from scratch. A column of the walls, or a row of floor and
;  ceiling, looks at one place of the corridor. How far away that is never changes, so
;  "distance + way flown" leads straight to what is there (rib, gap, panel, lamp), and
;  that to a prepared pattern. The walls consist of four different lines only; registers
;  hold them and are pushed onto the screen.
;  Nobody needs the polygon kernel in the meantime: this code borrows its place in the
;  fast memory (see "corridor" in tunnel.asm) and lies in the art's bank otherwise.
;
;  The kind of a place: bits 0-2 dim, lit, rib (none: a dark joint); bit 3 a lamp in the
;  slot of the wall; bits 4-6: 0 = not lit at all, 1..7 = shape of arrow and ceiling lamp.
; ============================================================================
CORPROF     EQU STARLST         ; way modulo 256 -> kind: two segments. Nobody needs the stars now
; lower halves of pages in the polygon buffer
CORPHASE    EQU #A100           ; column -> its distance, 128 steps per segment
CORKIND     EQU #A200           ; column -> kind in this picture
CORLINE     EQU #A300           ; the walls' four lines: 2 spare bytes, columns 0-13; at +64 the right wall
CORSLOT     EQU #A400           ; lamps of the columns 0-12, at +16 the rails
CORPAT      EQU #A800           ; pages 1, 2, 4: kind -> rows of floor (odd) and ceiling (even columns)
CORARROW    EQU #AB00           ; the middle of the floor: shape * 16 + row of cells, at +8 mirrored
CORCLAMP    EQU #AD00           ; the same for the ceiling
CORCOLS     EQU 112             ; columns in use: the last ones before the middle stay dark
CORSAFE     EQU STACK-32        ; what lies below may be hit by interrupts

; eight pixels of line n of both walls: D, E, B = which of them are dim, lit, rib
    MACRO CORMIX n_
        ld a,(hl)
        inc l
        and d
        ld c,a
        ld a,(hl)
        inc l
        and e
        or c
        ld c,a
        ld a,(hl)
        inc l
        and b
        or c
        ld (ix+n_*16),a
        exx
        ld l,a
        ld a,(hl)
        exx
        ld (iy+n_*16),a
    ENDM
; line of the left wall in cell row r of a third: w words, the first one BC, DE, BC', DE', IY, IX, HL'
    MACRO CORLEFT r_,w_
        ld l,r_*32+w_*2
        ld sp,hl
      IF w_ > 2
        exx
       IF w_ > 6
        push hl
       ENDIF
       IF w_ > 5
        push ix
       ENDIF
       IF w_ > 4
        push iy
       ENDIF
       IF w_ > 3
        push de
       ENDIF
        push bc
        exx
      ENDIF
      IF w_ > 1
        push de
      ENDIF
        push bc
    ENDM
    MACRO CORRIGHT r_,w_
        ld l,low (r_*32+32)
        ld sp,hl
        push bc
      IF w_ > 1
        push de
      ENDIF
      IF w_ > 2
        exx
        push bc
       IF w_ > 3
        push de
       ENDIF
       IF w_ > 4
        push iy
       ENDIF
       IF w_ > 5
        push ix
       ENDIF
       IF w_ > 6
        push hl
       ENDIF
        exx
      ENDIF
    ENDM
; line n of a row of cells of floor or ceiling, from corner to corner
    MACRO CORROW n_
        exx
        ld a,(hl)               ; what is there
        ld e,a
        ld c,l
        dec l
        dec l
        and 7
        or high CORPAT
        ld b,a
        ld a,(bc)               ; its pattern in this line
        exx
        ld d,a
        ld e,a
        ld l,b                  ; corner at the right: end of the wall, dark edge, start of the pattern
      IF (n_&3) == 0
        ld a,(hl)
        and #3F
      ENDIF
      IF (n_&3) == 1
        ld a,e
        xor (hl)
        and #0F
        xor e
        and #8F
      ENDIF
      IF (n_&3) == 2
        ld a,e
        xor (hl)
        and #03
        xor e
        and #E3
      ENDIF
      IF (n_&3) == 3
        ld a,e
        and #F8
      ENDIF
        ld (hl),a
        ld sp,hl
corJ_n_: jr $+2
        DUP 13+(n_>>2)
        push de
        EDUP
        ld sp,CORSAFE
        ld l,c                  ; corner at the left
      IF (n_&3) == 0
        ld a,(hl)
        and #FC
      ENDIF
      IF (n_&3) == 1
        ld a,e
        xor (hl)
        and #F0
        xor e
        and #F1
      ENDIF
      IF (n_&3) == 2
        ld a,e
        xor (hl)
        and #C0
        xor e
        and #C7
      ENDIF
      IF (n_&3) == 3
        ld a,e
        and #1F
      ENDIF
        ld (hl),a
        inc l                   ; an interrupt behind the last push may have hit these two
        ld (hl),e
        inc l
        ld (hl),e
        ld a,iyl                ; the middle: arrow or lamp
        ld l,a
        exx
        ld a,e
        and #70
        or iyh
        ld e,a
        ld a,(de)
        exx
        ld (hl),a
        inc l
        exx
        set 3,e
        ld a,(de)
        exx
        ld (hl),a
        exx                     ; seams, unless it is dark here
        ld a,b
        and 7
        exx
        jr z,.dark
        ld a,ixl
        ld l,a
        ld a,e
        or 1<<n_
        ld (hl),a
        ld a,ixh
        ld l,a
        ld a,e
        or 128>>n_
        ld (hl),a
.dark:
corI_n_: inc h
    ENDM

        DISP COR
        INCLUDE "data/corridor.inc"
        ASSERT high corWall == high (corWall+CORCOLS/8*12)
; B = 0: out, 1: in; C = number of the star system. The art's bank is there
corRun: ld hl,(STACK-2)         ; an interrupt behind the last push of the first line hits this word
        push hl
        push bc
        ld a,c                  ; nine colours
        and 3
        ld e,a
        add a,a
        add a,a
        add a,a
        add a,e
        ld e,a
        ld d,0
        ld ix,corColours
        add ix,de
        push ix
        ld hl,artCorTab
        ld ix,.pages
.tab:   ld d,(ix+0)
        inc ix
        ld e,0
        ld bc,128
        ldir
        ld a,d
        cp high CORCLAMP
        jr nz,.tab
        ld hl,corRuns
        ld de,CORPROF
.run:   ld b,(hl)
        inc hl
        ld a,(hl)
        inc hl
.fill:  ld (de),a
        inc e
        djnz .fill
        ld a,e
        or a
        jr nz,.run
        BANK 7                  ; empty views, then the colours
        xor a
        call viewFill
        ld hl,#4000
        call .clear
        ld hl,SCR
        call .clear
        pop ix
        ld hl,#5800
        call .paint
        ld hl,SCR+#1800
        call .paint
        ; ---- the course of things
        pop af                  ; (B: out or in)
        ld (corMode),a
        or a
        ld hl,corOut
        jr z,.s
        ld hl,corIn
.s:     ld de,corWay
        ld bc,6
        ldir
.step:  ld de,corLeft
        ld a,(hl)
        or a
        jp z,.end
        ldi
        ldi
        ldi
        push hl
.pic:   ld hl,corSpeed
        ld a,(corGain)
        add a,(hl)
        ld (hl),a
        ld e,a
        ld d,0
        ld hl,corTime
        add a,(hl)
        ld (hl),a
        ld hl,(corWay)
        or a
        sbc hl,de
        jr nc,.far
        ld hl,0
.far:   ld (corWay),hl
        call corEdge            ; where the corridor ends or begins
        push af
        ld a,(corDawn)          ; the light goes on or off
        ld l,a
        rla
        sbc a,a
        ld h,a
        DUP 4
        add hl,hl
        EDUP
        ld de,(corLight)
        add hl,de
        ld (corLight),hl
        call corEdge
        ld c,a
        pop af
        ld b,a
        ld a,(corMode)
        or a
        jr nz,.in
        ld a,b
        cp c
        jr nc,.lit
        ld c,b                  ; it is the end of the corridor that we see
.lit:   ld b,0
.in:    sbc a,a
        ld (corOpen),a
        call corDraw
        ld a,(corOpen)
        or a
        call nz,corSpace
        ld a,1
        ld (flipReq),a
.wait:  halt
        ld a,(flipReq)
        or a
        jr nz,.wait
        ld hl,corLeft
        dec (hl)
        jp nz,.pic
        pop hl
        jp .step
.end:   pop hl
        ld (STACK-2),hl
        ret
.pages: DB high CORPHASE,high CORPAT+1,high CORPAT+2,high CORPAT+4,high CORARROW,high CORCLAMP
.clear: ld d,h
        ld e,l
        inc e
        ld bc,VROWS*256-1
        ld (hl),0
        ldir
        ret
; IX -> colours of walls, floor, ceiling, slot, arrows, lamps, and of walls, floor, ceiling further
; away; HL -> attributes
.paint: ld b,0                  ; row
.pr:    ld a,b
        cp 8
        jr c,.up
        cpl
        and 15
.up:    add a,a
        inc a
        ld c,a                  ; so many columns are wall
        ld d,0
.pc:    ld a,d
        bit 4,a
        jr z,.half
        xor 31
.half:  cp c
        jr c,.wall
        cp 15
        jr z,.mid
        ld a,c
        cp CORNEAR
        jr nc,.deep
        bit 3,b
        ld a,(ix+2)
        jr z,.put
        ld a,(ix+1)
        jr .put
.deep:  bit 3,b
        ld a,(ix+8)
        jr z,.put
        ld a,(ix+7)
        jr .put
.mid:   bit 3,b
        ld a,(ix+5)
        jr z,.put
        ld a,(ix+4)
        jr .put
.wall:  ld e,a
        ld a,c
        cp 15
        ld a,(ix+3)
        jr z,.put
        ld a,e
        cp CORNEAR
        ld a,(ix+0)
        jr c,.put
        ld a,(ix+6)
.put:   ld (hl),a
        inc hl
        inc d
        bit 5,d
        jr z,.pc
        inc b
        bit 4,b
        jr z,.pr
        ret

; way to the exit or from the entrance, how far the light reaches, speed, place; then steps:
; pictures, gain in speed, light / 16
corOut: DW 1463,213
        DB 0,0
        DB 12,0,10, 24,2,0, 14,0,0, 0
corIn:  DW 1250,2100
        DB 40,0
        DB 32,0,0, 10,-4,0, 4,0,0, 12,0,-10, 0
corWay:     DW 0
corLight:   DW 0
corSpeed:   DB 0
corTime:    DB 0
corLeft:    DB 0
corGain:    DB 0
corDawn:    DB 0
corMode:    DB 0
corOpen:    DB 0                ; <> 0: we can see the way out
corTop:     DB 0                ; first page of the screen being drawn

; the way out: white cells and some stars behind it
corSpace:
        ld a,(corDraw.lim+1)    ; first column behind the last wall
        ld e,a
        add a,7
        rrca
        rrca
        rrca
        and 31
        ld c,a                  ; first column of cells
        ld a,e
        add a,15
        and #F0
        ld l,a
        rrca
        rrca
        rrca
        sub 16                  ; -rows
        jr nc,.stars
        neg
        ld b,a
        ld h,0
        add hl,hl
        ld a,(corTop)
        add a,#18
        add a,h
        ld h,a
        ld a,l
        add a,c
        ld l,a
        ld a,16
        sub c
        ld c,a
.row:   push hl
        ld d,c
        ld a,#47
.cell:  ld (hl),a
        inc l
        ld (hl),a
        inc l
        dec d
        jp nz,.cell
        pop hl
        ld a,l
        add a,32
        ld l,a
        jr nc,.nc
        inc h
.nc:    djnz .row
.stars: ld hl,corStars
.star:  ld a,(hl)
        inc hl
        inc a
        ret z
        cp e                    ; hidden by the wall?
        ld a,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld c,(hl)
        inc hl
        jr c,.star
        ld b,a
        ld a,(corTop)
        add a,d
        ld d,a
        ld a,e
        ld e,b
        ex de,hl
        ld (hl),c
        ex de,hl
        ld e,a
        jr .star

; HL = distance -> A = column where the wall is that far away: 128 - 27307/HL, at least 0
corEdge:
        ld de,214
        or a
        sbc hl,de
        ld a,0
        ret c
        add hl,de
        ex de,hl
        ld hl,27307>>7
        ld bc,7*256+(27307&127)*2
.l:     sla c
        adc hl,hl
        sbc hl,de
        jr nc,.one
        add hl,de               ; (carry again)
.one:   rla
        djnz .l
        inc a
        ret

; ---------------------------------------------------------------- one picture
; B = first lit column, C = the one behind the last, (corTime) = place
corDraw:
        ld (.lim+1),bc
        ld a,(dispbit)          ; 0: bank 5 is on show, so we draw in bank 7
        or a
        ld a,high SCR
        jr z,.top
        ld a,#40
.top:   ld (corTop),a
        ; ---- what is there in every column
        ld hl,CORPHASE
        ld b,high CORPROF
        ld a,(corTime)
        ld e,a
        ld d,CORCOLS/8
.kind:  DUP 8
        ld a,(hl)
        add a,e
        ld c,a
        ld a,(bc)
        inc h
        ld (hl),a
        dec h
        inc l
        EDUP
        dec d
        jp nz,.kind
        ; ---- where the light ends: darkness, and a bright frame around it
.lim:   ld bc,0
        inc h                   ; CORKIND
        ld a,c
        cp CORCOLS+1
        jr nc,.near
        ld l,a
.dark:  bit 7,l
        jr nz,.frame
        ld (hl),0
        inc l
        jr .dark
.frame: ld a,128
        sub c
        rrca
        rrca
        rrca
        and 31
        ld d,a
        ld l,c
.fr:    ld a,l
        cp b
        jr z,.near
        dec l
        ld (hl),CORRIM
        dec d
        jr nz,.fr
.near:  ld a,b
        or a
        jr z,.lines
        ld l,b
        ld a,128
        sub b
        rrca
        rrca
        rrca
        and 31
        jr nz,.w
        inc a
.w:     ld d,a
.nr:    ld a,l
        cp c
        jr nc,.nz
        ld (hl),CORRIM
        inc l
        dec d
        jr nz,.nr
.nz:    ld l,b
.nd:    dec l
        ld (hl),0
        jr nz,.nd
        ; ---- four lines of the walls
.lines: ld a,low corWall
        ld (.wall+1),a
        xor a
        ld (.from+1),a
        ld ix,CORLINE+2
        ld iy,CORLINE+64+2+13
        exx
        ld h,high MIRROR
        exx
.col:
.from:  ld hl,CORKIND
        DUP 8                   ; which of the eight pixels are dim, lit, rib, lamp
        ld a,(hl)
        inc l
        rra
        rl d
        rra
        rl e
        rra
        rl b
        rra
        rl c
        EDUP
        ld a,l
        ld (.from+1),a
        ld h,high CORSLOT
        ld a,ixl
        sub low (CORLINE+2)
        ld l,a
        ld (hl),c
        set 4,l
        ld a,d
        or e
        or b
        ld (hl),a
.wall:  ld hl,corWall
        CORMIX 0
        CORMIX 1
        CORMIX 2
        CORMIX 3
        ld a,l
        ld (.wall+1),a
        dec iyl
        inc ixl
        ld a,ixl
        cp low (CORLINE+2+CORCOLS/8)
        jp nz,.col
        ; ---- left wall. Behind the last push of a line an interrupt may hit the end of the
        ; line above: the right wall comes later
        ld (.sp1+1),sp
        ld a,(corTop)
        ld h,a
        ld a,low (CORLINE+2)
.lq:    ld (.lsp+1),a
.lsp:   ld sp,CORLINE+2
        pop bc
        pop de
        exx
        pop bc
        pop de
        exx
        pop iy
        pop ix
        exx
        pop hl
        exx
.ltw:   CORLEFT 0,1
        CORLEFT 1,2
        CORLEFT 2,3
        CORLEFT 3,4
        CORLEFT 4,5
        CORLEFT 5,6
        CORLEFT 6,7
        set 3,h
        CORLEFT 1,7
        CORLEFT 2,6
        CORLEFT 3,5
        CORLEFT 4,4
        CORLEFT 5,3
        CORLEFT 6,2
        CORLEFT 7,1
        res 3,h
        ld a,h
        xor 4
        ld h,a
        and 4
        jp nz,.ltw
        inc h
        ld a,(.lsp+1)
        add a,16
        cp low (CORLINE+2+64)
        jp nz,.lq
        ; ---- right wall
        ld a,(corTop)
        ld h,a
        ld a,low (CORLINE+64+2)
.rq:    ld (.rsp+1),a
.rsp:   ld sp,CORLINE+64+2
        exx
        pop hl
        pop ix
        pop iy
        pop de
        pop bc
        exx
        pop de
        pop bc
.rtw:   CORRIGHT 0,1
        CORRIGHT 1,2
        CORRIGHT 2,3
        CORRIGHT 3,4
        CORRIGHT 4,5
        CORRIGHT 5,6
        CORRIGHT 6,7
        set 3,h
        CORRIGHT 1,7
        CORRIGHT 2,6
        CORRIGHT 3,5
        CORRIGHT 4,4
        CORRIGHT 5,3
        CORRIGHT 6,2
        inc h
        CORRIGHT 7,1
        dec h
        res 3,h
        ld a,h
        xor 4
        ld h,a
        and 4
        jp nz,.rtw
        inc h
        ld a,(.rsp+1)
        add a,16
        cp low (CORLINE+2+128)
        jp nz,.rq
.sp1:   ld sp,0
        ; an interrupt behind the first or the ninth line of the left wall hits the end of the slot;
        ; two lines there are never drawn
        ld a,(corTop)
        add a,8+5
        ld h,a
        ld l,30
        call .two
        ld a,h
        xor 15
        ld h,a
        ld l,#FE
        call .two
        ; ---- lamps and rails in the slot between the walls' halves
        ld a,(corTop)
        add a,7
        ld (.up+1),a
        inc a
        ld (.down+1),a
        ld de,corSlot
        ld c,0                  ; column
.sl:    ld a,(de)               ; lines with lamp
        inc de
        ld (.n1+1),a
        ld (.n2+1),a
        ld a,(.down+1)
        ld l,a
        ld a,(de)               ; line of the rail
        inc de
        push de
        add a,l
        ld (.r1+1),a
        xor 15
        ld (.r2+1),a
        ld h,high CORSLOT
        ld l,c
        ld d,(hl)
        set 4,l
        ld e,(hl)
        ld a,c
        call .side
        ld h,high MIRROR
        ld l,d
        ld d,(hl)
        ld l,e
        ld e,(hl)
        ld a,31
        sub c
        call .side
        pop de
        inc c
        ld a,c
        cp 13
        jr c,.sl
        jr .seams
.two:   xor a                   ; two bytes in two lines
        ld (hl),a
        inc l
        ld (hl),a
        inc h
        ld (hl),a
        dec l
        ld (hl),a
        ret
.side:  ld l,a
.down:  ld h,0
.n1:    ld b,0
.d:     ld (hl),d
        inc h
        djnz .d
.r1:    ld h,0
        ld (hl),e
        add a,224
        ld l,a
.up:    ld h,0
.n2:    ld b,0
.u:     ld (hl),d
        dec h
        djnz .u
.r2:    ld h,0
        ld (hl),e
        ret
        ; ---- seams of the walls: strokes of four pixels, two of them per column of cells
.seams: ld a,(.down+1)
        ld h,a
        ld l,32+11
        ld d,high CORKIND
        ld b,12
.se:    ld a,l                  ; nothing to be seen there?
        and 15
        add a,a
        add a,a
        add a,a
        add a,4
        ld e,a
        ld a,(de)
        and 7
        jr z,.no
        ld a,(hl)               ; below, left
        or #0F
        ld (hl),a
        inc h
        ld a,(hl)
        or #F0
        ld (hl),a
        ld a,l
        xor 31
        ld l,a
        ld a,(hl)               ; right
        or #0F
        ld (hl),a
        dec h
        ld a,(hl)
        or #F0
        ld (hl),a
        ld a,h                  ; above, right
        xor 15
        ld h,a
        ld a,l
        xor #E0
        ld l,a
        ld a,(hl)
        or #F0
        ld (hl),a
        dec h
        ld a,(hl)
        or #0F
        ld (hl),a
        ld a,l
        xor 31
        ld l,a
        ld a,(hl)               ; left
        or #F0
        ld (hl),a
        inc h
        ld a,(hl)
        or #0F
        ld (hl),a
        ld a,h
        xor 15
        ld h,a
        ld a,l
        xor #E0
        ld l,a
.no:    dec l                   ; next column, two lines further from the middle
        inc h
        inc h
        ld a,h
        and 7
        jr nz,.nx
        ld a,h
        sub 8
        ld h,a
        ld a,l
        add a,32
        ld l,a
.nx:    djnz .se
        ; ---- floor and ceiling
        ld a,#25                ; dec h: the ceiling's lines go up
        ld bc,8*256+low -32
        call corDir
        ld a,(corTop)
        add a,7
        ld h,a
        ld iy,1*256+6*32+15     ; row of cells counted from the middle; place of the middle
        exx
        ld hl,CORKIND+CORCOLS-2
        ld d,high CORCLAMP
        call corFlat
        ld a,#24                ; inc h
        ld bc,low(-8)*256+32
        call corDir
        ld a,(corTop)
        add a,8
        ld h,a
        ld iy,1*256+1*32+15
        exx
        ld hl,CORKIND+CORCOLS-1
        ld d,high CORARROW
; 56 lines from the middle to the edge. HL -> kinds, D = table of the middle; other set: H = page
; of the first line
corFlat:
        exx
        ld (.sp+1),sp
.row:   ld a,iyl
        sub iyh
        ld ixl,a                ; places in the line: seam at the left
        sub iyh
        ld c,a                  ; corner at the left
        ld a,iyl
        inc a
        add a,iyh
        ld ixh,a                ; seam at the right
        add a,iyh
        ld b,a                  ; corner at the right
        ld a,14                 ; so many pushes are too many
        sub iyh
        sub iyh
        ld (corJ_0+1),a
        ld (corJ_1+1),a
        ld (corJ_2+1),a
        ld (corJ_3+1),a
        ld (corJ_4+1),a
        ld (corJ_5+1),a
        ld (corJ_6+1),a
        ld (corJ_7+1),a
        CORROW 0
        CORROW 1
        CORROW 2
        CORROW 3
        inc b
        dec c
        CORROW 4
        CORROW 5
        CORROW 6
        CORROW 7
        ld a,h
corBack:
        add a,0
        ld h,a
        ld a,iyl
corNext:
        add a,0
        ld iyl,a
        inc iyh
        ld a,iyh
        cp 8
        jp nz,corFlat.row
corFlat.sp:
        ld sp,0
        ret
; A = inc h or dec h, B = way back to the first line of the next cells, C = to the next row
corDir: ld (corI_0),a
        ld (corI_1),a
        ld (corI_2),a
        ld (corI_3),a
        ld (corI_4),a
        ld (corI_5),a
        ld (corI_6),a
        ld (corI_7),a
        ld a,b
        ld (corBack+1),a
        ld a,c
        ld (corNext+1),a
        ret
        ASSERT $ <= COR+CORLEN
corLast:
        ENT
