; written by tools/translate.py
showShip
; ld a,(dt)
	lda dt
; ld b,a
	sta rB
showShip__tick
; push bc
	lda rB
	pha
	lda rC
	pha
; ld hl,showT
	ldx #<showT
	stx rL
	ldx #>showT
	stx rH
; inc (hl)
	ldy #0
	lda (rL),y
	clc
	adc #1
	sta (rL),y
; ld a,(hl)
;;lda (rL),y
; cp SHOWNEXT
	cmp #<SHOWNEXT
; call nc,nextShip
	bcc *+5
	jsr nextShip
; ld hl,(showWay)
	ldx showWay
	stx rL
	ldx showWay+1
	stx rH
; ld d,h
	stx rD
; ld e,l
	ldx rL
	stx rE
; sra d
	ldx rD
	cpx #$80
	ror rD
; rr e
	ror rE
; sra d
	ldx rD
	cpx #$80
	ror rD
; rr e
	ror rE
; ld a,(showT)
	lda showT
; cp SHOWLEAVE
	cmp #<SHOWLEAVE
; jr nc,.leave
	jcs showShip__leave
; sra d
	ldx rD
	cpx #$80
	ror rD
; rr e
	ror rE
; or a
	sec
; sbc hl,de
	tax
	lda rL
	sbc rE
	sta rL
	lda rH
	sbc rD
	sta rH
	txa
; ld (showWay),hl
	ldx rL
	stx showWay
	ldx rH
	stx showWay+1
; ld c,a
	sta rC
; sub SHOWTURN
	sec
	sbc #<SHOWTURN
; jr nc,.turn
	jcs showShip__turn
; xor a
	lda #0
showShip__turn
; ld b,a
	sta rB
; ld a,SHOWLEAVE
	lda #<SHOWLEAVE
; sub c
	sec
	sbc rC
; cp b
	cmp rB
; jr c,.min
	jcc showShip__min
; ld a,b
	lda rB
showShip__min
; cp SHOWLEAN
	cmp #<SHOWLEAN
; jr c,.lean
	jcc showShip__lean
; ld a,SHOWLEAN
	lda #<SHOWLEAN
showShip__lean
; ld (showLean),a
	sta showLean
; ld c,a
	sta rC
; ld a,(showSpin)
	lda showSpin
; MUL16
	jsr z_mulp
; ld de,(showDir)
	ldx showDir
	stx rE
	ldx showDir+1
	stx rD
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; ld (showDir),hl
	ldx rL
	stx showDir
	ldx rH
	stx showDir+1
; jr .done
	jmp showShip__done
showShip__leave
; ld a,h
	lda rH
; cp 64
	cmp #<64
; jr nc,.done
	jcs showShip__done
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; ld de,4
	ldx #<4
	stx rE
	ldx #>4
	stx rD
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; ld (showWay),hl
	ldx rL
	stx showWay
	ldx rH
	stx showWay+1
showShip__done
; pop bc
	pla
	sta rC
	pla
	sta rB
; djnz .tick
	dec rB
	jne showShip__tick
; ld a,(showDir+1)
	lda 0+[showDir+1]
; ld hl,showSin
	ldx #<showSin
	stx rL
	ldx #>showSin
	stx rH
; call sinCos
	jsr sinCos
; ld a,(showLean)
	lda showLean
; srl a
	lsr @
; add a,4
	clc
	adc #<4
; call sinCos
	jsr sinCos
; ld a,(showSpin)
	lda showSpin
; rla
	rol @
; ld a,(showLean)
	lda showLean
; jr nc,.right
	jcc showShip__right
; neg
	eor #$FF
	clc
	adc #1
showShip__right
; call sinCos
	jsr sinCos
; ld ix,SHOW
	ldx #<SHOW
	stx rIXL
	ldx #>SHOW
	stx rIXH
; ld a,(showSin)
	lda showSin
; ld (ix+O_NOSE),0
	tax
	lda #<0
	ldy #[0+O_NOSE]
	sta (rIXL),y
	txa
; ld (ix+O_NOSE+1),a
	ldy #[[0+O_NOSE]+1]
	sta (rIXL),y
; ld a,(showSin+1)
	lda 0+[showSin+1]
; ld c,a
	sta rC
; ld a,(showSin+2)
	lda 0+[showSin+2]
; call prod
	jsr prod
; ld (ix+O_NOSE+2),l
	lda rL
	ldy #[[0+O_NOSE]+2]
	sta (rIXL),y
; ld (ix+O_NOSE+3),h
	lda rH
	ldy #[[0+O_NOSE]+3]
	sta (rIXL),y
; ld a,(showSin+3)
	lda 0+[showSin+3]
; call prod
	jsr prod
