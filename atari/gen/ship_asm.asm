; written by tools/translate.py
lightTab
; ld c,a
	sta rC
; add a,a
	asl @
; add a,a
	asl @
; neg
	eor #$FF
	clc
	adc #1
; ld (hl),a
	ldy #0
	sta (rL),y
; inc l
	inc rL
; add a,c
	clc
	adc rC
; ld (hl),a
	sta (rL),y
; inc l
	inc rL
; add a,c
	clc
	adc rC
; ld (hl),a
	sta (rL),y
; inc l
	inc rL
; add a,c
	clc
	adc rC
; ld (hl),a
	sta (rL),y
; inc l
	inc rL
; add a,c
	clc
	adc rC
; ld (hl),a
	sta (rL),y
; inc l
	inc rL
; add a,c
	clc
	adc rC
; ld (hl),a
	sta (rL),y
; inc l
	inc rL
; add a,c
	clc
	adc rC
; ld (hl),a
	sta (rL),y
; inc l
	inc rL
; add a,c
	clc
	adc rC
; ld (hl),a
	sta (rL),y
; inc l
	inc rL
; add a,c
	clc
	adc rC
; ld (hl),a
	sta (rL),y
; inc l
	inc rL
; ret
	rts
drawShip
; ld a,(iy+O_FLASH)
	ldy #[0+O_FLASH]
	lda (rIYL),y
; or a
	tax
; jr z,.col
	jeq drawShip__col
; dec (iy+O_FLASH)
	lda (rIYL),y
	sec
	sbc #1
	sta (rIYL),y
; ld a,255
	lda #<255
drawShip__col
; ld (hitFlash),a
	sta hitFlash
; ld a,(iy+O_DRAW)
	ldy #[0+O_DRAW]
	lda (rIYL),y
; add a,a
	asl @
; add a,low modelTab
	clc
	adc #<[<modelTab]
; ld l,a
	sta rL
; ld h,high modelTab
	ldx #<[>modelTab]
	stx rH
; jr nc,.mt
	jcc drawShip__mt
; inc h
	inc rH
drawShip__mt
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
; ex de,hl
	ldx rE
	ldy rL
	stx rL
	ldx rD
	ldy rH
	stx rH
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (nverts),a
	sta nverts
; inc hl
	inc rL
	bne *+4
	inc rH
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(hl)
	lda (rL),y
; ld (nbox),a
	sta nbox
; inc hl
	inc rL
	bne *+4
	inc rH
; ld e,(hl)
	lda (rL),y
	sta rE
; inc hl
	inc rL
	bne *+4
	inc rH
