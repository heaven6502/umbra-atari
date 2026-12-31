; written by tools/translate.py
worldLogic
; call lamps
	jsr lamps
; call steer
	jsr steer
; call turnWorld
	jsr turnWorld
; call moveSky
	jsr moveSky
; call moveObjs
	jsr moveObjs
; jp sortObjs
	jmp sortObjs
steer
; ld a,(frameTicks)
	lda frameTicks
; cp 5
	cmp #<5
; jr c,.dt
	jcc steer__dt
; ld a,4
	lda #<4
steer__dt
; ld (dt),a
	sta dt
; ld hl,rateX
	ldx #<rateX
	stx rL
	ldx #>rateX
	stx rH
; ld a,(stX)
	lda stX
; call .rest
	jsr steer__rest
; ld hl,rateY
	ldx #<rateY
	stx rL
	ldx #>rateY
	stx rH
; ld a,(stY)
	lda stY
; call .rest
	jsr steer__rest
; ld hl,(stX)
	ldx stX
	stx rL
	ldx stX+1
	stx rH
; ld de,(rateX)
	ldx rateX
	stx rE
	ldx rateX+1
	stx rD
; ld bc,(rateY)
	ldx rateY
	stx rC
	ldx rateY+1
	stx rB
; ld a,h
	lda rH
; or l
	ora rL
; or d
	ora rD
; or e
	ora rE
; or b
	ora rB
; or c
	ora rC
; jr nz,.turn
	jne steer__turn
; ld hl,(bank_)
	ldx bank_
	stx rL
	ldx bank_+1
	stx rH
; ld c,7
	ldx #<7
	stx rC
; add hl,bc
	tax
	clc
	lda rL
	adc rC
	sta rL
	lda rH
	adc rB
	sta rH
	txa
; or h
	ora rH
; jr nz,.turn
	jne steer__turn
; ld a,l
	lda rL
; cp 8
	cmp #<8
; jr nc,.turn
	jcs steer__turn
; xor a
	lda #0
; ld hl,camYaw
	ldx #<camYaw
	stx rL
	ldx #>camYaw
	stx rH
