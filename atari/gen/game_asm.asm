; written by tools/translate.py
sfx
; ld (sfxReq),a
	sta sfxReq
; ret
	rts
mood
; ld a,(speed)
	lda speed
; sub SPEED_CRUISE+3
	sec
	sbc #<[SPEED_CRUISE+3]
; jr nc,.fast
	jcs mood__fast
; xor a
	lda #0
mood__fast
; rrca
	lsr @
	lsr @
	lsr @
; and 31
	and #<31
; jr z,.idle
	jeq mood__idle
; inc a
	clc
	adc #1
mood__idle
; ld (roar),a
	sta roar
; ld hl,calmT
	ldx #<calmT
	stx rL
	ldx #>calmT
	stx rH
; ld a,(hostCnt)
	lda hostCnt
; or a
	tax
; jr z,.calm
	jeq mood__calm
; ld (hl),200
	lda #<200
	ldy #0
	sta (rL),y
; ld a,MUS_FIGHT
	lda #<MUS_FIGHT
; jr song
	jmp song
mood__calm
; ld a,(dt)
	lda dt
; ld c,a
	sta rC
; ld a,(hl)
	ldy #0
	lda (rL),y
; sub c
	sec
	sbc rC
; jr c,.quiet
	jcc mood__quiet
; ld (hl),a
	sta (rL),y
; ret
	rts
mood__quiet
; ld a,MUS_SPACE
	lda #<MUS_SPACE
song
; ld (musReq),a
	sta musReq
; ret
	rts
say
; ld a,c
	lda rC
; ld (msgCol),a
	sta msgCol
; ld de,MSGBUF
	ldx #<MSGBUF
	stx rE
	ldx #>MSGBUF
	stx rD
; ld b,MSGLEN
	ldx #<MSGLEN
	stx rB
say__c
; ld a,(hl)
	ldy #0
	lda (rL),y
; or a
	tax
; jr z,.pad
	jeq say__pad
; ld (de),a
	sta (rE),y
; inc hl
	inc rL
	bne *+4
	inc rH
; inc de
	inc rE
	bne *+4
	inc rD
; djnz .c
	dec rB
	jne say__c
; jr .go
	jmp say__go
say__pad
; ld a,NOTEXT
	lda #<NOTEXT
say__p
; ld (de),a
	sta (rE),y
; inc de
	inc rE
	bne *+4
	inc rD
; djnz .p
	dec rB
	jne say__p
say__go
; xor a
	lda #0
; ld (msgPos),a
	sta msgPos
; ld a,200
	lda #<200
; ld (msgTime),a
	sta msgTime
; ret
	rts
msgAge
; ld hl,msgTime
	ldx #<msgTime
	stx rL
	ldx #>msgTime
	stx rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; or a
	tax
; ret z
	bne *+3
	rts
; ld c,a
	sta rC
; ld a,(dt)
	lda dt
; ld b,a
	sta rB
; ld a,c
	lda rC
; sub b
	sec
	sbc rB
; jr nc,.ok
	jcs msgAge__ok
; xor a
	lda #0
msgAge__ok
; ld (hl),a
	sta (rL),y
; ret nz
	beq *+3
	rts
; ld hl,noText
	ldx #<noText
	stx rL
	ldx #>noText
	stx rH
; ld c,#45
	ldx #<$45
	stx rC
; call say
	jsr say
; xor a
	lda #0
; ld (msgTime),a
	sta msgTime
; ret
	rts
noText
	dta <[0]
sysPtr
; ld l,a
	sta rL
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
; ld de,systems
	ldx #<systems
	stx rE
	ldx #>systems
	stx rD
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; push hl
;;lda rH
	pha
	lda rL
	pha
; pop ix
	pla
	sta rIXL
	pla
	sta rIXH
; ret
	rts
loadSystem
; call sysPtr
	jsr sysPtr
; ld a,(ix+SY_DANGER)
	ldy #[0+SY_DANGER]
	lda (rIXL),y
; ld (danger),a
	sta danger
; ld hl,skyInit
	ldx #<skyInit
	stx rL
	ldx #>skyInit
	stx rH
; ld de,SKYOBJ
	ldx #<SKYOBJ
	stx rE
	ldx #>SKYOBJ
	stx rD
; ld bc,SB_SIZE*4
	ldx #<[SB_SIZE*4]
	stx rC
	ldx #>[SB_SIZE*4]
	stx rB
; ldir
	jsr z_ldir
; ld a,(ix+SY_SKY)
	ldy #[0+SY_SKY]
	lda (rIXL),y
; call arrange
	jsr arrange
; ld a,(ix+SY_NEB)
	ldy #[0+SY_NEB]
	lda (rIXL),y
; ld d,high LUT_NEBULA
	ldx #<[>LUT_NEBULA]
	stx rD
; call .lut
	jsr loadSystem__lut
; ld a,(ix+SY_SUN)
	ldy #[0+SY_SUN]
	lda (rIXL),y
; ld d,high LUT_GLOW
	ldx #<[>LUT_GLOW]
	stx rD
; call .lut
	jsr loadSystem__lut
; ld a,#46
	lda #<$46
; ld (fireCol),a
	sta fireCol
loadPlanet
; xor a
	lda #0
; ld (SB_PLANET+SB_LAST),a
	sta 0+[SB_PLANET+SB_LAST]
; dec a
	sec
	sbc #1
; ld (skyOld+SO_R),a
	sta 0+[skyOld+SO_R]
; ld a,(ix+SY_MAP)
	ldy #[0+SY_MAP]
	lda (rIXL),y
; ld b,a
	sta rB
; cp 3
	sta tA
	sec
	sbc #<3
	sta ZF
	lda tA
; ld a,MAPS_A
	lda #<MAPS_A
; jr nz,.b
	ldx ZF
	jne loadPlanet__b
; ld a,MAPS_B
	lda #<MAPS_B
loadPlanet__b
; ld (SB_PLANET+SO_BANK),a
	sta 0+[SB_PLANET+SO_BANK]
; ld a,b
	lda rB
; rrca
	lsr @
	bcc *+4
	ora #$80
; rrca
	lsr @
	bcc *+4
	ora #$80
; add a,32
	clc
	adc #<32
; ld (SB_PLANET+SO_MAP),a
	sta 0+[SB_PLANET+SO_MAP]
; ld a,(ix+SY_PAL)
	ldy #[0+SY_PAL]
	lda (rIXL),y
; ld (planetPal),a
	sta planetPal
; ld a,255
	lda #<255
; ld (planetLut),a
	sta planetLut
; ld a,(SB_PLANET+SB_RAD)
	lda 0+[SB_PLANET+SB_RAD]
planetSize
; ld (SB_PLANET+SB_RAD),a
	sta 0+[SB_PLANET+SB_RAD]
; cp PL_BIG
	cmp #<PL_BIG
; ld a,(planetPal)
	lda planetPal
; jr nc,.big
	jcs planetSize__big
; add a,PAL_SMALL
	clc
	adc #<PAL_SMALL
planetSize__big
; ld hl,planetLut
	ldx #<planetLut
	stx rL
	ldx #>planetLut
	stx rH
; cp (hl)
	ldy #0
	cmp (rL),y
; ret z
	bne *+3
	rts
; ld (hl),a
	sta (rL),y
; ld d,high LUT_PLANET
	ldx #<[>LUT_PLANET]
	stx rD
; ld c,0
	ldx #<0
	stx rC
; jp buildLut6
	jmp x_buildLut6
loadSystem__lut
; ld c,0
	ldx #<0
	stx rC
; push ix
	tax
	lda rIXH
	pha
	lda rIXL
	pha
	txa
; call buildLut3
	jsr x_buildLut3
; pop ix
	pla
	sta rIXL
	pla
	sta rIXH
; ret
	rts
arrange
; add a,a
	asl @
; add a,a
	asl @
; add a,a
	asl @
; add a,a
	asl @
; ld l,a
; ld h,0
	ldx #<0
	stx rH
; ld de,skies
	ldx #<skies
	stx rE
	ldx #>skies
	stx rD
; add hl,de
	clc
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; ld de,SKYOBJ+SB_RAD
	ldx #<[SKYOBJ+SB_RAD]
	stx rE
	ldx #>[SKYOBJ+SB_RAD]
	stx rD
; ld bc,4*256+255
	ldx #<[[4*256]+255]
	stx rC
	ldx #>[[4*256]+255]
	stx rB
arrange__body
; ldi
	jsr z_ldi
; inc e
	inc rE
; inc e
	inc rE
; xor a
	lda #0
; ld (de),a
	ldy #0
	sta (rE),y
; inc e
	inc rE
; ldi
	jsr z_ldi
; xor a
	lda #0
; ld (de),a
	ldy #0
	sta (rE),y
; inc e
	inc rE
; ldi
	jsr z_ldi
; xor a
	lda #0
; ld (de),a
	ldy #0
	sta (rE),y
; inc e
	inc rE
; ldi
	jsr z_ldi
; xor a
	lda #0
; ld (de),a
	ldy #0
	sta (rE),y
; ld a,e
	lda rE
; add a,SB_SIZE+SB_RAD-SB_POS-6
	clc
	adc #<[[[SB_SIZE+SB_RAD]-SB_POS]-6]
; ld e,a
	sta rE
; djnz .body
	dec rB
	jne arrange__body
; ret
	rts
skyInit
	dta a(0),a(0)
	dta <[0],<[8],<[MAPS_B]
	dta a([[[MAPWIN+[32*256]]+64]+32])
	dta <[[>LUT_NEBULA]]
	dta a(CLOUD_DU),a(0)
	dta <[[>EXT_CLOUD]],<[0]
	dta <[1]
	:[15] dta 0
	dta a(0),a(0)
	dta <[0],<[0],<[MAPS_B]
	dta a([[MAPWIN+[32*256]]+32])
	dta <[[>LUT_GLOW]]
	dta a(0),a(0)
	dta <[[>EXT_CLOUD]],<[0]
	dta <[1]
	:[15] dta 0
	dta a(0),a(0)
	dta <[0],<[1],<[MAPS_A]
	dta a([[MAPWIN+[32*256]]+32])
	dta <[[>LUT_PLANET]]
	dta a(0),a(0)
	dta <[[>EXT_PLANET]],<[0]
	dta <[1]
	:[15] dta 0
	dta a(0),a(0)
	dta <[0],<[8],<[MAPS_B]
	dta a([[[MAPWIN+[32*256]]+128]+32])
	dta <[[>LUT_NEBULA]]
	dta a(CLOUD_DU),a(0)
	dta <[[>EXT_CLOUD]],<[0]
	dta <[1]
	:[15] dta 0
clearSpace
; ld hl,OBJS
	ldx #<OBJS
	stx rL
	ldx #>OBJS
	stx rH
; ld de,OBJS+1
	ldx #<[OBJS+1]
	stx rE
	ldx #>[OBJS+1]
	stx rD
; ld bc,NOBJ*O_SIZE-1
	ldx #<[[NOBJ*O_SIZE]-1]
	stx rC
	ldx #>[[NOBJ*O_SIZE]-1]
	stx rB
; ld (hl),0
	lda #<0
	ldy #0
	sta (rL),y
; ldir
	jsr z_ldir
; ld hl,BLIPS
	ldx #<BLIPS
	stx rL
	ldx #>BLIPS
	stx rH
; ld de,BLIPS+1
	ldx #<[BLIPS+1]
	stx rE
	ldx #>[BLIPS+1]
	stx rD
; ld bc,NOBJ*4-1
	ldx #<[[NOBJ*4]-1]
	stx rC
	ldx #>[[NOBJ*4]-1]
	stx rB
; ld (hl),0
	lda #<0
	ldy #0
	sta (rL),y
; ldir
	jsr z_ldir
; ld hl,rateX
	ldx #<rateX
	stx rL
	ldx #>rateX
	stx rH
; ld de,rateX+1
	ldx #<[rateX+1]
	stx rE
	ldx #>[rateX+1]
	stx rD
; ld bc,ownStep+1-rateX
	ldx #<[[ownStep+1]-rateX]
	stx rC
	ldx #>[[ownStep+1]-rateX]
	stx rB
; ld (hl),0
	lda #<0
	ldy #0
	sta (rL),y
; ldir
	jsr z_ldir
; ld hl,0
	ldx #0
; ld (boltPic),hl
	stx boltPic
	stx boltPic+1
; ld (boltPic+2),hl
	stx 0+[boltPic+2]
	stx 0+[boltPic+2]+1
; ld hl,#FFFF
	ldx #<$FFFF
	stx rL
	ldx #>$FFFF
	stx rH
; ld (boltAge),hl
	ldx rL
	stx boltAge
	ldx rH
	stx boltAge+1
; xor a
	lda #0
; ld h,a
; ld l,a
; ld (skyEnds),hl
	sta skyEnds
	sta skyEnds+1
; ld (skyEnds+3),hl
	sta 0+[skyEnds+3]
	sta 0+[skyEnds+3]+1
; ld (skyStill),a
	sta skyStill
; ld (brkSize),a
	sta brkSize
; ld (border),a
	sta border
; ld (hostCnt),a
	sta hostCnt
; ld (reserve),a
	sta reserve
; inc a
	clc
	adc #1
; ld (skyHurt),a
	sta skyHurt
; dec a
	sec
	sbc #1
; ld (dustNow),a
	sta dustNow
; ld a,STARGRP
	lda #<STARGRP
; ld (starGroups),a
	sta starGroups
; ld a,255
	lda #<255
; ld (target),a
	sta target
; ld hl,DUST
	ldx #<DUST
	stx rL
	ldx #>DUST
	stx rH
; ld b,NDUST
	ldx #<NDUST
	stx rB
; xor a
	lda #0
