; ============================================================================
;  Hyperspace: 50 pictures per second
;
;  A still picture of numbered bands on each screen, the second one shifted by half a
;  band, both shaded with threads that follow the stream. All
;  movement comes from the table that gives every pair of neighbouring bands its colours
;  of the moment.
; ============================================================================
TUNNUM      EQU POLYBUF         ; numbers of the cells: 4 lower halves of pages per screen
TUNRAMP     EQU POLYBUF+#800    ; colours of the bands, twice
TUNSET      EQU POLYBUF+#840    ; the colours this time (BANDS of them, see artRamps)
TUNPAIR     EQU POLYBUF+#900    ; colours of a cell: 0-17 band n and the next one, 31 the hole, 32-49 both
WHIRLS      EQU 150             ; pictures

whirl:  ld a,(sysNo)
        push af
        BANK 7                  ; both views go black
        xor a
        call viewFill
        ld hl,artWhirl
        ld a,high SCR
        ld de,TUNNUM
        call .unpack
        ld a,#40
        ld de,TUNNUM+#400
        call .unpack
        pop af
        call artRamp
        BANK 7
        ld a,1
        ld (minTicks),a
        ld ix,0                 ; IXL = time in half bands, IXH = pictures so far
.frame: ld a,ixh                ; the bands light up one after the other
        cp BANDS
        jr nc,.lit
        ld e,a
        ld d,0
        ld hl,TUNSET
        add hl,de
        ld a,(hl)
        call .band
.lit:   ld a,WHIRLS             ; and go out like that
        sub ixh
        cp BANDS+1
        jr nc,.on
        dec a
        ld e,a
        ld d,0
        xor a
        call .band
.on:    ; ---- time: always an odd step, the two pictures take turns
        ld a,ixl
        inc a
        cp 2*BANDS
        jr c,.wrap
        xor a
.wrap:  ld c,a
        ld a,(dispbit)          ; 0: bank 5 is on show, so we draw in bank 7 = the first picture
        rrca
        rrca
        rrca
        xor c
        and 1
        ld a,c
        jr z,.par
        inc a
        cp 2*BANDS
        jr c,.par
        xor a
.par:   ld ixl,a
        ; ---- colours of all pairs
        srl a
        add a,low TUNRAMP
        ld l,a
        ld h,high TUNRAMP
        ld de,TUNPAIR
        ld b,BANDS/2
.pair:  ld a,(hl)               ; even number: paper, the next one ink
        inc l
        add a,a
        add a,a
        add a,a
        or #40
        ld c,a
        set 5,e                 ; (ink black: the hole)
        ld (de),a
        res 5,e
        or (hl)
        ld (de),a
        inc e
        ld a,(hl)               ; odd: the other way round
        inc l
        or #40
        ld c,a
        set 5,e
        ld (de),a
        res 5,e
        ld a,(hl)
        add a,a
        add a,a
        add a,a
        or c
        ld (de),a
        inc e
        djnz .pair
        ld a,(dispbit)
        or a
        ld hl,TUNNUM
        ld de,SCR+#1800
        jr z,.f
        ld hl,TUNNUM+#400
        ld de,#5800
.f:     push ix
        call tunFill
        pop ix
        ld a,1
        ld (flipReq),a
.w:     halt
        ld a,(flipReq)
        or a
        jr nz,.w
        inc ixh
        ld a,ixh
        cp WHIRLS
        jp c,.frame
; ---- leave everything as the space scenes expect it
tunnelEnd:
        BANK 7
        ld a,DIRTY
        call viewFill
        xor a
        ld (DLIST),a
        ld (DLIST+512),a
        ld (starCnt),a
        ld (starCnt+1),a
        ld h,high POLYBUF
        ld c,17
.cl:    ld l,0
        ld b,128
.cb:    ld (hl),0
        inc l
        djnz .cb
        inc h
        dec c
        jr nz,.cl
        ld a,2
        ld (minTicks),a
        jp gameBank
whirl.band:
        ld hl,TUNRAMP           ; colour A for band E
        add hl,de
        ld (hl),a
        ld e,BANDS
        add hl,de
        ld (hl),a
        ret
; HL -> 64 lines of 32 bytes and 256 numbers, A = page of the screen, DE = place for the numbers
whirl.unpack:
        ld (.scr+1),a
        push de
        ld c,0                  ; line
.line:  push bc
        BANK ARTBANK
        ld de,ROWBUF
        ld bc,32
        ldir
        BANK 7
        pop bc
        push hl
        call .addr
        ld a,c
        ld hl,ROWBUF
        ld bc,32
        ldir
        ld c,a
        cpl                     ; the same line upside down: there odd and even bands change places
        and 127
        push bc
        ld c,a
        call .addr
        pop bc
        ld a,e
        add a,31
        ld e,a
        ld hl,ROWBUF
        ld b,32
        exx                     ; every byte mirrored
        ld h,high MIRROR
        exx
.rev:   ld a,(hl)
        inc l
        exx
        ld l,a
        ld a,(hl)
        exx
        cpl
        ld (de),a
        dec e
        djnz .rev
        pop hl
        inc c
        ld a,c
        cp 64
        jr c,.line
        ; ---- numbers: the first half as it is, the second one backwards
        BANK ARTBANK
        pop de
        call tunNum
        jp tunNum
.addr:  push hl                 ; line C -> DE on the screen .scr
        ld l,c
        ld h,high YLO
        ld e,(hl)
        inc h
        ld a,(hl)
        and #1F
.scr:   or 0
        ld d,a
        pop hl
        ret

; ---- in and out of a station (corridor.asm): it borrows memory from the polygon kernel
COR         EQU #8100           ; the kernel's part between the sky and the interrupt routine
CORLEN      EQU #C00
CORSAVE     EQU LUT_PLANET      ; stays here for the time: loadSystem fills these tables anew
        ASSERT COR >= drawSky && COR+CORLEN <= isr && CORSAVE+CORLEN <= TILES
; A = 0: out, 1: in
corridor:
        ld b,a
        ld a,(sysNo)
        ld c,a
        push bc
        ld hl,COR
        ld de,CORSAVE
        ld bc,CORLEN
        ldir
        BANK ARTBANK
        ld hl,artCor
        ld de,COR
        ld bc,artCorEnd-artCor
        ldir
        pop bc
        call corRun
        ld hl,CORSAVE
        ld de,COR
        ld bc,CORLEN
        ldir
        jp tunnelEnd
