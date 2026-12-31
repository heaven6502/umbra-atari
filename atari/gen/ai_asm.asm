; written by tools/translate.py
aimAt
; ld e,(hl)
	ldy #0
	lda (rL),y
	sta rE
; inc hl
	inc rL
	bne *+4
	inc rH
; ld d,(hl)
	lda (rL),y
	sta rD
; inc hl
	inc rL
	bne *+4
	inc rH
; ld c,(hl)
	lda (rL),y
	sta rC
; inc hl
	inc rL
	bne *+4
	inc rH
; ld b,(hl)
	lda (rL),y
	sta rB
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
aimVec
; push hl
	lda rH
	pha
	lda rL
	pha
; ld a,h
	lda rH
; rla
	rol @
; jr nc,.p1
	jcc aimVec__p1
; ld a,h
	lda rH
; cpl
	eor #$FF
; ld h,a
	sta rH
aimVec__p1
; ld a,d
	lda rD
; rla
	rol @
; ld a,d
	lda rD
; jr nc,.p2
	jcc aimVec__p2
; cpl
	eor #$FF
aimVec__p2
; cp h
	cmp rH
; jr c,.m1
	jcc aimVec__m1
; ld h,a
	sta rH
aimVec__m1
; ld a,b
	lda rB
; rla
	jsr flip_carry
	rol @
; ld a,b
	lda rB
; jr nc,.p3
	jcc aimVec__p3
; cpl
	eor #$FF
aimVec__p3
; cp h
	cmp rH
; jr c,.m2
	jcc aimVec__m2
; ld h,a
	sta rH
aimVec__m2
; ld a,h
	lda rH
; pop hl
	tax
	pla
	sta rL
	pla
	sta rH
	txa
; ld (.dist+1),a
	sta aimVec__dist__imm
aimVec__up
; cp 32
	cmp #<32
; jr nc,.full
	jcs aimVec__full
; add a,a
	asl @
; jr nz,.nz
	jne aimVec__nz
; inc a
	clc
	adc #1
aimVec__nz
; add hl,hl
	asl rL
	rol rH
; sla e
	asl rE
; rl d
	rol rD
; sla c
	asl rC
; rl b
	rol rB
; jr .up
	jmp aimVec__up
aimVec__full
; ld a,h
	lda rH
; ld (.z+1),a
	sta aimVec__z__imm
; ld a,b
	lda rB
; ld (.y+1),a
	sta aimVec__y__imm
; ld a,d
	lda rD
; ld (.x+1),a
	sta aimVec__x__imm
; ld l,h
	ldx rH
	stx rL
; ld h,high SQLO
	ldx #<[>SQLO]
	stx rH
; ld c,(hl)
	ldy #0
	lda (rL),y
	sta rC
; inc h
	inc rH
; ld b,(hl)
	lda (rL),y
	sta rB
; ld h,high SQLO
	stx rH
; ld a,(.y+1)
	lda aimVec__y__imm
; ld l,a
	sta rL
; ld a,(hl)
	lda (rL),y
; inc h
	inc rH
; ld h,(hl)
	tax
	lda (rL),y
	sta rH
	txa
; ld l,a
; add hl,bc
	clc
	adc rC
	sta rL
	lda rH
	adc rB
; ld b,h
	sta rB
; ld c,l
	ldx rL
	stx rC
; ld l,d
	ldx rD
	stx rL
; ld h,high SQLO
	ldx #<[>SQLO]
	stx rH
; ld a,(hl)
	lda (rL),y
; inc h
	inc rH
; ld h,(hl)
	tax
	lda (rL),y
	sta rH
	txa
; ld l,a
; add hl,bc
	clc
	adc rC
	sta rL
	lda rH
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
; srl h
	lsr rH
; rr l
	ror rL
; ld h,high invTab
	ldx #<[>invTab]
	stx rH
; ld c,(hl)
	lda (rL),y
	sta rC
aimVec__x
; ld a,0
	lda aimVec__x__imm
; call .mul
	jsr aimVec__mul
; ld (VT),hl
	ldx rL
	stx VT
	ldx rH
	stx VT+1
aimVec__y
; ld a,0
	lda aimVec__y__imm
; call .mul
	jsr aimVec__mul
