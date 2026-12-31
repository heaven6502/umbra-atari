; written by tools/translate.py
radar
; ld a,(radarNo)
	lda radarNo
; inc a
	clc
	adc #1
; and NOBJ-1
	and #<[NOBJ-1]
; ld (radarNo),a
	sta radarNo
; ld l,a
	sta rL
; add a,a
	asl @
; add a,a
	asl @
; add a,low BLIPS
	clc
	adc #<[<BLIPS]
; ld ixl,a
	sta rIXL
; ld ixh,high BLIPS
	ldx #<[>BLIPS]
	stx rIXH
; ld h,0
	ldx #<0
	stx rH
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
; add hl,hl
	asl rL
	rol rH
; ld a,h
	lda rH
; add a,high OBJS
	clc
	adc #<[>OBJS]
; ld iyh,a
	sta rIYH
; ld a,l
	lda rL
; ld iyl,a
	sta rIYL
; ld a,(ix+3)
	ldy #[0+3]
	lda (rIXL),y
; or a
	tax
; jr z,.new
	jeq radar__new
; call .draw
	jsr radar__draw
; ld (ix+3),0
	lda #<0
	ldy #[0+3]
	sta (rIXL),y
radar__new
; ld a,(iy+O_TYPE)
	ldy #[0+O_TYPE]
	lda (rIYL),y
; or a
	tax
; jr nz,.there
	jne radar__there
; ld a,(radarNo)
	lda radarNo
; or a
	tax
; jr nz,.out
	jne radar__out
radar__there
; ld a,(iy+O_BLIP)
	ldy #[0+O_BLIP]
	lda (rIYL),y
; or a
	tax
; jr z,.out
	jeq radar__out
; ld h,high SQ8
	ldx #<[>SQ8]
	stx rH
; ld l,(iy+O_POS+1)
	ldy #[[0+O_POS]+1]
	lda (rIYL),y
	sta rL
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld l,(iy+O_POS+5)
	tax
	ldy #[[0+O_POS]+5]
	lda (rIYL),y
	sta rL
	txa
; add a,(hl)
	ldy #0
	clc
	adc (rL),y
; cp 27
	cmp #<27
; jr nc,.out
	jcs radar__out
; ld a,(iy+O_POS+1)
	ldy #[[0+O_POS]+1]
	lda (rIYL),y
; ld c,a
	sta rC
; sra a
	cmp #$80
	ror @
; sra a
	cmp #$80
	ror @
; ld b,a
	sta rB
; sra a
	cmp #$80
	ror @
; sra a
	cmp #$80
	ror @
; add a,c
	clc
	adc rC
; sub b
	sec
	sbc rB
; add a,RADX
	clc
	adc #<RADX
; ld (ix+0),a
	ldy #0
	sta (rIXL),y
; ld a,(iy+O_POS+5)
	ldy #[[0+O_POS]+5]
	lda (rIYL),y
; ld c,a
	sta rC
; sra a
	cmp #$80
	ror @
; add a,c
	clc
	adc rC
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
; add a,RADY
	clc
	adc #<RADY
; ld (ix+2),a
	ldy #[0+2]
	sta (rIXL),y
; ld c,a
	sta rC
; ld a,(iy+O_POS+3)
	ldy #[[0+O_POS]+3]
	lda (rIYL),y
; sra a
	cmp #$80
	ror @
; sra a
	cmp #$80
	ror @
; cp 11
	cmp #<11
; jr c,.hp
	jcc radar__hp
; cp -10
	cmp #<[0-10]
; jr nc,.hp
	jcs radar__hp
; rla
	jsr flip_carry
	rol @
; ld a,10
	lda #<10
; jr nc,.hp
	jcc radar__hp
; ld a,-10
	lda #<[0-10]
radar__hp
; neg
	eor #$FF
	clc
	adc #1
; add a,c
	clc
	adc rC
; cp 190
	cmp #<190
; jr c,.hq
	jcc radar__hq
; ld a,190
	lda #<190
radar__hq
; ld (ix+1),a
	ldy #[0+1]
	sta (rIXL),y
; ld a,(iy+O_BLIP)
	ldy #[0+O_BLIP]
	lda (rIYL),y
; ld (ix+3),a
	ldy #[0+3]
	sta (rIXL),y
; call .draw
	jsr radar__draw
radar__out
; ret
	rts
radar__draw
; ld a,(ix+0)
	ldy #0
	lda (rIXL),y
; ld l,a
	sta rL
; and 7
	and #<7
; ld e,a
	sta rE
; ld d,high BITS
	ldx #<[>BITS]
	stx rD
; ld a,(de)
	lda (rE),y
; ld c,a
	sta rC
; ld a,l
	lda rL
; rrca
	lsr @
	lsr @
	lsr @
; and 31
	and #<31
; ld (.cx+1),a
	sta radar__cx__imm
; ld a,(ix+1)
	ldy #[0+1]
	lda (rIXL),y
; call .addr
	jsr radar__addr
; ld a,c
	lda rC
; rrca
	lsr @
	bcc *+4
	ora #$80
; jr nc,.w
	jcc radar__w
; xor a
	lda #0
radar__w
; or c
	ora rC
; ld b,a
	sta rB
; call .xor
	jsr radar__xor
; ld a,(ix+1)
	ldy #[0+1]
	lda (rIXL),y
; inc a
	clc
	adc #1
; call .addr
	jsr radar__addr
; call .xor
	jsr radar__xor
; ld b,c
	ldx rC
	stx rB
; ld a,(ix+2)
	ldy #[0+2]
	lda (rIXL),y
; ld d,(ix+1)
	tax
	ldy #[0+1]
	lda (rIXL),y
	sta rD
	txa
; cp d
	cmp rD
; ret z
	bne *+3
	rts
; jr c,.up
	jcc radar__up
; sub d
	sec
	sbc rD
; sub 2
	sec
	sbc #<2
; ret c
	bcs *+3
	rts
; ret z
	bne *+3
	rts
; ld e,a
	sta rE
; inc d
	inc rD
; inc d
	inc rD
; jr .st
	jmp radar__st
radar__up
; ld e,a
	sta rE
; ld a,d
	lda rD
; ld d,e
	ldx rE
	stx rD
; sub e
	sec
	sbc rE
; ld e,a
	sta rE
radar__st
; ld a,d
	lda rD
; call .addr
	jsr radar__addr
; call .xor
	jsr radar__xor
; inc d
	inc rD
; dec e
	dec rE
; jr nz,.st
	jne radar__st
; ret
	rts
radar__xor
; ld a,(hl)
	ldy #0
	lda (rL),y
; xor b
	eor rB
; ld (hl),a
	sta (rL),y
; ret
	rts
radar__addr
; ld h,a
	sta rH
; and #38
	and #<$38
; add a,a
	asl @
; add a,a
	asl @
radar__cx
; or 0
	ora radar__cx__imm
; ld l,a
	sta rL
; ld a,h
	lda rH
; and 7
	and #<7
; or #D8
	ora #<$D8
; ld h,a
	sta rH
; ret
	rts
