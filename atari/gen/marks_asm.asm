; written by tools/translate.py
ballSetup
; ld a,(ix+3)
	ldy #[0+3]
	lda (rIXL),y
; cp 17
	cmp #<17
; jr c,.ok
	jcc ballSetup__ok
; ld a,16
	lda #<16
ballSetup__ok
; add a,low markNo
	clc
	adc #<[<markNo]
; ld l,a
	sta rL
; ld h,high markNo
	ldx #<[>markNo]
	stx rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (ballNo),a
	sta ballNo
; add a,low markR
	clc
	adc #<[<markR]
; ld l,a
	sta rL
; ld c,(hl)
	lda (rL),y
	sta rC
; ld (ix+3),c
;;lda rC
	ldy #[0+3]
	sta (rIXL),y
; ld a,(ballNo)
	lda ballNo
; add a,a
	asl @
; add a,a
	asl @
; add a,a
	asl @
; add a,a
	asl @
; add a,low markGrid
	clc
	adc #<[<markGrid]
; ld (mark.gx+1),a
	sta mark__gx__imm
; ld (mark.gy+1),a
	sta mark__gy__imm
; ld a,(ix+1)
	ldy #[0+1]
	lda (rIXL),y
; ld (mark.bx+1),a
	sta mark__bx__imm
; ld a,(ix+2)
	ldy #[0+2]
	lda (rIXL),y
; ld (mark.by+1),a
	sta mark__by__imm
; ret
	rts
skull
; call ballSetup
	jsr ballSetup
; ld a,(ballNo)
	lda ballNo
; cp 2
	cmp #<2
; jp c,.put
	jcc skull__put
; ld a,(cNz)
	lda cNz
; sub 30
	sec
	sbc #<30
; cp 63-30+2
	cmp #<[[63-30]+2]
; sbc a,a
	lda #0
	sbc #0
; ld (skullBack),a
	sta skullBack
; call scaleX
	jsr scaleX
; ld h,(ix+1)
	tax
	ldy #[0+1]
	lda (rIXL),y
	sta rH
	txa
; ld l,128
	ldx #<128
	stx rL
; ld (axO),hl
	stx axO
	ldx rH
	stx axO+1
; push ix
	tax
	lda rIXH
	pha
	lda rIXL
	pha
; push bc
	lda rB
	pha
	lda rC
	pha
	txa
; ld ix,WX+SKV
	ldx #<[WX+SKV]
	stx rIXL
	ldx #>[WX+SKV]
	stx rIXH
; call SKULLPTS_path
	jsr x_SKULLPTS_path
; pop bc
	tax
	pla
	sta rC
	pla
	sta rB
	txa
; call scaleY
	jsr scaleY
; pop ix
	tax
	pla
	sta rIXL
	pla
	sta rIXH
; ld h,(ix+2)
	ldy #[0+2]
	lda (rIXL),y
	sta rH
	txa
; ld l,128
	ldx #<128
	stx rL
; ld (axO),hl
	stx axO
	ldx rH
	stx axO+1
; push ix
	tax
	lda rIXH
	pha
	lda rIXL
	pha
	txa
; ld ix,WY+SKV
	ldx #<[WY+SKV]
	stx rIXL
	ldx #>[WY+SKV]
	stx rIXH
; call SKULLPTS_path
	jsr x_SKULLPTS_path
; pop ix
	pla
	sta rIXL
	pla
	sta rIXH
; ld a,(cUz)
	lda cUz
; cp 128
	cmp #<128
; jr nc,.top
	jcs skull__top
; cp 28
	cmp #<28
; jr c,.top
	jcc skull__top
; call .head
	jsr skull__head
; call .jaw
	jsr skull__jaw
; jr .teeth
	jmp skull__teeth
skull__top
; ld b,(ix+1)
	ldy #[0+1]
	lda (rIXL),y
	sta rB
; ld c,(ix+2)
	ldy #[0+2]
	lda (rIXL),y
	sta rC
; ld d,(ix+3)
	ldy #[0+3]
	lda (rIXL),y
	sta rD
; push bc
	lda rB
	pha
	lda rC
	pha
; push de
	lda rD
	pha
	lda rE
	pha
; call .jaw
	jsr skull__jaw