; ld (VT+2),hl
	ldx rL
	stx 0+[VT+2]
	ldx rH
	stx 0+[VT+2]+1
aimVec__z
; ld a,0
	lda aimVec__z__imm
; call .mul
	jsr aimVec__mul
; ld (VT+4),hl
	ldx rL
	stx 0+[VT+4]
	ldx rH
	stx 0+[VT+4]+1
aimVec__dist
; ld a,0
	lda aimVec__dist__imm
; ret
	rts
aimVec__mul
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
; add hl,hl
	asl rL
	rol rH
; ret
	rts
dot
; inc l
	inc rL
; inc e
	inc rE
; ld b,3
	ldx #<3
	stx rB
; exx
; ld h,high SQ8
	ldx #<[>SQ8]
	stx rH2
; ld d,0
	ldx #<0
	stx rD2
; exx
dot__l
; ld a,(de)
	ldy #0
	lda (rE),y
; inc e
	inc rE
; inc e
	inc rE
; sra a
	cmp #$80
	ror @
; exx
; ld c,a
	sta rC2
; exx
; ld a,(hl)
	lda (rL),y
; inc l
	inc rL
; inc l
	inc rL
; exx
; MUL7
	jsr z_mul7_alt
; add a,d
	clc
	adc rD2
; ld d,a
	sta rD2
; exx
; djnz .l
	dec rB
	jne dot__l
; exx
; ld a,d
	lda rD2
; exx
; ret
	rts
square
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
; ex de,hl
	ldx rE
	ldy rL
	sty rE
	ldx rD
	ldy rH
	sty rD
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
across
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
; call dot
	jsr dot
; pop de
	tax
	pla
	sta rE
	pla
	sta rD
; pop hl
	pla
	sta rL
	pla
	sta rH
	txa
; push af
	pha
	pha
; neg
	eor #$FF
	clc
	adc #1
; call nz,addVec
	beq *+5
	jsr addVec
; pop af
	pla
	pla
; ret
	rts
unit
; ld d,h
	ldx rH
	stx rD
; ld e,l
	ldx rL
	stx rE
; push hl
	lda rH
	pha
	lda rL
	pha
; call dot
	jsr dot
; pop hl
	tax
	pla
	sta rL
	pla
	sta rH
	txa
; ld d,h
	ldx rH
	stx rD
; ld e,l
	ldx rL
	stx rE
; sub 61
	sec
	sbc #<61
; sra a
	cmp #$80
	ror @
; neg
	eor #$FF
	clc
	adc #1
; ret z
	bne *+3
	rts
addVec
; inc l
	inc rL
; ld b,3
	ldx #<3
	stx rB
; exx
; ld c,a
	sta rC2
; exx
addVec__l
; ld a,(hl)
	ldy #0
	lda (rL),y
; inc l
	inc rL
; inc l
	inc rL
; exx
; MUL16
	jsr z_mulp_alt
; add hl,hl
	asl rL2
	rol rH2
; add hl,hl
	asl rL2
	rol rH2
; add hl,hl
	asl rL2
	rol rH2
; ld a,l
	lda rL2
; exx
; ex de,hl
	ldx rE
	ldy rL
	stx rL
	sty rE
	ldx rD
	ldy rH
	stx rH
	sty rD
; add a,(hl)
	ldy #0
	clc
	adc (rL),y
; ld (hl),a
	sta (rL),y
; inc l
	inc rL
; exx
; ld a,h
	lda rH2
; exx
; adc a,(hl)
	adc (rL),y
; ld (hl),a
	sta (rL),y
; inc l
	inc rL
; ex de,hl
	ldx rE
	ldy rL
	stx rL
	sty rE
	ldx rD
	ldy rH
	stx rH
	sty rD
; djnz .l
	dec rB
	jne addVec__l
; ret
	rts
turnTo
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
; ld de,VT
	ldx #<VT
	stx rE
	ldx #>VT
	stx rD
; call across
	jsr across
; push af
	pha
	pha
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
; ld de,VT
	ldx #<VT
	stx rE
	ldx #>VT
	stx rD
; call across
	jsr across
; pop bc
	tax
	pla
	sta rC
	pla
	sta rB
; bit 7,b
	and #128
	sta ZF
	txa
	ldx ZF
