; written by tools/translate.py
prepBoom
; ld ix,boomSO
	ldx #<boomSO
	stx rIXL
	ldx #>boomSO
	stx rIXH
; ld l,(iy+O_SX+1)
	ldy #[[0+O_SX]+1]
	lda (rIYL),y
	sta rL
; ld h,(iy+O_SX+2)
	ldy #[[0+O_SX]+2]
	lda (rIYL),y
	sta rH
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
; call .cell
	jsr prepBoom__cell
; ld (pbCol),a
	sta pbCol
; ld a,c
	lda rC
; ld (.cx+1),a
	sta prepBoom__cx__imm
; ld l,(iy+O_SY+1)
	ldy #[[0+O_SY]+1]
	lda (rIYL),y
	sta rL
; ld h,(iy+O_SY+2)
	ldy #[[0+O_SY]+2]
	lda (rIYL),y
	sta rH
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
; call .cell
	jsr prepBoom__cell
; ld (pbRow),a
	sta pbRow
; ld a,c
	lda rC
; ld (.cy+1),a
	sta prepBoom__cy__imm
; ld a,(iy+O_WAY)
	ldy #[0+O_WAY]
	lda (rIYL),y
; ld (puffWay+1),a
	sta puffWay__imm
; ld a,(iy+O_SCALE)
	ldy #[0+O_SCALE]
	lda (rIYL),y
; ld b,5
	ldx #<5
	stx rB
; cp BOOMFIRE
	cmp #<BOOMFIRE
; jr c,.few
	jcc prepBoom__few
; ld b,4
	ldx #<4
	stx rB
; bit 5,(iy+O_AGE)
	tax
	ldy #[0+O_AGE]
	lda (rIYL),y
	and #32
	sta ZF
	txa
	ldx ZF
; jr z,.few
	jeq prepBoom__few
; ld b,6
	ldx #<6
	stx rB
prepBoom__few
; ld c,a
	sta rC
; ld a,(hostCnt)
	lda hostCnt
; or a
	tax
; jr z,.all
	jeq prepBoom__all
; dec b
	dec rB
prepBoom__all
; ld a,c
	lda rC
; srl a
	lsr @
; add a,2
	clc
	adc #<2
; cp 9
	cmp #<9
; jr c,.rad
	jcc prepBoom__rad
; ld a,8
	lda #<8
prepBoom__rad
; ld c,a
	sta rC
; ld a,(iy+O_AGE)
	ldy #[0+O_AGE]
	lda (rIYL),y
; sub 20
	sec
	sbc #<20
; jr c,.young
	jcc prepBoom__young
; rrca
	lsr @
	lsr @
	lsr @
; and 7
	and #<7
; neg
	eor #$FF
	clc
	adc #1
; add a,c
	clc
	adc rC
; cp 2
	cmp #<2
; jp p,.old
	jpl prepBoom__old
; ld a,2
	lda #<2
prepBoom__old
; ld c,a
	sta rC
prepBoom__young
; ld a,c
	lda rC
; ld (.r+1),a
	sta prepBoom__r__imm
; ld ix,SPRLIST
	ldx #<SPRLIST
	stx rIXL
	ldx #>SPRLIST
	stx rIXH
; ld hl,puffDir
	ldx #<puffDir
	stx rL
	ldx #>puffDir
	stx rH
prepBoom__n
; push bc
	lda rB
	pha
	lda rC
	pha
; ld (ix+0),BK_SHINE
	lda #<BK_SHINE
	ldy #0
	sta (rIXL),y