; ld d,(hl)
	lda (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld (.path+1),de
	ldx rE
	stx drawShip__path__imm
	sta drawShip__path__imm+1
; ld (.path2+1),de
	stx drawShip__path2__imm
	sta drawShip__path2__imm+1
; ld (.path3+1),de
	stx drawShip__path3__imm
	sta drawShip__path3__imm+1
; ld de,mdlFaces
	ldx #<mdlFaces
	stx rE
	ldx #>mdlFaces
	stx rD
; ld bc,10
	ldx #<10
	stx rC
	ldx #>10
	stx rB
; ldir
	jsr z_ldir
; push iy
	lda rIYH
	pha
	lda rIYL
	pha
; pop hl
	pla
	sta rL
	pla
	sta rH
; ld a,l
	lda rL
; add a,O_NOSE
	clc
	adc #<O_NOSE
; ld l,a
	sta rL
; HIBYTE cNx
	jsr z_hibyte
	sta cNx
; HIBYTE cNy
	jsr z_hibyte
	sta cNy
; HIBYTE cNz
	jsr z_hibyte
	sta cNz
; inc l
	inc rL
; inc l
	inc rL
; HIBYTE cUx
	jsr z_hibyte
	sta cUx
; HIBYTE cUy
	jsr z_hibyte
	sta cUy
; HIBYTE cUz
	jsr z_hibyte
	sta cUz
; ld h,high SQ8
	ldx #<[>SQ8]
	stx rH
; CROSS cRx,cUy,cNz,cUz,cNy
	sta mulA
	lda cNy
	sta mulB
	lda cUy
	sta mulC
	lda cNz
	sta mulD
	jsr z_cross
	sta cRx
; CROSS cRy,cUz,cNx,cUx,cNz
	lda cUx
	sta mulA
	lda cNz
	sta mulB
	lda cUz
	sta mulC
	lda cNx
	sta mulD
	jsr z_cross
	sta cRy
; CROSS cRz,cUx,cNy,cUy,cNx
	lda cUy
	sta mulA
	lda cNx
	sta mulB
	lda cUx
	sta mulC
	lda cNy
	sta mulD
	jsr z_cross
	sta cRz
; LIGHT cRx,cRy,cRz
	lda cRx
	sta mulA
	lda cRy
	sta mulB
	lda cRz
	sta mulC
	jsr z_light
; ld hl,FTAB+LTAB
	ldx #<[FTAB+LTAB]
	stx rL
	ldx #>[FTAB+LTAB]
	stx rH
; call lightTab
	jsr lightTab
; ld h,high SQ8
	ldx #<[>SQ8]
	stx rH
; LIGHT cUx,cUy,cUz
	lda cUx
	sta mulA
	lda cUy
	sta mulB
	lda cUz
	sta mulC
	jsr z_light
; ld hl,FTAB+LTAB+9
	ldx #<[[FTAB+LTAB]+9]
	stx rL
	ldx #>[[FTAB+LTAB]+9]
	stx rH
; call lightTab
	jsr lightTab
; ld h,high SQ8
	ldx #<[>SQ8]
	stx rH
; LIGHT cNx,cNy,cNz
	lda cNx
	sta mulA
	lda cNy
	sta mulB
	lda cNz
	sta mulC
	jsr z_light
; ld hl,FTAB+LTAB+18
	ldx #<[[FTAB+LTAB]+18]
	stx rL
	ldx #>[[FTAB+LTAB]+18]
	stx rH
; call lightTab
	jsr lightTab
; ld c,(iy+O_SCALE)
	tax
	ldy #[0+O_SCALE]
	lda (rIYL),y
	sta rC
	txa
; call scaleX
	jsr scaleX
; ld l,(iy+O_SX)
	ldy #[0+O_SX]
	lda (rIYL),y
	sta rL
; ld a,(iy+O_SX+1)
	ldy #[[0+O_SX]+1]
	lda (rIYL),y
; and 7
	and #<7
; add a,64
	clc
	adc #<64
; ld (centreX),a
	sta centreX
; ld h,a
; ld de,128
	ldx #<128
	stx rE
	ldx #>128
	stx rD
; add hl,de
	tax
	clc
	lda rL
	adc rE
	sta rL
	txa
	adc rD
	sta rH
	txa
; ld (axO),hl
	ldx rL
	stx axO
	ldx rH
	stx axO+1
; ld ix,WX
	ldx #<WX
	stx rIXL
	ldx #>WX
	stx rIXH
; push bc
	tax
	lda rB
	pha
	lda rC
	pha
	txa
drawShip__path
; call 0
	jsr call_drawShip__path
; pop bc
	tax
	pla
	sta rC
	pla
	sta rB
	txa
; call scaleY
	jsr scaleY
; ld l,(iy+O_SY)
	ldy #[0+O_SY]
	lda (rIYL),y
	sta rL
; ld a,(iy+O_SY+1)
	ldy #[[0+O_SY]+1]
	lda (rIYL),y
; and 7
	and #<7
; add a,64
	clc
	adc #<64
; ld (centreY),a
	sta centreY
; ld h,a
; ld de,128
	ldx #<128
	stx rE
	ldx #>128
	stx rD
; add hl,de
	tax
	clc
	lda rL
	adc rE
	sta rL
	txa
	adc rD
	sta rH
	txa
; ld (axO),hl
	ldx rL
	stx axO
	ldx rH
	stx axO+1
; ld ix,WY
	ldx #<WY
	stx rIXL
	ldx #>WY
	stx rIXH
; push bc
	tax
	lda rB
	pha
	lda rC
	pha
	txa
drawShip__path2
; call 0
	jsr call_drawShip__path2
; pop bc
	pla
	sta rC
	pla
	sta rB
; ld a,c
	lda rC
; cp PERSPMIN
	cmp #<PERSPMIN
; jr c,.flat
	jcc drawShip__flat
; ld a,(iy+O_MODEL)
	ldy #[0+O_MODEL]
	lda (rIYL),y
; cp MD_STATION
	cmp #<MD_STATION
; jr z,.flat
	jeq drawShip__flat
; push bc
	tax
	lda rB
	pha
	lda rC
	pha
	txa
; call scaleZ
	jsr scaleZ
; ld hl,#8080
	ldx #<$8080
	stx rL
	ldx #>$8080
	stx rH
; ld (axO),hl
	ldx rL
	stx axO
	ldx rH
	stx axO+1
; ld ix,WZ
	ldx #<WZ
	stx rIXL
	ldx #>WZ
	stx rIXH
drawShip__path3
; call 0
	jsr call_drawShip__path3
; call perspective
	jsr perspective
; pop bc
	pla
	sta rC
	pla
	sta rB
drawShip__flat
; ld a,255
	lda #<255
; ld (SPRLIST),a
	sta SPRLIST
; ld hl,(mdlBalls)
	ldx mdlBalls
	stx rL
	ldx mdlBalls+1
	stx rH
; ld a,h
	txa
; or l
	ora rL
	clc
; call nz,balls
	beq *+5
	jsr balls
; ld hl,WY
	ldx #<WY
	stx rL
	ldx #>WY
	stx rH
; call minmax
	jsr minmax
; ld iy,(curobj)
	ldx curobj
	stx rIYL
	ldx curobj+1
	stx rIYH
; ld l,(iy+O_SY+1)
	ldy #[[0+O_SY]+1]
	lda (rIYL),y
	sta rL
; ld h,(iy+O_SY+2)
	ldy #[[0+O_SY]+2]
	lda (rIYL),y
	sta rH
; call boxY
	jsr boxY
; push af
	php
	pha
; ld hl,WX
	ldx #<WX
	stx rL
	ldx #>WX
	stx rH
; call minmax
	jsr minmax
; ld l,(iy+O_SX+1)
	ldy #[[0+O_SX]+1]
	lda (rIYL),y
	sta rL
; ld h,(iy+O_SX+2)
	ldy #[[0+O_SX]+2]
	lda (rIYL),y
	sta rH
; call boxX
	jsr boxX
; jp nc,.noX
	jcc drawShip__noX
; pop af
	pla
	sta tA
	pla
	tax
	lda tA
	txa
	pha
	lda tA
	plp
; jp nc,drawBalls
	jcc x_drawBalls
; ld hl,(mdlFaces)
	ldx mdlFaces
	stx rL
	ldx mdlFaces+1
	stx rH
; call faces
	jsr faces
; ld hl,0
	ldx #0
	stx rL
	stx rH
; ld a,(iy+O_SCALE)
	ldy #[0+O_SCALE]
	lda (rIYL),y
; cp DETSCALE
	cmp #<DETSCALE
; jr c,.nodet
	jcc drawShip__nodet
; ld a,(detail)
	lda detail
; or a
	tax
; jr z,.nodet
	jeq drawShip__nodet
; ld hl,(mdlDet)
	ldx mdlDet
	stx rL
	ldx mdlDet+1
	stx rH
; ld a,h
	txa
; or a
	tax
; call nz,details
	beq *+5
	jsr details
drawShip__nodet
; push hl
	tax
	lda rH
	pha
	lda rL
	pha
	txa
; ld hl,(mdlEdges)
	ldx mdlEdges
	stx rL
	ldx mdlEdges+1
	stx rH
; call drawEdges
	jsr drawEdges
; ld hl,(mdlDots)
	ldx mdlDots
	stx rL
	ldx mdlDots+1
	stx rH
; call drawDots
	jsr drawDots
; pop hl
	pla
	sta rL
	pla
	sta rH
; ld a,h
;;lda rH
; or a
	tax
; jr z,.out
	jeq drawShip__out
; call drawEdges
	jsr drawEdges
; ld hl,(dotList2)
	ldx dotList2
	stx rL
	ldx dotList2+1
	stx rH
; call drawDots
	jsr drawDots
drawShip__out
; jp shipOut
	jmp shipOut
drawShip__noX
; pop af
	pla
	sta tA
	pla
	tax
	lda tA
	txa
	pha
	lda tA
	plp
; jp drawBalls
	jmp x_drawBalls
details
; ld a,(nverts)
	lda nverts
; add a,FT_Y
	clc
	adc #<FT_Y
; ld ixl,a
	sta rIXL
; ld d,high FTAB
	ldx #<[>FTAB]
	stx rD
details__mid
; ld a,(hl)
	ldy #0
	lda (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; or a
	tax
; jr z,.ops
	jeq details__ops
; ld e,a
	sta rE
; ld a,(de)
	lda (rE),y
; ld c,a
	sta rC
; res 6,e
	lda rE
	and #191
	sta rE
; ld a,(de)
	lda (rE),y
; ld b,a
	sta rB
; ld e,(hl)
	lda (rL),y
	sta rE
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(de)
	lda (rE),y
; add a,c
	clc
	adc rC
; rra
	ror @
; ld c,a
	sta rC
; res 6,e
	lda rE
	and #191
	sta rE
; ld a,(de)
	lda (rE),y
; add a,b
	clc
	adc rB
; rra
	ror @
; ld e,ixl
	ldx rIXL
	stx rE
; ld (de),a
	sta (rE),y
; set 6,e
	txa
	ora #64
	sta rE
; ld a,c
	lda rC
; ld (de),a
	sta (rE),y
; inc ixl
	inc rIXL
; jp .mid
	jmp details__mid
details__ops
; ld a,(hl)
	lda (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; or a
	tax
; jr z,.end
	jeq details__end
; ld e,a
	sta rE
; ld a,(de)
	lda (rE),y
; or a
	tax
; jr z,.zero
	jeq details__zero
; and (hl)
	and (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; xor (hl)
	eor (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
details__store
; ld e,(hl)
	tax
	lda (rL),y
	sta rE
	txa
; inc hl
	inc rL
	bne *+4
	inc rH
; ld (de),a
	sta (rE),y
; jr .ops
	jmp details__ops
details__zero
; inc hl
	inc rL
	bne *+4
	inc rH
; inc hl
	inc rL
	bne *+4
	inc rH
; jr .store
	jmp details__store
details__end
; ld e,(hl)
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
; ld (dotList2),hl
	sta dotList2
	ldx rH
	stx dotList2+1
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
balls
; ld b,(hl)
	ldy #0
	lda (rL),y
	sta rB
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(cNz)
	lda cNz
; rla
	rol @
; jr nc,.order
	jcc balls__order
; ld a,b
	lda rB
; add a,a
	asl @
; add a,a
	asl @
; add a,l
	clc
	adc rL
; ld l,a
	sta rL
; jr nc,.order
	jcc balls__order
; inc h
	inc rH
balls__order
; ld ix,SPRLIST
	ldx #<SPRLIST
	stx rIXL
	ldx #>SPRLIST
	stx rIXH
balls__next
; push bc
	lda rB
	pha
	lda rC
	pha
; ld e,(hl)
	ldy #0
	lda (rL),y
	sta rE
; inc hl
	inc rL
	bne *+4
	inc rH
; ld d,high FTAB
	ldx #<[>FTAB]
	stx rD
; ld a,(de)
	lda (rE),y
; ld (ix+1),a
	ldy #[0+1]
	sta (rIXL),y
; res 6,e
	lda rE
	and #191
	sta rE
; ld a,(de)
	ldy #0
	lda (rE),y
; ld (ix+2),a
	ldy #[0+2]
	sta (rIXL),y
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
; MUL16
	jsr z_mulp
; ld de,32
	ldx #<32
	stx rE
	ldx #>32
	stx rD
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; add hl,hl
	asl rL
	rol rH
; add hl,hl
	asl rL
	rol rH
; ld a,h
	lda rH
; cp 13
	cmp #<13
; pop hl
	tax
	pla
	sta rL
	pla
	sta rH
	txa
; jr c,.fits
	jcc balls__fits
; ld a,(hl)
	ldy #0
	lda (rL),y
; cp BK_SKULL
	cmp #<BK_SKULL
; jr z,.r12
	jeq balls__r12
; cp BK_EYE
	cmp #<BK_EYE
; jr z,.r12
	jeq balls__r12
; cp BK_BONE
	sta tA
	sec
	sbc #<BK_BONE
	sta ZF
	lda tA
; ld a,16
	lda #<16
; jr nz,.fits
	ldx ZF
	jne balls__fits
balls__r12
; ld a,12
	lda #<12
balls__fits
; ld (ix+3),a
	ldy #[0+3]
	sta (rIXL),y
; ld a,(hl)
	ldy #0
	lda (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld (ix+0),a
	sta (rIXL),y
; cp BK_SHINE
	sta tA
	sec
	sbc #<BK_SHINE
	sta ZF
	lda tA
; ld a,(hl)
	lda (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; jr c,.take
	jcc balls__take
; jr nz,.face
	ldx ZF
	jne balls__face
; cp 61
	cmp #<61
; jr z,.shine
	jeq balls__shine
; ld a,(cNz)
	lda cNz
; cp 8
	cmp #<8
; jr c,.skip
	jcc balls__skip
; rla
	jsr flip_carry
	rol @
; jr c,.skip
	jcs balls__skip
balls__shine
; ld a,(ticks)
	lda ticks
; rrca
	lsr @
; and 1
	and #<1
; add a,(ix+3)
	ldy #[0+3]
	clc
	adc (rIXL),y
; ld (ix+3),a
	sta (rIXL),y
; cp 9
	cmp #<9
; jr c,.take
	jcc balls__take
; ld (ix+3),8
	tax
	lda #<8
	sta (rIXL),y
	txa
balls__take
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
balls__skip
; pop bc
	tax
	pla
	sta rC
	pla
	sta rB
	txa
; djnz .next
	dec rB
	jne balls__next
; ld (ix+0),255
	tax
	lda #<255
	ldy #0
	sta (rIXL),y
	txa
; ret
	rts
balls__face
; push hl
	lda rH
	pha
	lda rL
	pha
; ld a,(ix+0)
	lda (rIXL),y
; cp BK_EYE
	cmp #<BK_EYE
; call c,skull
	bcs *+5
	jsr skull
; call z,eye
	bne *+5
	jsr eye
; call nz,.hub
	beq *+5
	jsr balls__hub
; pop hl
	tax
	pla
	sta rL
	pla
	sta rH
	txa
; jr .skip
	jmp balls__skip
balls__hub
; cp BK_HUB
	cmp #<BK_HUB
; jp z,hub
	jeq hub
; ret
	rts
boxX
; ld bc,128
	ldx #<128
	stx rC
	ldx #>128
	stx rB
; add hl,bc
	clc
	lda rL
	adc rC
	sta rL
	lda rH
	adc rB
	sta rH
; call cell8
	jsr cell8
; ld (pbCol),a
	sta pbCol
; ld b,a
	sta rB
; ld a,d
	lda rD
; dec a
	sec
	sbc #1
; rrca
	lsr @
	lsr @
	lsr @
; and #1F
	and #<$1F
; ld (pbC0),a
	sta pbC0
; ld c,a
	sta rC
; ld a,e
	lda rE
; rrca
	lsr @
	lsr @
	lsr @
; and #1F
	and #<$1F
; ld d,a
	sta rD
; sub c
	sec
	sbc rC
; add a,2
	clc
	adc #<2
; ld (pbW),a
	sta pbW
; ld a,b
	lda rB
; add a,d
	clc
	adc rD
; jp m,.no
	jmi boxX__no
; ld a,b
	lda rB
; add a,c
	clc
	adc rC
; jp m,.yes
	jmi boxX__yes
; cp 32
	cmp #<32
	jsr flip_carry
; ret
	rts
boxX__yes
; scf
	sec
; ret
	rts
boxX__no
; or a
	tax
	clc
; ret
	rts
boxY
; ld bc,VLINES/2
	ldx #<[VLINES/2]
	stx rC
	ldx #>[VLINES/2]
	stx rB
; add hl,bc
	clc
	lda rL
	adc rC
	sta rL
	lda rH
	adc rB
	sta rH
; call cell8
	jsr cell8
; ld (pbRow),a
	sta pbRow
; ld b,a
	sta rB
; ld a,d
	lda rD
; rrca
	lsr @
	lsr @
	lsr @
; and #1F
	and #<$1F
; ld (pbR0),a
	sta pbR0
; ld c,a
	sta rC
; ld a,e
	lda rE
; rrca
	lsr @
	lsr @
	lsr @
; and #1F
	and #<$1F
; ld d,a
	sta rD
; sub c
	sec
	sbc rC
; inc a
	clc
	adc #1
; ld (pbH),a
	sta pbH
; ld a,b
	lda rB
; add a,d
	clc
	adc rD
; jp m,boxX.no
	jmi boxX__no
; ld a,b
	lda rB
; add a,c
	clc
	adc rC
; jp m,boxX.yes
	jmi boxX__yes
; cp VROWS
	cmp #<VROWS
	jsr flip_carry
; ret
	rts
cell8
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
; ret
	rts
drawShot
; ld ix,SPRLIST
	ldx #<SPRLIST
	stx rIXL
	ldx #>SPRLIST
	stx rIXH
; ld a,(iy+O_SX+1)
	ldy #[[0+O_SX]+1]
	lda (rIYL),y
; and 7
	and #<7
; add a,64
	clc
	adc #<64
; ld (ix+1),a
	ldy #[0+1]
	sta (rIXL),y
; ld l,(iy+O_SX+1)
	ldy #[[0+O_SX]+1]
	lda (rIYL),y
	sta rL
; ld h,(iy+O_SX+2)
	ldy #[[0+O_SX]+2]
	lda (rIYL),y
	sta rH
; ld bc,128
	ldx #<128
	stx rC
	ldx #>128
	stx rB
; add hl,bc
	clc
	lda rL
	adc rC
	sta rL
	lda rH
	adc rB
	sta rH
; call cell8
	jsr cell8
; ld (pbCol),a
	sta pbCol
; ld a,(iy+O_SY+1)
	ldy #[[0+O_SY]+1]
	lda (rIYL),y
; and 7
	and #<7
; add a,64
	clc
	adc #<64
; ld (ix+2),a
	ldy #[0+2]
	sta (rIXL),y
; ld l,(iy+O_SY+1)
	ldy #[[0+O_SY]+1]
	lda (rIYL),y
	sta rL
; ld h,(iy+O_SY+2)
	ldy #[[0+O_SY]+2]
	lda (rIYL),y
	sta rH
; ld bc,VLINES/2
	ldx #<[VLINES/2]
	stx rC
	ldx #>[VLINES/2]
	stx rB
; add hl,bc
	clc
	lda rL
	adc rC
	sta rL
	lda rH
	adc rB
	sta rH
; call cell8
	jsr cell8
; ld (pbRow),a
	sta pbRow
; ld a,(iy+O_SCALE)
	ldy #[0+O_SCALE]
	lda (rIYL),y
; ld (ix+3),a
	ldy #[0+3]
	sta (rIXL),y
; ld (ix+0),BK_SHINE
	tax
	lda #<BK_SHINE
	ldy #0
	sta (rIXL),y
; ld (ix+4),255
	lda #<255
	ldy #[0+4]
	sta (rIXL),y
	txa
; jp drawBalls
	jmp x_drawBalls