; jr z,.ahead
	jeq turnTo__ahead
; sub b
	sec
	sbc rB
turnTo__ahead
; sra a
	cmp #$80
	ror @
; ld c,a
	sta rC
; ld a,60
	lda #<60
; sub b
	sec
	sbc rB
; sra a
	cmp #$80
	ror @
; push af
	pha
	pha
; ld h,high SQ8
	ldx #<[>SQ8]
	stx rH
; MUL7
	jsr z_mul7
; sra a
	cmp #$80
	ror @
; add a,c
	clc
	adc rC
; sra a
	cmp #$80
	ror @
; pop bc
	tax
	pla
	sta rC
	pla
	sta rB
	txa
; push af
	pha
	pha
; ld a,b
	lda rB
; ld hl,VT
	ldx #<VT
	stx rL
	ldx #>VT
	stx rH
; ld d,h
	stx rD
; ld e,l
	ldx rL
	stx rE
; call addVec
	jsr addVec
; push iy
	lda rIYH
	pha
	lda rIYL
	pha
; ld hl,VT
	ldx #<VT
	stx rL
	ldx #>VT
	stx rH
; ld b,3
	ldx #<3
	stx rB
turnTo__c
; ld e,(hl)
	ldy #0
	lda (rL),y
	sta rE
; inc l
	inc rL
; ld d,(hl)
	lda (rL),y
	sta rD
; inc l
	inc rL
; sra d
	ldx rD
	cpx #$80
	ror rD
; rr e
	ror rE
; ld (iy+O_DU),e
	lda rE
	ldy #[0+O_DU]
	sta (rIYL),y
; ld (iy+O_DU+1),d
	lda rD
	ldy #[[0+O_DU]+1]
	sta (rIYL),y
; sra d
	ldx rD
	cpx #$80
	ror rD
; rr e
	ror rE
; ld (iy+O_DN),e
	lda rE
	ldy #[0+O_DN]
	sta (rIYL),y
; ld (iy+O_DN+1),d
	lda rD
	ldy #[[0+O_DN]+1]
	sta (rIYL),y
; inc iy
	inc rIYL
	bne *+4
	inc rIYH
; inc iy
	inc rIYL
	bne *+4
	inc rIYH
; djnz .c
	dec rB
	jne turnTo__c
; pop iy
	pla
	sta rIYL
	pla
	sta rIYH
; ld a,iyh
;;lda rIYH
; ld h,a
	sta rH
; ld a,iyl
	lda rIYL
; add a,O_DU
	clc
	adc #<O_DU
; ld l,a
	sta rL
; ex de,hl
	ldx rE
	ldy rL
	sty rE
	ldx rD
	ldy rH
	sty rD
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
; pop af
	pla
	pla
; push af
	pha
	pha
; neg
	eor #$FF
	clc
	adc #1
; call addVec
	jsr addVec
; ld a,iyh
	lda rIYH
; ld h,a
	sta rH
; ld a,iyl
	lda rIYL
; add a,O_DN
	clc
	adc #<O_DN
; ld l,a
	sta rL
; ex de,hl
	ldx rE
	ldy rL
	sty rE
	ldx rD
	ldy rH
	sty rD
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
; pop af
	pla
	pla
; call addVec
	jsr addVec
; ld a,iyh
	lda rIYH
; ld h,a
	sta rH
; ld a,iyl
	lda rIYL
; add a,O_DN
	clc
	adc #<O_DN
; ld l,a
	sta rL
; ld b,6
	ldx #<6
	stx rB
turnTo__s
; ld e,(hl)
	ldy #0
	lda (rL),y
	sta rE
; inc l
	inc rL
; ld a,(hl)
	lda (rL),y
; sra a
	cmp #$80
	ror @
; rr e
	ror rE
; sra a
	cmp #$80
	ror @
; rr e
	ror rE
; sra a
	cmp #$80
	ror @
; rr e
	ror rE
; sra a
	cmp #$80
	ror @
; rr e
	ror rE
; ld (hl),a
	sta (rL),y
; dec l
	dec rL
; ld (hl),e
	lda rE
	sta (rL),y
; inc l
	inc rL
; inc l
	inc rL
; djnz .s
	dec rB
	jne turnTo__s
; ret
	rts