; ld a,(hl)
	lda (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; push hl
	tax
	lda rH
	pha
	lda rL
	pha
	txa
; call puffWay
	jsr puffWay
; ld a,l
	lda rL
prepBoom__cx
; add a,0
	clc
	adc prepBoom__cx__imm
; ld (ix+1),a
	ldy #[0+1]
	sta (rIXL),y
; pop hl
	pla
	sta rL
	pla
	sta rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; push hl
	tax
	lda rH
	pha
	lda rL
	pha
	txa
; call puffWay
	jsr puffWay
; ld a,l
	lda rL
prepBoom__cy
; add a,0
	clc
	adc prepBoom__cy__imm
; ld (ix+2),a
	ldy #[0+2]
	sta (rIXL),y
; pop hl
	pla
	sta rL
	pla
	sta rH
prepBoom__r
; ld a,0
	lda prepBoom__r__imm
; sub (hl)
	ldy #0
	sec
	sbc (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld (ix+3),a
	ldy #[0+3]
	sta (rIXL),y
; ld bc,4
	ldx #<4
	stx rC
	ldx #>4
	stx rB
; add ix,bc
	clc
	lda rIXL
	adc rC
	sta rIXL
	lda rIXH
	adc rB
	sta rIXH
; pop bc
	pla
	sta rC
	pla
	sta rB
; djnz .n
	dec rB
	jne prepBoom__n
; ld (ix+0),255
	lda #<255
	ldy #0
	sta (rIXL),y
; ld a,(iy+O_SCALE)
	ldy #[0+O_SCALE]
	lda (rIYL),y
; cp BOOMFIRE
	cmp #<BOOMFIRE
	jsr flip_carry
; ret c
	bcc *+3
	rts
; ld c,a
	sta rC
; srl c
	lsr rC
; srl c
	lsr rC
; sub c
	sec
	sbc rC
; ld ix,boomSO
	ldx #<boomSO
	stx rIXL
	ldx #>boomSO
	stx rIXH
; ld (ix+SO_R),a
	ldy #[0+SO_R]
	sta (rIXL),y
; ld (ix+SO_FLAGS),3
	tax
	lda #<3
	ldy #[0+SO_FLAGS]
	sta (rIXL),y
	txa
; cp 21
	cmp #<21
; jr c,.edge
	jcc prepBoom__edge
; ld (ix+SO_FLAGS),0
	tax
	lda #<0
	sta (rIXL),y
	txa
prepBoom__edge
; add a,low fireStep-15
	clc
	adc #<[[<fireStep]-15]
; ld l,a
	sta rL
; ld h,high fireStep
	ldx #<[>fireStep]
	stx rH
; jr nc,.fs
	jcc prepBoom__fs
; inc h
	inc rH
prepBoom__fs
; ld l,(hl)
	tax
	ldy #0
	lda (rL),y
	sta rL
	txa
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
; ld (ix+SO_DUX),l
	tax
	lda rL
	ldy #[0+SO_DUX]
	sta (rIXL),y
; ld (ix+SO_DUX+1),h
	lda rH
	ldy #[[0+SO_DUX]+1]
	sta (rIXL),y
	txa
; or a
	clc
; ret
	rts
prepBoom__cell
; ld a,l
	lda rL
; and 7
	and #<7
; add a,64
	clc
	adc #<64
; ld c,a
	sta rC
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
; sub 8
	sec
	sbc #<8
	jsr flip_carry
; ret
	rts
prepSun
; ld hl,(SB_SUN+SO_CX)
	ldx 0+[SB_SUN+SO_CX]
	stx rL
	ldx 0+[SB_SUN+SO_CX]+1
	stx rH
; call prepBoom.cell
	jsr prepBoom__cell
; ld (pbCol),a
	sta pbCol
; ld a,c
	lda rC
; ld (SPRLIST+1),a
	sta 0+[SPRLIST+1]
; ld hl,(SB_SUN+SO_CY)
	ldx 0+[SB_SUN+SO_CY]
	stx rL
	ldx 0+[SB_SUN+SO_CY]+1
	stx rH
; call prepBoom.cell
	jsr prepBoom__cell
; ld (pbRow),a
	sta pbRow
; ld a,c
	lda rC
; ld (SPRLIST+2),a
	sta 0+[SPRLIST+2]
; ld a,BK_SHINE
	lda #<BK_SHINE
; ld (SPRLIST),a
	sta SPRLIST
; ld a,SUNC
	lda #<SUNC
; ld (SPRLIST+3),a
	sta 0+[SPRLIST+3]
; ld a,255
	lda #<255
; ld (SPRLIST+4),a
	sta 0+[SPRLIST+4]
; ret
	rts
puffWay
; ld c,0
	ldx puffWay__imm
	stx rC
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
; ld l,h
	ldx rH
	stx rL
; ret
	rts
puffDir
	dta <[[0-5]],<[[0-6]],<[0],<[25],<[8],<[1],<[[0-10]],<[26],<[0],<[8],<[[0-28]],<[0],<[[0-27]],<[[0-4]],<[1],<[31]
	dta <[[0-19]],<[1],<[19],<[29],<[2]
fireStep
	dta <[[[1664+[r_/2]]/r_]]
	dta <[[[1664+[r_/2]]/r_]]
	dta <[[[1664+[r_/2]]/r_]]
	dta <[[[1664+[r_/2]]/r_]]
	dta <[[[1664+[r_/2]]/r_]]
	dta <[[[1664+[r_/2]]/r_]]
	dta <[[[1664+[r_/2]]/r_]]
	dta <[[[1664+[r_/2]]/r_]]
	dta <[[[1664+[r_/2]]/r_]]
	dta <[[[1664+[r_/2]]/r_]]
	dta <[[[1664+[r_/2]]/r_]]
	dta <[[[1664+[r_/2]]/r_]]
	dta <[[[1664+[r_/2]]/r_]]
	dta <[[[1664+[r_/2]]/r_]]
	dta <[[[1664+[r_/2]]/r_]]
	dta <[[[1664+[r_/2]]/r_]]
