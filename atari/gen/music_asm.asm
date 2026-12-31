; written by tools/translate.py
musicTick
; ld a,(musReq)
	lda musReq
; or a
	tax
; call nz,startSong
	beq *+5
	jsr startSong
musicTick__count
; ld a,1
	lda musicTick__count__imm
; dec a
	sec
	sbc #1
; jr nz,.same
	jne musicTick__same
; push ix
	lda m_rIXH
	pha
	lda m_rIXL
	pha
; ld ix,chA
	ldx #<chA
	stx m_rIXL
	ldx #>chA
	stx m_rIXH
; call row
	jsr row
; ld ix,chB
	ldx #<chB
	stx m_rIXL
	ldx #>chB
	stx m_rIXH
; call row
	jsr row
; ld ix,chC
	ldx #<chC
	stx m_rIXL
	ldx #>chC
	stx m_rIXH
; call row
	jsr row
; pop ix
	pla
	sta m_rIXL
	pla
	sta m_rIXH
musicTick__speed
; ld a,6
	lda musicTick__speed__imm
musicTick__same
; ld (.count+1),a
	sta musicTick__count__imm
; ld b,#38
	ldx #<$38
	stx m_rB
; ld hl,(chA+CH_STEP)
	ldx 0+[chA+CH_STEP]
	stx m_rL
	ldx 0+[chA+CH_STEP]+1
	stx m_rH