think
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
; call unit
	jsr unit
; call square
	jsr square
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
; call unit
	jsr unit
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
; call aimAt
	jsr aimAt
; ld (iy+O_DIST),a
	ldy #[0+O_DIST]
	sta (rIYL),y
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
; ld de,VT
	ldx #<VT
	stx rE
	ldx #>VT
	stx rD
; call dot
	jsr dot
; ld (cosine),a
	sta cosine
; ld a,(iy+O_AI)
	ldy #[0+O_AI]
	lda (rIYL),y
; cp AI_ATTACK
	cmp #<AI_ATTACK
; jr z,.attack
	jeq think__attack
; cp AI_EVADE
	cmp #<AI_EVADE
; jp z,.evade
	jeq think__evade
; cp AI_FLEE
	cmp #<AI_FLEE
	jsr flip_carry
; jp z,.away
	jeq think__away
; ld a,iyh
	lda rIYH
; ld h,a
	sta rH
; ld a,iyl
	lda rIYL
; add a,O_DN
	clc
	adc #<O_DN
; ld l,a
	sta rL
; ld b,12
	ldx #<12
	stx rB
; xor a
	lda #0
think__z
; ld (hl),a
	ldy #0
	sta (rL),y
; inc l
	inc rL
; djnz .z
	dec rB
	jne think__z
; ret
	rts
think__attack
; ld a,(iy+O_DIST)
	ldy #[0+O_DIST]
	lda (rIYL),y
; cp 6
	cmp #<6
; ld b,50
	ldx #<50
	stx rB
; jr c,.break
	jcc think__break
think__far
; cp WAITDIST
	cmp #<WAITDIST
; jr nc,.aim
	jcs think__aim
; ld c,a
	sta rC
; ld ix,OBJS+O_SIZE
	ldx #<[OBJS+O_SIZE]
	stx rIXL
	ldx #>[OBJS+O_SIZE]
	stx rIXH
; ld de,O_SIZE
	ldx #<O_SIZE
	stx rE
	ldx #>O_SIZE
	stx rD
; ld b,3
	ldx #<3
	stx rB
think__mate
; ld a,(ix+O_TYPE)
	ldy #[0+O_TYPE]
	lda (rIXL),y
; dec a
	sec
	sbc #1
; jr nz,.nomate
	jne think__nomate
; ld a,(ix+O_SIDE)
	ldy #[0+O_SIDE]
	lda (rIXL),y
; or a
	tax
; jr z,.nomate
	jeq think__nomate
; ld a,(ix+O_DIST)
	ldy #[0+O_DIST]
	lda (rIXL),y
; cp c
	cmp rC
; jr c,.first
	jcc think__first
; jr nz,.nomate
	jne think__nomate
; ld a,ixl
	lda rIXL
; cp iyl
	cmp rIYL
; jr nc,.nomate
	jcs think__nomate
; ld a,c
	lda rC
think__first
think__close
; cp BUSYDIST
	cmp #<BUSYDIST
; jr c,.wait
	jcc think__wait
; ld a,(ix+O_AI)
	ldy #[0+O_AI]
	lda (rIXL),y
; cp AI_ATTACK
	cmp #<AI_ATTACK
; jr z,.wait
	jeq think__wait
think__nomate
; add ix,de
	clc
	lda rIXL
	adc rE
	sta rIXL
	lda rIXH
	adc rD
	sta rIXH
; djnz .mate
	dec rB
	jne think__mate
; jr .aim
	jmp think__aim
think__wait
; ld b,128+30
	ldx #<[128+30]
	stx rB
think__break
; ld (iy+O_AI),AI_EVADE
	tax
	lda #<AI_EVADE
	ldy #[0+O_AI]
	sta (rIYL),y
	txa
; call rnd
	jsr rnd
; and 63
	and #<63
; add a,b
	clc
	adc rB
; ld (iy+O_TIMER),a
	ldy #[0+O_TIMER]
	sta (rIYL),y
; jr .away
	jmp think__away
think__aim
; call negVT
	jsr negVT
; call .guns
	jsr think__guns
; jp turnTo
	jmp turnTo
think__evade
; ld a,(iy+O_TIMER)
	ldy #[0+O_TIMER]
	lda (rIYL),y
; ld c,a
	sta rC