; pop de
	tax
	pla
	sta rE
	pla
	sta rD
; pop bc
	pla
	sta rC
	pla
	sta rB
; ld (ix+1),b
	ldy #[0+1]
	sta (rIXL),y
; ld (ix+2),c
	lda rC
	ldy #[0+2]
	sta (rIXL),y
; ld (ix+3),d
	lda rD
	ldy #[0+3]
	sta (rIXL),y
	txa
; call .head
	jsr skull__head
skull__teeth
; ld a,(ballNo)
	lda ballNo
; cp TEETH
	cmp #<TEETH
; ret c
	bcs *+3
	rts
skull__face
; ld a,0
	lda skull__face__imm
; cp -10
	cmp #<[0-10]
; ret nc
	bcc *+3
	rts
; cp 128
	cmp #<128
; ret c
	bcs *+3
	rts
; ld hl,FTAB+FT_X+SKV+4
	ldx #<[[[FTAB+FT_X]+SKV]+4]
	stx rL
	ldx #>[[[FTAB+FT_X]+SKV]+4]
	stx rH
; call tooth
	jsr tooth
; ld l,FT_X+SKV+6
	ldx #<[[FT_X+SKV]+6]
	stx rL
; call tooth
	jsr tooth
; ld l,FT_X+SKV+8
	ldx #<[[FT_X+SKV]+8]
	stx rL
; jp tooth
	jmp tooth
skull__jaw
; ld a,(WX+SKV)
	lda 0+[WX+SKV]
; ld (ix+1),a
	ldy #[0+1]
	sta (rIXL),y
; ld a,(WY+SKV)
	lda 0+[WY+SKV]
; ld (ix+2),a
	ldy #[0+2]
	sta (rIXL),y
; ld a,(ballNo)
	lda ballNo
; add a,low jawR
	clc
	adc #<[<jawR]
; ld l,a
	sta rL
; ld h,high jawR
	ldx #<[>jawR]
	stx rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (ix+3),a
	ldy #[0+3]
	sta (rIXL),y
; jr .put
	jmp skull__put
skull__head
; call .put
	jsr skull__put
; ld a,(cUz)
	lda cUz
; ld c,a
	sta rC
; ld a,(cNz)
	lda cNz
; ld b,a
	sta rB
; add a,c
	clc
	adc rC
; sra a
	cmp #$80
	ror @
; sra a
	cmp #$80
	ror @
; sra a
	cmp #$80
	ror @
; neg
	eor #$FF
	clc
	adc #1
; add a,b
	clc
	adc rB
; ld e,a
	sta rE
; ld a,c
	lda rC
; sra a
	cmp #$80
	ror @
; ld d,a
	sta rD
; ld a,b
	lda rB
; sra a
	cmp #$80
	ror @
; sra a
	cmp #$80
	ror @
; sra a
	cmp #$80
	ror @
; add a,d
	clc
	adc rD
; neg
	eor #$FF
	clc
	adc #1
; add a,b
	clc
	adc rB
; ld (.face+1),a
	sta skull__face__imm
; push af
	pha
	pha
; ld a,(cRz)
	lda cRz
; sra a
	cmp #$80
	ror @
; ld d,a
	sta rD
; ld a,e
	lda rE
; add a,d
	clc
	adc rD
; push de
	tax
	lda rD
	pha
	lda rE
	pha
	txa
; ld de,(WX+SKV+1)
	ldx 0+[[WX+SKV]+1]
	stx rE
	ldx 0+[[WX+SKV]+1]+1
	stx rD
; ld bc,(WY+SKV+1)
	ldx 0+[[WY+SKV]+1]
	stx rC
	ldx 0+[[WY+SKV]+1]+1
; ld b,low mksocket
	ldx #<[<mksocket]
	stx rB
; call .mark
	jsr skull__mark
; pop de
	pla
	sta rE
	pla
	sta rD
; ld a,e
	lda rE
; sub d
	sec
	sbc rD
; ld de,(WX+SKV+2)
	ldx 0+[[WX+SKV]+2]
	stx rE
	ldx 0+[[WX+SKV]+2]+1
	stx rD
; ld bc,(WY+SKV+2)
	ldx 0+[[WY+SKV]+2]
	stx rC
	ldx 0+[[WY+SKV]+2]+1