; ld (hl),a
	ldy #0
	sta (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld (hl),a
	sta (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld (hl),a
	sta (rL),y
; ret
	rts
steer__rest
; or a
	tax
; ret nz
	beq *+3
	rts
; ld a,(hl)
	ldy #0
	lda (rL),y
; cp -7
	cmp #<[0-7]
; ret c
	bcs *+3
	rts
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(hl)
	lda (rL),y
; inc a
	clc
	adc #1
; ret nz
	beq *+3
	rts
; ld (hl),a
	sta (rL),y
; dec hl
	ldx rL
	bne *+4
	dec rH
	dec rL
; ld (hl),a
	sta (rL),y
; ret
	rts
steer__turn
; ld a,(stX)
	lda stX
; call stickCurve
	jsr stickCurve
; ld (axT),hl
	ldx rL
	stx axT
	ldx rH
	stx axT+1
; ld a,(stY)
	lda stY
; call stickCurve
	jsr stickCurve
; ld (axT+2),hl
	ldx rL
	stx 0+[axT+2]
	ldx rH
	stx 0+[axT+2]+1
; call steerTicks
	jsr steerTicks
; ld hl,accX
	ldx #<accX
	stx rL
	ldx #>accX
	stx rH
; ld de,camYaw
	ldx #<camYaw
	stx rE
	ldx #>camYaw
	stx rD
; call .whole
	jsr steer__whole
; ld hl,accY
	ldx #<accY
	stx rL
	ldx #>accY
	stx rH
; inc e
	inc rE
; call .whole
	jsr steer__whole
; ld hl,accR
	ldx #<accR
	stx rL
	ldx #>accR
	stx rH
; inc e
	inc rE
steer__whole
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (hl),0
	tax
	lda #<0
	sta (rL),y
	txa
; inc hl
	inc rL
	bne *+4
	inc rH
; ld c,a
	sta rC
; ld a,(hl)
	lda (rL),y
; ld (hl),0
	tax
	lda #<0
	sta (rL),y
	txa
; dec hl
	ldx rL
	bne *+4
	dec rH
	dec rL
; bit 7,c
	tax
	lda rC
	and #128
	sta ZF
	txa
	ldx ZF
; jr z,.w1
	jeq steer__w1
; inc a
	clc
	adc #1
; inc hl
	inc rL
	bne *+4
	inc rH
; ld (hl),#FF
	tax
	lda #<$FF
	sta (rL),y
	txa
; dec hl
	ldx rL
	bne *+4
	dec rH
	dec rL
steer__w1
; ld (hl),c
	tax
	lda rC
	sta (rL),y
	txa
; cp 64
	cmp #<64
; jr c,.w3
	jcc steer__w3
; cp -60
	cmp #<[0-60]
; jr nc,.w3
	jcs steer__w3
; rla
	jsr flip_carry
	rol @
; ld a,60
	lda #<60
; jr nc,.w3
	jcc steer__w3
; ld a,-60
	lda #<[0-60]
steer__w3
; ld (de),a
	sta (rE),y
; ret
	rts
turnWorld
; call setTurn
	jsr setTurn
; ld (turning),a
	sta turning
; ld a,(OBJS+O_TYPE)
	lda 0+[OBJS+O_TYPE]
; or a
	tax
; jr nz,.near
	jne turnWorld__near
; ld hl,wayDir
	ldx #<wayDir
	stx rL
	ldx #>wayDir
	stx rH
; call project
	jsr project
; ld a,0
	lda #<0
; jr nc,.hid
	jcc turnWorld__hid
; ld hl,(pX+1)
	ldx 0+[pX+1]
	stx rL
	ldx 0+[pX+1]+1
	stx rH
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
; ld b,l
	ldx rL
	stx rB
; ld a,h
; ld hl,(pY+1)
	ldx 0+[pY+1]
	stx rL
	ldx 0+[pY+1]+1
	stx rH
; ld e,VLINES/2
	ldx #<[VLINES/2]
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
; ld c,l
	ldx rL
	stx rC
; or h
	ora rH
; jr nz,.off
	jne turnWorld__off
; ld a,c
	lda rC
; cp VLINES
	cmp #<VLINES
; jr nc,.off
	jcs turnWorld__off
; ld (wayScr),bc
	ldx rC
	stx wayScr
	ldx rB
	stx wayScr+1
; ld a,5
	lda #<5
; jr .hid
	jmp turnWorld__hid
turnWorld__off
; xor a
	lda #0
turnWorld__hid
; ld (waySeen),a
	sta waySeen
turnWorld__near
; ld a,(turning)
	lda turning
; or a
	tax
; jr z,.light
	jeq turnWorld__light
; ld a,(camYaw)
	lda camYaw
; neg
	eor #$FF
	clc
	adc #1
	jsr flip_carry
; call .px
	jsr turnWorld__px
; push hl
	lda rH
	pha
	lda rL
	pha
; ld a,(camPitch)
	lda camPitch
; call .px
	jsr turnWorld__px
; ex de,hl
	ldx rE
	ldy rL
	sty rE
	ldx rD
	ldy rH
	sty rD
; pop hl
	tax
	pla
	sta rL
	pla
	sta rH
	txa
; call moveStars
	jsr moveStars
turnWorld__light
; ld hl,sunDir+1
	ldx #<[sunDir+1]
	stx rL
	ldx #>[sunDir+1]
	stx rH
; ld de,lightX
	ldx #<lightX
	stx rE
	ldx #>lightX
	stx rD
; ld b,3
	ldx #<3
	stx rB
turnWorld__li
; ld a,(hl)
	ldy #0
	lda (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; inc hl
	inc rL
	bne *+4
	inc rH
; ld c,a
	sta rC
; sra a
	cmp #$80
	ror @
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
; add a,c
	clc
	adc rC
; ld (de),a
	sta (rE),y
; inc e
	inc rE
; djnz .li
	dec rB
	jne turnWorld__li
; ld a,(turning)
	lda turning
; or a
	tax
; ret z
	bne *+3
	rts
; ld hl,wayDir
	ldx #<wayDir
	stx rL
	ldx #>wayDir
	stx rH
; jp rotVec
	jmp rotVec
turnWorld__px
; ld l,a
	sta rL
; rla
	rol @
; sbc a,a
	lda #0
	adc #$FF
	eor #$FF
; ld h,a
	sta rH
; ld d,h
	sta rD
; ld e,l
	ldx rL
	stx rE
; add hl,hl
	asl rL
	rol rH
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
; add hl,hl
	asl rL
	rol rH
; add hl,hl
	asl rL
	rol rH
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
moveSky
; ld ix,SB_NEB
	ldx #<SB_NEB
	stx rIXL
	ldx #>SB_NEB
	stx rIXH
; call .body
	jsr moveSky__body
; ld ix,SB_GALAXY
	ldx #<SB_GALAXY
	stx rIXL
	ldx #>SB_GALAXY
	stx rIXH
; call .body
	jsr moveSky__body
; ld ix,SB_SUN
	ldx #<SB_SUN
	stx rIXL
	ldx #>SB_SUN
	stx rIXH
; call .body
	jsr moveSky__body
; ld ix,SB_PLANET
	ldx #<SB_PLANET
	stx rIXL
	ldx #>SB_PLANET
	stx rIXH
moveSky__body
; ld a,(ix+SB_KIND)
	ldy #[0+SB_KIND]
	lda (rIXL),y
; or a
	tax
; ret z
	bne *+3
	rts
; ld a,(turning)
	lda turning
; or a
	tax
; jr nz,.new
	jne moveSky__new
; ld a,(ix+SB_RAD)
	ldy #[0+SB_RAD]
	lda (rIXL),y
; cp (ix+SB_LAST)
	ldy #[0+SB_LAST]
	sta tA
	sec
	sbc (rIXL),y
	sta ZF
	lda tA
; ld a,(ix+SB_SEEN)
	ldy #[0+SB_SEEN]
	lda (rIXL),y
; jr z,.same
	ldx ZF
	jeq moveSky__same
moveSky__new
; ld a,(ix+SB_RAD)
	ldy #[0+SB_RAD]
	lda (rIXL),y
; ld (ix+SB_LAST),a
	ldy #[0+SB_LAST]
	sta (rIXL),y
; push ix
	lda rIXH
	pha
	lda rIXL
	pha
; ld a,ixl
; add a,SB_POS
	clc
	adc #<SB_POS
; ld l,a
	sta rL
; ld a,ixh
	lda rIXH
; ld h,a
	sta rH
; push hl
;;lda rH
	pha
	lda rL
	pha
; ld a,(turning)
	lda turning
; or a
	tax
; call nz,rotVec
	beq *+5
	jsr rotVec
; pop hl
	tax
	pla
	sta rL
	pla
	sta rH
; pop ix
	pla
	sta rIXL
	pla
	sta rIXH
	txa
; call project
	jsr project
; sbc a,a
	lda #0
	adc #$FF
	eor #$FF
; and (ix+SB_RAD)
	ldy #[0+SB_RAD]
	and (rIXL),y
	sta ZF
; ld (ix+SB_SEEN),a
	ldy #[0+SB_SEEN]
	sta (rIXL),y
moveSky__same
; ld (ix+SO_R),a
	ldy #[0+SO_R]
	sta (rIXL),y
; ret z
	ldx ZF
	bne *+3
	rts
; ld hl,(pX+1)
	ldx 0+[pX+1]
	stx rL
	ldx 0+[pX+1]+1
	stx rH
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
; ld (ix+SO_CX),l
	lda rL
	ldy #[0+SO_CX]
	sta (rIXL),y
; ld (ix+SO_CX+1),h
	lda rH
	ldy #[[0+SO_CX]+1]
	sta (rIXL),y
; ld hl,(pY+1)
	ldx 0+[pY+1]
	stx rL
	ldx 0+[pY+1]+1
	stx rH
; ld de,VLINES/2
	ldx #<[VLINES/2]
	stx rE
	ldx #>[VLINES/2]
	stx rD
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; ld (ix+SO_CY),l
	lda rL
	ldy #[0+SO_CY]
	sta (rIXL),y
; ld (ix+SO_CY+1),h
	lda rH
	ldy #[[0+SO_CY]+1]
	sta (rIXL),y
; bit 3,(ix+SO_FLAGS)
	ldy #[0+SO_FLAGS]
	lda (rIXL),y
	and #8
	sta ZF
; ret nz
	beq *+3
	rts
; ld l,(ix+SO_R)
	ldy #[0+SO_R]
	lda (rIXL),y
	sta rL
; ld h,high RSTEP
	ldx #<[>RSTEP]
	stx rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (.k+1),a
	sta moveSky__k__imm
; bit 0,(ix+SO_FLAGS)
	tax
	ldy #[0+SO_FLAGS]
	lda (rIXL),y
	and #1
	sta ZF
	txa
	ldx ZF
; jr nz,.disc
	jne moveSky__disc
; call .glow
	jsr moveSky__glow
; ld (ix+SO_DVX),0
	lda #<0
	ldy #[0+SO_DVX]
	sta (rIXL),y
; ld (ix+SO_DVX+1),0
	ldy #[[0+SO_DVX]+1]
	sta (rIXL),y
; ret
	rts
moveSky__glow
; ld e,a
	sta rE
; ld d,0
	ldx #<0
	stx rD
; ld h,a
	sta rH
; ld l,d
	stx rL
; srl h
	lsr rH
; rr l
	ror rL
; srl h
	lsr rH
; rr l
	ror rL
; or a
	sec
; sbc hl,de
	lda rL
	sbc rE
	sta rL
	lda rH
	sbc rD
	sta rH
; call .scale
	jsr moveSky__scale
; ld (ix+SO_DUX),l
	lda rL
	ldy #[0+SO_DUX]
	sta (rIXL),y
; ld (ix+SO_DUX+1),h
	lda rH
	ldy #[[0+SO_DUX]+1]
	sta (rIXL),y
; ret
	rts
moveSky__disc
; ld h,high SQLO
	ldx #<[>SQLO]
	stx rH
; ld a,(sunDir+1)
	lda 0+[sunDir+1]
; ld l,a
	sta rL
; ld c,(hl)
	ldy #0
	lda (rL),y
	sta rC
; inc h
	inc rH
; ld b,(hl)
	lda (rL),y
	sta rB
; ld a,(sunDir+3)
	lda 0+[sunDir+3]
; ld l,a
	sta rL
; ld d,(hl)
	lda (rL),y
	sta rD
; dec h
	dec rH
; ld e,(hl)
	lda (rL),y
	sta rE
; ex de,hl
	ldx rE
	ldy rL
	stx rL
	sty rE
	ldx rD
	ldy rH
	sty rD
; add hl,bc
	clc
	lda rL
	adc rC
	sta rL
	txa
	adc rB
	sta rH
; srl h
	lsr rH
; rr l
	ror rL
; srl h
	lsr rH
; rr l
	ror rL
; bit 7,l
	lda rL
	and #128
	sta ZF
; jr z,.norm
	jeq moveSky__norm
; ld l,127
	ldx #<127
	stx rL
moveSky__norm
; set 7,l
	lda rL
	ora #128
	sta rL
; ld h,high NORMT
	ldx #<[>NORMT]
	stx rH
; ld e,(hl)
	ldy #0
	lda (rL),y
	sta rE
moveSky__k
; ld h,0
	ldx moveSky__k__imm
	stx rH
; call mul8
	jsr mul8
; add hl,hl
	asl rL
	rol rH
; ld a,h
	lda rH
; jr nc,.kok
	jcc moveSky__kok
; ld a,255
	lda #<255
moveSky__kok
; ld (.kn+1),a
	sta moveSky__kn__imm
; ld de,(sunDir)
	ldx sunDir
	stx rE
	ldx sunDir+1
	stx rD
; call .comp
	jsr moveSky__comp
; ld (ix+SO_DUX),l
	lda rL
	ldy #[0+SO_DUX]
	sta (rIXL),y
; ld (ix+SO_DUX+1),h
	lda rH
	ldy #[[0+SO_DUX]+1]
	sta (rIXL),y
; ld de,(sunDir+2)
	ldx 0+[sunDir+2]
	stx rE
	ldx 0+[sunDir+2]+1
	stx rD
; call .comp
	jsr moveSky__comp
; ld (ix+SO_DVX),l
	lda rL
	ldy #[0+SO_DVX]
	sta (rIXL),y
; ld (ix+SO_DVX+1),h
	lda rH
	ldy #[[0+SO_DVX]+1]
	sta (rIXL),y
; ret
	rts
moveSky__comp
; xor a
	lda #0
; sub e
	sec
	sbc rE
; ld e,a
	sta rE
; sbc a,a
	lda #0
	sbc #0
; sub d
	sec
	sbc rD
; ld d,a
	sta rD
moveSky__kn
; ld c,0
	ldx moveSky__kn__imm
	stx rC
; call mulS
	jsr mulS
moveSky__scale
; ld a,(ix+SO_R)
	ldy #[0+SO_R]
	lda (rIXL),y
; cp 27
	cmp #<27
; jr c,.s1
	jcc moveSky__s1
; sra h
	ldx rH
	cpx #$80
	ror rH
; rr l
	ror rL
; sra h
	ldx rH
	cpx #$80
	ror rH
; rr l
	ror rL
moveSky__s1
; sra h
	ldx rH
	cpx #$80
	ror rH
; rr l
	ror rL
; ret
	rts
mul8
; ld d,0
	ldx #<0
	stx rD
; ld l,d
	stx rL
; add hl,hl
	asl rL
	rol rH
; jr nc,9F
	jcc tmp_9_0
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
tmp_9_0
; add hl,hl
	asl rL
	rol rH
; jr nc,9F
	jcc tmp_9_1
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
tmp_9_1
; add hl,hl
	asl rL
	rol rH
; jr nc,9F
	jcc tmp_9_2
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
tmp_9_2
; add hl,hl
	asl rL
	rol rH
; jr nc,9F
	jcc tmp_9_3
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
tmp_9_3
; add hl,hl
	asl rL
	rol rH
; jr nc,9F
	jcc tmp_9_4
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
tmp_9_4
; add hl,hl
	asl rL
	rol rH
; jr nc,9F
	jcc tmp_9_5
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
tmp_9_5
; add hl,hl
	asl rL
	rol rH
; jr nc,9F
	jcc tmp_9_6
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
tmp_9_6
; add hl,hl
	asl rL
	rol rH
; jr nc,9F
	jcc tmp_9_7
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
tmp_9_7
; ret
	rts
lamps
; ld a,(ticks)
	lda ticks
; ld c,a
	sta rC
; rrca
	lsr @
	lsr @
; and 3
	and #<3
	sta ZF
; ld hl,FTAB+FT_LAMP
	ldx #<[FTAB+FT_LAMP]
	stx rL
	ldx #>[FTAB+FT_LAMP]
	stx rH
; ld b,3
	ldx #<3
	stx rB
lamps__l
; ld (hl),0
	tax
	lda #<0
	ldy #0
	sta (rL),y
	txa
; jr nz,.o
	ldx ZF
	jne lamps__o
; ld (hl),255
	tax
	lda #<255
	sta (rL),y
	txa
lamps__o
; inc l
	inc rL
; dec a
	sec
	sbc #1
	sta ZF
; djnz .l
	dec rB
	jne lamps__l
; ld a,c
	lda rC
; and 16
	and #<16
; jr z,.b
	jeq lamps__b
; ld a,255
	lda #<255
lamps__b
; ld (hl),a
	sta (rL),y
; inc l
	inc rL
; cpl
	eor #$FF
; ld (hl),a
	sta (rL),y
; inc l
	inc rL
; ld (hl),255
	lda #<255
	sta (rL),y
; ld a,255
; ld (FTAB+61),a
	sta 0+[FTAB+61]
; bit 1,c
	tax
	lda rC
	and #2
	sta ZF
	txa
	ldx ZF
; jr z,.e
	jeq lamps__e
; ld a,#D7
	lda #<$D7
lamps__e
; ld (engine),a
	sta engine
; ret
	rts
moveObjs
; ld a,VF_DUST
	lda #<VF_DUST
; ld (dustMask),a
	sta dustMask
; ld iy,OBJS
	ldx #<OBJS
	stx rIYL
	ldx #>OBJS
	stx rIYH
; ld b,NOBJ
	ldx #<NOBJ
	stx rB
moveObjs__next
; ld a,(iy+O_TYPE)
	ldy #[0+O_TYPE]
	lda (rIYL),y
; or a
	tax
; jp z,.free
	jeq moveObjs__free
; push bc
	lda rB
	pha
	lda rC
	pha
; ld (curobj),iy
	ldx rIYL
	stx curobj
	ldx rIYH
	stx curobj+1
; ld a,(turning)
	lda turning
; or a
	tax
; jr z,.still
	jeq moveObjs__still
; ld a,iyh
	lda rIYH
; ld h,a
	sta rH
; ld a,iyl
	lda rIYL
; add a,O_POS
	clc
	adc #<O_POS
; ld l,a
	sta rL
; call rotVec
	jsr rotVec
; ld a,(iy+O_SCALE)
	ldy #[0+O_SCALE]
	lda (rIYL),y
; or (iy+O_FIXED)
	ldy #[0+O_FIXED]
	ora (rIYL),y
; jr z,.still
	jeq moveObjs__still
; ld a,(iy+O_TYPE)
	ldy #[0+O_TYPE]
	lda (rIYL),y
; cp OT_BOOM
	cmp #<OT_BOOM
; jr z,.still
	jeq moveObjs__still
; ld a,(iy+O_SPIN)
	ldy #[0+O_SPIN]
	lda (rIYL),y
; dec a
	sec
	sbc #1
; jp p,.still
	jpl moveObjs__still
; ld a,iyh
	lda rIYH
; ld h,a
	sta rH
; ld a,iyl
	lda rIYL
; add a,O_NOSE
	clc
	adc #<O_NOSE
; ld l,a
	sta rL
; call rotVec
	jsr rotVec
; ld a,(iy+O_TYPE)
	ldy #[0+O_TYPE]
	lda (rIYL),y
; dec a
	sec
	sbc #1
; jr nz,.still
	jne moveObjs__still
; ld a,iyh
	lda rIYH
; ld h,a
	sta rH
; ld a,iyl
	lda rIYL
; add a,O_UP
	clc
	adc #<O_UP
; ld l,a
	sta rL
; call rotVec
	jsr rotVec
; bit 7,(iy+O_SPIN)
	ldy #[0+O_SPIN]
	lda (rIYL),y
	and #128
	sta ZF
; jr z,.still
	jeq moveObjs__still
; ld a,iyh
	lda rIYH
; ld h,a
	sta rH
; ld a,iyl
	lda rIYL
; add a,O_DU
	clc
	adc #<O_DU
; ld l,a
	sta rL
; call rotVec
	jsr rotVec
moveObjs__still
; ld a,(iy+O_SPEED)
	ldy #[0+O_SPEED]
	lda (rIYL),y
; or a
	tax
; call nz,flyObj
	beq *+5
	jsr flyObj
; ld a,(iy+O_AI)
	ldy #[0+O_AI]
	lda (rIYL),y
; or a
	tax
; call nz,turnObj
	beq *+5
	jsr turnObj
; ld a,(iy+O_SPIN)
	ldy #[0+O_SPIN]
	lda (rIYL),y
; or a
	tax
; call nz,spinObj
	beq *+5
	jsr spinObj
; ld l,(iy+O_POS+4)
	tax
	ldy #[[0+O_POS]+4]
	lda (rIYL),y
	sta rL
; ld h,(iy+O_POS+5)
	ldy #[[0+O_POS]+5]
	lda (rIYL),y
	sta rH
; ld de,(ownStep)
	ldx ownStep
	stx rE
	ldx ownStep+1
	stx rD
; or a
	sec
; sbc hl,de
	lda rL
	sbc rE
	sta rL
	lda rH
	sbc rD
	sta rH
; ld (iy+O_POS+4),l
	lda rL
	ldy #[[0+O_POS]+4]
	sta (rIYL),y
; ld (iy+O_POS+5),h
	lda rH
	ldy #[[0+O_POS]+5]
	sta (rIYL),y
; ld a,iyh
	lda rIYH
; ld h,a
	sta rH
; ld a,iyl
	lda rIYL
; add a,O_POS
	clc
	adc #<O_POS
; ld l,a
	sta rL
; call project
	jsr project
; ld (iy+O_SCALE),0
	tax
	lda #<0
	ldy #[0+O_SCALE]
	sta (rIYL),y
	txa
; jr nc,.done
	jcc moveObjs__done
; ld a,(iy+O_TYPE)
	ldy #[0+O_TYPE]
	lda (rIYL),y
; dec a
	sec
	sbc #1
; jr z,.model
	jeq moveObjs__model
; dec a
	sec
	sbc #1
	sta ZF
; ld c,1
	ldx #<1
	stx rC
; jr z,.ball
	ldx ZF
	jeq moveObjs__ball
; xor a
	lda #0
; ld (dustMask),a
	sta dustMask
; ld a,(iy+O_AGE)
	ldy #[0+O_AGE]
	lda (rIYL),y
; rrca
	lsr @
	lsr @
; and 15
	and #<15
; ld hl,boomWay
	ldx #<boomWay
	stx rL
	ldx #>boomWay
	stx rH
; add a,l
	clc
	adc rL
; ld l,a
	sta rL
; ld c,(hl)
	ldy #0
	lda (rL),y
	sta rC
; push hl
	txa
	pha
	lda rL
	pha
; call .radius
	jsr moveObjs__radius
; pop hl
	pla
	sta rL
	pla
	sta rH
; ld a,(iy+O_SCALE)
	ldy #[0+O_SCALE]
	lda (rIYL),y
; ld (iy+O_WAY),a
	ldy #[0+O_WAY]
	sta (rIYL),y
; set 4,l
	lda rL
	ora #16
	sta rL
; ld c,(hl)
	ldy #0
	lda (rL),y
	sta rC
; call .radius
	jsr moveObjs__radius
; ld a,(iy+O_AGE)
	ldy #[0+O_AGE]
	lda (rIYL),y
; cp 34
	cmp #<34
; jr nc,.done
	jcs moveObjs__done
; ld a,(iy+O_SCALE)
	ldy #[0+O_SCALE]
	lda (rIYL),y
; cp 20
	cmp #<20
; jr c,.done
	jcc moveObjs__done
; xor a
	lda #0
; ld (SB_NEB+SO_R),a
	sta 0+[SB_NEB+SO_R]
; ld (SB_GALAXY+SO_R),a
	sta 0+[SB_GALAXY+SO_R]
; jr .done
	jmp moveObjs__done
moveObjs__ball
; ld a,10
	lda #<10
; call .capped
	jsr moveObjs__capped
; jr .done
	jmp moveObjs__done
moveObjs__model
; call scaleObj
	jsr scaleObj
moveObjs__done
; pop bc
	tax
	pla
	sta rC
	pla
	sta rB
	txa
moveObjs__free
; ld de,O_SIZE
	ldx #<O_SIZE
	stx rE
	ldx #>O_SIZE
	stx rD
; add iy,de
	tax
	clc
	lda rIYL
	adc rE
	sta rIYL
	lda rIYH
	adc rD
	sta rIYH
	txa
; dec b
	dec rB
; jp nz,.next
	jne moveObjs__next
; ret
	rts
moveObjs__radius
; ld a,c
	lda rC
; srl a
	lsr @
; add a,c
	clc
	adc rC
; add a,c
	clc
	adc rC
moveObjs__capped
; ld (.max+1),a
	sta moveObjs__max__imm
; ld a,(pS)
	lda pS
; ld e,a
	sta rE
; ld d,0
	ldx #<0
	stx rD
; ld hl,0
	ldx #0
	stx rL
	stx rH
; ld b,5
	ldx #<5
	stx rB
moveObjs__rm
; srl c
	lsr rC
; jr nc,.ra
	jcc moveObjs__ra
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
moveObjs__ra
; ex de,hl
	ldx rE
	ldy rL
	stx rL
	sty rE
	ldx rD
	ldy rH
	stx rH
	sty rD
; add hl,hl
	asl rL
	rol rH
; ex de,hl
	ldx rE
	ldy rL
	stx rL
	sty rE
	ldx rD
	ldy rH
	stx rH
	sty rD
; djnz .rm
	dec rB
	jne moveObjs__rm
; ld a,(pN)
	lda pN
; sub 7
	sec
	sbc #<7
moveObjs__rs
; srl h
	lsr rH
; rr l
	ror rL
; inc a
	clc
	adc #1
; jr nz,.rs
	jne moveObjs__rs
; ld a,h
	lda rH
; or a
	tax
	sta ZF
moveObjs__max
; ld a,0
	lda moveObjs__max__imm
; jr nz,.rok
	ldx ZF
	jne moveObjs__rok
; cp l
	cmp rL
; jr c,.rok
	jcc moveObjs__rok
; ld a,l
	lda rL
moveObjs__rok
; cp 1
	cmp #<1
; adc a,0
	jsr flip_carry
	adc #<0
; ld (iy+O_SCALE),a
	ldy #[0+O_SCALE]
	sta (rIYL),y
; jp scaleObj.place
	jmp scaleObj__place
	.align 32,0
boomWay
	dta <[1],<[3],<[5],<[7],<[8],<[9],<[10],<[11],<[12],<[12],<[13],<[13],<[14],<[14],<[15],<[15]
boomSize
	dta <[5],<[8],<[10],<[12],<[13],<[14],<[14],<[14],<[13],<[12],<[10],<[8],<[6],<[4],<[2],<[1]
spinObj
; and #7F
	and #<$7F
; ld c,a
	sta rC
; ld a,(dt)
	lda dt
; ld b,a
	sta rB
; xor a
	lda #0
spinObj__m
; add a,c
	clc
	adc rC
; djnz .m
	dec rB
	jne spinObj__m
; ld c,a
	sta rC
; bit 7,(iy+O_SPIN)
	ldy #[0+O_SPIN]
	lda (rIYL),y
	and #128
	sta ZF
; ld de,O_UP*256+O_NOSE
	ldx #<[[O_UP*256]+O_NOSE]
	stx rE
	ldx #>[[O_UP*256]+O_NOSE]
	stx rD
; jr z,.go
	ldx ZF
	jeq spinObj__go
; ld de,O_DU*256+O_UP
	ldx #<[[O_DU*256]+O_UP]
	stx rE
	ldx #>[[O_DU*256]+O_UP]
	stx rD
spinObj__go
; push de
	lda rD
	pha
	lda rE
	pha
; call .add
	jsr spinObj__add
; pop de
	pla
	sta rE
	pla
; ld a,d
;;lda rD
; ld d,e
	ldx rE
	stx rD
; ld e,a
	sta rE
; ld a,c
	lda rC
; neg
	eor #$FF
	clc
	adc #1
; ld c,a
	sta rC
spinObj__add
; ld a,iyl
	lda rIYL
; add a,e
	clc
	adc rE
; ld e,a
	sta rE
; ld a,iyl
	lda rIYL
; add a,d
	clc
	adc rD
; inc a
	clc
	adc #1
; ld l,a
	sta rL
; ld b,3
	ldx #<3
	stx rB
spinObj__c
; push bc
	lda rB
	pha
	lda rC
	pha
; push hl
	lda rH
	pha
	lda rL
	pha
; push de
	lda rD
	pha
	lda rE
	pha
; ld a,iyh
	lda rIYH
; ld h,a
	sta rH
; ld a,(hl)
	ldy #0
	lda (rL),y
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
; pop de
	pla
	sta rE
	pla
; ld a,iyh
	lda rIYH
; ld d,a
	sta rD
; ld a,(de)
	ldy #0
	lda (rE),y
; add a,l
	clc
	adc rL
; ld (de),a
	sta (rE),y
; inc e
	inc rE
; ld a,(de)
	lda (rE),y
; adc a,h
	adc rH
; ld (de),a
	sta (rE),y
; inc e
	inc rE
; pop hl
	tax
	pla
	sta rL
	pla
	sta rH
	txa
; inc l
	inc rL
; inc l
	inc rL
; pop bc
	tax
	pla
	sta rC
	pla
	sta rB
	txa
; djnz .c
	dec rB
	jne spinObj__c
; ret
	rts
	.align 32,0
modelHead
	dta <[5],<[52],<[5],<[52],<[5],<[50],<[5],<[50],<[5],<[33],<[5],<[42],<[5],<[53],<[5],<[53]
	dta <[5],<[64],<[5],<[64],<[6],<[64],<[6],<[64],<[3],<[56]
scaleObj
; ld a,(iy+O_MODEL)
	ldy #[0+O_MODEL]
	lda (rIYL),y
; add a,a
	asl @
; add a,low modelHead
	clc
	adc #<[<modelHead]
; ld l,a
	sta rL
; ld h,high modelHead
	ldx #<[>modelHead]
	stx rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; inc l
	inc rL
; dec a
	sec
	sbc #1
; ld b,a
	sta rB
; ld a,(hl)
	lda (rL),y
; ld c,a
	sta rC
; ld a,(pN)
	lda pN
; sub b
	sec
	sbc rB
	sta ZF
; ld b,a
	sta rB
; ld a,(pS)
	lda pS
; jr z,.lim
	ldx ZF
	jeq scaleObj__lim
; jp p,.up
	jpl scaleObj__up
scaleObj__dn
; srl a
	lsr @
; inc b
	inc rB
; jr nz,.dn
	jne scaleObj__dn
; adc a,0
	adc #<0
; jr .lim
	jmp scaleObj__lim
scaleObj__up
; add a,a
	asl @
; jr c,.max
	jcs scaleObj__max
; djnz .up
	dec rB
	jne scaleObj__up
scaleObj__lim
; cp c
	cmp rC
; jr c,.ok
	jcc scaleObj__ok
scaleObj__max
; ld a,c
	lda rC
scaleObj__ok
; ld (iy+O_SCALE),a
	ldy #[0+O_SCALE]
	sta (rIYL),y
; ld c,(iy+O_MODEL)
	tax
	ldy #[0+O_MODEL]
	lda (rIYL),y
	sta rC
	txa
; cp LODSCALE
	cmp #<LODSCALE
; ld a,c
	lda rC
; adc a,0
	jsr flip_carry
	adc #<0
; ld (iy+O_DRAW),a
	ldy #[0+O_DRAW]
	sta (rIYL),y
scaleObj__place
; ld a,(iy+O_POS+5)
	ldy #[[0+O_POS]+5]
	lda (rIYL),y
; ld (iy+O_ZKEY),a
	ldy #[0+O_ZKEY]
	sta (rIYL),y
; ld hl,(pX)
	ldx pX
	stx rL
	ldx pX+1
; ld (iy+O_SX),l
	lda rL
	ldy #[0+O_SX]
	sta (rIYL),y
; ld (iy+O_SX+1),h
	txa
	ldy #[[0+O_SX]+1]
	sta (rIYL),y
; ld a,(pX+2)
	lda 0+[pX+2]
; ld (iy+O_SX+2),a
	ldy #[[0+O_SX]+2]
	sta (rIYL),y
; ld hl,(pY)
	ldx pY
	stx rL
	ldx pY+1
	stx rH
; ld (iy+O_SY),l
	lda rL
	ldy #[0+O_SY]
	sta (rIYL),y
; ld (iy+O_SY+1),h
	txa
	ldy #[[0+O_SY]+1]
	sta (rIYL),y
; ld a,(pY+2)
	lda 0+[pY+2]
; ld (iy+O_SY+2),a
	ldy #[[0+O_SY]+2]
	sta (rIYL),y
; ret
	rts
