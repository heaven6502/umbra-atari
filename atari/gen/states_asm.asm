; written by tools/translate.py
game
; ld hl,STARS
	ldx #<STARS
	stx rL
	ldx #>STARS
	stx rH
; ld b,STARGRP*4
	ldx #<[STARGRP*4]
	stx rB
game__st
; push hl
	tax
	lda rH
	pha
	lda rL
	pha
	txa
; call rnd
	jsr rnd
; pop hl
	tax
	pla
	sta rL
	pla
	sta rH
	txa
; ld (hl),a
	ldy #0
	sta (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; djnz .st
	dec rB
	jne game__st
title
; ld sp,STACK
	jsr reset_stack
; ld a,MUS_TITLE
	lda #<MUS_TITLE
; call song
	jsr x_song
; call titleScene
	jsr titleScene
; call play
	jsr play
; call newGame
	jsr newGame
launch
; call cockpit
	jsr cockpit
; ld hl,mLaunch
	ldx #<mLaunch
	stx rL
	ldx #>mLaunch
	stx rH
; ld c,#46
	ldx #<$46
	stx rC
; call say
	jsr x_say
; call typeOut
	jsr typeOut
; xor a
	lda #0
; ld (calmT),a
	sta calmT
; ld a,MUS_SPACE
	lda #<MUS_SPACE
; call song
	jsr x_song
; ld a,SFX_TUNNEL
	lda #<SFX_TUNNEL
; call sfx
	jsr x_sfx
; xor a
	lda #0
; call corridor
	jsr x_corridor
; ld a,(sysNo)
	lda sysNo
; call loadSystem
	jsr x_loadSystem
; ld a,PL_NEAR
	lda #<PL_NEAR
; call planetSize
	jsr x_planetSize
; call clearSpace
	jsr x_clearSpace
; call stationBehind
	jsr stationBehind
; ld hl,300
	ldx #<300
	stx rL
	ldx #>300
	stx rH
; ld (waveT),hl
	ldx rL
	stx waveT
	ldx rH
	stx waveT+1
; ld a,2
	lda #<2
; ld (waves),a
	sta waves
; ld a,(course)
	lda course
; inc a
	clc
	adc #1
	sta ZF
; ld hl,mFirst
	ldx #<mFirst
	stx rL
	ldx #>mFirst
	stx rH
; ld c,#45
	ldx #<$45
	stx rC
; call nz,say
	ldx ZF
	beq *+5
	jsr x_say
fly
; ld a,VF_CROSS|VF_DUST
	lda #<[VF_CROSS|VF_DUST]
; ld (viewFlags),a
	sta viewFlags
; ld hl,stFlight
	ldx #<x_stFlight
	stx rL
	ldx #>x_stFlight
	stx rH
; ld (state),hl
	ldx rL
	stx state
	ldx rH
	stx state+1
; call play
	jsr play
; cp LV_DEAD
	cmp #<LV_DEAD
; jp z,dead
	jeq dead
; cp LV_DOCK
	cmp #<LV_DOCK
; jp z,docking
	jeq docking
; xor a
	lda #0
; ld (viewFlags),a
	sta viewFlags
; ld a,SFX_TUNNEL
	lda #<SFX_TUNNEL
; call sfx
	jsr x_sfx
; call whirl
	jsr x_whirl
; ld hl,courseLy
	ldx #<courseLy
	stx rL
	ldx #>courseLy
	stx rH
; ld a,(fuel)
	lda fuel
; sub (hl)
	ldy #0
	sec
	sbc (rL),y
; ld (fuel),a
	sta fuel
; ld a,(course)
	lda course
; ld (sysNo),a
	sta sysNo
; ld a,255
	lda #<255
; ld (course),a
	sta course
; call newPrices
	jsr newPrices
; ld a,(sysNo)
	lda sysNo
; call loadSystem
	jsr x_loadSystem
; call clearSpace
	jsr x_clearSpace
; ld hl,6500
	ldx #<6500
	stx rL
	ldx #>6500
	stx rH
; ld (wayDist),hl
	ldx rL
	stx wayDist
	ldx rH
	stx wayDist+1
; ld a,(sysNo)
	lda sysNo
; call sysPtr
	jsr x_sysPtr
; ld a,(ix+SY_SKY)
	ldy #[0+SY_SKY]
	lda (rIXL),y
; add a,a
	asl @
; ld c,a
	sta rC
; add a,a
	asl @
; add a,c
	clc
	adc rC
; ld c,a
	sta rC
; ld b,0
	ldx #<0
	stx rB
; ld hl,ways-6
	ldx #<[ways-6]
	stx rL
	ldx #>[ways-6]
; add hl,bc
	clc
	lda rL
	adc rC
	sta rL
	txa
	adc rB
	sta rH
; ld de,wayDir
	ldx #<wayDir
	stx rE
	ldx #>wayDir
	stx rD
; ld c,6
	ldx #<6
	stx rC
; ldir
	jsr z_ldir
; ld a,(danger)
	lda danger
; add a,2
	clc
	adc #<2
; ld (waves),a
	sta waves
; ld hl,250
	ldx #<250
	stx rL
	ldx #>250
	stx rH
; ld (waveT),hl
	ldx rL
	stx waveT
	ldx rH
	stx waveT+1
; ld de,LINEBUF
	ldx #<LINEBUF
	stx rE
	ldx #>LINEBUF
	stx rD
; ld hl,mWelcome
	ldx #<mWelcome
	stx rL
	ldx #>mWelcome
	stx rH
; call copyStr
	jsr copyStr
; call sysName
	jsr sysName
; call copyStr
	jsr copyStr
; call endStr
	jsr endStr
; ld hl,LINEBUF
	ldx #<LINEBUF
	stx rL
	ldx #>LINEBUF
	stx rH
; ld c,#47
	ldx #<$47
	stx rC
; call say
	jsr x_say
; jp fly
	jmp fly
docking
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
; ld bc,accX-rateX-1
	ldx #<[[accX-rateX]-1]
	stx rC
	ldx #>[[accX-rateX]-1]
	stx rB
; ld (hl),0
	lda #<0
	ldy #0
	sta (rL),y
; ldir
	jsr z_ldir
; ld a,STARGRP/2
	lda #<[STARGRP/2]
; ld (starGroups),a
	sta starGroups
; xor a
	lda #0
; ld (viewFlags),a
	sta viewFlags
; ld hl,mDocking
	ldx #<mDocking
	stx rL
	ldx #>mDocking
	stx rH
; ld c,#47
	ldx #<$47
	stx rC
; call say
	jsr x_say
; ld a,MUS_WALTZ
	lda #<MUS_WALTZ
; call song
	jsr x_song
; ld hl,stDocking
	ldx #<stDocking
	stx rL
	ldx #>stDocking
	stx rH
; ld (state),hl
	ldx rL
	stx state
	ldx rH
	stx state+1
; call play
	jsr play
; ld a,SFX_TUNNEL
	lda #<SFX_TUNNEL
; call sfx
	jsr x_sfx
; ld a,1
	lda #<1
; call corridor
	jsr x_corridor
docked
; call dockScene
	jsr dockScene
; ld a,LV_GO
	lda #<LV_GO
; call play
	jsr play
; jp launch
	jmp launch
play
; xor a
	lda #0
; ld (leave),a
	sta leave
play__l
; call flightFrame
	jsr flightFrame
; ld a,(leave)
	lda leave
; or a
	tax
; jr z,.l
	jeq play__l
; ld hl,roar
	ldx #<roar
	stx rL
	ldx #>roar
	stx rH
; ld (hl),0
	tax
	lda #<0
	ldy #0
	sta (rL),y
	txa
; ret
	rts
dead
; xor a
	lda #0
; ld (viewFlags),a
	sta viewFlags
; ld hl,mLost
	ldx #<mLost
	stx rL
	ldx #>mLost
	stx rH
; ld c,#42
	ldx #<$42
	stx rC
; call say
	jsr x_say
; ld a,MUS_OVER
	lda #<MUS_OVER
; call song
	jsr x_song
; ld hl,OBJS
	ldx #<OBJS
	stx rL
	ldx #>OBJS
	stx rH
; ld de,O_SIZE
	ldx #<O_SIZE
	stx rE
	ldx #>O_SIZE
	stx rD
; ld b,NOBJ
	ldx #<NOBJ
	stx rB
dead__s
; ld a,(hl)
	ldy #0
	lda (rL),y
; cp OT_SHOT
	cmp #<OT_SHOT
; jr nz,.ns
	jne dead__ns
; ld (hl),0
	lda #<0
	sta (rL),y
dead__ns
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; djnz .s
	dec rB
	jne dead__s
; ld b,3
	ldx #<3
	stx rB
; ld hl,.booms
	ldx #<dead__booms
	stx rL
	ldx #>dead__booms
	stx rH
dead__b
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
; call newThing
	jsr x_newThing
; pop hl
	pla
	sta rL
	pla
	sta rH
; jr z,.nb
	ldx ZF
	jeq dead__nb
; ld a,OT_BOOM
	lda #<OT_BOOM
; ld (de),a
	ldy #0
	sta (rE),y
; push hl
	lda rH
	pha
	lda rL
	pha
; ld hl,O_AGE
	ldx #<O_AGE
	stx rL
	ldx #>O_AGE
; add hl,de
	clc
	lda rL
	adc rE
	txa
	adc rD
; ld c,b
	ldx rB
; pop hl
	pla
	sta rL
	pla
	sta rH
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
dead__nb
; pop bc
	pla
	sta rC
	pla
	sta rB
; djnz .b
	dec rB
	jne dead__b
; ld a,SFX_BOOM
	lda #<SFX_BOOM
; call sfx
	jsr x_sfx
; ld a,7
	lda #<7
; ld (border),a
	sta border
; ld hl,0
	ldx #0
; ld (timer),hl
	stx timer
	stx timer+1
; ld hl,stDead
	ldx #<stDead
	stx rL
	ldx #>stDead
	stx rH
; ld (state),hl
	ldx rL
	stx state
	ldx rH
	stx state+1
; call play
	jsr play
; jp title
	jmp title
dead__booms
	dta a([0-350]),a(100),a(1300),a(420),a([0-160]),a(1700),a(0),a(260),a(1500)
stDead
; call timing
	jsr timing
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
; ld bc,3
	ldx #<3
	stx rC
	ldx #>3
	stx rB
; ld (hl),0
	lda #<0
	ldy #0
	sta (rL),y
; ldir
	jsr z_ldir
; ld a,(border)
	lda border
; or a
	tax
; jr z,.nb
	jeq stDead__nb
; dec a
	sec
	sbc #1
; ld (border),a
	sta border
stDead__nb
; ld a,3
	lda #<3
; ld (stX),a
	sta stX
; xor a
	lda #0
; ld (stY),a
	sta stY
; call ageBooms
	jsr ageBooms
; call msgTick
	jsr x_msgTick
; ld hl,(timer)
	ldx timer
	stx rL
	ldx timer+1
	stx rH
; ld de,110
	ldx #<110
	stx rE
	ldx #>110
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
; ret c
	bcs *+3
	rts
; ld a,h
	lda rH
; or a
	tax
; jr nz,.wait
	jne stDead__wait
; ld a,l
	lda rL
; cp 5
	cmp #<5
; jr nc,.wait
	jcs stDead__wait
; jp overPage
	jmp overPage
stDead__wait
; call readInput
	jsr readInput
; ld a,(btnNew)
	lda btnNew
; and 1<<BT_FIRE
	and #<[1<<BT_FIRE]
; ret z
	bne *+3
	rts
; ld a,LV_GO
	lda #<LV_GO
; ld (leave),a
	sta leave
; ret
	rts
ageBooms
; ld iy,OBJS
	ldx #<OBJS
	stx rIYL
	ldx #>OBJS
	stx rIYH
; ld b,NOBJ
	ldx #<NOBJ
	stx rB
ageBooms__n
; ld a,(iy+O_TYPE)
	ldy #[0+O_TYPE]
	lda (rIYL),y
; cp OT_BOOM
	cmp #<OT_BOOM
; jr nz,.no
	jne ageBooms__no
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
; jr c,.no
	jcc ageBooms__no
; ld (iy+O_TYPE),0
	tax
	lda #<0
	ldy #[0+O_TYPE]
	sta (rIYL),y
	txa
ageBooms__no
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
; djnz .n
	dec rB
	jne ageBooms__n
; ret
	rts
timing
; ld hl,(timer)
	ldx timer
	stx rL
	ldx timer+1
	stx rH
; ld a,(dt)
	lda dt
; ld e,a
	sta rE
; ld d,0
	ldx #<0
	stx rD
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; ld (timer),hl
	ldx rL
	stx timer
	ldx rH
	stx timer+1
; ret
	rts
newGame
; ld hl,gameVars
	ldx #<gameVars
	stx rL
	ldx #>gameVars
	stx rH
; ld de,gameVars+1
	ldx #<[gameVars+1]
	stx rE
	ldx #>[gameVars+1]
	stx rD
; ld bc,gameVarsEnd-gameVars-1
	ldx #<[[gameVarsEnd-gameVars]-1]
	stx rC
	ldx #>[[gameVarsEnd-gameVars]-1]
	stx rB
; ld (hl),0
	lda #<0
	ldy #0
	sta (rL),y
; ldir
	jsr z_ldir
; ld hl,250
	ldx #<250
	stx rL
	ldx #>250
	stx rH
; ld (credits),hl
	ldx rL
	stx credits
	ldx rH
	stx credits+1
; ld a,GMAX
	lda #<GMAX
; ld (hull),a
	sta hull
; ld (shield),a
	sta shield
; ld a,FUELMAX
	lda #<FUELMAX
; ld (fuel),a
	sta fuel
; ld a,2
	lda #<2
; ld (missiles),a
	sta missiles
; ld a,8
	lda #<8
; ld (holdMax),a
	sta holdMax
; ld a,1
	lda #<1
; ld (laser),a
	sta laser
; ld (shieldLv),a
	sta shieldLv
; ld a,START_SYS
	lda #<START_SYS
; ld (sysNo),a
	sta sysNo
; call newPrices
	jsr newPrices
; xor a
	lda #0
setCourse
; call nearPtr
	jsr nearPtr
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld (course),a
	sta course
; inc hl
	inc rL
	bne *+4
	inc rH
; ld a,(hl)
	lda (rL),y
; ld (courseLy),a
	sta courseLy
; ret
	rts
nearPtr
; ld c,a
	sta rC
; ld a,(sysNo)
	lda sysNo
; add a,a
	asl @
; ld l,a
	sta rL
; ld h,0
	ldx #<0
	stx rH
; ld d,h
	stx rD
; ld e,l
	sta rE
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
; ld a,c
	lda rC
; add a,l
	clc
	adc rL
; ld l,a
	sta rL
; add hl,hl
	asl rL
	rol rH
; ld de,nearTab
	ldx #<nearTab
	stx rE
	ldx #>nearTab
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
stationBehind
; ld hl,dStation
	ldx #<dStation
	stx rL
	ldx #>dStation
	stx rH
; ld de,OBJS
	ldx #<OBJS
	stx rE
	ldx #>OBJS
	stx rD
; call describe
	jsr x_describe
; ld (ix+O_FIXED),1
	lda #<1
	ldy #[0+O_FIXED]
	sta (rIXL),y
; ld (ix+O_POS+5),-10
	lda #<[0-10]
	ldy #[[0+O_POS]+5]
	sta (rIXL),y
; ld (ix+O_NOSE+5),63
	lda #<63
	ldy #[[0+O_NOSE]+5]
	sta (rIXL),y
; ld (ix+O_UP+3),63
	ldy #[[0+O_UP]+3]
	sta (rIXL),y
; ld (ix+O_DU+1),63
	ldy #[[0+O_DU]+1]
	sta (rIXL),y
; ret
	rts
stDocking
; call timing
	jsr timing
; ld hl,picNo
	ldx #<picNo
	stx rL
	ldx #>picNo
	stx rH
; inc (hl)
	ldy #0
	lda (rL),y
	clc
	adc #1
	sta (rL),y
; xor a
	lda #0
; ld (stX),a
	sta stX
; ld (stY),a
	sta stY
; ld (dustNow),a
	sta dustNow
; ld h,a
; ld l,a
; ld (ownStep),hl
	sta ownStep
	sta ownStep+1
; ld ix,OBJS
	ldx #<OBJS
	stx rIXL
	ldx #>OBJS
	stx rIXH
; ld l,(ix+O_POS)
	tax
	ldy #[0+O_POS]
	lda (rIXL),y
	sta rL
; ld h,(ix+O_POS+1)
	ldy #[[0+O_POS]+1]
	lda (rIXL),y
	sta rH
	txa
; call .centre
	jsr stDocking__centre
; ld (ix+O_POS),l
	tax
	lda rL
	ldy #[0+O_POS]
	sta (rIXL),y
; ld (ix+O_POS+1),h
	lda rH
	ldy #[[0+O_POS]+1]
	sta (rIXL),y
; ld l,(ix+O_POS+2)
	ldy #[[0+O_POS]+2]
	lda (rIXL),y
	sta rL
; ld h,(ix+O_POS+3)
	ldy #[[0+O_POS]+3]
	lda (rIXL),y
	sta rH
	txa
; call .centre
	jsr stDocking__centre
; ld (ix+O_POS+2),l
	lda rL
	ldy #[[0+O_POS]+2]
	sta (rIXL),y
; ld (ix+O_POS+3),h
	lda rH
	ldy #[[0+O_POS]+3]
	sta (rIXL),y
; ld l,(ix+O_POS+4)
	ldy #[[0+O_POS]+4]
	lda (rIXL),y
	sta rL
; ld h,(ix+O_POS+5)
	ldy #[[0+O_POS]+5]
	lda (rIXL),y
	sta rH
; ld a,(dt)
	lda dt
; ld b,a
	sta rB
; ld de,-40
	ldx #<[0-40]
	stx rE
	ldx #>[0-40]
	stx rD
stDocking__z
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; djnz .z
	dec rB
	jne stDocking__z
; ld (ix+O_POS+4),l
	lda rL
	ldy #[[0+O_POS]+4]
	sta (rIXL),y
; ld (ix+O_POS+5),h
	lda rH
	ldy #[[0+O_POS]+5]
	sta (rIXL),y
; ld a,h
; cp 30
	cmp #<30
	jsr flip_carry
; jr nc,.go
	jcc stDocking__go
; ld a,LV_GO
	lda #<LV_GO
; ld (leave),a
	sta leave
stDocking__go
; call instruments
	jsr instruments
; call radar
	jsr x_radar
; jp msgTick
	jmp x_msgTick
stDocking__centre
; ld d,h
	ldx rH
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
; ret
	rts
titleScene
; ld a,(seed)
	lda seed
; and 31
	and #<31
; ld (sysNo),a
	sta sysNo
; call loadSystem
	jsr x_loadSystem
; xor a
	lda #0
; call arrange
	jsr x_arrange
; call clearSpace
	jsr x_clearSpace
; xor a
	lda #0
; ld (viewFlags),a
	sta viewFlags
; ld (paradeNo),a
	sta paradeNo
; ld (swing),a
	sta swing
; ld a,SHOWNEXT-1
	lda #<[SHOWNEXT-1]
; ld (showT),a
	sta showT
; ld hl,.light
	ldx #<titleScene__light
	stx rL
	ldx #>titleScene__light
	stx rH
; ld de,sunDir
	ldx #<sunDir
	stx rE
	ldx #>sunDir
	stx rD
; ld bc,6
	ldx #<6
	stx rC
	ldx #>6
	stx rB
; ldir
	jsr z_ldir
; ld hl,.planet
	ldx #<titleScene__planet
	stx rL
	ldx #>titleScene__planet
	stx rH
; ld de,SB_PLANET+SB_POS
	ldx #<[SB_PLANET+SB_POS]
	stx rE
	ldx #>[SB_PLANET+SB_POS]
	stx rD
; ld bc,6
	ldx #<6
	stx rC
	ldx #>6
	stx rB
; ldir
	jsr z_ldir
; ld a,42
	lda #<42
; call planetSize
	jsr x_planetSize
; call clearPanel
	jsr clearPanel
; call drawLogo
	jsr x_drawLogo
; call titleText
	jsr titleText
; ld hl,stTitle
	ldx #<stTitle
	stx rL
	ldx #>stTitle
	stx rH
; ld (state),hl
	ldx rL
	stx state
	ldx rH
	stx state+1
; ret
	rts
titleScene__light
	dta a([0-10200]),a(7600),a([0-9900])
titleScene__planet
	dta a(7600),a(2200),a(14055)
stTitle
; call readInput
	jsr readInput
; ld a,(btnNew)
	lda btnNew
; and 1<<BT_FIRE
	and #<[1<<BT_FIRE]
; jr z,.nf
	jeq stTitle__nf
; ld a,LV_GO
	lda #<LV_GO
; ld (leave),a
	sta leave
stTitle__nf
; ld a,(picNo)
	lda picNo
; inc a
	clc
	adc #1
; ld (picNo),a
	sta picNo
; ld hl,swing
	ldx #<swing
	stx rL
	ldx #>swing
	stx rH
; and 3
	and #<3
; jr nz,.sw
	jne stTitle__sw
; inc (hl)
	ldy #0
	lda (rL),y
	clc
	adc #1
	sta (rL),y
stTitle__sw
; ld l,(hl)
	ldy #0
	lda (rL),y
	sta rL
; ld h,high sin6
	ldx #<[>sin6]
	stx rH
; ld a,(hl)
	lda (rL),y
; sra a
	cmp #$80
	ror @
; sra a
	cmp #$80
	ror @
; add a,TITLEX
	clc
	adc #<TITLEX
; ld b,a
	sta rB
; ld a,(SB_PLANET+SO_CX)
	lda 0+[SB_PLANET+SO_CX]
; sub b
	sec
	sbc rB
; sra a
	cmp #$80
	ror @
; ld (stX),a
	sta stX
; sla l
	asl rL
; ld a,(hl)
	lda (rL),y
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
; add a,TITLEY
	clc
	adc #<TITLEY
; ld hl,SB_PLANET+SO_CY
	ldx #<[SB_PLANET+SO_CY]
	stx rL
	ldx #>[SB_PLANET+SO_CY]
	stx rH
; sub (hl)
	sec
	sbc (rL),y
; sra a
	cmp #$80
	ror @
; ld (stY),a
	sta stY
; jp showShip
	jmp showShip
printAt
; push de
	lda rD
	pha
	lda rE
	pha
; push bc
	lda rB
	pha
	lda rC
	pha
; ld de,LINEBUF
	ldx #<LINEBUF
	stx rE
	ldx #>LINEBUF
	stx rD
; call copyStr
	jsr copyStr
; call endStr
	jsr endStr
; pop bc
	tax
	pla
	sta rC
	pla
	sta rB
; pop de
	pla
	sta rE
	pla
	sta rD
	txa
; ld hl,LINEBUF
	ldx #<LINEBUF
	stx rL
	ldx #>LINEBUF
	stx rH
; jp print
	jmp x_print
copyStr
; ld a,(hl)
	ldy #0
	lda (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; or a
	tax
; ret z
	bne *+3
	rts
; ld (de),a
	sta (rE),y
; inc de
	inc rE
	bne *+4
	inc rD
; jr copyStr
	jmp copyStr
endStr
; xor a
	lda #0
; ld (de),a
	ldy #0
	sta (rE),y
; ret
	rts
word
; or a
	tax
; ret z
	bne *+3
	rts
; ld b,a
	sta rB
word__w
; ld a,(hl)
	ldy #0
	lda (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; or a
	tax
; jr nz,.w
	jne word__w
; djnz .w
	dec rB
	jne word__w
; ret
	rts
modelName
; srl a
	lsr @
; ld hl,names
	ldx #<names
	stx rL
	ldx #>names
	stx rH
; jr word
	jmp word
sysName
; ld a,(sysNo)
	lda sysNo
nameOf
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
; ld bc,systems
	ldx #<systems
	stx rC
	ldx #>systems
	stx rB
; add hl,bc
	clc
	lda rL
	adc rC
	sta rL
	lda rH
	adc rB
	sta rH
; ret
	rts
putNum
; ld ix,.tab
	ldx #<putNum__tab
	stx rIXL
	ldx #>putNum__tab
	stx rIXH
; ld b,0
	ldx #<0
	stx rB
putNum__d
; push de
	lda rD
	pha
	lda rE
	pha
; ld e,(ix+0)
	ldy #0
	lda (rIXL),y
	sta rE
; ld d,(ix+1)
	ldy #[0+1]
	lda (rIXL),y
	sta rD
; inc ix
	inc rIXL
	bne *+4
	inc rIXH
; inc ix
	inc rIXL
	bne *+4
	inc rIXH
; ld a,'0'-1
	lda #<[48-1]
putNum__s
; inc a
	clc
	adc #1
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
; jr nc,.s
	jcs putNum__s
; add hl,de
	tax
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
	txa
; ld c,a
	sta rC
; cp '0'
	cmp #<48
; jr nz,.p
	jne putNum__p
; ld a,b
	lda rB
; or a
	tax
; jr nz,.p
	jne putNum__p
; ld a,ixl
	lda rIXL
; cp low .tabEnd
	cmp #<[<putNum__tabEnd]
; jr nz,.n
	jne putNum__n
putNum__p
; ld a,c
	lda rC
; ld (de),a
	ldy #0
	sta (rE),y
; inc de
	inc rE
	bne *+4
	inc rD
; inc b
	inc rB
putNum__n
; ld a,ixl
	lda rIXL
; cp low .tabEnd
	cmp #<[<putNum__tabEnd]
; jr nz,.d
	jne putNum__d
; ret
	rts
putNum__tab
	dta a(10000),a(1000),a(100),a(10),a(1)
putNum__tabEnd
putTenths
; ld c,'0'-1
	ldx #<[48-1]
	stx rC
putTenths__t
; inc c
	inc rC
; sub 10
	sec
	sbc #<10
; jr nc,.t
	jcs putTenths__t
; add a,10+'0'
	clc
	adc #<[10+48]
; ex de,hl
	ldx rE
	ldy rL
	stx rL
	sty rE
	ldx rD
	ldy rH
	stx rH
	sty rD
; ld (hl),c
	tax
	lda rC
	ldy #0
	sta (rL),y
	txa
; inc hl
	inc rL
	bne *+4
	inc rH
; ld (hl),'.'
	tax
	lda #<46
	sta (rL),y
	txa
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
newLine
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
; ld hl,LINEBUF
	ldx #<LINEBUF
	stx rL
	ldx #>LINEBUF
	stx rH
; ld de,LINEBUF+1
	ldx #<[LINEBUF+1]
	stx rE
	ldx #>[LINEBUF+1]
	stx rD
; ld bc,31
	ldx #<31
	stx rC
	ldx #>31
	stx rB
; ld (hl),' '
	lda #<32
	ldy #0
	sta (rL),y
; ldir
	jsr z_ldir
; xor a
	lda #0
; ld (de),a
	ldy #0
	sta (rE),y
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
centred
; call newLine
	jsr newLine
; push hl
	lda rH
	pha
	lda rL
	pha
; ld b,255
	ldx #<255
	stx rB
centred__l
; ld a,(hl)
	ldy #0
	lda (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; inc b
	inc rB
; or a
	tax
; jr nz,.l
	jne centred__l
; pop hl
	pla
	sta rL
	pla
	sta rH
; ld a,32
	lda #<32
; sub b
	sec
	sbc rB
; rra
	jsr flip_carry
	ror @
inLine
; call at
	jsr at
; jp copyStr
	jmp copyStr
at
; add a,low LINEBUF
	clc
	adc #<[<LINEBUF]
; ld e,a
	sta rE
; ld d,high LINEBUF
	ldx #<[>LINEBUF]
	stx rD
; ret
	rts
showLine
; ld d,a
	sta rD
; ld e,0
	ldx #<0
	stx rE
; ld hl,LINEBUF
	ldx #<LINEBUF
	stx rL
	ldx #>LINEBUF
	stx rH
; jp print
	jmp x_print
clearPanel
; call panelPlain
	jsr x_panelPlain
; ld a,PANEL
	lda #<PANEL
clearPanel__r
; push af
	pha
	pha
; call newLine
	jsr newLine
; pop af
	pla
	pla
; push af
	pha
	pha
; ld c,#45
	ldx #<$45
	stx rC
; call showLine
	jsr showLine
; pop af
	pla
	pla
; inc a
	clc
	adc #1
; cp 24
	cmp #<24
; jr c,.r
	jcc clearPanel__r
; ret
	rts
typeOut
; ld b,MSGLEN/2
	ldx #<[MSGLEN/2]
	stx rB
typeOut__t
; push bc
	tax
	lda rB
	pha
	lda rC
	pha
	txa
; call msgTick
	jsr x_msgTick
; pop bc
	tax
	pla
	sta rC
	pla
	sta rB
	txa
; djnz .t
	dec rB
	jne typeOut__t
; ret
	rts
cockpit
; call drawCockpit
	jsr x_drawCockpit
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
	php
	jsr z_ldir
	plp
; ld hl,last
	ldx #<last
	stx rL
	ldx #>last
	stx rH
; ld de,last+1
	ldx #<[last+1]
	stx rE
	ldx #>[last+1]
	stx rD
; ld bc,lastEnd-last-1
	ldx #<[[lastEnd-last]-1]
	stx rC
	ldx #>[[lastEnd-last]-1]
	stx rB
; ld (hl),255
	lda #<255
	ldy #0
	sta (rL),y
; ldir
	php
	jsr z_ldir
	plp
; ld b,13
	ldx #<13
	stx rB
cockpit__i
; push bc
	lda rB
	pha
	lda rC
	pha
; call instruments
	jsr instruments
; pop bc
	pla
	sta rC
	pla
	sta rB
; djnz .i
	dec rB
	jne cockpit__i
; ret
	rts
instruments
; ld a,(instNo)
	lda instNo
; rra
	ror @
; ld hl,iShield
	ldx #<iShield
	stx rL
	ldx #>iShield
	stx rH
; jr nc,.f
	jcc instruments__f
; ld hl,iHeat
	ldx #<iHeat
	stx rL
	ldx #>iHeat
	stx rH
instruments__f
; call .go
	jsr instruments__go
; ld a,(instNo)
	lda instNo
; inc a
	clc
	adc #1
; cp 11
	cmp #<11
; jr c,.n
	jcc instruments__n
; xor a
	lda #0
instruments__n
; ld (instNo),a
	sta instNo
; add a,a
	asl @
; ld l,a
; ld h,0
	ldx #<0
	stx rH
; ld de,.tab
	ldx #<instruments__tab
	stx rE
	ldx #>instruments__tab
	stx rD
; add hl,de
	clc
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; ld a,(hl)
	ldy #0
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
instruments__go
; jp (hl)
	jmp (rL)
instruments__tab
	dta a(iHull),a(iSpeed),a(iFuel),a(iRockets),a(iCredits),a(iKills),a(iCargo),a(iRange),a(iTarget),a(iTgtHull),a(iCourse)
iShield
; ld a,(shield)
	lda shield
; ld hl,last+0
	ldx #<[last+0]
	stx rL
	ldx #>[last+0]
	stx rH
; ld de,#1103
	ldx #<$1103
	stx rE
	ldx #>$1103
	stx rD
iGauge
; cp (hl)
	ldy #0
	cmp (rL),y
; ret z
	bne *+3
	rts
; ld (hl),a
	sta (rL),y
; jp gauge
	jmp x_gauge
iHeat
; ld a,(heat)
	lda heat
; ld hl,last+1
	ldx #<[last+1]
	stx rL
	ldx #>[last+1]
	stx rH
; ld de,#1303
	ldx #<$1303
	stx rE
	ldx #>$1303
	stx rD
; jr iGauge
	jmp iGauge
iHull
; ld a,(hull)
	lda hull
; ld hl,last+2
	ldx #<[last+2]
	stx rL
	ldx #>[last+2]
	stx rH
; ld de,#1203
	ldx #<$1203
	stx rE
	ldx #>$1203
	stx rD
; jr iGauge
	jmp iGauge
iSpeed
; ld a,(speed)
	lda speed
; call .s
	jsr iSpeed__s
; ld hl,last+3
	ldx #<[last+3]
	stx rL
	ldx #>[last+3]
	stx rH
; ld de,#111A
	ldx #<$111A
	stx rE
	ldx #>$111A
	stx rD
; jr iGauge
	jmp iGauge
iSpeed__s
; ld c,a
	sta rC
; srl a
	lsr @
; srl a
	lsr @
; srl a
	lsr @
; ld b,a
	sta rB
; ld a,c
	lda rC
; srl a
	lsr @
; add a,b
	clc
	adc rB
; cp GMAX
	cmp #<GMAX
; ret c
	bcs *+3
	rts
; ld a,GMAX
	lda #<GMAX
; ret
	rts
iFuel
; ld a,(fuel)
	lda fuel
; call iSpeed.s
	jsr iSpeed__s
; ld hl,last+4
	ldx #<[last+4]
	stx rL
	ldx #>[last+4]
	stx rH
; ld de,#1403
	ldx #<$1403
	stx rE
	ldx #>$1403
	stx rD
; jr iGauge
	jmp iGauge
iRockets
; ld a,(missiles)
	lda missiles
; ld hl,last+5
	ldx #<[last+5]
	stx rL
	ldx #>[last+5]
	stx rH
; cp (hl)
	ldy #0
	cmp (rL),y
; ret z
	bne *+3
	rts
; ld (hl),a
	sta (rL),y
; ld c,a
	sta rC
; call blank6
	jsr blank6
; ld a,c
	lda rC
; or a
	tax
; jr z,.p
	jeq iRockets__p
; ld b,a
	sta rB
; ld hl,LINEBUF
	ldx #<LINEBUF
	stx rL
	ldx #>LINEBUF
	stx rH
iRockets__r
; ld (hl),'#'
	tax
	lda #<35
	ldy #0
	sta (rL),y
	txa
; inc l
	inc rL
; djnz .r
	dec rB
	jne iRockets__r
iRockets__p
; ld de,#121A
	ldx #<$121A
	stx rE
	ldx #>$121A
	stx rD
; ld c,#46
	ldx #<$46
	stx rC
print6
; ld hl,LINEBUF
	ldx #<LINEBUF
	stx rL
	ldx #>LINEBUF
	stx rH
; jp print
	jmp x_print
blank6
; ld hl,LINEBUF
	ldx #<LINEBUF
	stx rL
	ldx #>LINEBUF
	stx rH
; ld b,6
	ldx #<6
	stx rB
blank6__b
; ld (hl),' '
	lda #<32
	ldy #0
	sta (rL),y
; inc l
	inc rL
; djnz .b
	dec rB
	jne blank6__b
; ld (hl),0
	lda #<0
	sta (rL),y
; ret
	rts
iCredits
; ld hl,(credits)
	ldx credits
	stx rL
	ldx credits+1
	stx rH
; ld de,(last+6)
	ldx 0+[last+6]
	stx rE
	ldx 0+[last+6]+1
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
	ora rL
; ret z
	bne *+3
	rts
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; ld (last+6),hl
	ldx rL
	stx 0+[last+6]
	sta 0+[last+6]+1
; ld de,#131A
	ldx #<$131A
	stx rE
	ldx #>$131A
	stx rD
; ld c,#46
	ldx #<$46
	stx rC
iNumber
; push de
	lda rD
	pha
	lda rE
	pha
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
; call blank6
	jsr blank6
; pop hl
	pla
	sta rL
	pla
	sta rH
; ld de,LINEBUF
	ldx #<LINEBUF
	stx rE
	ldx #>LINEBUF
	stx rD
; call putNum
	jsr putNum
; pop bc
	tax
	pla
	sta rC
	pla
	sta rB
; pop de
	pla
	sta rE
	pla
	sta rD
	txa
; jr print6
	jmp print6
iKills
; ld hl,(kills)
	ldx kills
	stx rL
	ldx kills+1
	stx rH
; ld de,(last+8)
	ldx 0+[last+8]
	stx rE
	ldx 0+[last+8]+1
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
	ora rL
; ret z
	bne *+3
	rts
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
; ld (last+8),hl
	ldx rL
	stx 0+[last+8]
	sta 0+[last+8]+1
; ld de,#141A
	ldx #<$141A
	stx rE
	ldx #>$141A
	stx rD
; ld c,#47
	ldx #<$47
	stx rC
; jr iNumber
	jmp iNumber
iCargo
; call cargoSum
	jsr x_cargoSum
; ld hl,last+10
	ldx #<[last+10]
	stx rL
	ldx #>[last+10]
	stx rH
; cp (hl)
	ldy #0
	cmp (rL),y
; ret z
	bne *+3
	rts
; ld (hl),a
	sta (rL),y
; ld c,a
	sta rC
; call blank6
	jsr blank6
; ld de,LINEBUF
	ldx #<LINEBUF
	stx rE
	ldx #>LINEBUF
	stx rD
; call putCargo
	jsr putCargo
; ld de,#151A
	ldx #<$151A
	stx rE
	ldx #>$151A
	stx rD
; ld c,#47
	ldx #<$47
	stx rC
; jr print6
	jmp print6
putCargo
; ld l,c
	ldx rC
	stx rL
; ld h,0
	ldx #<0
	stx rH
; call putNum
	jsr putNum
; ld a,'/'
	lda #<47
; ld (de),a
	ldy #0
	sta (rE),y
; inc de
	inc rE
	bne *+4
	inc rD
; ld a,(holdMax)
	lda holdMax
; ld l,a
	sta rL
; ld h,0
	ldx #<0
	stx rH
; jp putNum
	jmp putNum
iRange
; call targetPtr
	jsr targetPtr
; ld a,255
	lda #<255
; jr nc,.none
	jcs iRange__none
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
; call bigXY
	jsr x_bigXY
; ld c,a
	sta rC
; srl a
	lsr @
; srl a
	lsr @
; srl a
	lsr @
; ld b,a
	sta rB
; ld a,c
	lda rC
; srl a
	lsr @
; sub b
	sec
	sbc rB
iRange__none
; ld hl,last+11
	ldx #<[last+11]
	stx rL
	ldx #>[last+11]
	stx rH
; cp (hl)
	ldy #0
	cmp (rL),y
; ret z
	bne *+3
	rts
; ld (hl),a
	sta (rL),y
; ld c,a
	sta rC
; call blank6
	jsr blank6
; ld a,c
	lda rC
; inc a
	clc
	adc #1
; jr z,.p
	jeq iRange__p
; ld l,c
	ldx rC
	stx rL
; ld h,0
	ldx #<0
	stx rH
; ld de,LINEBUF
	ldx #<LINEBUF
	stx rE
	ldx #>LINEBUF
	stx rD
; call putNum
	jsr putNum
; ld a,'K'
	lda #<75
; ld (de),a
	ldy #0
	sta (rE),y
; inc e
	inc rE
; ld a,'M'
	lda #<77
; ld (de),a
	sta (rE),y
iRange__p
; ld de,#1503
	ldx #<$1503
	stx rE
	ldx #>$1503
	stx rD
; ld a,(last+11)
	lda 0+[last+11]
; cp LASERZ*3/8+1
	cmp #<[[[LASERZ*3]/8]+1]
; ld c,#70
	ldx #<$70
	stx rC
; jr c,.pr
	jcc iRange__pr
; ld c,#42
	ldx #<$42
	stx rC
iRange__pr
; jp print6
	jmp print6
iTarget
; call targetPtr
	jsr targetPtr
; ld a,254
	lda #<254
; jr nc,.none
	jcs iTarget__none
; ld a,(ix+O_MODEL)
	ldy #[0+O_MODEL]
	lda (rIXL),y
iTarget__none
; ld hl,last+12
	ldx #<[last+12]
	stx rL
	ldx #>[last+12]
	stx rH
; cp (hl)
	ldy #0
	cmp (rL),y
; ret z
	bne *+3
	rts
; ld (hl),a
	sta (rL),y
; push af
	pha
	pha
; call newLine
	jsr newLine
; pop af
	pla
	pla
; cp 254
	cmp #<254
; jr z,.p
	jeq iTarget__p
; call modelName
	jsr modelName
; xor a
	lda #0
; call inLine
	jsr inLine
iTarget__p
; ld de,#1600
	ldx #<$1600
	stx rE
	ldx #>$1600
	stx rD
; ld a,9
	lda #<9
; ld c,#46
	ldx #<$46
	stx rC
printN
; ld hl,LINEBUF
	ldx #<LINEBUF
	stx rL
	ldx #>LINEBUF
	stx rH
; push hl
	tax
	lda rH
	pha
	lda rL
	pha
	txa
; add a,l
	clc
	adc rL
; ld l,a
	sta rL
; ld (hl),0
	tax
	lda #<0
	ldy #0
	sta (rL),y
; pop hl
	pla
	sta rL
	pla
	sta rH
	txa
; jp print
	jmp x_print
iTgtHull
; call targetPtr
	jsr targetPtr
; ld a,0
	lda #<0
; jr nc,.none
	jcs iTgtHull__none
; ld a,(ix+O_HULL)
	ldy #[0+O_HULL]
	lda (rIXL),y
; add a,6
	clc
	adc #<6
; srl a
	lsr @
; srl a
	lsr @
; srl a
	lsr @
; cp 9
	cmp #<9
; jr c,.none
	jcc iTgtHull__none
; ld a,9
	lda #<9
iTgtHull__none
; ld hl,last+13
	ldx #<[last+13]
	stx rL
	ldx #>[last+13]
	stx rH
; cp (hl)
	ldy #0
	cmp (rL),y
; ret z
	bne *+3
	rts
; ld (hl),a
	sta (rL),y
; push af
	pha
	pha
; call newLine
	jsr newLine
; pop af
	pla
	pla
; or a
	tax
; jr z,.p
	jeq iTgtHull__p
; ld b,a
	sta rB
; ld hl,LINEBUF
	ldx #<LINEBUF
	stx rL
	ldx #>LINEBUF
	stx rH
iTgtHull__b
; ld (hl),']'
	lda #<93
	ldy #0
	sta (rL),y
; inc l
	inc rL
; djnz .b
	dec rB
	jne iTgtHull__b
iTgtHull__p
; ld de,#1700
	ldx #<$1700
	stx rE
	ldx #>$1700
	stx rD
; ld a,9
	lda #<9
; ld c,#42
	ldx #<$42
	stx rC
; jr printN
	jmp printN
targetPtr
; ld a,(target)
	lda target
; cp NOBJ
	cmp #<NOBJ
; ret nc
	bcc *+3
	rts
; call objPtr
	jsr x_objPtr
; ld a,(ix+O_TYPE)
	ldy #[0+O_TYPE]
	lda (rIXL),y
; dec a
	sec
	sbc #1
; jr nz,.no
	jne targetPtr__no
; scf
	clc
; ret
	rts
targetPtr__no
; or a
	sec
; ret
	rts
iCourse
; ld a,(course)
	lda course
; ld hl,last+14
	ldx #<[last+14]
	stx rL
	ldx #>[last+14]
	stx rH
; cp (hl)
	ldy #0
	cmp (rL),y
; ret z
	bne *+3
	rts
; ld (hl),a
	sta (rL),y
; push af
	pha
	pha
; call newLine
	jsr newLine
; pop af
	pla
	pla
; cp 255
	sta tA
	sec
	sbc #<255
	sta ZF
	lda tA
; ld hl,tNone
	ldx #<tNone
	stx rL
	ldx #>tNone
	stx rH
; jr z,.n
	ldx ZF
	jeq iCourse__n
; call nameOf
	jsr nameOf
iCourse__n
; xor a
	lda #0
; call inLine
	jsr inLine
; ld de,#1717
	ldx #<$1717
	stx rE
	ldx #>$1717
	stx rD
; ld a,9
	lda #<9
; ld c,#46
	ldx #<$46
	stx rC
; call printN
	jsr printN
; call blank6
	jsr blank6
; ld a,(course)
	lda course
; inc a
	clc
	adc #1
; jr z,.p
	jeq iCourse__p
; ld a,(courseLy)
	lda courseLy
; ld de,LINEBUF
	ldx #<LINEBUF
	stx rE
	ldx #>LINEBUF
	stx rD
; call putTenths
	jsr putTenths
; ld a,'L'
	lda #<76
; ld (de),a
	ldy #0
	sta (rE),y
; inc de
	inc rE
	bne *+4
	inc rD
; ld a,'Y'
	lda #<89
; ld (de),a
	sta (rE),y
iCourse__p
; ld de,#161A
	ldx #<$161A
	stx rE
	ldx #>$161A
	stx rD
; ld c,#46
	ldx #<$46
	stx rC
; jp print6
	jmp print6
titleText
; ld hl,tFire
	ldx #<tFire
	stx rL
	ldx #>tFire
	stx rH
; ld de,#170B
	ldx #<$170B
	stx rE
	ldx #>$170B
	stx rD
; ld c,#45
	ldx #<$45
	stx rC
; call printAt
	jsr printAt
; ld hl,tVersion
	ldx #<tVersion
	stx rL
	ldx #>tVersion
	stx rH
; ld de,#171B
	ldx #<$171B
	stx rE
	ldx #>$171B
	stx rD
; ld c,#43
	ldx #<$43
	stx rC
; jp printAt
	jmp printAt