; ld b,low mksocket
	ldx #<[<mksocket]
	stx rB
; call .mark
	jsr skull__mark
; pop af
	pla
	pla
; ld de,(WX+SKV+3)
	ldx 0+[[WX+SKV]+3]
	stx rE
	ldx 0+[[WX+SKV]+3]+1
	stx rD
; ld bc,(WY+SKV+3)
	ldx 0+[[WY+SKV]+3]
	stx rC
	ldx 0+[[WY+SKV]+3]+1
; ld b,low mknose
	ldx #<[<mknose]
	stx rB
skull__mark
; cp -6
	cmp #<[0-6]
; ret nc
	bcc *+3
	rts
; cp 128
	cmp #<128
; ret c
	bcs *+3
	rts
; ld d,e
	ldx rE
	stx rD
; ld e,c
	ldx rC
	stx rE
; ld a,b
	lda rB
; jp mark
	jmp mark
skull__put
; ld (ix+0),BK_BONE
	tax
	lda #<BK_BONE
	ldy #0
	sta (rIXL),y
	txa
nextEntry
; ld bc,4
	ldx #<4
	stx rC
	ldx #>4
	stx rB
; add ix,bc
	tax
	clc
	lda rIXL
	adc rC
	sta rIXL
	lda rIXH
	adc rB
	sta rIXH
	txa
; ret
	ldx ZF
	rts
eye
; call ballSetup
	jsr ballSetup
; ld (ix+0),BK_BONE
	lda #<BK_BONE
	ldy #0
	sta (rIXL),y
; ld a,(cNz)
	lda cNz
; cp -6
	cmp #<[0-6]
; jr nc,nextEntry
	jcs nextEntry
; cp 128
	cmp #<128
; jr c,nextEntry
	jcc nextEntry
; call .place
	jsr eye__place
; call nextEntry
	jsr nextEntry
; push de
	lda rD
	pha
	lda rE
	pha
; ld a,low mkiris
	lda #<[<mkiris]
; call mark
	jsr mark
; ld a,low mkiris2
	lda #<[<mkiris2]
; call mark.half
	jsr mark__half
; pop de
	pla
	sta rE
	pla
	sta rD
; ld a,(ballNo)
	lda ballNo
; cp 2
	cmp #<2
; ret c
	bcs *+3
	rts
; ld a,low mkpupil
	lda #<[<mkpupil]
; call mark
	jsr mark
; ld (ix+0),255
	lda #<255
	ldy #0
	sta (rIXL),y
; ld a,(mark.last+1)
	lda mark__last__imm
; ld l,a
	sta rL
; ld h,high SPRLIST
	ldx #<[>SPRLIST]
	stx rH
; ld (hl),BK_SPOT
	tax
	lda #<BK_SPOT
	sta (rL),y
	txa
; ret
	ldx ZF
	rts
eye__place
; call .x
	jsr eye__x
; ld a,(ix+1)
	ldy #[0+1]
	lda (rIXL),y
; add a,h
	clc
	adc rH
; ld d,a
	sta rD
; push de
;;lda rD
	pha
	lda rE
	pha
; call .y
	jsr eye__y
; pop de
	pla
	pla
	sta rD
; ld a,(ix+2)
	ldy #[0+2]
	lda (rIXL),y
; add a,h
	clc
	adc rH
; ld e,a
	sta rE
; ret
	rts
eye__x
; ld a,(cNx)
	lda cNx
; MUL16
	jsr z_mulp
; jr .m8
	jmp eye__m8
eye__y
; ld a,(cNy)
	lda cNy
; MUL16
	jsr z_muln
eye__m8
; add hl,hl
	asl rL
	rol rH
; add hl,hl
	asl rL
	rol rH
; add hl,hl
	asl rL
	rol rH
; ld de,128
	ldx #<128
	stx rE
	ldx #>128
	stx rD
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; ret
	rts
hub
; call ballSetup
	jsr ballSetup
; ld (ix+0),BK_TANK
	lda #<BK_TANK
	ldy #0
	sta (rIXL),y
; call eye.place
	jsr eye__place
; ld a,(cNz)
	lda cNz
; rla
	rol @
; jr c,.front
	jcs hub__front