tmp_1_8
; ld a,(hl)
	ldy #0
	lda (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; or a
	tax
; jp p,2F
	jpl tmp_2_9
; and 127
	and #<127
	sec
; ld e,a
	sta m_rE
; ld d,0
	ldx #<0
	stx m_rD
; sbc hl,de
	lda m_rL
	sbc m_rE
	sta m_rL
	lda m_rH
	sbc m_rD
	sta m_rH
; jr 1B
	jmp tmp_1_8
tmp_2_9
; ld c,a
	sta m_rC
; and 15
	and #<15
; ld (AYB+8+0),a
	sta 0+[[AYB+8]+0]
; bit 4,c
	lda m_rC
	and #16
	sta m_ZF
; jr z,3F
	jeq tmp_3_10
; res 3+0,b
	lda m_rB
	and #247
	sta m_rB
; ld a,(hl)
	lda (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld (AYB+6),a
	sta 0+[AYB+6]
tmp_3_10
; bit 5,c
	lda m_rC
	and #32
	sta m_ZF
; jr z,5F
	jeq tmp_5_12
; bit 4,c
	lda m_rC
	and #16
	sta m_ZF
; jr nz,4F
	jne tmp_4_11
; ld a,16
	lda #<16
; ld (AYB+8+0),a
	sta 0+[[AYB+8]+0]
; jr 5F
	jmp tmp_5_12
tmp_4_11
; set 0,b
	lda m_rB
	ora #1
	sta m_rB
tmp_5_12
; ld a,(chA+CH_NOTE)
	lda 0+[chA+CH_NOTE]
; add a,(hl)
	clc
	adc (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld (chA+CH_STEP),hl
	ldx m_rL
	stx 0+[chA+CH_STEP]
	ldx m_rH
	stx 0+[chA+CH_STEP]+1
; add a,a
	asl @
; add a,low noteTab
	clc
	adc #<[<noteTab]
; ld l,a
	sta m_rL
; ld h,high noteTab
	ldx #<[>noteTab]
	stx m_rH
; ld e,(hl)
	lda (m_rL),y
	sta m_rE
; inc l
	inc m_rL
; ld d,(hl)
	lda (m_rL),y
	sta m_rD
; bit 6,c
	lda m_rC
	and #64
	sta m_ZF
; call nz,vibrato
	beq *+5
	jsr vibrato
; ld (AYB+2*0),de
	ldx m_rE
	stx 0+[AYB+[2*0]]
	ldx m_rD
	stx 0+[AYB+[2*0]]+1
; ld hl,(chB+CH_STEP)
	ldx 0+[chB+CH_STEP]
	stx m_rL
	ldx 0+[chB+CH_STEP]+1
	stx m_rH
tmp_1_13
; ld a,(hl)
	ldy #0
	lda (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; or a
	tax
; jp p,2F
	jpl tmp_2_14
; and 127
	and #<127
	sec
; ld e,a
	sta m_rE
; ld d,0
	ldx #<0
	stx m_rD
; sbc hl,de
	lda m_rL
	sbc m_rE
	sta m_rL
	lda m_rH
	sbc m_rD
	sta m_rH
; jr 1B
	jmp tmp_1_13
tmp_2_14
; ld c,a
	sta m_rC
; and 15
	and #<15
; ld (AYB+8+1),a
	sta 0+[[AYB+8]+1]
; bit 4,c
	lda m_rC
	and #16
	sta m_ZF
; jr z,3F
	jeq tmp_3_15
; res 3+1,b
	lda m_rB
	and #239
	sta m_rB
; ld a,(hl)
	lda (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld (AYB+6),a
	sta 0+[AYB+6]
tmp_3_15
; bit 5,c
	lda m_rC
	and #32
	sta m_ZF
; jr z,5F
	jeq tmp_5_17
; bit 4,c
	lda m_rC
	and #16
	sta m_ZF
; jr nz,4F
	jne tmp_4_16
; ld a,16
	lda #<16
; ld (AYB+8+1),a
	sta 0+[[AYB+8]+1]
; jr 5F
	jmp tmp_5_17
tmp_4_16
; set 1,b
	lda m_rB
	ora #2
	sta m_rB
tmp_5_17
; ld a,(chB+CH_NOTE)
	lda 0+[chB+CH_NOTE]
; add a,(hl)
	clc
	adc (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld (chB+CH_STEP),hl
	ldx m_rL
	stx 0+[chB+CH_STEP]
	ldx m_rH
	stx 0+[chB+CH_STEP]+1
; add a,a
	asl @
; add a,low noteTab
	clc
	adc #<[<noteTab]
; ld l,a
	sta m_rL
; ld h,high noteTab
	ldx #<[>noteTab]
	stx m_rH
; ld e,(hl)
	lda (m_rL),y
	sta m_rE
; inc l
	inc m_rL
; ld d,(hl)
	lda (m_rL),y
	sta m_rD
; bit 6,c
	lda m_rC
	and #64
	sta m_ZF
; call nz,vibrato
	beq *+5
	jsr vibrato
; ld (AYB+2*1),de
	ldx m_rE
	stx 0+[AYB+[2*1]]
	ldx m_rD
	stx 0+[AYB+[2*1]]+1
; ld hl,(chC+CH_STEP)
	ldx 0+[chC+CH_STEP]
	stx m_rL
	ldx 0+[chC+CH_STEP]+1
	stx m_rH
tmp_1_18
; ld a,(hl)
	ldy #0
	lda (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; or a
	tax
; jp p,2F
	jpl tmp_2_19
; and 127
	and #<127
	sec
; ld e,a
	sta m_rE
; ld d,0
	ldx #<0
	stx m_rD
; sbc hl,de
	lda m_rL
	sbc m_rE
	sta m_rL
	lda m_rH
	sbc m_rD
	sta m_rH
; jr 1B
	jmp tmp_1_18
tmp_2_19
; ld c,a
	sta m_rC
; and 15
	and #<15
; ld (AYB+8+2),a
	sta 0+[[AYB+8]+2]
; bit 4,c
	lda m_rC
	and #16
	sta m_ZF
; jr z,3F
	jeq tmp_3_20
; res 3+2,b
	lda m_rB
	and #223
	sta m_rB
; ld a,(hl)
	lda (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld (AYB+6),a
	sta 0+[AYB+6]
tmp_3_20
; bit 5,c
	lda m_rC
	and #32
	sta m_ZF
; jr z,5F
	jeq tmp_5_22
; bit 4,c
	lda m_rC
	and #16
	sta m_ZF
; jr nz,4F
	jne tmp_4_21
; ld a,16
	lda #<16
; ld (AYB+8+2),a
	sta 0+[[AYB+8]+2]
; jr 5F
	jmp tmp_5_22
tmp_4_21
; set 2,b
	lda m_rB
	ora #4
	sta m_rB
tmp_5_22
; ld a,(chC+CH_NOTE)
	lda 0+[chC+CH_NOTE]
; add a,(hl)
	clc
	adc (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld (chC+CH_STEP),hl
	ldx m_rL
	stx 0+[chC+CH_STEP]
	ldx m_rH
	stx 0+[chC+CH_STEP]+1
; add a,a
	asl @
; add a,low noteTab
	clc
	adc #<[<noteTab]
; ld l,a
	sta m_rL
; ld h,high noteTab
	ldx #<[>noteTab]
	stx m_rH
; ld e,(hl)
	lda (m_rL),y
	sta m_rE
; inc l
	inc m_rL
; ld d,(hl)
	lda (m_rL),y
	sta m_rD
; bit 6,c
	lda m_rC
	and #64
	sta m_ZF
; call nz,vibrato
	beq *+5
	jsr vibrato
; ld (AYB+2*2),de
	ldx m_rE
	stx 0+[AYB+[2*2]]
	ldx m_rD
	stx 0+[AYB+[2*2]]+1
; ld a,b
	lda m_rB
; ld (AYB+7),a
	sta 0+[AYB+7]
; ld a,(sfxReq)
	lda sfxReq
; or a
	tax
; call nz,startFx
	beq *+5
	jsr startFx
; ld a,(fxLeft)
	lda fxLeft
; or a
	tax
; jr z,.engine
	jeq musicTick__engine
; call effect
	jsr effect
; jr .chip
	jmp musicTick__chip
musicTick__engine
; ld a,(roar)
	lda roar
; or a
	tax
; jr z,.chip
	jeq musicTick__chip
; ld c,a
	sta m_rC
; add a,3
	clc
	adc #<3
; ld (AYB+10),a
	sta 0+[AYB+10]
; ld a,24
	lda #<24
; sub c
	sec
	sbc m_rC
; sub c
	sec
	sbc m_rC
; ld (AYB+6),a
	sta 0+[AYB+6]
; ld a,(AYB+7)
	lda 0+[AYB+7]
; or %100
	ora #<%100
; and %011111
	and #<%011111
; ld (AYB+7),a
	sta 0+[AYB+7]
musicTick__chip
; jp pokeyOut
	jmp pokeyOut
vibrato
; ld a,(ticks)
	lda ticks
; rrca
	lsr @
; and 3
	and #<3
; ld l,a
	sta m_rL
; ld a,e
	lda m_rE
; dec l
	dec m_rL
; jr nz,.n1
	jne vibrato__n1
; add a,2
	clc
	adc #<2
; jr nc,.ok
	jcc vibrato__ok
; inc d
	inc m_rD
; jr .ok
	jmp vibrato__ok
vibrato__n1
; dec l
	dec m_rL
; dec l
	dec m_rL
; jr nz,.ok
	jne vibrato__ok
; sub 2
	sec
	sbc #<2
; jr nc,.ok
	jcs vibrato__ok
; dec d
	dec m_rD
vibrato__ok
; ld e,a
	sta m_rE
; ret
	rts
row
; dec (ix+CH_ROWS)
	ldy #[0+CH_ROWS]
	lda (m_rIXL),y
	sec
	sbc #1
	sta (m_rIXL),y
	sta m_ZF
; ret nz
	beq *+3
	rts
; ld l,(ix+CH_PTR)
	ldy #[0+CH_PTR]
	lda (m_rIXL),y
	sta m_rL
; ld h,(ix+CH_PTR+1)
	ldy #[[0+CH_PTR]+1]
	lda (m_rIXL),y
	sta m_rH
row__next
; ld a,(hl)
	ldy #0
	lda (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; cp 96
	cmp #<96
; jr c,.note
	jcc row__note
; cp 112
	cmp #<112
; jr c,.ins
	jcc row__ins
; cp 176
	cmp #<176
; jr c,.len
	jcc row__len
; jr nz,.end
	jne row__end
; ld de,insNone
	ldx #<insNone
	stx m_rE
	ldx #>insNone
	stx m_rD
; jr .play
	jmp row__play
row__len
; sub 111
	sec
	sbc #<111
; ld (ix+CH_LEN),a
	ldy #[0+CH_LEN]
	sta (m_rIXL),y
; jr .next
	jmp row__next
row__ins
; add a,a
	asl @
; add a,low (insTab-192)
	clc
	adc #<[<[insTab-192]]
; ld e,a
	sta m_rE
; ld d,high insTab
	ldx #<[>insTab]
	stx m_rD
; ld a,(de)
	lda (m_rE),y
; ld (ix+CH_START),a
	ldy #[0+CH_START]
	sta (m_rIXL),y
; inc e
	inc m_rE
; ld a,(de)
	ldy #0
	lda (m_rE),y
; ld (ix+CH_START+1),a
	ldy #[[0+CH_START]+1]
	sta (m_rIXL),y
; jr .next
	jmp row__next
row__note
; add a,(ix+CH_TRANS)
	ldy #[0+CH_TRANS]
	clc
	adc (m_rIXL),y
; ld (ix+CH_NOTE),a
	ldy #[0+CH_NOTE]
	sta (m_rIXL),y
; ld e,(ix+CH_START)
	ldy #[0+CH_START]
	lda (m_rIXL),y
	sta m_rE
; ld d,(ix+CH_START+1)
	ldy #[[0+CH_START]+1]
	lda (m_rIXL),y
	sta m_rD
row__play
; ld (ix+CH_STEP),e
	lda m_rE
	ldy #[0+CH_STEP]
	sta (m_rIXL),y
; ld (ix+CH_STEP+1),d
	lda m_rD
	ldy #[[0+CH_STEP]+1]
	sta (m_rIXL),y
; ld a,(ix+CH_LEN)
	ldy #[0+CH_LEN]
	lda (m_rIXL),y
; ld (ix+CH_ROWS),a
	ldy #[0+CH_ROWS]
	sta (m_rIXL),y
; ld (ix+CH_PTR),l
	lda m_rL
	ldy #[0+CH_PTR]
	sta (m_rIXL),y
; ld (ix+CH_PTR+1),h
	lda m_rH
	ldy #[[0+CH_PTR]+1]
	sta (m_rIXL),y
; ret
	rts
row__end
; ld l,(ix+CH_LIST)
	ldy #[0+CH_LIST]
	lda (m_rIXL),y
	sta m_rL
; ld h,(ix+CH_LIST+1)
	ldy #[[0+CH_LIST]+1]
	lda (m_rIXL),y
	sta m_rH
row__list
; ld a,(hl)
	ldy #0
	lda (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; cp 128
	cmp #<128
; jr c,.pattern
	jcc row__pattern
; cp 254
	cmp #<254
; jr nc,.loop
	jcs row__loop
; sub 160
	sec
	sbc #<160
; ld (ix+CH_TRANS),a
	ldy #[0+CH_TRANS]
	sta (m_rIXL),y
; jr .list
	jmp row__list
row__loop
; jr nz,.again
	jne row__again
; ld (ix+CH_LOOP),l
	lda m_rL
	ldy #[0+CH_LOOP]
	sta (m_rIXL),y
; ld (ix+CH_LOOP+1),h
	lda m_rH
	ldy #[[0+CH_LOOP]+1]
	sta (m_rIXL),y
; jr .list
	jmp row__list
row__again
; ld l,(ix+CH_LOOP)
	ldy #[0+CH_LOOP]
	lda (m_rIXL),y
	sta m_rL
; ld h,(ix+CH_LOOP+1)
	ldy #[[0+CH_LOOP]+1]
	lda (m_rIXL),y
	sta m_rH
; jp .list
	jmp row__list
row__pattern
; ld (ix+CH_LIST),l
	tax
	lda m_rL
	ldy #[0+CH_LIST]
	sta (m_rIXL),y
; ld (ix+CH_LIST+1),h
	lda m_rH
	ldy #[[0+CH_LIST]+1]
	sta (m_rIXL),y
	txa
; ld l,a
	sta m_rL
; ld h,0
	ldx #<0
	stx m_rH
; add hl,hl
	asl m_rL
	rol m_rH
; ld de,patTab
	ldx #<patTab
	stx m_rE
	ldx #>patTab
	stx m_rD
; add hl,de
	clc
	lda m_rL
	adc m_rE
	sta m_rL
	lda m_rH
	adc m_rD
	sta m_rH
; ld a,(hl)
	ldy #0
	lda (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld h,(hl)
	tax
	lda (m_rL),y
	sta m_rH
	txa
; ld l,a
	sta m_rL
; jp .next
	jmp row__next
startSong
; ld c,a
	sta m_rC
; xor a
	lda #0
; ld (musReq),a
	sta musReq
; ld a,c
	lda m_rC
; ld hl,musNow
	ldx #<musNow
	stx m_rL
	ldx #>musNow
	stx m_rH
; cp (hl)
	ldy #0
	cmp (m_rL),y
; ret z
	bne *+3
	rts
; ld (hl),a
	sta (m_rL),y
; ld l,a
	sta m_rL
; ld h,0
	ldx #<0
	stx m_rH
; ld d,h
	stx m_rD
; ld e,l
	sta m_rE
; add hl,hl
	asl m_rL
	rol m_rH
; add hl,de
	clc
	lda m_rL
	adc m_rE
	sta m_rL
	lda m_rH
	adc m_rD
	sta m_rH
; add hl,hl
	asl m_rL
	rol m_rH
; add hl,de
	clc
	lda m_rL
	adc m_rE
	sta m_rL
	lda m_rH
	adc m_rD
	sta m_rH
; ld de,songs-7
	ldx #<[songs-7]
	stx m_rE
	ldx #>[songs-7]
	stx m_rD
; add hl,de
	clc
	lda m_rL
	adc m_rE
	sta m_rL
	lda m_rH
	adc m_rD
	sta m_rH
; ld a,(hl)
	lda (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld (musicTick.speed+1),a
	sta musicTick__speed__imm
; ld a,1
	lda #<1
; ld (musicTick.count+1),a
	sta musicTick__count__imm
; ld de,chA
	ldx #<chA
	stx m_rE
	ldx #>chA
	stx m_rD
; ld b,3
	ldx #<3
	stx m_rB
startSong__ch
; push bc
	lda m_rB
	pha
	lda m_rC
	pha
; ld c,(hl)
	ldy #0
	lda (m_rL),y
	sta m_rC
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld b,(hl)
	lda (m_rL),y
	sta m_rB
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; push hl
	lda m_rH
	pha
	lda m_rL
	pha
; ex de,hl
	ldx m_rE
	ldy m_rL
	stx m_rL
	ldx m_rD
	ldy m_rH
	stx m_rH
; ld (hl),1
	lda #<1
	ldy #0
	sta (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld de,patEnd
	ldx #<patEnd
	stx m_rE
	ldx #>patEnd
; ld (hl),e
	lda m_rE
	sta (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld (hl),d
	txa
	sta (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld (hl),c
	lda m_rC
	sta (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld (hl),b
	lda m_rB
	sta (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld (hl),c
	lda m_rC
	sta (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld (hl),b
	lda m_rB
	sta (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld (hl),0
	lda #<0
	sta (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld (hl),1
	lda #<1
	sta (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld de,insNone
	ldx #<insNone
	stx m_rE
	ldx #>insNone
	stx m_rD
; ld (hl),e
	lda m_rE
	sta (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld (hl),d
	txa
	sta (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ex de,hl
	ldx m_rE
	ldy m_rL
	sty m_rE
	ldx m_rD
	ldy m_rH
	sty m_rD
; pop hl
	pla
	sta m_rL
	pla
	sta m_rH
; pop bc
	pla
	sta m_rC
	pla
	sta m_rB
; djnz .ch
	dec m_rB
	jne startSong__ch
; ret
	rts
patEnd
	dta <[255]
startFx
; ld c,a
	sta m_rC
; xor a
	lda #0
; ld (sfxReq),a
	sta sfxReq
; ld a,c
	lda m_rC
; add a,a
	asl @
; add a,low (fxTab-2)
	clc
	adc #<[<[fxTab-2]]
; ld l,a
	sta m_rL
; ld h,high fxTab
	ldx #<[>fxTab]
	stx m_rH
; ld a,(hl)
	ldy #0
	lda (m_rL),y
; inc l
	inc m_rL
; ld h,(hl)
	tax
	lda (m_rL),y
	sta m_rH
	txa
; ld l,a
	sta m_rL
; ld a,(fxLeft)
	lda fxLeft
; or a
	sta m_ZF
; ld a,(hl)
	lda (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; jr z,.go
	ldx m_ZF
	jeq startFx__go
; ld c,a
	sta m_rC
; ld a,(fxRank)
	lda fxRank
; cp c
	cmp m_rC
; ret z
	bne *+3
	rts
; ret nc
	bcc *+3
	rts
; ld a,c
	lda m_rC
startFx__go
; ld (fxRank),a
	sta fxRank
; ld (fxNext),hl
	ldx m_rL
	stx fxNext
	ldx m_rH
	stx fxNext+1
; ld a,1
	lda #<1
; ld (fxLeft),a
	sta fxLeft
; ret
	rts
effect
; dec a
	sec
	sbc #1
; ld (fxLeft),a
	sta fxLeft
; jr nz,.run
	jne effect__run
; ld hl,(fxNext)
	ldx fxNext
	stx m_rL
	ldx fxNext+1
	stx m_rH
; ld a,(hl)
	ldy #0
	lda (m_rL),y
; or a
	tax
; ret z
	bne *+3
	rts
; inc a
	clc
	adc #1
; ld (fxLeft),a
	sta fxLeft
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; ld de,fxVol
	ldx #<fxVol
	stx m_rE
	ldx #>fxVol
	stx m_rD
; ld b,8
	ldx #<8
	stx m_rB
tmp_1_23
; ld a,(hl)
	lda (m_rL),y
; ld (de),a
	sta (m_rE),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; inc de
	inc m_rE
	bne *+4
	inc m_rD
; djnz 1B
	dec m_rB
	jne tmp_1_23
; ld (fxNext),hl
	ldx m_rL
	stx fxNext
	ldx m_rH
	stx fxNext+1
; ld a,(fxVol)
	lda fxVol
; and 15
	and #<15
; ld (fxFlags),a
	sta fxFlags
effect__run
; ld hl,fxVol
	ldx #<fxVol
	stx m_rL
	ldx #>fxVol
	stx m_rH
; ld a,(hl)
	ldy #0
	lda (m_rL),y
; rrca
	lsr @
	lsr @
	lsr @
	lsr @
; and 15
	and #<15
; ld (AYB+10),a
	sta 0+[AYB+10]
; ld a,(hl)
	lda (m_rL),y
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; bit 7,(hl)
	tax
	lda (m_rL),y
	and #128
	sta m_ZF
	txa
	ldx m_ZF
; jr nz,.up
	jne effect__up
; sub (hl)
	sec
	sbc (m_rL),y
; jr nc,.v
	jcs effect__v
; xor a
	lda #0
; jr .v
	jmp effect__v
effect__up
; sub (hl)
	sec
	sbc (m_rL),y
; jr c,.v
	jcc effect__v
; ld a,255
	lda #<255
effect__v
; dec hl
	ldx m_rL
	bne *+4
	dec m_rH
	dec m_rL
; ld (hl),a
	sta (m_rL),y
; ld hl,(fxPer)
	ldx fxPer
	stx m_rL
	ldx fxPer+1
	stx m_rH
; ld de,(fxSlide)
	ldx fxSlide
	stx m_rE
	ldx fxSlide+1
	stx m_rD
; ld a,h
	lda m_rH
; and 15
	and #<15
; ld h,a
	sta m_rH
; ld (AYB+4),hl
	ldx m_rL
	stx 0+[AYB+4]
	sta 0+[AYB+4]+1
; add hl,de
	clc
	txa
	adc m_rE
	sta m_rL
	lda m_rH
	adc m_rD
	sta m_rH
; ld (fxPer),hl
	ldx m_rL
	stx fxPer
	ldx m_rH
	stx fxPer+1
; ld a,(AYB+7)
	lda 0+[AYB+7]
; or %100100
	ora #<%100100
	clc
; ld b,a
	sta m_rB
; ld a,(fxFlags)
	lda fxFlags
; rra
	ror @
; jr nc,.nt
	jcc effect__nt
; res 2,b
	tax
	lda m_rB
	and #251
	sta m_rB
	txa
effect__nt
; rra
	ror @
; jr nc,.nn
	jcc effect__nn
; res 5,b
	lda m_rB
	and #223
	sta m_rB
; ld hl,fxNoise
	ldx #<fxNoise
	stx m_rL
	ldx #>fxNoise
	stx m_rH
; ld a,(hl)
	lda (m_rL),y
; ld c,a
	sta m_rC
; rrca
	lsr @
	lsr @
	lsr @
; and 31
	and #<31
; ld (AYB+6),a
	sta 0+[AYB+6]
; ld a,c
	lda m_rC
; inc hl
	inc m_rL
	bne *+4
	inc m_rH
; add a,(hl)
	clc
	adc (m_rL),y
; dec hl
	ldx m_rL
	bne *+4
	dec m_rH
	dec m_rL
; ld (hl),a
	sta (m_rL),y
effect__nn
; ld a,b
	lda m_rB
; ld (AYB+7),a
	sta 0+[AYB+7]
; ret
	rts
fxLeft
	dta <[0]
fxRank
	dta <[0]
fxNext
	dta a(0)
fxFlags
	dta <[0]
fxVol
	dta <[0],<[0]
fxPer
	dta a(0)
fxSlide
	dta a(0)
fxNoise
	dta <[0],<[0]
musNow
	dta <[0]
AYB
	:[14] dta 0
chA
	dta <[1]
	dta a(patEnd),a(listNone),a(listNone)
	dta <[0],<[1]
	dta a(insNone),a(insNone)
	dta <[0]
chB
	dta <[1]
	dta a(patEnd),a(listNone),a(listNone)
	dta <[0],<[1]
	dta a(insNone),a(insNone)
	dta <[0]
chC
	dta <[1]
	dta a(patEnd),a(listNone),a(listNone)
	dta <[0],<[1]
	dta a(insNone),a(insNone)
	dta <[0]
