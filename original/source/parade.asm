; ============================================================================
;  Title page: one ship after the other shoots into view, turns around in the
;  middle of the stage and shoots away again (bank 6)
;
;  A ship always flies along its nose. Its place is the middle plus some way along
;  the nose; what is missing of that way shrinks by an eighth per tick when it comes,
;  and the way grows by a quarter per tick when it leaves.
; ============================================================================
SHOWTURN    EQU 20              ; ticks: it begins to turn
SHOWLEAVE   EQU 204             ; it has seen enough and leaves
SHOWNEXT    EQU 240             ; here comes the next one
SHOWLEAN    EQU 32              ; ticks until it has banked fully and turns at full speed
SHOW        EQU OBJS+O_SIZE

showShip:
        ld a,(dt)
        ld b,a
.tick:  push bc
        ld hl,showT
        inc (hl)
        ld a,(hl)
        cp SHOWNEXT
        call nc,nextShip
        ld hl,(showWay)
        ld d,h
        ld e,l
        sra d
        rr e
        sra d
        rr e
        ld a,(showT)
        cp SHOWLEAVE
        jr nc,.leave
        sra d
        rr e
        or a                    ; it comes: way -= way / 8, and way is negative
        sbc hl,de
        ld (showWay),hl
        ld c,a                  ; how much it banks: 0..SHOWLEAN..0
        sub SHOWTURN
        jr nc,.turn
        xor a
.turn:  ld b,a
        ld a,SHOWLEAVE
        sub c
        cp b
        jr c,.min
        ld a,b
.min:   cp SHOWLEAN
        jr c,.lean
        ld a,SHOWLEAN
.lean:  ld (showLean),a
        ld c,a                  ; angle += bank * turn
        ld a,(showSpin)
        MUL16
        ex de,hl
        or a
        sbc hl,de
        ld de,(showDir)
        add hl,de
        ld (showDir),hl
        jr .done
.leave: ld a,h                  ; far enough?
        cp 64
        jr nc,.done
        add hl,de
        ld de,4
        add hl,de
        ld (showWay),hl
.done:  pop bc
        djnz .tick

        ; ---- how it lies: E = right, U = (0,ct,-st), F = (0,st,ct); st, ct: tilted towards us
        ; nose = E * sin + F * cos, right = E * cos - F * sin, up = U * cb + right * sb
        ld a,(showDir+1)
        ld hl,showSin
        call sinCos
        ld a,(showLean)
        srl a
        add a,4
        call sinCos
        ld a,(showSpin)         ; it leans into the turn
        rla
        ld a,(showLean)
        jr nc,.right
        neg
.right: call sinCos
        ld ix,SHOW
        ld a,(showSin)
        ld (ix+O_NOSE),0
        ld (ix+O_NOSE+1),a
        ld a,(showSin+1)
        ld c,a
        ld a,(showSin+2)
        call prod
        ld (ix+O_NOSE+2),l
        ld (ix+O_NOSE+3),h
        ld a,(showSin+3)
        call prod
        ld (ix+O_NOSE+4),l
        ld (ix+O_NOSE+5),h
        ld a,(showSin+4)
        call prod
        ld (ix+O_UP),l
        ld (ix+O_UP+1),h
        ld a,(showSin)
        ld c,a
        ld a,(showSin+4)
        call prod
        ld a,l
        rla
        ld a,h
        adc a,0
        ld c,a                  ; sin * sb
        ld a,(showSin+3)
        call prod
        push hl
        ld a,(showSin+2)
        call prod
        push hl
        ld a,(showSin+5)
        ld c,a
        ld a,(showSin+3)
        call prod
        pop de
        or a
        sbc hl,de
        ld (ix+O_UP+2),l
        ld (ix+O_UP+3),h
        ld a,(showSin+2)
        call prod
        pop de
        add hl,de
        ex de,hl
        ld hl,0
        or a
        sbc hl,de
        ld (ix+O_UP+4),l
        ld (ix+O_UP+5),h

        ; ---- and where it is
        ld a,(ix+O_NOSE+1)
        call along
        ld (ix+O_POS),l
        ld (ix+O_POS+1),h
        ld a,(ix+O_NOSE+3)
        call along
        ld (ix+O_POS+2),l
        ld (ix+O_POS+3),h
        ld a,(ix+O_NOSE+5)
        call along
        ld a,(showZ)
        add a,h
        ld h,a
        ld (ix+O_POS+4),l
        ld (ix+O_POS+5),h
        ret

; A = angle -> sine and cosine at HL, HL += 2
sinCos: ex de,hl
        ld h,high sin6
        ld l,a
        ldi
        ld h,high sin6          ; (after the last sine, LDI went on to the next page)
        add a,64
        ld l,a
        ldi
        ex de,hl
        ret
; HL = A * C / 64, 8.8
prod:   MUL16
        ex de,hl
        or a
        sbc hl,de
        add hl,hl
        add hl,hl
        add hl,hl
        ret
; HL = way * A / 64
along:  ld de,(showWay)
        ld c,a
        or a
        jp p,.p
        neg
.p:     add a,a
        add a,a
        ld hl,0
        ld b,6
.l:     sra d
        rr e
        add a,a
        jr nc,.n
        add hl,de
.n:     djnz .l
        bit 7,c
        ret z
        ex de,hl
        ld hl,0
        or a
        sbc hl,de
        ret

nextShip:
        xor a
        ld (showT),a
        ld (showLean),a
        ld a,(paradeNo)
.again: ld l,a
        inc a
        ld (paradeNo),a
        ld h,0
        ld d,h
        ld e,l
        add hl,hl
        add hl,hl
        add hl,hl
        ld de,parade
        add hl,de
        ld a,(hl)
        inc a
        jr z,.again             ; (A = 0: from the beginning)
        dec a
        ld ix,SHOW
        ld (ix+O_MODEL),a
        ld (ix+O_DRAW),a
        ld (ix+O_FIXED),1
        ld (ix+O_TYPE),OT_MODEL
        inc hl
        ld a,(hl)
        ld (ix+O_STYLE),a
        inc hl
        ld de,showDir
        xor a
        ld (de),a
        inc de
        ldi
        ldi                     ; showSpin
        ldi                     ; showZ
        ld (showWay),a
        ld c,(hl)
        inc hl
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld a,c
        ld (showWay+1),a
        call centred
        ld a,(SHOW+O_STYLE)
        ld c,a
        ld a,22
        jp showLine

; model, colour, direction it comes with (0 = away from us, 64 = to the right, 128 = towards us),
; turn (* 19 / 256 of a full one), distance / 256, way / 256, text
parade: DB MD_KESTREL,ST_PIRATE,132,17,7,-64
        DW pKestrel
        DB MD_HAULER,ST_TRADER,60,-14,7,-11
        DW pHauler
        DB MD_SHADE,ST_ALIEN,120,-17,7,-64
        DW pShade
        DB MD_LANCER,ST_POLICE,200,14,7,-11
        DW pLancer
        DB 255
pKestrel:   DB "KESTREL  PIRATE",0
pHauler:    DB "HAULER  TRADER",0
pShade:     DB "SHADE  ORIGIN UNKNOWN",0
pLancer:    DB "LANCER  POLICE",0