; ld a,(ix+1)
	ldy #[0+1]
	lda (rIXL),y
; add a,a
	asl @
; sub d
	sec
	sbc rD
; ld d,a
	sta rD
; ld a,(ix+2)
	ldy #[0+2]
	lda (rIXL),y
; add a,a
	asl @
; sub e
	sec
	sbc rE
; ld e,a
	sta rE
hub__front
; call nextEntry
	jsr nextEntry
; push de
	lda rD
	pha
	lda rE
	pha
; ld a,low mkport
	lda #<[<mkport]
; call mark
	jsr mark
; ld a,low mkport2
	lda #<[<mkport2]
; call mark.half
	jsr mark__half
; pop de
	tax
	pla
	sta rE
	pla
	sta rD
	txa
; ret
	rts
mark
; ex af,af'
	ldx rA2
	sta rA2
; ld a,d
	lda rD
mark__bx
; sub 0
	sec
	sbc mark__bx__imm
; ld bc,0
	ldx #0
	stx rC
	stx rB
; jr nc,.xp
	jcs mark__xp
; neg
	eor #$FF
	clc
	adc #1
; inc c
	inc rC
mark__xp
; cp 16
	cmp #<16
; jr c,.x15
	jcc mark__x15
; ld a,15
	lda #<15
mark__x15
mark__gx
; add a,0
	clc
	adc mark__gx__imm
; ld l,a
	sta rL
; ld h,high markGrid
	ldx #<[>markGrid]
	stx rH
; ld b,(hl)
	ldy #0
	lda (rL),y
	sta rB
; ld a,e
	lda rE
mark__by
; sub 0
	sec
	sbc mark__by__imm
; jr nc,.yp
	jcs mark__yp
; neg
	eor #$FF
	clc
	adc #1
; inc c
	inc rC
mark__yp
; cp 16
	cmp #<16
; jr c,.y15
	jcc mark__y15
; ld a,15
	lda #<15
mark__y15
mark__gy
; add a,0
	clc
	adc mark__gy__imm
; ld l,a
	sta rL
; ld a,(hl)
	lda (rL),y
; ld l,a
	sta rL
; add a,a
	asl @
; add a,a
	asl @
; add a,l
	clc
	adc rL
; add a,b
	clc
	adc rB
; ld (.ix+1),a
	sta mark__ix__imm
; ld a,c
	lda rC
; ld (.mir+1),a
	sta mark__mir__imm
; ex af,af'
	ldx rA2
	sta rA2
	txa
mark__half
; ld hl,ballNo
	ldx #<ballNo
	stx rL
	ldx #>ballNo
	stx rH
; add a,(hl)
	ldy #0
	clc
	adc (rL),y
; add a,(hl)
	clc
	adc (rL),y
; ld l,a
	sta rL
; ld h,high mksocket
	ldx #<[>mksocket]
	stx rH
; ld a,(hl)
	lda (rL),y
; inc l
	inc rL
; ld h,(hl)
	tax
	lda (rL),y
	sta rH
	txa
; ld l,a
	sta rL
; or h
	ora rH
; ret z
	bne *+3
	rts
; push de
	lda rD
	pha
	lda rE
	pha
; push hl
	lda rH
	pha
	lda rL
	pha
mark__ix
; ld de,0
	ldx mark__ix__imm
	stx rE
	ldx mark__ix__imm+1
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
	lda (rL),y
; pop hl
	tax
	pla
	sta rL
	pla
	sta rH
	txa
; ld e,25
	ldx #<25
	stx rE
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
; ld e,a
	sta rE
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; pop de
	pla
	sta rE
	pla
	sta rD