; ld (ix+O_NOSE+4),l
	lda rL
	ldy #[[0+O_NOSE]+4]
	sta (rIXL),y
; ld (ix+O_NOSE+5),h
	lda rH
	ldy #[[0+O_NOSE]+5]
	sta (rIXL),y
; ld a,(showSin+4)
	lda 0+[showSin+4]
; call prod
	jsr prod
; ld (ix+O_UP),l
	lda rL
	ldy #[0+O_UP]
	sta (rIXL),y
; ld (ix+O_UP+1),h
	lda rH
	ldy #[[0+O_UP]+1]
	sta (rIXL),y
; ld a,(showSin)
	lda showSin
; ld c,a
	sta rC
; ld a,(showSin+4)
	lda 0+[showSin+4]
; call prod
	jsr prod
; ld a,l
	lda rL
; rla
	rol @
; ld a,h
	lda rH
; adc a,0
	adc #<0
; ld c,a
	sta rC
; ld a,(showSin+3)
	lda 0+[showSin+3]
; call prod
	jsr prod
; push hl
	lda rH
	pha
	lda rL
	pha
; ld a,(showSin+2)
	lda 0+[showSin+2]
; call prod
	jsr prod
; push hl
	lda rH
	pha
	lda rL
	pha
; ld a,(showSin+5)
	lda 0+[showSin+5]
; ld c,a
	sta rC
; ld a,(showSin+3)
	lda 0+[showSin+3]
; call prod
	jsr prod
; pop de
	tax
	pla
	sta rE
	pla
	sta rD
; or a
	sec
; sbc hl,de
	lda rL
	sbc rE
	sta rL
	lda rH
	sbc rD
	sta rH
; ld (ix+O_UP+2),l
	lda rL
	ldy #[[0+O_UP]+2]
	sta (rIXL),y
; ld (ix+O_UP+3),h
	lda rH
	ldy #[[0+O_UP]+3]
	sta (rIXL),y
; ld a,(showSin+2)
	lda 0+[showSin+2]
; call prod
	jsr prod
; pop de
	pla
	sta rE
	pla
	sta rD
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; ex de,hl
	ldx rE
	ldy rL
	sty rE
	ldx rD
	ldy rH
	sty rD
; ld hl,0
	ldx #0
; or a
	sec
; sbc hl,de
	txa
	sbc rE
	sta rL
	txa
	sbc rD
	sta rH
; ld (ix+O_UP+4),l
	lda rL
	ldy #[[0+O_UP]+4]
	sta (rIXL),y
; ld (ix+O_UP+5),h
	lda rH
	ldy #[[0+O_UP]+5]
	sta (rIXL),y
; ld a,(ix+O_NOSE+1)
	ldy #[[0+O_NOSE]+1]
	lda (rIXL),y
; call along
	jsr along
; ld (ix+O_POS),l
	lda rL
	ldy #[0+O_POS]
	sta (rIXL),y
; ld (ix+O_POS+1),h
	lda rH
	ldy #[[0+O_POS]+1]
	sta (rIXL),y
; ld a,(ix+O_NOSE+3)
	ldy #[[0+O_NOSE]+3]
	lda (rIXL),y
; call along
	jsr along
; ld (ix+O_POS+2),l
	lda rL
	ldy #[[0+O_POS]+2]
	sta (rIXL),y
; ld (ix+O_POS+3),h
	lda rH
	ldy #[[0+O_POS]+3]
	sta (rIXL),y
; ld a,(ix+O_NOSE+5)
	ldy #[[0+O_NOSE]+5]
	lda (rIXL),y
; call along
	jsr along
; ld a,(showZ)
	lda showZ
; add a,h
	clc
	adc rH
; ld h,a
	sta rH
; ld (ix+O_POS+4),l
	tax
	lda rL
	ldy #[[0+O_POS]+4]
	sta (rIXL),y
; ld (ix+O_POS+5),h
	txa
	ldy #[[0+O_POS]+5]
	sta (rIXL),y
	txa
; ret
	rts
sinCos
; ex de,hl
	ldx rE
	ldy rL
	sty rE
	ldx rD
	ldy rH
	sty rD
; ld h,high sin6
	ldx #<[>sin6]
	stx rH
; ld l,a
	sta rL
; ldi
	jsr z_ldi
; ld h,high sin6
	ldx #<[>sin6]
	stx rH
; add a,64
	clc
	adc #<64
; ld l,a
	sta rL
; ldi
	php
	jsr z_ldi
	plp
; ex de,hl
	ldx rE
	ldy rL
	stx rL
	sty rE
	ldx rD
	ldy rH
	stx rH
	sty rD
; ret
	rts
prod
; MUL16
	jsr z_mulp
; add hl,hl
	asl rL
	rol rH
; add hl,hl
	asl rL
	rol rH