; sub 8
	sec
	sbc #<8
; jr c,.again
	jcc think__again
; ld (iy+O_TIMER),a
	sta (rIYL),y
; xor c
	eor rC
	clc
; rla
	rol @
; jr nc,.away
	jcc think__away
think__again
; ld (iy+O_AI),AI_ATTACK
	lda #<AI_ATTACK
	ldy #[0+O_AI]
	sta (rIYL),y
; jr .aim
	jmp think__aim
think__away
; ld a,(iy+O_TIMER)
	ldy #[0+O_TIMER]
	lda (rIYL),y
; rla
	rol @
; jp nc,turnTo
	jcc turnTo
; ld hl,VT+5
	ldx #<[VT+5]
	stx rL
	ldx #>[VT+5]
	stx rH
; ld b,3
	ldx #<3
	stx rB
think__half
; sra (hl)
	ldy #0
	lda (rL),y
	cmp #$80
	ror @
	sta (rL),y
; dec l
	dec rL
; rr (hl)
	lda (rL),y
	ror @
	sta (rL),y
; dec l
	dec rL
; djnz .half
	dec rB
	jne think__half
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
; ld de,VT
	ldx #<VT
	stx rE
	ldx #>VT
	stx rD
; ld a,32
	lda #<32
; call addVec
	jsr addVec
; jp turnTo
	jmp turnTo
think__guns
; ld a,(iy+O_GUN)
	ldy #[0+O_GUN]
	lda (rIYL),y
; or a
	tax
; ret nz
	beq *+3
	rts
; ld a,(cosine)
	lda cosine
; cp -57
	cmp #<[0-57]
; ret nc
	bcc *+3
	rts
; cp 128
	cmp #<128
; ret c
	bcs *+3
	rts
; ld a,(iy+O_DIST)
	ldy #[0+O_DIST]
	lda (rIYL),y
; cp 27
	cmp #<27
; ret nc
	bcc *+3
	rts
; call rnd
	jsr rnd
; and 31
	and #<31
; ld b,a
	sta rB
; ld a,(gunPause)
	lda gunPause
; add a,b
	clc
	adc rB
; ld (iy+O_GUN),a
	ldy #[0+O_GUN]
	sta (rIYL),y
; jp enemyShot
	jmp enemyShot
negVT
; ld hl,VT
	ldx #<VT
	stx rL
	ldx #>VT
	stx rH
; ld b,3
	ldx #<3
	stx rB
negVT__l
; xor a
	lda #0
; sub (hl)
	ldy #0
	sec
	sbc (rL),y