; ld a,d
;;lda rD
; sub (hl)
	sec
	sbc (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld (ix+1),a
	ldy #[0+1]
	sta (rIXL),y
; ld b,(hl)
	ldy #0
	lda (rL),y
	sta rB
; ld a,b
;;lda rB
; srl a
	lsr @
; neg
	eor #$FF
	clc
	adc #1
; add a,e
	clc
	adc rE
; ld (ix+2),a
	ldy #[0+2]
	sta (rIXL),y
; ld c,(hl)
	ldy #0
	lda (rL),y
	sta rC
; inc hl
	inc rL
	bne *+4
	inc rH
mark__mir
; ld a,0
	lda mark__mir__imm
; rra
	ror @
mark__runs
; push de
	lda rD
	pha
	lda rE
	pha
; ld (ix+0),BK_HOLE
	lda #<BK_HOLE
	ldy #0
	sta (rIXL),y
; ld (ix+3),c
	lda rC
	ldy #[0+3]
	sta (rIXL),y
; ld a,ixl
	lda rIXL
; ld (.last+1),a
	sta mark__last__imm
; ld d,ixh
	ldx rIXH
	stx rD
; ld b,0
	ldx #<0
	stx rB
; jr c,.rev
	jcs mark__rev
; add a,4
	clc
	adc #<4
; ld e,a
	sta rE
; ldir
	jsr z_ldir
; jr .end
	jmp mark__end
mark__rev
; add a,4
	clc
	adc #<4
; ld e,a
	sta rE
; add hl,bc
	clc
	lda rL
	adc rC
	sta rL
	lda rH
	adc rB
	sta rH
; ld b,c
	ldx rC
	stx rB
mark__r1
; dec hl
	ldx rL
	bne *+4
	dec rH
	dec rL
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (de),a
	sta (rE),y
; inc e
	inc rE
; djnz .r1
	dec rB
	jne mark__r1
mark__end
; ld a,e
	lda rE
; ld ixl,a
	sta rIXL
; pop de
	pla
	sta rE
	pla
	sta rD
mark__last
; ld a,0
	lda mark__last__imm
; ret
	ldx ZF
	rts
tooth
; push hl
	lda rH
	pha
	lda rL
	pha
; ld d,(hl)
	ldy #0
	lda (rL),y
	sta rD
; inc l
	inc rL
; ld a,(hl)
	lda (rL),y
; dec l
	dec rL
; res 6,l
	tax
	lda rL
	and #191
	sta rL
; ld e,(hl)
	lda (rL),y
	sta rE
	txa
; inc l
	inc rL
; ld h,(hl)
	tax
	lda (rL),y
	sta rH
	txa
; ld c,0
	ldx #<0
	stx rC
; ld l,a
	sta rL
; sub d
	sec
	sbc rD
; jr nc,.x
	jcs tooth__x
; neg
	eor #$FF
	clc
	adc #1
; inc c
	inc rC
; ld d,l
	ldx rL
	stx rD
tooth__x
; cp 7
	cmp #<7
; jr c,.x6
	jcc tooth__x6
; ld a,6
	lda #<6
tooth__x6
; ld b,a
	sta rB
; ld a,h
	lda rH
; sub e
	sec
	sbc rE
; jr nc,.y
	jcs tooth__y
; neg
	eor #$FF
	clc
	adc #1
; inc c
	inc rC
; ld e,h
	ldx rH
	stx rE
tooth__y
; cp 7
	cmp #<7
; jr c,.y6
	jcc tooth__y6
; ld a,6
	lda #<6
tooth__y6
; ld (ix+1),d
	tax
	lda rD
	ldy #[0+1]
	sta (rIXL),y
; ld (ix+2),e
	lda rE
	ldy #[0+2]
	sta (rIXL),y
	txa
; ld l,a
	sta rL
; add a,a
	asl @
; add a,a
	asl @
; add a,a
	asl @
; sub l
	sec
	sbc rL
; add a,b
	clc
	adc rB
; ld e,a
	sta rE
; ld d,0
	ldx #<0
	stx rD
; ld hl,markLines
	ldx #<markLines
	stx rL
	ldx #>markLines
	txa
; push hl
	pha
	lda rL
	pha
; add hl,de
	clc
	adc rE
	sta rL
	txa
	adc rD
	sta rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; pop hl
	tax
	pla
	sta rL
	pla
	sta rH
	txa
; ld e,49
	ldx #<49
	stx rE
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
; ld e,a
	sta rE
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,c
	lda rC
; ld c,(hl)
	tax
	lda (rL),y
	sta rC
	txa
; inc hl
	inc rL
	bne *+4
	inc rH
; rra
	ror @
; call mark.runs
	jsr mark__runs
; pop hl
	tax
	pla
	sta rL
	pla
	sta rH
	txa
; ret
	ldx ZF
	rts