clearSpace__du
; ld (hl),a
	ldy #0
	sta (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; inc a
	clc
	adc #1
; ld (hl),a
	sta (rL),y
; dec a
	sec
	sbc #1
; inc hl
	inc rL
	bne *+4
	inc rH
; inc hl
	inc rL
	bne *+4
	inc rH
; inc hl
	inc rL
	bne *+4
	inc rH
; djnz .du
	dec rB
	jne clearSpace__du
; ret
	rts
describe
; ld ix,0
	ldx #0
; add ix,de
	clc
	txa
	adc rE
	sta rIXL
	txa
	adc rD
	sta rIXH
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (ix+O_TYPE),a
	ldy #[0+O_TYPE]
	sta (rIXL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (ix+O_MODEL),a
	ldy #[0+O_MODEL]
	sta (rIXL),y
; ld (ix+O_DRAW),a
	ldy #[0+O_DRAW]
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
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (ix+O_BLIP),a
	ldy #[0+O_BLIP]
	sta (rIXL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (ix+O_HULL),a
	ldy #[0+O_HULL]
	sta (rIXL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (ix+O_AI),a
	ldy #[0+O_AI]
	sta (rIXL),y
; ld (ix+O_FIXED),a
	ldy #[0+O_FIXED]
	sta (rIXL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (ix+O_SIDE),a
	ldy #[0+O_SIDE]
	sta (rIXL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (ix+O_WORTH),a
	ldy #[0+O_WORTH]
	sta (rIXL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (ix+O_SPEED),a
	ldy #[0+O_SPEED]
	sta (rIXL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (ix+O_SPIN),a
	ldy #[0+O_SPIN]
	sta (rIXL),y
; ret
	rts
placeAhead
; call rnd
	jsr rnd
; call .side
	jsr placeAhead__side
; ld (ix+O_POS),l
	tax
	lda rL
	ldy #[0+O_POS]
	sta (rIXL),y
; ld (ix+O_POS+1),h
	lda rH
	ldy #[[0+O_POS]+1]
	sta (rIXL),y
	txa
; call rnd
	jsr rnd
; call .side
	jsr placeAhead__side
; sra h
	ldx rH
	cpx #$80
	ror rH
; rr l
	ror rL
; ld (ix+O_POS+2),l
	tax
	lda rL
	ldy #[[0+O_POS]+2]
	sta (rIXL),y
; ld (ix+O_POS+3),h
	lda rH
	ldy #[[0+O_POS]+3]
	sta (rIXL),y
	txa
; call rnd
	jsr rnd
; and 7
	and #<7
; add a,34
	clc
	adc #<34
; ld (ix+O_POS+5),a
	ldy #[[0+O_POS]+5]
	sta (rIXL),y
; ld (ix+O_NOSE+5),-63
	tax
	lda #<[0-63]
	ldy #[[0+O_NOSE]+5]
	sta (rIXL),y
	txa
; call rnd
	jsr rnd
; ld l,a
	sta rL
; rla
	rol @
; ld a,63
	lda #<63
; jr c,.up
	jcs placeAhead__up
; ld a,-63
	lda #<[0-63]
placeAhead__up
; bit 0,l
	tax
	lda rL
	and #1
	sta ZF
	txa
	ldx ZF
; jr z,.uy
	jeq placeAhead__uy
; ld (ix+O_UP+1),a
	ldy #[[0+O_UP]+1]
	sta (rIXL),y
; ret
	rts
placeAhead__uy
; ld (ix+O_UP+3),a
	ldy #[[0+O_UP]+3]
	sta (rIXL),y
; ret
	rts
placeAhead__side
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
; add hl,hl
	asl rL
	rol rH
; add hl,hl
	asl rL
	rol rH
; add hl,hl
	asl rL
	rol rH
; ld d,h
	ldx rH
	stx rD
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
; ret
	rts
dKestrel
	dta <[OT_MODEL],<[MD_KESTREL],<[ST_PIRATE],<[$42],<[30],<[AI_ATTACK],<[1],<[8],<[10],<[0]
dShade
	dta <[OT_MODEL],<[MD_SHADE],<[ST_ALIEN],<[$44],<[60],<[AI_ATTACK],<[1],<[25],<[12],<[0]
dHauler
	dta <[OT_MODEL],<[MD_HAULER],<[ST_TRADER],<[$46],<[60],<[AI_CRUISE],<[0],<[0],<[7],<[0]
dLancer
	dta <[OT_MODEL],<[MD_LANCER],<[ST_POLICE],<[$45],<[50],<[AI_CRUISE],<[0],<[0],<[11],<[0]
dRock
	dta <[OT_MODEL],<[MD_ROCK],<[ST_ROCK],<[$07],<[36],<[AI_NONE],<[0],<[1],<[2],<[1]
dPod
	dta <[OT_MODEL],<[MD_POD],<[ST_POD],<[$43],<[4],<[AI_NONE],<[0],<[0],<[2],<[2]
director
; ld a,(reserve)
	lda reserve
; or a
	tax
; jr z,.new
	jeq director__new
; ld a,(hostCnt)
	lda hostCnt
; cp MAXFOES
	cmp #<MAXFOES
; ret nc
	bcc *+3
	rts
; ld hl,groupT
	ldx #<groupT
	stx rL
	ldx #>groupT
	stx rH
; ld a,(dt)
	lda dt
; ld c,a
	sta rC
; ld a,(hl)
	ldy #0
	lda (rL),y
; sub c
	sec
	sbc rC
; ld (hl),a
	sta (rL),y
; ret nc
	bcc *+3
	rts
; ld (hl),0
	lda #<0
	sta (rL),y
; call newShip
	jsr newShip
; ret z
	bne *+3
	rts
; ld hl,reserve
	ldx #<reserve
	stx rL
	ldx #>reserve
	stx rH
; dec (hl)
	ldy #0
	lda (rL),y
	sec
	sbc #1
	sta (rL),y
; ld hl,(group)
	ldx group
	stx rL
	ldx group+1
	stx rH
; call describe
	jsr describe
; jp placeAhead
	jmp placeAhead
director__new
; ld a,(hostCnt)
	lda hostCnt
; or a
	tax
; ret nz
	beq *+3
	rts
; ld a,(OBJS+O_TYPE)
	lda 0+[OBJS+O_TYPE]
; or a
	tax
	clc
; ret nz
	beq *+3
	rts
; ld a,(wayDir+5)
	lda 0+[wayDir+5]
; rla
	rol @
; jr c,.leaving
	jcs director__leaving
; ld a,(wayDist+1)
	lda 0+[wayDist+1]
; cp 6
	cmp #<6
; ret c
	bcs *+3
	rts
director__leaving
; ld hl,(waveT)
	ldx waveT
	stx rL
	ldx waveT+1
	stx rH
; ld a,(dt)
	lda dt
; ld e,a
	sta rE
; ld d,0
	ldx #<0
	stx rD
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
; ld (waveT),hl
	ldx rL
	stx waveT
	ldx rH
	stx waveT+1
; ret nc
	bcc *+3
	rts
; call rnd
	jsr rnd
; and 127
	and #<127
; ld l,a
	sta rL
; ld h,1
	ldx #<1
	stx rH
; add hl,hl
	asl rL
	rol rH
; ld a,(waves)
	lda waves
; sub 1
	sec
	sbc #<1
; jr c,.rare
	jcc director__rare
; ld (waves),a
	sta waves
; jr .set
	jmp director__set
director__rare
; ld d,h
	ldx rH
	stx rD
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
director__set
; ld (waveT),hl
	ldx rL
	stx waveT
	ldx rH
	stx waveT+1
; call rnd
	jsr rnd
; and 7
	and #<7
; ld c,a
	sta rC
; ld a,(danger)
	lda danger
; add a,a
	asl @
; add a,c
	clc
	adc rC
; cp 3
	cmp #<3
; jr c,.quiet
	jcc director__quiet
; cp 6
	cmp #<6
; ld b,1
	ldx #<1
	stx rB
; jr c,.pirates
	jcc director__pirates
; cp 9
	cmp #<9
; ld b,2
	ldx #<2
	stx rB
; jr c,.pirates
	jcc director__pirates
; cp 12
	cmp #<12
; ld b,3
	ldx #<3
	stx rB
; jr c,.pirates
	jcc director__pirates
; ld b,2
	ldx #<2
	stx rB
; ld hl,dShade
	ldx #<dShade
	stx rL
	ldx #>dShade
	stx rH
; ld de,mAliens
	ldx #<mAliens
	stx rE
	ldx #>mAliens
	stx rD
; jr .spawn
	jmp director__spawn
director__pirates
; ld hl,dKestrel
	ldx #<dKestrel
	stx rL
	ldx #>dKestrel
	stx rH
; ld de,mPirates
	ldx #<mPirates
	stx rE
	ldx #>mPirates
	stx rD
director__spawn
; ld (group),hl
	ldx rL
	stx group
	ldx rH
	stx group+1
; push de
	lda rD
	pha
	lda rE
	pha
; ld a,b
	lda rB
; sub MAXFOES
	sec
	sbc #<MAXFOES
; jr c,.sp
	jcc director__sp
; ld (reserve),a
	sta reserve
; ld b,MAXFOES
	ldx #<MAXFOES
	stx rB
director__sp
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
; push hl
	lda rH
	pha
	lda rL
	pha
; call newShip
	jsr newShip
; pop hl
	pla
	sta rL
	pla
	sta rH
; jr z,.full
	ldx ZF
	jeq director__full
; call describe
	jsr describe
; call placeAhead
	jsr placeAhead
director__full
; pop hl
	pla
	sta rL
	pla
	sta rH
; pop bc
	pla
	sta rC
	pla
	sta rB
; djnz .sp
	dec rB
	jne director__sp
; pop hl
	pla
	sta rL
	pla
	sta rH
; ld c,#42
	ldx #<$42
	stx rC
; ld a,SFX_ALARM
	lda #<SFX_ALARM
; call sfx
	jsr sfx
; jp say
	jmp say
director__quiet
; or a
	tax
; jr z,.rocks
	jeq director__rocks
; dec a
	sec
	sbc #1
	sta ZF
; ld hl,dHauler
	ldx #<dHauler
	stx rL
	ldx #>dHauler
	stx rH
; ld de,mTrader
	ldx #<mTrader
	stx rE
	ldx #>mTrader
	stx rD
; ld b,1
	ldx #<1
	stx rB
; jr z,.friend
	ldx ZF
	jeq director__friend
; ld hl,dLancer
	ldx #<dLancer
	stx rL
	ldx #>dLancer
	stx rH
; ld de,mPolice
	ldx #<mPolice
	stx rE
	ldx #>mPolice
	stx rD
director__friend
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
; call newShip
	jsr newShip
; pop hl
	pla
	sta rL
	pla
	sta rH
; jr z,.nf
	ldx ZF
	jeq director__nf
; call describe
	jsr describe
; call placeAhead
	jsr placeAhead
; ld (ix+O_POS+5),30
	tax
	lda #<30
	ldy #[[0+O_POS]+5]
	sta (rIXL),y
	txa
; call rnd
	jsr rnd
; and 31
	and #<31
; sub 16
	sec
	sbc #<16
; ld (ix+O_NOSE+1),a
	ldy #[[0+O_NOSE]+1]
	sta (rIXL),y
; ld (ix+O_NOSE+5),-61
	lda #<[0-61]
	ldy #[[0+O_NOSE]+5]
	sta (rIXL),y
director__nf
; pop hl
	pla
	sta rL
	pla
	sta rH
; ld c,#46
	ldx #<$46
	stx rC
; jp say
	jmp say
director__rocks
; ld b,2
	ldx #<2
	stx rB
director__r
; push bc
	lda rB
	pha
	lda rC
	pha
; call newThing
	jsr newThing
; jr z,.nr
	jeq director__nr
; ld hl,dRock
	ldx #<dRock
	stx rL
	ldx #>dRock
	stx rH
; call describe
	jsr describe
; call placeAhead
	jsr placeAhead
director__nr
; pop bc
	pla
	sta rC
	pla
	sta rB
; djnz .r
	dec rB
	jne director__r
; ld hl,mRocks
	ldx #<mRocks
	stx rL
	ldx #>mRocks
	stx rH
; ld c,#46
	ldx #<$46
	stx rC
; jp say
	jmp say
engines
; ld a,(btn)
	lda btn
; bit BT_BOOST,a
	sta tA
	lda #64
	and tA
	sta ZF
; ld c,SPEED_CRUISE
	ldx #<SPEED_CRUISE
	stx rC
; jr z,.go
	ldx ZF
	jeq engines__go
; ld a,(hostCnt)
	lda hostCnt
; or a
	tax
; jr z,.ok
	jeq engines__ok
; ld a,(btnNew)
	lda btnNew
; bit BT_BOOST,a
	sta tA
	lda #64
	and tA
	sta ZF
; jr z,.go
	jeq engines__go
; ld hl,mLocked
	ldx #<mLocked
	stx rL
	ldx #>mLocked
	stx rH
; ld c,#46
	ldx #<$46
	stx rC
; call say
	jsr say
; ld c,SPEED_CRUISE
	ldx #<SPEED_CRUISE
	stx rC
; jr .go
	jmp engines__go
engines__ok
; ld c,SPEED_BOOST
	ldx #<SPEED_BOOST
	stx rC
engines__go
; ld a,(dt)
	lda dt
; ld b,a
	sta rB
; ld a,(speed)
	lda speed
engines__t
; cp c
	cmp rC
; jr z,.same
	jeq engines__same
; jr c,.fast
	jcc engines__fast
; sub 3
	sec
	sbc #<3
; cp c
	cmp rC
; jr nc,.n
	jcs engines__n
; ld a,c
	lda rC
; jr .n
	jmp engines__n
engines__fast
; add a,2
	clc
	adc #<2
; cp c
	cmp rC
; jr c,.n
	jcc engines__n
; ld a,c
	lda rC
engines__n
; djnz .t
	dec rB
	jne engines__t
engines__same
; ld (speed),a
	sta speed
; ld e,a
	sta rE
; ld d,0
	ldx #<0
	stx rD
; ld hl,0
	ldx #0
	stx rL
	stx rH
; ld a,(dt)
	lda dt
; ld b,a
	sta rB
engines__m
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; djnz .m
	dec rB
	jne engines__m
; ld (ownStep),hl
	ldx rL
	stx ownStep
	ldx rH
	stx ownStep+1
; ld a,l
	lda rL
; cp 60
	cmp #<60
; ccf
	jsr flip_carry
; sbc a,a
	lda #0
	sbc #0
; or h
	ora rH
; jr z,.d
	jeq engines__d
; ld a,1
	lda #<1
engines__d
; ld (dustNow),a
	sta dustNow
; ret
	rts
guns
; ld a,(dt)
	lda dt
; ld c,a
	sta rC
; ld hl,heatT
	ldx #<heatT
	stx rL
	ldx #>heatT
	stx rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; add a,c
	clc
	adc rC
; ld (hl),a
	sta (rL),y
; cp 5
	cmp #<5
; jr c,.nc
	jcc guns__nc
; sub 5
	sec
	sbc #<5
; ld (hl),a
	sta (rL),y
; ld hl,heat
	ldx #<heat
	stx rL
	ldx #>heat
	stx rH
; ld a,(hl)
	lda (rL),y
; or a
	tax
; jr z,.nc
	jeq guns__nc
; dec (hl)
	lda (rL),y
	sec
	sbc #1
	sta (rL),y
guns__nc
; ld a,(heat)
	lda heat
; cp 18
	cmp #<18
; jr nc,.hot
	jcs guns__hot
; xor a
	lda #0
; ld (tooHot),a
	sta tooHot
guns__hot
; ld hl,gunT
	ldx #<gunT
	stx rL
	ldx #>gunT
	stx rH
; ld a,(hl)
	lda (rL),y
; sub c
	sec
	sbc rC
; jr nc,.w
	jcs guns__w
; xor a
	lda #0
guns__w
; ld (hl),a
	sta (rL),y
; jr nz,.fly
	jne guns__fly
; ld a,(btn)
	lda btn
; bit BT_FIRE,a
	sta tA
	lda #16
	and tA
	sta ZF
; jr z,.fly
	jeq guns__fly
; ld a,(tooHot)
	lda tooHot
; or a
	tax
; jr nz,.fly
	jne guns__fly
; ld de,boltAge
	ldx #<boltAge
	stx rE
	ldx #>boltAge
	stx rD
; ld a,(de)
	lda (rE),y
; inc a
	clc
	adc #1
; jr z,.free
	jeq guns__free
; inc de
	inc rE
	bne *+4
	inc rD
; ld a,(de)
	lda (rE),y
; inc a
	clc
	adc #1
; jr nz,.fly
	jne guns__fly
guns__free
; ld (de),a
	sta (rE),y
; ld (hl),9
	lda #<9
	sta (rL),y
; ld a,SFX_LASER
	lda #<SFX_LASER
; call sfx
	jsr sfx
; ld hl,heat
	ldx #<heat
	stx rL
	ldx #>heat
	stx rH
; inc (hl)
	ldy #0
	lda (rL),y
	clc
	adc #1
	sta (rL),y
; inc (hl)
;;lda (rL),y
	clc
	adc #1
	sta (rL),y
; ld a,(hl)
;;lda (rL),y
; cp GMAX
	cmp #<GMAX
; jr c,.fly
	jcc guns__fly
; ld (hl),GMAX
	lda #<GMAX
	sta (rL),y
; ld a,1
	lda #<1
; ld (tooHot),a
	sta tooHot
; ld hl,mHot
	ldx #<mHot
	stx rL
	ldx #>mHot
	stx rH
; ld c,#42
	ldx #<$42
	stx rC
; call say
	jsr say
guns__fly
; ld a,(dt)
	lda dt
; ld hl,boltClk
	ldx #<boltClk
	stx rL
	ldx #>boltClk
	stx rH
; add a,(hl)
	ldy #0
	clc
	adc (rL),y
; ld c,a
	sta rC
; and 1
	and #<1
; ld (hl),a
	sta (rL),y
; srl c
	lsr rC
; ld hl,boltAge
	ldx #<boltAge
	stx rL
	ldx #>boltAge
	stx rH
; ld ix,boltPic
	ldx #<boltPic
	stx rIXL
	ldx #>boltPic
	stx rIXH
; call .one
	jsr guns__one
; inc hl
	inc rL
	bne *+4
	inc rH
; inc ix
	inc rIXL
	bne *+4
	inc rIXH
; inc ix
	inc rIXL
	bne *+4
	inc rIXH
guns__one
; ld a,(hl)
	ldy #0
	lda (rL),y
; cp 255
	cmp #<255
; ret z
	bne *+3
	rts
; cp 8
	cmp #<8
; jr c,.show
	jcc guns__show
; ld (hl),255
	lda #<255
	sta (rL),y
; ld (ix+1),0
	lda #<0
	ldy #[0+1]
	sta (rIXL),y
; ret
	rts
guns__show
; push af
	pha
	pha
; add a,a
	asl @
; add a,low boltTab
	clc
	adc #<[<boltTab]
; ld e,a
	sta rE
; ld d,high boltTab
	ldx #<[>boltTab]
	stx rD
; ld a,(de)
	lda (rE),y
; ld (ix+0),a
	sta (rIXL),y
; inc e
	inc rE
; ld a,(de)
	lda (rE),y
; ld (ix+1),a
	ldy #[0+1]
	sta (rIXL),y
; pop af
	pla
	pla
; ld b,a
	sta rB
; add a,c
	clc
	adc rC
; ld (hl),a
	ldy #0
	sta (rL),y
; cp 3
	cmp #<3
; ret c
	bcs *+3
	rts
; ld a,b
	lda rB
; cp 3
	cmp #<3
; ret nc
	bcc *+3
	rts
; push hl
	lda rH
	pha
	lda rL
	pha
; push bc
	lda rB
	pha
	lda rC
	pha
; push ix
	lda rIXH
	pha
	lda rIXL
	pha
; call boltHits
	jsr boltHits
; pop ix
	pla
	sta rIXL
	pla
	sta rIXH
; pop bc
	pla
	sta rC
	pla
	sta rB
; pop hl
	pla
	sta rL
	pla
	sta rH
; ret
	rts
boltHits
; ld iy,OBJS
	ldx #<OBJS
	stx rIYL
	ldx #>OBJS
	stx rIYH
; ld b,NOBJ
	ldx #<NOBJ
	stx rB
; ld c,255
	ldx #<255
	stx rC
; ld ix,0
	ldx #0
	stx rIXL
	stx rIXH
boltHits__next
; ld a,(iy+O_TYPE)
	ldy #[0+O_TYPE]
	lda (rIYL),y
; dec a
	sec
	sbc #1
; jr nz,.no
	jne boltHits__no
; ld a,(iy+O_SCALE)
	ldy #[0+O_SCALE]
	lda (rIYL),y
; or a
	tax
; jr z,.no
	jeq boltHits__no
; ld d,a
	sta rD
; srl d
	lsr rD
; srl d
	lsr rD
; sub d
	sec
	sbc rD
; add a,7
	clc
	adc #<7
; ld d,a
	sta rD
; ld a,(iy+O_SX+2)
	ldy #[[0+O_SX]+2]
	lda (rIYL),y
; ld e,(iy+O_SX+1)
	tax
	ldy #[[0+O_SX]+1]
	lda (rIYL),y
	sta rE
	txa
; call .in
	jsr boltHits__in
; jr nc,.no
	jcs boltHits__no
; ld a,(iy+O_SY+2)
	ldy #[[0+O_SY]+2]
	lda (rIYL),y
; ld e,(iy+O_SY+1)
	tax
	ldy #[[0+O_SY]+1]
	lda (rIYL),y
	sta rE
	txa
; call .in
	jsr boltHits__in
; jr nc,.no
	jcs boltHits__no
; ld a,(iy+O_ZKEY)
	ldy #[0+O_ZKEY]
	lda (rIYL),y
; cp LASERZ
	cmp #<LASERZ
; jr nc,.no
	jcs boltHits__no
; cp c
	cmp rC
; jr nc,.no
	jcs boltHits__no
; ld c,a
	sta rC
; push iy
	lda rIYH
	pha
	lda rIYL
	pha
; pop ix
	pla
	sta rIXL
	pla
	sta rIXH
boltHits__no
; ld de,O_SIZE
	ldx #<O_SIZE
	stx rE
	ldx #>O_SIZE
	stx rD
; add iy,de
	clc
	lda rIYL
	adc rE
	sta rIYL
	lda rIYH
	adc rD
	sta rIYH
; djnz .next
	dec rB
	jne boltHits__next
; ld a,ixh
	lda rIXH
; or a
	tax
; ret z
	bne *+3
	rts
; push ix
	lda rIXH
	pha
	lda rIXL
	pha
; pop iy
	pla
	sta rIYL
	pla
	sta rIYH
; ld a,(laser)
	lda laser
; ld c,a
	sta rC
; add a,a
	asl @
; add a,a
	asl @
; add a,c
	clc
	adc rC
; add a,3
	clc
	adc #<3
; jr damage
	jmp damage
boltHits__in
; or a
	tax
	sec
; jr z,.pos
	jeq boltHits__pos
; inc a
	tax
	inx
	txa
; ret nz
	beq *+3
	rts
; sub e
	sec
	sbc rE
; ret z
	bne *+3
	rts
; cp d
	cmp rD
; ret
	rts
boltHits__pos
; ld a,e
	lda rE
; cp d
	cmp rD
; ret
	rts
damage
; ld (iy+O_FLASH),2
	tax
	lda #<2
	ldy #[0+O_FLASH]
	sta (rIYL),y
	txa
; ld c,a
	sta rC
; ld a,iyl
	lda rIYL
; or a
	tax
; jr nz,.go
	jne damage__go
; ld a,iyh
	lda rIYH
; cp high OBJS
	cmp #<[>OBJS]
; jr nz,.go
	jne damage__go
; ld hl,mHold
	ldx #<mHold
	stx rL
	ldx #>mHold
	stx rH
; ld c,#47
	ldx #<$47
	stx rC
; jp say
	jmp say
damage__go
; ld a,(iy+O_HULL)
	ldy #[0+O_HULL]
	lda (rIYL),y
; sub c
	sec
	sbc rC
; jr z,destroy
	jeq destroy
; jr c,destroy
	jcc destroy
; ld (iy+O_HULL),a
	sta (rIYL),y
; ld a,SFX_HIT
	lda #<SFX_HIT
; call sfx
	jsr sfx
; ld a,(iy+O_AI)
	ldy #[0+O_AI]
	lda (rIYL),y
; cp AI_CRUISE
	cmp #<AI_CRUISE
; ret nz
	beq *+3
	rts
; ld a,(iy+O_MODEL)
	ldy #[0+O_MODEL]
	lda (rIYL),y
; cp MD_HAULER
	sta tA
	sec
	sbc #<MD_HAULER
	sta ZF
	lda tA
; ld a,AI_FLEE
	lda #<AI_FLEE
; jr z,.fl
	ldx ZF
	jeq damage__fl
; ld (iy+O_SIDE),1
	lda #<1
	ldy #[0+O_SIDE]
	sta (rIYL),y
; ld (iy+O_BLIP),#42
	lda #<$42
	ldy #[0+O_BLIP]
	sta (rIYL),y
; ld a,AI_ATTACK
	lda #<AI_ATTACK
damage__fl
; ld (iy+O_AI),a
	ldy #[0+O_AI]
	sta (rIYL),y
; ret
	rts
destroy
; ld (iy+O_TYPE),OT_BOOM
	lda #<OT_BOOM
	ldy #[0+O_TYPE]
	sta (rIYL),y
; xor a
	lda #0
; ld (iy+O_AGE),a
	ldy #[0+O_AGE]
	sta (rIYL),y
; ld (iy+O_SPEED),a
	ldy #[0+O_SPEED]
	sta (rIYL),y
; ld (iy+O_AI),a
	ldy #[0+O_AI]
	sta (rIYL),y
; ld (iy+O_SPIN),a
	ldy #[0+O_SPIN]
	sta (rIYL),y
; ld (iy+O_BLIP),a
	ldy #[0+O_BLIP]
	sta (rIYL),y
; ld a,SFX_BOOM
	lda #<SFX_BOOM
; call sfx
	jsr sfx
; ld a,(iy+O_WORTH)
	ldy #[0+O_WORTH]
	lda (rIYL),y
; ld l,a
	sta rL
; ld h,0
	ldx #<0
	stx rH
; add hl,hl
	asl rL
	rol rH
; ld d,h
	ldx rH
	stx rD
; ld e,l
	ldx rL
	stx rE
; add hl,hl
	asl rL
	rol rH
; add hl,hl
	asl rL
	rol rH
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; ld (bounty),hl
	ldx rL
	stx bounty
	sta bounty+1
; ex de,hl
	ldx rE
	ldy rL
	sty rE
	ldx rD
	ldy rH
	sty rD
; ld hl,(credits)
	ldx credits
	stx rL
	ldx credits+1
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	txa
	adc rD
	sta rH
; jr nc,.cr
	jcc destroy__cr
; ld hl,65535
	ldx #<65535
	stx rL
	ldx #>65535
	stx rH
destroy__cr
; ld (credits),hl
	ldx rL
	stx credits
	ldx rH
	stx credits+1
; ld a,(iy+O_SIDE)
	ldy #[0+O_SIDE]
	lda (rIYL),y
; or a
	tax
; jr z,.nokill
	jeq destroy__nokill
; ld hl,(kills)
	ldx kills
	stx rL
	ldx kills+1
	stx rH
; inc hl
	inc rL
	bne *+4
	inc rH
; ld (kills),hl
	ldx rL
	stx kills
	ldx rH
	stx kills+1
; ld a,GROUPT
	lda #<GROUPT
; ld (groupT),a
	sta groupT
; ld a,(iy+O_MODEL)
	ldy #[0+O_MODEL]
	lda (rIYL),y
; call modelName
	jsr x_modelName
; ld de,LINEBUF
	ldx #<LINEBUF
	stx rE
	ldx #>LINEBUF
	stx rD
; call copyStr
	jsr x_copyStr
; ld hl,mDown
	ldx #<mDown
	stx rL
	ldx #>mDown
	stx rH
; call copyStr
	jsr x_copyStr
; ld hl,(bounty)
	ldx bounty
	stx rL
	ldx bounty+1
	stx rH
; call putNum
	jsr x_putNum
; xor a
	lda #0
; ld (de),a
	ldy #0
	sta (rE),y
; ld hl,LINEBUF
	ldx #<LINEBUF
	stx rL
	ldx #>LINEBUF
	stx rH
; ld c,#46
	ldx #<$46
	stx rC
; call say
	jsr say
destroy__nokill
; ld (iy+O_TIMER),0
	lda #<0
	ldy #[0+O_TIMER]
	sta (rIYL),y
; ld a,(iy+O_MODEL)
	ldy #[0+O_MODEL]
	lda (rIYL),y
; cp MD_ROCK
	cmp #<MD_ROCK
; ret z
	bne *+3
	rts
; cp MD_POD
	cmp #<MD_POD
; ret z
	bne *+3
	rts
; call rnd
	jsr rnd
; cp 170
	cmp #<170
; ret nc
	bcc *+3
	rts
; ld (iy+O_TIMER),1
	lda #<1
	ldy #[0+O_TIMER]
	sta (rIYL),y
; ret
	rts
leavePod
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
; pop de
	pla
	sta rE
	pla
	sta rD
; ld hl,dPod
	ldx #<dPod
	stx rL
	ldx #>dPod
	stx rH
; call describe
	jsr describe
; ld (ix+O_UP+3),63
	lda #<63
	ldy #[[0+O_UP]+3]
	sta (rIXL),y
; ld (ix+O_NOSE+1),63
	ldy #[[0+O_NOSE]+1]
	sta (rIXL),y
; ret
	rts
hurt
; ld c,a
	sta rC
; ld a,2
	lda #<2
; ld (border),a
	sta border
; ld a,(shield)
	lda shield
; sub c
	sec
	sbc rC
; jr nc,.sh
	jcs hurt__sh
; neg
	eor #$FF
	clc
	adc #1
; ld c,a
	sta rC
; ld a,(hull)
	lda hull
; sub c
	sec
	sbc rC
; jr nc,.hu
	jcs hurt__hu
; xor a
	lda #0
hurt__hu
; ld (hull),a
	sta hull
; cp 13
	cmp #<13
; jr nc,.nw
	jcs hurt__nw
; ld hl,mHull
	ldx #<mHull
	stx rL
	ldx #>mHull
	stx rH
; ld c,#42
	ldx #<$42
	stx rC
; call say
	jsr say
hurt__nw
; xor a
	lda #0
hurt__sh
; ld (shield),a
	sta shield
; call rnd
	jsr rnd
; call .kick
	jsr hurt__kick
; ld hl,(rateX)
	ldx rateX
	stx rL
	ldx rateX+1
	stx rH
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
; ld (rateX),hl
	ldx rL
	stx rateX
	ldx rH
	stx rateX+1
; call rnd
	jsr rnd
; call .kick
	jsr hurt__kick
; ld hl,(rateY)
	ldx rateY
	stx rL
	ldx rateY+1
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	txa
	adc rD
	sta rH
; ld (rateY),hl
	ldx rL
	stx rateY
	ldx rH
	stx rateY+1
; ld a,SFX_OUCH
	lda #<SFX_OUCH
; call sfx
	jsr sfx
; ld a,(hull)
	lda hull
; or a
	tax
; ret nz
	beq *+3
	rts
; jp toDead
	jmp toDead
hurt__kick
; ld e,a
	sta rE
; rla
	rol @
; sbc a,a
	lda #0
	adc #$FF
	eor #$FF
; ld d,a
	sta rD
; sla e
	asl rE
; rl d
	rol rD
; sla e
	asl rE
; rl d
	rol rD
; ret
	rts
things
; ld a,(border)
	lda border
; or a
	tax
; jr z,.nb
	jeq things__nb
; dec a
	sec
	sbc #1
; ld (border),a
	sta border
things__nb
; xor a
	lda #0
; ld (hostNew),a
	sta hostNew
; ld a,(picNo)
	lda picNo
; inc a
	clc
	adc #1
; ld (picNo),a
	sta picNo
; ld iy,OBJS+O_SIZE
	ldx #<[OBJS+O_SIZE]
	stx rIYL
	ldx #>[OBJS+O_SIZE]
	stx rIYH
; ld b,NOBJ-1
	ldx #<[NOBJ-1]
	stx rB
things__next
; ld a,(iy+O_TYPE)
	ldy #[0+O_TYPE]
	lda (rIYL),y
; or a
	tax
; jr z,.free
	jeq things__free
; push bc
	tax
	lda rB
	pha
	lda rC
	pha
	txa
; dec a
	sec
	sbc #1
; jr z,.model
	jeq things__model
; dec a
	sec
	sbc #1
; jr z,.shot
	jeq things__shot
; ld a,(dt)
	lda dt
; add a,(iy+O_AGE)
	ldy #[0+O_AGE]
	clc
	adc (rIYL),y
; ld (iy+O_AGE),a
	sta (rIYL),y
; cp 64
	cmp #<64
; jr c,.done
	jcc things__done
; ld a,(iy+O_TIMER)
	ldy #[0+O_TIMER]
	lda (rIYL),y
; or a
	tax
; call nz,leavePod
	beq *+5
	jsr leavePod
things__gone
; ld (iy+O_TYPE),0
	lda #<0
	ldy #[0+O_TYPE]
	sta (rIYL),y
things__done
; pop bc
	pla
	sta rC
	pla
	sta rB
things__free
; ld de,O_SIZE
	ldx #<O_SIZE
	stx rE
	ldx #>O_SIZE
	stx rD
; add iy,de
	clc
	lda rIYL
	adc rE
	sta rIYL
	lda rIYH
	adc rD
	sta rIYH
; djnz .next
	dec rB
	jne things__next
; ld a,(hostNew)
	lda hostNew
; ld (hostCnt),a
	sta hostCnt
; ret
	rts
things__shot
; ld a,(iy+O_AI)
	ldy #[0+O_AI]
	lda (rIYL),y
; cp AI_HOMING
	cmp #<AI_HOMING
; jp z,.missile
	jeq things__missile
; ld a,(dt)
	lda dt
; add a,(iy+O_AGE)
	ldy #[0+O_AGE]
	clc
	adc (rIYL),y
; ld (iy+O_AGE),a
	sta (rIYL),y
; cp SHOTAGE
	cmp #<SHOTAGE
; jr nc,.gone
	jcs things__gone
; ld a,(iy+O_POS+5)
	ldy #[[0+O_POS]+5]
	lda (rIYL),y
; cp -4
	cmp #<[0-4]
; jr nc,.near
	jcs things__near
; cp 2
	cmp #<2
; jr c,.near
	jcc things__near
; rla
	jsr flip_carry
	rol @
; jr nc,.done
	jcc things__done
; bit 7,(iy+O_NOSE+5)
	ldy #[[0+O_NOSE]+5]
	lda (rIYL),y
	and #128
	sta ZF
; jr nz,.gone
	jne things__gone
; jr .done
	jmp things__done
things__near
; call closeXY
	jsr closeXY
; cp 2
	cmp #<2
; jr nc,.done
	jcs things__done
; ld (iy+O_TYPE),0
	lda #<0
	ldy #[0+O_TYPE]
	sta (rIYL),y
; ld a,(danger)
	lda danger
; add a,6
	clc
	adc #<6
; call hurt
	jsr hurt
; jr .done
	jmp things__done
things__model
; ld a,(iy+O_GUN)
	ldy #[0+O_GUN]
	lda (rIYL),y
; ld c,a
	sta rC
; ld a,(dt)
	lda dt
; ld b,a
	sta rB
; ld a,c
	lda rC
; sub b
	sec
	sbc rB
; jr nc,.g
	jcs things__g
; xor a
	lda #0
things__g
; ld (iy+O_GUN),a
	sta (rIYL),y
; ld a,(iy+O_SIDE)
	ldy #[0+O_SIDE]
	lda (rIYL),y
; or a
	tax
; jr z,.neutral
	jeq things__neutral
; ld hl,hostNew
	ldx #<hostNew
	stx rL
	ldx #>hostNew
	stx rH
; inc (hl)
	ldy #0
	lda (rL),y
	clc
	adc #1
	sta (rL),y
things__neutral
; ld a,(iy+O_AI)
	ldy #[0+O_AI]
	lda (rIYL),y
; or a
	tax
; jr z,.drift
	jeq things__drift
; ld a,(picNo)
	lda picNo
; ld c,a
	sta rC
; ld a,iyl
	lda rIYL
; rlca
	cmp #$80
	rol @
; rlca
	cmp #$80
	rol @
; xor c
	eor rC
; and 3
	and #<3
; jr nz,.nothink
	jne things__nothink
; call think
	jsr think
things__nothink
; call bigXY
	jsr bigXY
; cp 60
	cmp #<60
; jp nc,.gone
	jcs things__gone
; cp 1
	cmp #<1
; jp nc,.done
	jcs things__done
; ld (iy+O_AI),AI_EVADE
	lda #<AI_EVADE
	ldy #[0+O_AI]
	sta (rIYL),y
; ld (iy+O_TIMER),60
	lda #<60
	ldy #[0+O_TIMER]
	sta (rIYL),y
; ld a,(iy+O_POS+1)
	ldy #[[0+O_POS]+1]
	lda (rIYL),y
; xor 4
	eor #<4
; ld (iy+O_POS+1),a
	sta (rIYL),y
; ld a,12
	lda #<12
; call hurt
	jsr hurt
; jp .done
	jmp things__done
things__drift
; call bigXY
	jsr bigXY
; cp 60
	cmp #<60
; jp nc,.gone
	jcs things__gone
; ld a,(iy+O_MODEL)
	ldy #[0+O_MODEL]
	lda (rIYL),y
; cp MD_POD
	cmp #<MD_POD
; jr z,.pod
	jeq things__pod
; call bigXY
	jsr bigXY
; cp 1
	cmp #<1
; jp nc,.done
	jcs things__done
; ld a,14
	lda #<14
; call hurt
	jsr hurt
; call destroy
	jsr destroy
; jp .done
	jmp things__done
things__pod
; call bigXY
	jsr bigXY
; cp 3
	cmp #<3
; jp nc,.done
	jcs things__done
; ld (iy+O_TYPE),0
	lda #<0
	ldy #[0+O_TYPE]
	sta (rIYL),y
; call scoop
	jsr scoop
; jp .done
	jmp things__done
things__missile
; ld a,(dt)
	lda dt
; add a,(iy+O_AGE)
	ldy #[0+O_AGE]
	clc
	adc (rIYL),y
; ld (iy+O_AGE),a
	sta (rIYL),y
; cp 250
	cmp #<250
; jp nc,.gone
	jcs things__gone
; ld a,(iy+O_TIMER)
	ldy #[0+O_TIMER]
	lda (rIYL),y
; call objPtr
	jsr objPtr
; ld a,(ix+O_TYPE)
	ldy #[0+O_TYPE]
	lda (rIXL),y
; dec a
	sec
	sbc #1
; jp nz,.done
	jne things__done
; ld l,(ix+O_POS+2)
	tax
	ldy #[[0+O_POS]+2]
	lda (rIXL),y
	sta rL
; ld h,(ix+O_POS+3)
	ldy #[[0+O_POS]+3]
	lda (rIXL),y
	sta rH
; ld e,(iy+O_POS+2)
	ldy #[[0+O_POS]+2]
	lda (rIYL),y
	sta rE
; ld d,(iy+O_POS+3)
	ldy #[[0+O_POS]+3]
	lda (rIYL),y
	sta rD
	txa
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
; ld b,h
	ldx rH
	stx rB
; ld c,l
	ldx rL
	stx rC
; ld l,(ix+O_POS)
	tax
	ldy #[0+O_POS]
	lda (rIXL),y
	sta rL
; ld h,(ix+O_POS+1)
	ldy #[[0+O_POS]+1]
	lda (rIXL),y
	sta rH
; ld e,(iy+O_POS)
	ldy #[0+O_POS]
	lda (rIYL),y
	sta rE
; ld d,(iy+O_POS+1)
	ldy #[[0+O_POS]+1]
	lda (rIYL),y
	sta rD
	txa
; or a
	sec
; sbc hl,de
	tax
	lda rL
	sbc rE
	sta rL
	lda rH
	sbc rD
; push hl
	pha
	lda rL
	pha
; ld l,(ix+O_POS+4)
	ldy #[[0+O_POS]+4]
	lda (rIXL),y
	sta rL
; ld h,(ix+O_POS+5)
	ldy #[[0+O_POS]+5]
	lda (rIXL),y
	sta rH
; ld e,(iy+O_POS+4)
	ldy #[[0+O_POS]+4]
	lda (rIYL),y
	sta rE
; ld d,(iy+O_POS+5)
	ldy #[[0+O_POS]+5]
	lda (rIYL),y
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
	jsr flip_carry
; pop de
	pla
	sta rE
	pla
	sta rD
; push ix
	lda rIXH
	pha
	lda rIXL
	pha
; call aimVec
	jsr aimVec
; pop ix
	tax
	pla
	sta rIXL
	pla
	sta rIXH
	txa
; cp 2
	cmp #<2
; jr c,.impact
	jcc things__impact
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
; ex de,hl
	ldx rE
	ldy rL
	sty rE
	ldx rD
	ldy rH
	sty rD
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
; jp .done
	jmp things__done
things__impact
; ld (iy+O_TYPE),0
	lda #<0
	ldy #[0+O_TYPE]
	sta (rIYL),y
; push iy
	lda rIYH
	pha
	lda rIYL
	pha
; push ix
	lda rIXH
	pha
	lda rIXL
	pha
; pop iy
	pla
	sta rIYL
	pla
	sta rIYH
; ld a,70
	lda #<70
; call damage
	jsr damage
; pop iy
	pla
	sta rIYL
	pla
	sta rIYH
; jp .done
	jmp things__done
bigXY
; call closeXY
	jsr closeXY
; ld a,(iy+O_POS+5)
	ldy #[[0+O_POS]+5]
	lda (rIYL),y
; call absA
	jsr absA
; cp c
	cmp rC
; ret nc
	bcc *+3
	rts
; ld a,c
	lda rC
; ret
	rts
closeXY
; ld a,(iy+O_POS+1)
	ldy #[[0+O_POS]+1]
	lda (rIYL),y
; call absA
	jsr absA
; ld c,a
	sta rC
; ld a,(iy+O_POS+3)
	ldy #[[0+O_POS]+3]
	lda (rIYL),y
; call absA
	jsr absA
; cp c
	cmp rC
; jr nc,.m
	jcs closeXY__m
; ld a,c
	lda rC
closeXY__m
; ld c,a
	sta rC
; ret
	rts
absA
; bit 7,a
	sta tA
	lda #128
	and tA
	sta ZF
	lda tA
	ldx ZF
; ret z
	bne *+3
	rts
; cpl
	eor #$FF
; ret
	rts
objPtr
; ld l,a
	sta rL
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
; ld de,OBJS
	ldx #<OBJS
	stx rE
	ldx #>OBJS
	stx rD
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; push hl
;;lda rH
	pha
	lda rL
	pha
; pop ix
	pla
	sta rIXL
	pla
	sta rIXH
; ret
	rts
scoop
; ld a,SFX_POD
	lda #<SFX_POD
; call sfx
	jsr sfx
; call cargoSum
	jsr cargoSum
; ld hl,holdMax
	ldx #<holdMax
	stx rL
	ldx #>holdMax
	stx rH
; cp (hl)
	ldy #0
	cmp (rL),y
; ld hl,mFull
	ldx #<mFull
	stx rL
	ldx #>mFull
	stx rH
; ld c,#46
	ldx #<$46
	stx rC
; jp nc,say
	jcs say
; call rnd
	jsr rnd
; and 7
	and #<7
; cp 6
	cmp #<6
; jr c,.k
	jcc scoop__k
; sub 5
	sec
	sbc #<5
scoop__k
; ld e,a
	sta rE
; ld d,0
	ldx #<0
	stx rD
; ld hl,hold
	ldx #<hold
	stx rL
	ldx #>hold
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	txa
	adc rD
	sta rH
; inc (hl)
	ldy #0
	lda (rL),y
	clc
	adc #1
	sta (rL),y
; ld a,e
	lda rE
; call goodPtr
	jsr goodPtr
; ld de,LINEBUF
	ldx #<LINEBUF
	stx rE
	ldx #>LINEBUF
	stx rD
; push hl
	lda rH
	pha
	lda rL
	pha
; ld hl,mScoop
	ldx #<mScoop
	stx rL
	ldx #>mScoop
	stx rH
; call copyStr
	jsr x_copyStr
; pop hl
	pla
	sta rL
	pla
	sta rH
; call copyStr
	jsr x_copyStr
; call endStr
	jsr x_endStr
; ld hl,LINEBUF
	ldx #<LINEBUF
	stx rL
	ldx #>LINEBUF
	stx rH
; ld c,#44
	ldx #<$44
	stx rC
; jp say
	jmp say
cargoSum
; ld hl,hold
	ldx #<hold
	stx rL
	ldx #>hold
	stx rH
; ld b,6
	ldx #<6
	stx rB
; xor a
	lda #0
cargoSum__l
; add a,(hl)
	ldy #0
	clc
	adc (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; djnz .l
	dec rB
	jne cargoSum__l
; ret
	rts
goodPtr
; ld l,a
	sta rL
; ld h,0
	ldx #<0
	stx rH
; add hl,hl
	asl rL
	rol rH
; ld d,h
	ldx rH
	stx rD
; ld e,l
	ldx rL
	stx rE
; add hl,hl
	asl rL
	rol rH
; add hl,hl
	asl rL
	rol rH
; add hl,hl
	asl rL
	rol rH
; or a
	sec
; sbc hl,de
	lda rL
	sbc rE
	sta rL
	lda rH
	sbc rD
	sta rH
; ld de,goodsTab
	ldx #<goodsTab
	stx rE
	ldx #>goodsTab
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
aiming
; ld a,(target)
	lda target
; cp NOBJ
	cmp #<NOBJ
; jr nc,.look
	jcs aiming__look
; call objPtr
	jsr objPtr
; ld a,(ix+O_TYPE)
	ldy #[0+O_TYPE]
	lda (rIXL),y
; dec a
	sec
	sbc #1
; jr nz,.look
	jne aiming__look
; ld a,(ix+O_SCALE)
	ldy #[0+O_SCALE]
	lda (rIXL),y
; or a
	tax
; jr z,.look
	jeq aiming__look
; ld a,(ix+O_SIDE)
	ldy #[0+O_SIDE]
	lda (rIXL),y
; or a
	tax
	clc
; jr nz,.have
	jne aiming__have
aiming__look
; ld ix,OBJS
	ldx #<OBJS
	stx rIXL
	ldx #>OBJS
	stx rIXH
; ld b,NOBJ
	ldx #<NOBJ
	stx rB
; ld c,0
	ldx #<0
	stx rC
; ld de,#FFFF
	ldx #<$FFFF
	stx rE
	ldx #>$FFFF
	stx rD
aiming__next
; ld a,(ix+O_TYPE)
	ldy #[0+O_TYPE]
	lda (rIXL),y
; dec a
	sec
	sbc #1
; jr nz,.no
	jne aiming__no
; ld a,(ix+O_SCALE)
	ldy #[0+O_SCALE]
	lda (rIXL),y
; or a
	tax
; jr z,.no
	jeq aiming__no
; ld a,(ix+O_SIDE)
	ldy #[0+O_SIDE]
	lda (rIXL),y
; dec a
	sec
	sbc #1
; and 128
	and #<128
; or (ix+O_ZKEY)
	ldy #[0+O_ZKEY]
	ora (rIXL),y
; cp e
	cmp rE
; jr nc,.no
	jcs aiming__no
; ld e,a
	sta rE
; ld d,c
	ldx rC
	stx rD
aiming__no
; push de
	lda rD
	pha
	lda rE
	pha
; ld de,O_SIZE
	ldx #<O_SIZE
	stx rE
	ldx #>O_SIZE
	stx rD
; add ix,de
	clc
	lda rIXL
	adc rE
	sta rIXL
	lda rIXH
	adc rD
	sta rIXH
; pop de
	pla
	sta rE
	pla
	sta rD
; inc c
	inc rC
; djnz .next
	dec rB
	jne aiming__next
; ld a,d
	lda rD
; ld (target),a
	sta target
; cp NOBJ
	cmp #<NOBJ
; jr nc,.none
	jcs aiming__none
; call objPtr
	jsr objPtr
aiming__have
; ld a,(ix+O_SX+1)
	ldy #[[0+O_SX]+1]
	lda (rIXL),y
; ld e,(ix+O_SX+2)
	tax
	ldy #[[0+O_SX]+2]
	lda (rIXL),y
	sta rE
	txa
; ld c,a
	sta rC
; rla
	rol @
; sbc a,a
	lda #0
	adc #$FF
	eor #$FF
; cp e
	cmp rE
; jr nz,.none
	jne aiming__none
; ld a,c
	lda rC
; add a,128
	clc
	adc #<128
; ld (brkPos+1),a
	sta 0+[brkPos+1]
; ld a,(ix+O_SY+1)
	ldy #[[0+O_SY]+1]
	lda (rIXL),y
; add a,VLINES/2
	clc
	adc #<[VLINES/2]
; cp VLINES
	cmp #<VLINES
; jr nc,.none
	jcs aiming__none
; ld (brkPos),a
	sta brkPos
; ld a,(ix+O_SCALE)
	ldy #[0+O_SCALE]
	lda (rIXL),y
; ld c,a
	sta rC
; srl c
	lsr rC
; srl c
	lsr rC
; sub c
	sec
	sbc rC
; add a,4
	clc
	adc #<4
; cp 60
	cmp #<60
; jr c,.sz
	jcc aiming__sz
; ld a,60
	lda #<60
aiming__sz
; ld (brkSize),a
	sta brkSize
; ret
	rts
aiming__none
; ld hl,(wayScr)
	ldx wayScr
	stx rL
	ldx wayScr+1
	stx rH
; ld (brkPos),hl
	ldx rL
	stx brkPos
	ldx rH
	stx brkPos+1
; ld a,(OBJS+O_TYPE)
	lda 0+[OBJS+O_TYPE]
; dec a
	sec
	sbc #1
	sta ZF
; ld a,(waySeen)
	lda waySeen
; jr nz,.w
	ldx ZF
	jne aiming__w
; xor a
	lda #0
aiming__w
; ld (brkSize),a
	sta brkSize
; ret
	rts
launchMissile
; ld a,(btnNew)
	lda btnNew
; bit BT_MISSILE,a
	sta tA
	lda #32
	and tA
	sta ZF
; ret z
	bne *+3
	rts
; ld a,(missiles)
	lda missiles
; or a
	tax
	sta ZF
; ld hl,mNoMiss
	ldx #<mNoMiss
	stx rL
	ldx #>mNoMiss
	stx rH
; jr z,.say
	ldx ZF
	jeq launchMissile__say
; ld a,(brkSize)
	lda brkSize
; or a
	sta ZF
; ld hl,mNoTgt
	ldx #<mNoTgt
	stx rL
	ldx #>mNoTgt
	stx rH
; jr z,.say
	ldx ZF
	jeq launchMissile__say
; ld a,(target)
	lda target
; cp 1
	cmp #<1
; jr c,.say
	jcc launchMissile__say
; cp 4
	cmp #<4
; jr nc,.say
	jcs launchMissile__say
; call newThing
	jsr newThing
; ret z
	bne *+3
	rts
; ld ix,0
	ldx #0
	stx rIXL
	stx rIXH
; add ix,de
	clc
	txa
	adc rE
	sta rIXL
	txa
	adc rD
	sta rIXH
; ld (ix+O_TYPE),OT_SHOT
	lda #<OT_SHOT
	ldy #[0+O_TYPE]
	sta (rIXL),y
; ld (ix+O_AI),AI_HOMING
	lda #<AI_HOMING
	ldy #[0+O_AI]
	sta (rIXL),y
; ld a,(target)
	lda target
; ld (ix+O_TIMER),a
	ldy #[0+O_TIMER]
	sta (rIXL),y
; ld (ix+O_STYLE),#46
	lda #<$46
	ldy #[0+O_STYLE]
	sta (rIXL),y
; ld (ix+O_SPEED),12
	lda #<12
	ldy #[0+O_SPEED]
	sta (rIXL),y
; ld (ix+O_FAST),1
	lda #<1
	ldy #[0+O_FAST]
	sta (rIXL),y
; ld (ix+O_BLIP),#47
	lda #<$47
	ldy #[0+O_BLIP]
	sta (rIXL),y
; ld (ix+O_POS+3),-1
	lda #<[0-1]
	ldy #[[0+O_POS]+3]
	sta (rIXL),y
; ld (ix+O_POS+5),2
	lda #<2
	ldy #[[0+O_POS]+5]
	sta (rIXL),y
; ld (ix+O_NOSE+5),63
	lda #<63
	ldy #[[0+O_NOSE]+5]
	sta (rIXL),y
; ld (ix+O_UP+3),63
	ldy #[[0+O_UP]+3]
	sta (rIXL),y
; ld hl,missiles
	ldx #<missiles
	stx rL
	ldx #>missiles
	stx rH
; dec (hl)
	ldy #0
	lda (rL),y
	sec
	sbc #1
	sta (rL),y
; ld a,SFX_MISSILE
	lda #<SFX_MISSILE
; call sfx
	jsr sfx
; ld hl,mMissile
	ldx #<mMissile
	stx rL
	ldx #>mMissile
	stx rH
launchMissile__say
; ld c,#46
	ldx #<$46
	stx rC
; jp say
	jmp say
recharge
; ld hl,shieldT
	ldx #<shieldT
	stx rL
	ldx #>shieldT
	stx rH
; ld a,(dt)
	lda dt
; add a,(hl)
	ldy #0
	clc
	adc (rL),y
; ld (hl),a
	sta (rL),y
; ld c,a
	sta rC
; ld a,(shieldLv)
	lda shieldLv
; add a,a
	asl @
; add a,a
	asl @
; add a,a
	asl @
; sub 32
	sec
	sbc #<32
; neg
	eor #$FF
	clc
	adc #1
; cp c
	cmp rC
; ret nc
	bcc *+3
	rts
; ld (hl),0
	lda #<0
	sta (rL),y
; ld hl,shield
	ldx #<shield
	stx rL
	ldx #>shield
	stx rH
; ld a,(hl)
	lda (rL),y
; cp GMAX
	cmp #<GMAX
; ret nc
	bcc *+3
	rts
; inc (hl)
	lda (rL),y
	clc
	adc #1
	sta (rL),y
; ret
	rts
travel
; ld a,(OBJS+O_TYPE)
	lda 0+[OBJS+O_TYPE]
; or a
	tax
; jp nz,.object
	jne travel__object
; ld hl,(ownStep)
	ldx ownStep
	stx rL
	ldx ownStep+1
	stx rH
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
; ld c,l
	ldx rL
	stx rC
; ld a,(wayDir+5)
	lda 0+[wayDir+5]
; MUL16
	jsr z_mulp
; add hl,hl
	asl rL
	rol rH
; add hl,hl
	asl rL
	rol rH
; ex de,hl
	ldx rE
	ldy rL
	sty rE
	ldx rD
	ldy rH
	sty rD
; ld a,d
	lda rD
; rla
	rol @
; sbc a,a
	lda #0
	adc #$FF
	eor #$FF
; ld b,a
	sta rB
; ld hl,(wayFrac)
	ldx wayFrac
	stx rL
	ldx wayFrac+1
; or a
	sec
; sbc hl,de
	lda rL
	sbc rE
	sta rL
	txa
	sbc rD
	sta rH
; ld (wayFrac),hl
	ldx rL
	stx wayFrac
	ldx rH
	stx wayFrac+1
; ld a,(wayDist+1)
	lda 0+[wayDist+1]
; sbc a,b
	sbc rB
; jp p,.pos
	jpl travel__pos
; xor a
	lda #0
travel__pos
; ld (wayDist+1),a
	sta 0+[wayDist+1]
; ld hl,(wayDist)
	ldx wayDist
	stx rL
	ldx wayDist+1
	stx rH
; push hl
	txa
	pha
	lda rL
	pha
; ld a,PL_NEAR+(STATION_IN/4096)
	lda #<[PL_NEAR+[STATION_IN/4096]]
; sub h
	sec
	sbc rH
; jr c,.min
	jcc travel__min
; cp PL_FAR
	cmp #<PL_FAR
; jr nc,.r
	jcs travel__r
travel__min
; ld a,PL_FAR
	lda #<PL_FAR
travel__r
; call planetSize
	jsr planetSize
; ld hl,wayDir
	ldx #<wayDir
	stx rL
	ldx #>wayDir
	stx rH
; ld de,OBJS+O_POS
	ldx #<[OBJS+O_POS]
	stx rE
	ldx #>[OBJS+O_POS]
	stx rD
; ld b,3
	ldx #<3
	stx rB
travel__w
; push bc
	tax
	lda rB
	pha
	lda rC
	pha
; ld c,(hl)
	ldy #0
	lda (rL),y
	sta rC
	txa
; inc hl
	inc rL
	bne *+4
	inc rH
; ld b,(hl)
	tax
	lda (rL),y
	sta rB
	txa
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
; ld h,b
	ldx rB
	stx rH
; ld l,c
	ldx rC
	stx rL
; sra b
	ldx rB
	cpx #$80
	ror rB
; rr c
	ror rC
; sra b
	ldx rB
	cpx #$80
	ror rB
; rr c
	ror rC
; sra b
	ldx rB
	cpx #$80
	ror rB
; rr c
	ror rC
; or a
	sec
; sbc hl,bc
	tax
	lda rL
	sbc rC
	sta rL
	lda rH
	sbc rB
	sta rH
	txa
; ex de,hl
	ldx rE
	ldy rL
	stx rL
	sty rE
	ldx rD
	ldy rH
	stx rH
	sty rD
; ld (hl),e
	tax
	lda rE
	ldy #0
	sta (rL),y
	txa
; inc hl
	inc rL
	bne *+4
	inc rH
; ld (hl),d
	tax
	lda rD
	sta (rL),y
	txa
; inc hl
	inc rL
	bne *+4
	inc rH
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
; pop bc
	pla
	sta rC
	pla
	sta rB
	txa
; djnz .w
	dec rB
	jne travel__w
; ld a,#47
	lda #<$47
; ld (OBJS+O_BLIP),a
	sta 0+[OBJS+O_BLIP]
; pop hl
	pla
	sta rL
	pla
	sta rH
; ld de,STATION_IN/16
	ldx #<[STATION_IN/16]
	stx rE
	ldx #>[STATION_IN/16]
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
; ret nc
	bcc *+3
	rts
; ld de,OBJS
	ldx #<OBJS
	stx rE
	ldx #>OBJS
	stx rD
; ld hl,dStation
	ldx #<dStation
	stx rL
	ldx #>dStation
	stx rH
; call describe
	jsr describe
; ld (ix+O_FIXED),1
	lda #<1
	ldy #[0+O_FIXED]
	sta (rIXL),y
; ld hl,wayDir
	ldx #<wayDir
	stx rL
	ldx #>wayDir
	stx rH
; call aimAt
	jsr aimAt
; ld hl,VT
	ldx #<VT
	stx rL
	ldx #>VT
	stx rH
; ld de,OBJS+O_POS
	ldx #<[OBJS+O_POS]
	stx rE
	ldx #>[OBJS+O_POS]
	stx rD
; ld b,3
	ldx #<3
	stx rB
travel__c
; push bc
	tax
	lda rB
	pha
	lda rC
	pha
; ld c,(hl)
	ldy #0
	lda (rL),y
	sta rC
	txa
; inc hl
	inc rL
	bne *+4
	inc rH
; ld b,(hl)
	tax
	lda (rL),y
	sta rB
	txa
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
; ld h,b
	ldx rB
	stx rH
; ld l,c
	ldx rC
	stx rL
; sra b
	ldx rB
	cpx #$80
	ror rB
; rr c
	ror rC
; sra b
	ldx rB
	cpx #$80
	ror rB
; rr c
	ror rC
; sra b
	ldx rB
	cpx #$80
	ror rB
; rr c
	ror rC
; or a
	sec
; sbc hl,bc
	tax
	lda rL
	sbc rC
	sta rL
	lda rH
	sbc rB
	sta rH
	txa
; ex de,hl
	ldx rE
	ldy rL
	stx rL
	sty rE
	ldx rD
	ldy rH
	stx rH
	sty rD
; ld (hl),e
	tax
	lda rE
	ldy #0
	sta (rL),y
	txa
; inc hl
	inc rL
	bne *+4
	inc rH
; ld (hl),d
	tax
	lda rD
	sta (rL),y
	txa
; inc hl
	inc rL
	bne *+4
	inc rH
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
; pop bc
	pla
	sta rC
	pla
	sta rB
	txa
; djnz .c
	dec rB
	jne travel__c
; call negVT
	jsr negVT
; ld hl,VT
	ldx #<VT
	stx rL
	ldx #>VT
	stx rH
; ld de,OBJS+O_NOSE
	ldx #<[OBJS+O_NOSE]
	stx rE
	ldx #>[OBJS+O_NOSE]
	stx rD
; ld bc,6
	ldx #<6
	stx rC
	ldx #>6
	stx rB
; ldir
	jsr z_ldir
; ld iy,OBJS
	ldx #<OBJS
	stx rIYL
	ldx #>OBJS
	stx rIYH
; ld (iy+O_UP+3),63
	lda #<63
	ldy #[[0+O_UP]+3]
	sta (rIYL),y
; ld (iy+O_UP+1),20
	lda #<20
	ldy #[[0+O_UP]+1]
	sta (rIYL),y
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
; call rightAxis
	jsr rightAxis
; ld hl,mStation
	ldx #<mStation
	stx rL
	ldx #>mStation
	stx rH
; ld c,#47
	ldx #<$47
	stx rC
; call say
	jsr say
; ld a,SFX_POD
	lda #<SFX_POD
; jp sfx
	jmp sfx
travel__object
; ld iy,OBJS
	ldx #<OBJS
	stx rIYL
	ldx #>OBJS
	stx rIYH
; call bigXY
	jsr bigXY
; ld (iy+O_DIST),a
	ldy #[0+O_DIST]
	sta (rIYL),y
; cp 62
	cmp #<62
; jr c,.near
	jcc travel__near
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
; ld l,a
	sta rL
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
; ld (wayDist),hl
	ldx rL
	stx wayDist
	ldx rH
	stx wayDist+1
; ld hl,VT
	ldx #<VT
	stx rL
	ldx #>VT
	stx rH
; ld de,wayDir
	ldx #<wayDir
	stx rE
	ldx #>wayDir
	stx rD
; ld bc,6
	ldx #<6
	stx rC
	ldx #>6
	stx rB
; ldir
	jsr z_ldir
; ld (iy+O_TYPE),0
	lda #<0
	ldy #[0+O_TYPE]
	sta (rIYL),y
; ret
	rts
travel__near
; ld a,(picNo)
	lda picNo
; and 31
	and #<31
; jr nz,.nk
	jne travel__nk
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
; call rightAxis
	jsr rightAxis
travel__nk
; ld a,(iy+O_POS+5)
	ldy #[[0+O_POS]+5]
	lda (rIYL),y
; cp 35
	cmp #<35
; ret nc
	bcc *+3
	rts
; cp 8
	cmp #<8
; ret c
	bcs *+3
	rts
; ld a,(hostCnt)
	lda hostCnt
; or a
	tax
; ret nz
	beq *+3
	rts
; call closeXY
	jsr closeXY
; cp 11
	cmp #<11
; ret nc
	bcc *+3
	rts
; jp toDocking
	jmp toDocking
rightAxis
; ld h,high SQ8
	ldx #<[>SQ8]
	stx rH
; CROSS cRx,iy+O_UP+3,iy+O_NOSE+5,iy+O_UP+5,iy+O_NOSE+3
	ldy #[[0+O_UP]+5]
	lda (rIYL),y
	sta mulA
	ldy #[[0+O_NOSE]+3]
	lda (rIYL),y
	sta mulB
	ldy #[[0+O_UP]+3]
	lda (rIYL),y
	sta mulC
	ldy #[[0+O_NOSE]+5]
	lda (rIYL),y
	sta mulD
	jsr z_cross
	sta cRx
; CROSS cRy,iy+O_UP+5,iy+O_NOSE+1,iy+O_UP+1,iy+O_NOSE+5
	ldy #[[0+O_UP]+1]
	lda (rIYL),y
	sta mulA
	ldy #[[0+O_NOSE]+5]
	lda (rIYL),y
	sta mulB
	ldy #[[0+O_UP]+5]
	lda (rIYL),y
	sta mulC
	ldy #[[0+O_NOSE]+1]
	lda (rIYL),y
	sta mulD
	jsr z_cross
	sta cRy
; CROSS cRz,iy+O_UP+1,iy+O_NOSE+3,iy+O_UP+3,iy+O_NOSE+1
	ldy #[[0+O_UP]+3]
	lda (rIYL),y
	sta mulA
	ldy #[[0+O_NOSE]+1]
	lda (rIYL),y
	sta mulB
	ldy #[[0+O_UP]+1]
	lda (rIYL),y
	sta mulC
	ldy #[[0+O_NOSE]+3]
	lda (rIYL),y
	sta mulD
	jsr z_cross
	sta cRz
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
; ld de,cRx
	ldx #<cRx
	stx rE
	ldx #>cRx
	stx rD
; ld b,3
	ldx #<3
	stx rB
rightAxis__l
; ld (hl),0
	lda #<0
	ldy #0
	sta (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(de)
	lda (rE),y
; ld (hl),a
	sta (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; inc de
	inc rE
	bne *+4
	inc rD
; djnz .l
	dec rB
	jne rightAxis__l
; ret
	rts
jumpDrive
; ld a,(jumpT)
	lda jumpT
; or a
	tax
; jr nz,.count
	jne jumpDrive__count
; ld a,(btnNew)
	lda btnNew
; bit BT_JUMP,a
	sta tA
	lda #128
	and tA
	sta ZF
; ret z
	bne *+3
	rts
; ld a,(course)
	lda course
; cp 255
	sta tA
	sec
	sbc #<255
	sta ZF
	lda tA
; ld hl,mNoCourse
	ldx #<mNoCourse
	stx rL
	ldx #>mNoCourse
	stx rH
; jr z,.say
	ldx ZF
	jeq jumpDrive__say
; ld a,(hostCnt)
	lda hostCnt
; or a
	sta ZF
; ld hl,mLocked
	ldx #<mLocked
	stx rL
	ldx #>mLocked
	stx rH
; jr nz,.say
	ldx ZF
	jne jumpDrive__say
; ld a,(courseLy)
	lda courseLy
; ld c,a
	sta rC
; ld a,(fuel)
	lda fuel
; cp c
	cmp rC
; ld hl,mNoFuel
	ldx #<mNoFuel
	stx rL
	ldx #>mNoFuel
	stx rH
; jr c,.say
	jcc jumpDrive__say
; ld a,150
	lda #<150
; ld (jumpT),a
	sta jumpT
; ld a,SFX_CHARGE
	lda #<SFX_CHARGE
; call sfx
	jsr sfx
; ld hl,mJump
	ldx #<mJump
	stx rL
	ldx #>mJump
	stx rH
jumpDrive__say
; ld c,#46
	ldx #<$46
	stx rC
; jp say
	jmp say
jumpDrive__count
; ld c,a
	sta rC
; ld a,(dt)
	lda dt
; ld b,a
	sta rB
; ld a,c
	lda rC
; sub b
	sec
	sbc rB
; jr z,.now
	jeq jumpDrive__now
; jr c,.now
	jcc jumpDrive__now
; ld (jumpT),a
	sta jumpT
; ret
	rts
jumpDrive__now
; xor a
	lda #0
; ld (jumpT),a
	sta jumpT
; jp toHyper
	jmp toHyper
keepSky
; xor a
	lda #0
; ld (litSet),a
	sta litSet
; ld hl,skyEnds
	ldx #<skyEnds
	stx rL
	ldx #>skyEnds
	stx rH
; ld a,(bufno)
	lda bufno
; or a
	tax
; jr nz,.other
	jne keepSky__other
; ld hl,skyEnds+3
	ldx #<[skyEnds+3]
	stx rL
	ldx #>[skyEnds+3]
	stx rH
keepSky__other
; ld de,(skyEnd)
	ldx skyEnd
	stx rE
	ldx skyEnd+1
	stx rD
; ld (hl),e
	lda rE
	ldy #0
	sta (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld (hl),d
	txa
	sta (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(skyHurt)
	lda skyHurt
; ld (hl),a
	sta (rL),y
; xor a
	lda #0
; ld (SB_NEB+SB_SKIP),a
	sta 0+[SB_NEB+SB_SKIP]
; ld (SB_SUN+SB_SKIP),a
	sta 0+[SB_SUN+SB_SKIP]
; ld (SB_PLANET+SB_SKIP),a
	sta 0+[SB_PLANET+SB_SKIP]
; ld (SB_GALAXY+SB_SKIP),a
	sta 0+[SB_GALAXY+SB_SKIP]
; ld (plotNote),a
	sta plotNote
; call .cover
	jsr keepSky__cover
; ld (skyHurt),a
	sta skyHurt
; ld a,(turning)
	lda turning
; or a
	tax
; jr nz,.moved
	jne keepSky__moved
; ld hl,SKYOBJ
	ldx #<SKYOBJ
	stx rL
	ldx #>SKYOBJ
	stx rH
; ld de,skyOld
	ldx #<skyOld
	stx rE
	ldx #>skyOld
	stx rD
; ld c,4
	ldx #<4
	stx rC
keepSky__body
; ld b,SO_FLAGS+1
	ldx #<[SO_FLAGS+1]
	stx rB
keepSky__cmp
; ld a,(de)
	ldy #0
	lda (rE),y
; cp (hl)
	cmp (rL),y
; jp nz,.new
	jne keepSky__new
; inc de
	inc rE
	bne *+4
	inc rD
; inc l
	inc rL
; djnz .cmp
	dec rB
	jne keepSky__cmp
; ld a,l
	lda rL
; add a,SB_SIZE-SO_FLAGS-1
	clc
	adc #<[[SB_SIZE-SO_FLAGS]-1]
; ld l,a
	sta rL
; dec c
	dec rC
; jr nz,.body
	jne keepSky__body
; ld hl,skyMark
	ldx #<skyMark
	stx rL
	ldx #>skyMark
	stx rH
; ld b,4
	ldx #<4
	stx rB
keepSky__cmpm
; ld a,(de)
	lda (rE),y
; cp (hl)
	cmp (rL),y
; jr nz,.new
	jne keepSky__new
; inc de
	inc rE
	bne *+4
	inc rD
; inc hl
	inc rL
	bne *+4
	inc rH
; djnz .cmpm
	dec rB
	jne keepSky__cmpm
; ld a,(skyStill)
	lda skyStill
; inc a
	clc
	adc #1
; cp 3
	cmp #<3
; jr c,.count
	jcc keepSky__count
; ld a,2
	lda #<2
keepSky__count
; ld (skyStill),a
	sta skyStill
; cp 2
	cmp #<2
; jr c,.all
	jcc keepSky__all
; ld hl,skyEnds
	ldx #<skyEnds
	stx rL
	ldx #>skyEnds
	stx rH
; ld a,(bufno)
	lda bufno
; or a
	tax
; jr z,.this
	jeq keepSky__this
; ld hl,skyEnds+3
	ldx #<[skyEnds+3]
	stx rL
	ldx #>[skyEnds+3]
	stx rH
keepSky__this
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
; ld a,d
; or a
	tax
; jr z,.all
	jeq keepSky__all
; ld (dlist),de
	ldx rE
	stx dlist
	ldx rD
	stx dlist+1
; ld (skyEnd),de
	ldx rE
	stx skyEnd
	ldx rD
	stx skyEnd+1
; ld a,(hl)
	lda (rL),y
; or a
	tax
; jr nz,.hurt
	jne keepSky__hurt
; scf
	sec
; ret
	rts
keepSky__moved
; ld a,255
	lda #<255
; ld (skyOld+SO_R),a
	sta 0+[skyOld+SO_R]
; jr .zero
	jmp keepSky__zero
keepSky__new
; ld hl,SKYOBJ
	ldx #<SKYOBJ
	stx rL
	ldx #>SKYOBJ
	stx rH
; ld de,skyOld
	ldx #<skyOld
	stx rE
	ldx #>skyOld
	stx rD
; ld a,4
	lda #<4
keepSky__copy
; ld bc,SO_FLAGS+1
	ldx #<[SO_FLAGS+1]
	stx rC
	ldx #>[SO_FLAGS+1]
	stx rB
; ldir
	jsr z_ldir
; ld c,SB_SIZE-SO_FLAGS-1
	ldx #<[[SB_SIZE-SO_FLAGS]-1]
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
; dec a
	sec
	sbc #1
; jr nz,.copy
	jne keepSky__copy
; ld hl,skyMark
	ldx #<skyMark
	stx rL
	ldx #>skyMark
	stx rH
; ld c,4
	ldx #<4
	stx rC
; ldir
	jsr z_ldir
keepSky__zero
; xor a
	lda #0
; ld (skyStill),a
	sta skyStill
keepSky__all
; ld a,(bufno)
	lda bufno
; add a,a
	asl @
; add a,high DLIST
	clc
	adc #<[>DLIST]
; ld h,a
	sta rH
; ld l,0
	ldx #<0
	stx rL
; ld (dlist),hl
	stx dlist
	ldx rH
	stx dlist+1
; ret
	rts
keepSky__hurt
; ld hl,DMG
	ldx #<DMG
	stx rL
	ldx #>DMG
	stx rH
; ld b,16
	ldx #<16
	stx rB
; ld a,255
	lda #<255
keepSky__h1
; ld (hl),a
	sta (rL),y
; inc l
	inc rL
; djnz .h1
	dec rB
	jne keepSky__h1
; ld b,16
	ldx #<16
	stx rB
; xor a
	lda #0
keepSky__h2
; ld (hl),a
	sta (rL),y
; inc l
	inc rL
; djnz .h2
	dec rB
	jne keepSky__h2
; ld b,high DMG
	ldx #<[>DMG]
	stx rB
keepSky__run
; ld a,(de)
	lda (rE),y
; or a
	tax
; jr z,.found
	jeq keepSky__found
; inc de
	inc rE
	bne *+4
	inc rD
; ld l,a
	sta rL
; ld a,(de)
	lda (rE),y
; inc de
	inc rE
	bne *+4
	inc rD
; ld c,a
	sta rC
; ld h,b
	ldx rB
	stx rH
; ld a,(hl)
	lda (rL),y
; cp c
	cmp rC
; jr c,.n1
	jcc keepSky__n1
; ld (hl),c
	lda rC
	sta (rL),y
keepSky__n1
; set 4,l
	lda rL
	ora #16
	sta rL
; ld a,(de)
	lda (rE),y
; inc de
	inc rE
	bne *+4
	inc rD
; add a,c
	clc
	adc rC
; cp (hl)
	cmp (rL),y
; jr c,.run
	jcc keepSky__run
; ld (hl),a
	sta (rL),y
; jr .run
	jmp keepSky__run
keepSky__found
; ld ix,SKYOBJ
	ldx #<SKYOBJ
	stx rIXL
	ldx #>SKYOBJ
	stx rIXH
; ld bc,4*256
	ldx #<[4*256]
	stx rC
	ldx #>[4*256]
	stx rB
keepSky__look
; push bc
	lda rB
	pha
	lda rC
	pha
; call .touch
	jsr keepSky__touch
; pop bc
	pla
	sta rC
	pla
	sta rB
; sbc a,a
	lda #0
	sbc #0
; inc a
	clc
	adc #1
	sta ZF
; ld (ix+SB_SKIP),a
	ldy #[0+SB_SKIP]
	sta (rIXL),y
; jr nz,.no
	ldx ZF
	jne keepSky__no
; inc c
	inc rC
keepSky__no
; ld de,SB_SIZE
	ldx #<SB_SIZE
	stx rE
	ldx #>SB_SIZE
	stx rD
; add ix,de
	clc
	lda rIXL
	adc rE
	sta rIXL
	lda rIXH
	adc rD
	sta rIXH
; djnz .look
	dec rB
	jne keepSky__look
; ld a,c
	lda rC
; or a
	tax
; scf
	sec
; ret z
	bne *+3
	rts
; ld a,1
	lda #<1
; ld (skyMode),a
	sta skyMode
; or a
	clc
; ret
	rts
keepSky__touch
; ld a,(ix+SO_R)
	ldy #[0+SO_R]
	lda (rIXL),y
; or a
	tax
	sec
; ret z
	bne *+3
	rts
; ld l,(ix+SO_CX)
	tax
	ldy #[0+SO_CX]
	lda (rIXL),y
	sta rL
; ld h,(ix+SO_CX+1)
	ldy #[[0+SO_CX]+1]
	lda (rIXL),y
	sta rH
	txa
; ld b,32
	ldx #<32
	stx rB
; call .span
	jsr keepSky__span
; push bc
	tax
	lda rB
	pha
	lda rC
	pha
; ld l,(ix+SO_CY)
	ldy #[0+SO_CY]
	lda (rIXL),y
	sta rL
; ld h,(ix+SO_CY+1)
	ldy #[[0+SO_CY]+1]
	lda (rIXL),y
	sta rH
	txa
; ld b,VROWS
	ldx #<VROWS
	stx rB
; call .span
	jsr keepSky__span
; pop de
	pla
	sta rE
	pla
	sta rD
; ld a,b
	lda rB
; sub c
	sec
	sbc rC
; ret z
	bne *+3
	rts
; ld b,a
	sta rB
; ld a,c
	lda rC
; add a,low DMG
	clc
	adc #<[<DMG]
; ld l,a
	sta rL
; ld h,high DMG
	ldx #<[>DMG]
	stx rH
keepSky__row
; ld a,(hl)
	ldy #0
	lda (rL),y
; cp d
	cmp rD
; jr nc,.out
	jcs keepSky__out
; set 4,l
	lda rL
	ora #16
	sta rL
; ld a,e
	lda rE
; cp (hl)
	cmp (rL),y
; ret c
	bcs *+3
	rts
; res 4,l
	tax
	lda rL
	and #239
	sta rL
	txa
keepSky__out
; inc l
	inc rL
; djnz .row
	dec rB
	jne keepSky__row
; or a
	sec
; ret
	rts
keepSky__span
; ld e,(ix+SO_R)
	tax
	ldy #[0+SO_R]
	lda (rIXL),y
	sta rE
	txa
; ld d,0
	ldx #<0
	stx rD
; push hl
	tax
	lda rH
	pha
	lda rL
	pha
; or a
	sec
; sbc hl,de
	sbc rE
	sta rL
	lda rH
	sbc rD
	sta rH
; call .cell
	jsr keepSky__cell
; ld c,a
	sta rC
; pop hl
	pla
	sta rL
	pla
	sta rH
; ld a,e
	lda rE
; add a,8
	clc
	adc #<8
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
; call .cell
	jsr keepSky__cell
; ld b,a
	sta rB
; ret
	rts
keepSky__cell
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
; or a
	tax
; jp p,.lim
	jpl keepSky__lim
; xor a
	lda #0
keepSky__lim
; cp b
	cmp rB
; ret c
	bcs *+3
	rts
; ld a,b
	lda rB
; ret
	rts
keepSky__cover
; ld hl,0
	ldx #0
	stx rL
; ld (skyMark),hl
	stx skyMark
	stx skyMark+1
; ld a,(viewFlags)
	lda viewFlags
; and VF_CROSS
	and #<VF_CROSS
; ld h,a
	sta rH
; ld (skyMark+2),hl
	stx 0+[skyMark+2]
	sta 0+[skyMark+2]+1
; ld a,(turning)
	lda turning
; or a
	tax
; ret nz
	beq *+3
	rts
; ld hl,(boltPic)
	ldx boltPic
	stx rL
	ldx boltPic+1
	stx rH
; ld a,(boltPic+3)
	lda 0+[boltPic+3]
; or h
	ora rH
; ret nz
	beq *+3
	rts
; ld hl,ORDER+1
	ldx #<[ORDER+1]
	stx rL
	ldx #>[ORDER+1]
	stx rH
keepSky__obj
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
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,d
; or a
	tax
; jr z,.marks
	jeq keepSky__marks
; push hl
	lda rH
	pha
	lda rL
	pha
; ld iyl,e
	ldx rE
	stx rIYL
; ld iyh,d
	ldx rD
	stx rIYH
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
; ld (.cx+1),hl
	ldx rL
	stx keepSky__cx__imm
	sta keepSky__cx__imm+1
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
; ld (.cy+1),hl
	ldx rL
	stx keepSky__cy__imm
	sta keepSky__cy__imm+1
; ld a,(iy+O_TYPE)
	ldy #[0+O_TYPE]
	lda (rIYL),y
; cp OT_BOOM
	sta tA
	sec
	sbc #<OT_BOOM
	sta ZF
	lda tA
; ld a,(iy+O_SCALE)
	ldy #[0+O_SCALE]
	lda (rIYL),y
; call nz,.size
	ldx ZF
	beq *+5
	jsr keepSky__size
; pop hl
	tax
	pla
	sta rL
	pla
	sta rH
	txa
; or a
	tax
; ret nz
	beq *+3
	rts
; jr .obj
	jmp keepSky__obj
keepSky__marks
; ld a,(brkSize)
	lda brkSize
; or a
	tax
; ret z
	bne *+3
	rts
; ld hl,(brkPos)
	ldx brkPos
	stx rL
	ldx brkPos+1
	stx rH
; ld d,0
	ldx #<0
	stx rD
; ld e,h
	ldx rH
; ld (.cx+1),de
	stx keepSky__cx__imm
	ldx rD
	stx keepSky__cx__imm+1
; ld e,l
	ldx rL
	stx rE
; ld (.cy+1),de
	stx keepSky__cy__imm
	ldx rD
	stx keepSky__cy__imm+1
; ex af,af'
	ldx rA2
	sta rA2
; ld a,#C9
	lda #<$C9
; ld (roundBox),a
	sta roundBox
; ex af,af'
	ldx rA2
	sta rA2
	txa
; call .box
	jsr keepSky__box
; or a
	tax
; ret z
	bne *+3
	rts
; ld a,(ORDER+2)
	lda 0+[ORDER+2]
; or a
	tax
; ret nz
	beq *+3
	rts
; ld hl,(brkPos)
	ldx brkPos
	stx rL
	ldx brkPos+1
	stx rH
; ld (skyMark),hl
	ldx rL
	stx skyMark
	ldx rH
	stx skyMark+1
; ld a,(brkSize)
	lda brkSize
; ld (skyMark+2),a
	sta 0+[skyMark+2]
; ld a,#C9
	lda #<$C9
; ld (plotNote),a
	sta plotNote
; xor a
	lda #0
; ret
	rts
keepSky__size
; ld c,a
	sta rC
; xor a
	lda #0
; ld (roundBox),a
	sta roundBox
; ld a,iyh
	lda rIYH
; sub high OBJS
	sec
	sbc #<[>OBJS]
; or iyl
	ora rIYL
	sta ZF
; ld a,c
	lda rC
; jr nz,.box
	ldx ZF
	jne keepSky__box
; srl c
	lsr rC
; srl c
	lsr rC
; sub c
	sec
	sbc rC
; add a,4
	clc
	adc #<4
keepSky__box
; add a,12
	clc
	adc #<12
; ld c,a
	sta rC
; ld ix,SKYOBJ
	ldx #<SKYOBJ
	stx rIXL
	ldx #>SKYOBJ
	stx rIXH
; ld b,4
	ldx #<4
	stx rB
keepSky__next
; push bc
	lda rB
	pha
	lda rC
	pha
; call .near
	jsr keepSky__near
; pop bc
	pla
	sta rC
	pla
	sta rB
; ld a,1
	lda #<1
; ret c
	bcs *+3
	rts
; ld de,SB_SIZE
	ldx #<SB_SIZE
	stx rE
	ldx #>SB_SIZE
	stx rD
; add ix,de
	clc
	lda rIXL
	adc rE
	sta rIXL
	lda rIXH
	adc rD
	sta rIXH
; djnz .next
	dec rB
	jne keepSky__next
; xor a
	lda #0
; ret
	rts
keepSky__near
; ld a,(ix+SB_KIND)
	ldy #[0+SB_KIND]
	lda (rIXL),y
; or a
	tax
	sec
; ret z
	bne *+3
	rts
; ld a,(ix+SO_R)
	ldy #[0+SO_R]
	lda (rIXL),y
; or a
	tax
	sec
; ret z
	bne *+3
	rts
; add a,c
	clc
	adc rC
; ld b,a
	sta rB
; ld l,(ix+SO_CX)
	tax
	ldy #[0+SO_CX]
	lda (rIXL),y
	sta rL
; ld h,(ix+SO_CX+1)
	ldy #[[0+SO_CX]+1]
	lda (rIXL),y
	sta rH
	txa
keepSky__cx
; ld de,0
	ldx keepSky__cx__imm
	stx rE
	ldx keepSky__cx__imm+1
	stx rD
; call .gap
	jsr keepSky__gap
; ret nc
	bcc *+3
	rts
; ld (.dx+1),a
	sta keepSky__dx__imm
; ld l,(ix+SO_CY)
	tax
	ldy #[0+SO_CY]
	lda (rIXL),y
	sta rL
; ld h,(ix+SO_CY+1)
	ldy #[[0+SO_CY]+1]
	lda (rIXL),y
	sta rH
	txa
keepSky__cy
; ld de,0
	ldx keepSky__cy__imm
	stx rE
	ldx keepSky__cy__imm+1
	stx rD
; call .gap
	jsr keepSky__gap
; ret nc
	bcc *+3
	rts
; ld l,a
	sta rL
; ld a,(roundBox)
	lda roundBox
; or a
	tax
; scf
	clc
; ret nz
	beq *+3
	rts
; ld h,high SQLO
	ldx #<[>SQLO]
	stx rH
; ld e,(hl)
	ldy #0
	lda (rL),y
	sta rE
; inc h
	inc rH
; ld d,(hl)
	lda (rL),y
	sta rD
keepSky__dx
; ld l,0
	ldx keepSky__dx__imm
	stx rL
; ld a,(hl)
	lda (rL),y
; dec h
	dec rH
; ld l,(hl)
	tax
	lda (rL),y
	sta rL
	txa
; ld h,a
	sta rH
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; ld a,b
	lda rB
; add a,3
	clc
	adc #<3
; scf
	clc
; ret m
	bpl *+3
	rts
; ex de,hl
	ldx rE
	ldy rL
	stx rL
	sty rE
	ldx rD
	ldy rH
	sty rD
; ld l,a
	sta rL
; ld h,high SQLO
	ldx #<[>SQLO]
	stx rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; inc h
	inc rH
; ld h,(hl)
	tax
	lda (rL),y
	sta rH
	txa
; ld l,a
	sta rL
; ex de,hl
	ldx rE
	ldy rL
	stx rL
	sty rE
	ldx rD
	ldy rH
	sty rD
; or a
	sec
; sbc hl,de
	lda rL
	sbc rE
	sta rL
	txa
	sbc rD
	sta rH
; ret
	rts
keepSky__gap
; or a
	sec
; sbc hl,de
	lda rL
	sbc rE
	sta rL
	lda rH
	sbc rD
	sta rH
; ld a,h
;;lda rH
; or a
	sta ZF
	sec
; ld a,l
	lda rL
; jr z,.pos
	ldx ZF
	jeq keepSky__pos
; inc h
	inc rH
; ret nz
	beq *+3
	rts
; neg
	eor #$FF
	clc
	adc #1
keepSky__pos
; cp b
	cmp rB
; ret
	rts
cloudR
	dta <[36],<[36],<[36],<[35],<[34],<[32],<[30],<[26],<[24],<[22],<[20],<[17],<[0]
exposure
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
; ld bc,#0300
	ldx #<$0300
	stx rC
	ldx #>$0300
	stx rB
exposure__ship
; ld a,(ix+O_TYPE)
	ldy #[0+O_TYPE]
	lda (rIXL),y
; dec a
	sec
	sbc #1
; jr nz,.next
	jne exposure__next
; ld a,(ix+O_SCALE)
	ldy #[0+O_SCALE]
	lda (rIXL),y
; cp c
	cmp rC
; jr c,.next
	jcc exposure__next
; ld c,a
	sta rC
exposure__next
; add ix,de
	clc
	lda rIXL
	adc rE
	sta rIXL
	lda rIXH
	adc rD
	sta rIXH
; djnz .ship
	dec rB
	jne exposure__ship
; ld hl,crowd
	ldx #<crowd
	stx rL
	ldx #>crowd
	stx rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; or a
	sta ZF
; ld a,NEAR_ON
	lda #<NEAR_ON
; jr z,.near
	ldx ZF
	jeq exposure__near
; ld a,NEAR_OFF
	lda #<NEAR_OFF
exposure__near
; cp c
	cmp rC
; ld a,1
	lda #<1
; jr c,.crowd
	jcc exposure__crowd
; ld a,(hostCnt)
	lda hostCnt
; srl a
	lsr @
exposure__crowd
; ld (hl),a
	sta (rL),y
; or a
	tax
; jr z,.seen
	jeq exposure__seen
; ld b,GLARE_TWO
	ldx #<GLARE_TWO
	stx rB
; ld a,c
	lda rC
; cp NEAR_BIG
	cmp #<NEAR_BIG
; jr c,.seen
	jcc exposure__seen
; ld b,GLARE_NEAR
	ldx #<GLARE_NEAR
	stx rB
exposure__seen
; ld hl,glare
	ldx #<glare
	stx rL
	ldx #>glare
	stx rH
; ld a,(dustMask)
	lda dustMask
; or a
	tax
; jr nz,.calm
	jne exposure__calm
; ld b,(hl)
	lda (rL),y
	sta rB
; ld a,(turning)
	lda turning
; or a
	tax
; jr z,.calm
	jeq exposure__calm
; ld b,GLARE_BOOM
	ldx #<GLARE_BOOM
	stx rB
exposure__calm
; ld a,(OBJS+O_TYPE)
	lda 0+[OBJS+O_TYPE]
; or a
	tax
; jr z,.go
	jeq exposure__go
; ld a,(OBJS+O_SCALE)
	lda 0+[OBJS+O_SCALE]
; or a
	tax
; jr z,.go
	jeq exposure__go
; ld b,GLARE_MAX
	ldx #<GLARE_MAX
	stx rB
exposure__go
; ld a,(dt)
	lda dt
; ld c,a
	sta rC
; ld a,(hl)
	lda (rL),y
; cp b
	cmp rB
; jr nc,.down
	jcs exposure__down
; add a,c
	clc
	adc rC
; add a,c
	clc
	adc rC
; add a,c
	clc
	adc rC
; cp b
	cmp rB
; jr c,.set
	jcc exposure__set
; jr .lim
	jmp exposure__lim
exposure__down
; sub c
	sec
	sbc rC
; jr c,.lim
	jcc exposure__lim
; cp b
	cmp rB
; jr nc,.set
	jcs exposure__set
exposure__lim
; ld a,b
	lda rB
exposure__set
; ld (hl),a
	sta (rL),y
; and #F0
	and #<$F0
; ld b,a
	sta rB
; or 8
	ora #<8
; ld (SB_NEB+SO_FLAGS),a
	sta 0+[SB_NEB+SO_FLAGS]
; ld (SB_GALAXY+SO_FLAGS),a
	sta 0+[SB_GALAXY+SO_FLAGS]
; ld a,b
	lda rB
; rrca
	lsr @
	bcc *+4
	ora #$80
; rrca
	lsr @
	bcc *+4
	ora #$80
; rrca
	lsr @
	bcc *+4
	ora #$80
; rrca
	lsr @
	bcc *+4
	ora #$80
; ld c,a
	sta rC
; add a,low cloudR
	clc
	adc #<[<cloudR]
; ld l,a
	sta rL
; ld h,high cloudR
	ldx #<[>cloudR]
	stx rH
; jr nc,.nc
	jcc exposure__nc
; inc h
	inc rH
exposure__nc
; ld a,(hl)
	lda (rL),y
; ld (SB_NEB+SB_RAD),a
	sta 0+[SB_NEB+SB_RAD]
; ld (SB_GALAXY+SB_RAD),a
	sta 0+[SB_GALAXY+SB_RAD]
; srl c
	lsr rC
; ld a,SUN_R
	lda #<SUN_R
; sub c
	sec
	sbc rC
; ld (SB_SUN+SB_RAD),a
	sta 0+[SB_SUN+SB_RAD]
; ld a,b
	lda rB
; cp GLARE_MAX/3
	cmp #<[GLARE_MAX/3]
; jr nc,.still
	jcs exposure__still
; ld a,(crowd)
	lda crowd
; or a
	sta ZF
; ld a,VF_CROSS|VF_DUST
	lda #<[VF_CROSS|VF_DUST]
; jr z,.dust
	ldx ZF
	jeq exposure__dust
exposure__still
; ld a,VF_CROSS
	lda #<VF_CROSS
exposure__dust
; ld (viewFlags),a
	sta viewFlags
; ld hl,starGroups
	ldx #<starGroups
	stx rL
	ldx #>starGroups
	stx rH
; ld a,(dustMask)
	lda dustMask
; or a
	sta ZF
	clc
; ld a,STARGRP/2
	lda #<[STARGRP/2]
; jr z,.few
	ldx ZF
	jeq exposure__few
; ld a,(picNo)
	lda picNo
; and 7
	and #<7
	clc
; ret nz
	beq *+3
	rts
; ld a,(crowd)
	lda crowd
; or a
	tax
	sta ZF
; ld a,(hl)
	lda (rL),y
; jr z,.more
	ldx ZF
	jeq exposure__more
; cp STARGRP/2
	cmp #<[STARGRP/2]
	jsr flip_carry
; ret z
	bne *+3
	rts
; dec a
	tax
	dex
	txa
; jr .few
	jmp exposure__few
exposure__more
; cp STARGRP
	cmp #<STARGRP
	jsr flip_carry
; ret z
	bne *+3
	rts
; inc a
	tax
	inx
	txa
exposure__few
; ld (hl),a
	sta (rL),y
; ret
	rts
stFlight
; call flyInput
	jsr flyInput
; call engines
	jsr engines
; call guns
	jsr guns
; call launchMissile
	jsr launchMissile
; call jumpDrive
	jsr jumpDrive
; call recharge
	jsr recharge
; call things
	jsr things
; call aiming
	jsr aiming
; call director
	jsr director
; call travel
	jsr travel
; call exposure
	jsr exposure
; call instruments
	jsr x_instruments
; call blip
	jsr blip
; call mood
	jsr mood
; call msgAge
	jsr msgAge
; jp msgTick
	jmp x_msgTick
blip
; ld a,(radarNo)
	lda radarNo
; ld c,a
	sta rC
; ld b,NOBJ
	ldx #<NOBJ
	stx rB
blip__next
; inc c
	inc rC
; ld a,c
	lda rC
; and NOBJ-1
	and #<[NOBJ-1]
; jr z,.this
	jeq blip__this
; ld c,a
	sta rC
; add a,a
	asl @
; add a,a
	asl @
; add a,low BLIPS+3
	clc
	adc #<[[<BLIPS]+3]
; ld l,a
	sta rL
; ld h,high BLIPS
	ldx #<[>BLIPS]
	stx rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; or a
	tax
; jr nz,.this
	jne blip__this
; ld a,c
	lda rC
; rrca
	lsr @
	bcc *+4
	ora #$80
; rrca
	lsr @
	bcc *+4
	ora #$80
; ld l,a
	sta rL
; and 1
	and #<1
; add a,high OBJS
	clc
	adc #<[>OBJS]
; ld h,a
	sta rH
; ld a,l
	lda rL
; and #C0
	and #<$C0
; ld l,a
	sta rL
; ld a,(hl)
	lda (rL),y
; or a
	tax
; jr nz,.this
	jne blip__this
; djnz .next
	dec rB
	jne blip__next
blip__this
; dec c
	dec rC
; ld a,c
	lda rC
; and NOBJ-1
	and #<[NOBJ-1]
; ld (radarNo),a
	sta radarNo
; jp radar
	jmp x_radar
toDead
; ld a,LV_DEAD
	lda #<LV_DEAD
; jr toLeave
	jmp toLeave
toDocking
; ld a,LV_DOCK
	lda #<LV_DOCK
; jr toLeave
	jmp toLeave
toHyper
; ld a,LV_HYPER
	lda #<LV_HYPER
toLeave
; ld hl,leave
	ldx #<leave
	stx rL
	ldx #>leave
	stx rH
; inc (hl)
	tax
	ldy #0
	lda (rL),y
	clc
	adc #1
	sta (rL),y
; dec (hl)
	lda (rL),y
	sec
	sbc #1
	sta (rL),y
	sta ZF
	txa
	ldx ZF
; ret nz
	beq *+3
	rts
; ld (hl),a
	sta (rL),y
; ret
	rts
flyInput
; call readInput
	jsr readInput
; call invertKey
	jsr invertKey
; call c,invFlip
	bcc *+5
	jsr invFlip
; ld a,(invY)
	lda invY
; or a
	tax
; ret z
	bne *+3
	rts
; ld hl,stY
	ldx #<stY
	stx rL
	ldx #>stY
	stx rH
; xor a
	lda #0
; sub (hl)
	ldy #0
	sec
	sbc (rL),y
; ld (hl),a
	sta (rL),y
; ret
	rts
invFlip
; ld hl,invY
	ldx #<invY
	stx rL
	ldx #>invY
	stx rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; cpl
	eor #$FF
; ld (hl),a
	sta (rL),y
; or a
	sta ZF
; ld hl,mInverted
	ldx #<mInverted
	stx rL
	ldx #>mInverted
	stx rH
; jr nz,.say
	ldx ZF
	jne invFlip__say
; ld hl,mNormal
	ldx #<mNormal
	stx rL
	ldx #>mNormal
	stx rH
invFlip__say
; ld c,#45
	ldx #<$45
	stx rC
; jp say
	jmp say