; ld (hl),a
	sta (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,0
	lda #<0
; sbc a,(hl)
	sbc (rL),y
; ld (hl),a
	sta (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; djnz .l
	dec rB
	jne negVT__l
; ret
	rts
newThing
; ld hl,OBJS+4*O_SIZE
	ldx #<[OBJS+[4*O_SIZE]]
	stx rL
	ldx #>[OBJS+[4*O_SIZE]]
	stx rH
; ld b,4
	ldx #<4
	stx rB
; jr newSlot
	jmp newSlot
newShip
; ld hl,OBJS+O_SIZE
	ldx #<[OBJS+O_SIZE]
	stx rL
	ldx #>[OBJS+O_SIZE]
	stx rH
; ld b,3
	ldx #<3
	stx rB
newSlot
newSlot__l
; ld a,(hl)
	ldy #0
	lda (rL),y
; or a
	tax
; jr z,.free
	jeq newSlot__free
; ld a,l
	lda rL
; add a,O_SIZE
	clc
	adc #<O_SIZE
; ld l,a
	sta rL
; jr nc,.nc
	jcc newSlot__nc
; inc h
	inc rH
newSlot__nc
; djnz .l
	dec rB
	jne newSlot__l
; xor a
	lda #0
	sta ZF
; ret
	rts
newSlot__free
; push hl
	lda rH
	pha
	lda rL
	pha
; ld b,O_SIZE
	ldx #<O_SIZE
	stx rB
newSlot__c
; ld (hl),0
	lda #<0
	sta (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; djnz .c
	dec rB
	jne newSlot__c
; pop de
	pla
	sta rE
	pla
	sta rD
; ld a,1
	lda #<1
; or a
	tax
	sta ZF
; ret
	rts
enemyShot
; call newThing
	jsr newThing
; ret z
	bne *+3
	rts
; push de
	lda rD
	pha
	lda rE
	pha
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
; ld a,e
	lda rE
; add a,O_POS
	clc
	adc #<O_POS
; ld e,a
	sta rE
; ld bc,6
	ldx #<6
	stx rC
	ldx #>6
	stx rB
; ldir
	jsr z_ldir
; ld a,e
	lda rE
; add a,O_NOSE-O_POS-6
	clc
	adc #<[[O_NOSE-O_POS]-6]
; ld e,a
	sta rE
; ld hl,VT
	ldx #<VT
	stx rL
	ldx #>VT
	stx rH
; ld bc,6
	ldx #<6
	stx rC
	ldx #>6
	stx rB
; ldir
	jsr z_ldir
; bit 7,(iy+O_POS+5)
	tax
	ldy #[[0+O_POS]+5]
	lda (rIYL),y
	and #128
	sta ZF
	txa
	ldx ZF
; jr z,.sure
	jeq enemyShot__sure
; call rnd
	jsr rnd
; ld b,a
	sta rB
; ld h,d
	ldx rD
	stx rH
; ld a,e
	lda rE
; sub 5
	sec
	sbc #<5
; ld l,a
	sta rL
; call .stray
	jsr enemyShot__stray
; call .stray
	jsr enemyShot__stray
enemyShot__sure
; ld a,(danger)
	lda danger
; ld c,a
	sta rC
; call rnd
	jsr rnd
; and 3
	and #<3
; cp c
	cmp rC
; jr nc,.nolead
	jcs enemyShot__nolead
; pop hl
	pla
	sta rL
	pla
	sta rH
; push hl
;;lda rH
	pha
	lda rL
	pha
; ld a,l
; add a,O_NOSE+5
	clc
	adc #<[O_NOSE+5]
; ld l,a
	sta rL
; ld a,(hl)
	ldy #0
	lda (rL),y
; add a,14
	clc
	adc #<14
; jp p,.lok
	jpl enemyShot__lok
; cp 64
	cmp #<64
; jr c,.lok
	jcc enemyShot__lok
; ld a,63
	lda #<63
enemyShot__lok
; ld (hl),a
	sta (rL),y
enemyShot__nolead
; pop hl
	pla
	sta rL
	pla
	sta rH
; ld (hl),OT_SHOT
	lda #<OT_SHOT
	ldy #0
	sta (rL),y
; ld a,l
	lda rL
; add a,O_STYLE
	clc
	adc #<O_STYLE
; ld l,a
	sta rL
; ld (hl),#43
	tax
	lda #<$43
	sta (rL),y
	txa
; add a,O_SPEED-O_STYLE
	clc
	adc #<[O_SPEED-O_STYLE]
; ld l,a
	sta rL
; ld (hl),12
	tax
	lda #<12
	sta (rL),y
	txa
; add a,O_FIXED-O_SPEED
	clc
	adc #<[O_FIXED-O_SPEED]
; ld l,a
	sta rL
; ld (hl),a
	sta (rL),y
; add a,O_BLIP-O_FIXED
	clc
	adc #<[O_BLIP-O_FIXED]
; ld l,a
	sta rL
; ld (hl),0
	tax
	lda #<0
	sta (rL),y
	txa
; add a,O_FAST-O_BLIP
	clc
	adc #<[O_FAST-O_BLIP]
; ld l,a
	sta rL
; ld (hl),1
	lda #<1
	sta (rL),y
; ld a,SFX_SHOT
	lda #<SFX_SHOT
; jp sfx
	jmp sfx
enemyShot__stray
; ld a,b
	lda rB
; and 31
	and #<31
; sub 16
	sec
	sbc #<16
; add a,(hl)
	ldy #0
	clc
	adc (rL),y
; ld (hl),a
	sta (rL),y
; inc l
	inc rL
; inc l
	inc rL
; rrc b
	ldx rB
	stx tA
	lsr tA
	ror rB
; rrc b
	ldx rB
	stx tA
	lsr tA
	ror rB
; rrc b
	ldx rB
	stx tA
	lsr tA
	ror rB
; ret
	rts