; add hl,hl
	asl rL
	rol rH
; ret
	rts
along
; ld de,(showWay)
	ldx showWay
	stx rE
	ldx showWay+1
	stx rD
; ld c,a
	sta rC
; or a
	tax
; jp p,.p
	jpl along__p
; neg
	eor #$FF
	clc
	adc #1
along__p
; add a,a
	asl @
; add a,a
	asl @
; ld hl,0
	ldx #0
	stx rL
	stx rH
; ld b,6
	ldx #<6
	stx rB
along__l
; sra d
	ldx rD
	cpx #$80
	ror rD
; rr e
	ror rE
; add a,a
	asl @
; jr nc,.n
	jcc along__n
; add hl,de
	tax
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
	txa
along__n
; djnz .l
	dec rB
	jne along__l
; bit 7,c
	tax
	lda rC
	and #128
	sta ZF
	txa
	ldx ZF
; ret z
	bne *+3
	rts
; ex de,hl
	ldx rE
	ldy rL
	stx rL
	sty rE
	ldx rD
	ldy rH
	sty rD
; ld hl,0
	ldx #0
; or a
	sec
; sbc hl,de
	txa
	sbc rE
	sta rL
	txa
	sbc rD
	sta rH
; ret
	rts
nextShip
; xor a
	lda #0
; ld (showT),a
	sta showT
; ld (showLean),a
	sta showLean
; ld a,(paradeNo)
	lda paradeNo
nextShip__again
; ld l,a
	sta rL
; inc a
	clc
	adc #1
; ld (paradeNo),a
	sta paradeNo
; ld h,0
	ldx #<0
	stx rH
; ld d,h
; ld e,l
	ldx rL
; add hl,hl
	asl rL
	rol rH
; add hl,hl
	asl rL
	rol rH
; add hl,hl
	asl rL
	rol rH
; ld de,parade
	ldx #<parade
	stx rE
	ldx #>parade
	stx rD
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; inc a
	clc
	adc #1
; jr z,.again
	jeq nextShip__again
; dec a
	sec
	sbc #1
; ld ix,SHOW
	ldx #<SHOW
	stx rIXL
	ldx #>SHOW
	stx rIXH
; ld (ix+O_MODEL),a
	ldy #[0+O_MODEL]
	sta (rIXL),y
; ld (ix+O_DRAW),a
	ldy #[0+O_DRAW]
	sta (rIXL),y
; ld (ix+O_FIXED),1
	lda #<1
	ldy #[0+O_FIXED]
	sta (rIXL),y
; ld (ix+O_TYPE),OT_MODEL
	lda #<OT_MODEL
	ldy #[0+O_TYPE]
	sta (rIXL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (ix+O_STYLE),a
	ldy #[0+O_STYLE]
	sta (rIXL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld de,showDir
	ldx #<showDir
	stx rE
	ldx #>showDir
	stx rD
; xor a
	lda #0
; ld (de),a
	ldy #0
	sta (rE),y
; inc de
	inc rE
	bne *+4
	inc rD
; ldi
; 3 * ldi
	ldy #3
	jsr z_ldi_n
; ld (showWay),a
	sta showWay
; ld c,(hl)
	ldy #0
	lda (rL),y
	sta rC
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(hl)
	lda (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld h,(hl)
	tax
	lda (rL),y
	sta rH
	txa
; ld l,a
	sta rL
; ld a,c
	lda rC
; ld (showWay+1),a
	sta 0+[showWay+1]
; call centred
	jsr centred
; ld a,(SHOW+O_STYLE)
	lda 0+[SHOW+O_STYLE]
; ld c,a
	sta rC
; ld a,22
	lda #<22
; jp showLine
	jmp showLine
parade
	dta <[MD_KESTREL],<[ST_PIRATE],<[132],<[17],<[7],<[[0-64]]
	dta a(pKestrel)
	dta <[MD_HAULER],<[ST_TRADER],<[60],<[[0-14]],<[7],<[[0-11]]
	dta a(pHauler)
	dta <[MD_SHADE],<[ST_ALIEN],<[120],<[[0-17]],<[7],<[[0-64]]
	dta a(pShade)
	dta <[MD_LANCER],<[ST_POLICE],<[200],<[14],<[7],<[[0-11]]
	dta a(pLancer)
	dta <[255]
pKestrel
	dta 75,69,83,84,82,69,76,32,32,80,73,82,65,84,69,<[0]
pHauler
	dta 72,65,85,76,69,82,32,32,84,82,65,68,69,82,<[0]
pShade
	dta 83,72,65,68,69,32,32,79,82,73,71,73,78,32,85,78
	dta 75,78,79,87,78,<[0]
pLancer
	dta 76,65,78,67,69,82,32,32,80,79,76,73,67,69,<[0]
