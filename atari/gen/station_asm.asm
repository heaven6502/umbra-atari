; written by tools/translate.py
dockScene
; ld a,GMAX
	lda #<GMAX
; ld (shield),a
	sta shield
; xor a
	lda #0
; ld (viewFlags),a
	sta viewFlags
; ld (heat),a
	sta heat
; ld (page),a
	sta page
; ld (sel),a
	sta sel
; call panelPlain
	jsr x_panelPlain
; call outside
	jsr outside
; call drawPage
	jsr drawPage
; ld hl,stDocked
	ldx #<stDocked
	stx rL
	ldx #>stDocked
	stx rH
; ld (state),hl
	ldx rL
	stx state
	ldx rH
	stx state+1
; ret
	rts
outside
; ld a,(sysNo)
	lda sysNo
; call loadSystem
	jsr x_loadSystem
; xor a
	lda #0
; call arrange
	jsr x_arrange
; call clearSpace
	jsr x_clearSpace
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
; ld hl,.pose
	ldx #<outside__pose
	stx rL
	ldx #>outside__pose
	stx rH
; ld de,OBJS+O_POS
	ldx #<[OBJS+O_POS]
	stx rE
	ldx #>[OBJS+O_POS]
	stx rD
; ld bc,6
	ldx #<6
	stx rC
	ldx #>6
	stx rB
; ldir
	jsr z_ldir
; ld de,OBJS+O_NOSE
	ldx #<[OBJS+O_NOSE]
	stx rE
	ldx #>[OBJS+O_NOSE]
	stx rD
; ld c,6
	ldx #<6
	stx rC
; ldir
	jsr z_ldir
; ld de,OBJS+O_UP
	ldx #<[OBJS+O_UP]
	stx rE
	ldx #>[OBJS+O_UP]
	stx rD
; ld c,6
	ldx #<6
	stx rC
; ldir
	jsr z_ldir
; ld de,OBJS+O_DU
	ldx #<[OBJS+O_DU]
	stx rE
	ldx #>[OBJS+O_DU]
	stx rD
; ld c,6
	ldx #<6
	stx rC
; ldir
	jsr z_ldir
; ld a,1
	lda #<1
; ld (OBJS+O_FIXED),a
	sta 0+[OBJS+O_FIXED]
; ld a,44
	lda #<44
; call planetSize
	jsr x_planetSize
; jp planetColors
	jmp x_planetColors
outside__pose
	dta a([0-2050]),a(160),a(8500)
	dta a(8900),a(3300),a([0-13040])
	dta a([0-1810]),a(15740),a(2750)
	dta a([0-13310]),a(0),a([0-9090])
stDocked
; call readInput
	jsr readInput
; ld a,(stX)
	lda stX
; ld (stickX),a
	sta stickX
; ld a,(stY)
	lda stY
; ld (stickY),a
	sta stickY
; xor a
	lda #0
; ld (stX),a
	sta stX
; ld (stY),a
	sta stY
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
; call menuKeys
	jsr menuKeys
; or a
	tax
; ret z
	bne *+3
	rts
; ld c,a
	sta rC
; push bc
	lda rB
	pha
	lda rC
	pha
; ld a,SFX_CLICK
	lda #<SFX_CLICK
; call sfx
	jsr x_sfx
; pop bc
	pla
	sta rC
	pla
; ld a,(sel)
	lda sel
; ld b,a
	sta rB
; bit 0,c
	tax
	lda rC
	and #1
	sta ZF
	txa
	ldx ZF
; jr z,.nu
	jeq stDocked__nu
; dec a
	sec
	sbc #1
; jp p,.moved
	jpl stDocked__moved
; call lastItem
	jsr lastItem
; jr .moved
	jmp stDocked__moved
stDocked__nu
; bit 1,c
	lda rC
	and #2
	sta ZF
; jr z,action
	jeq action
; call lastItem
	jsr lastItem
; cp b
	sta tA
	sec
	sbc rB
	sta ZF
	lda tA
; ld a,0
	lda #<0
; jr z,.moved
	ldx ZF
	jeq stDocked__moved
; ld a,b
	lda rB
; inc a
	clc
	adc #1
stDocked__moved
; ld (sel),a
	sta sel
; ld a,b
	lda rB
; call drawItem
	jsr drawItem
; ld a,(sel)
	lda sel
; call drawItem
	jsr drawItem
; ld a,(page)
	lda page
; cp PG_MAP
	cmp #<PG_MAP
; jp z,mapView
	jeq mapView
; ret
	rts
lastItem
; ld a,(page)
	lda page
; or a
	sta ZF
; ld a,3
	lda #<3
; ret z
	ldx ZF
	bne *+3
	rts
; ld a,IT_BACK
	lda #<IT_BACK
; ret
	rts
action
; ld a,(page)
	lda page
; or a
	tax
; jr z,.main
	jeq action__main
; ld a,(sel)
	lda sel
; cp IT_BACK
	cmp #<IT_BACK
; jr z,.back
	jeq action__back
; ld a,(page)
	lda page
; dec a
	sec
	sbc #1
; jp z,trade
	jeq trade
; dec a
	sec
	sbc #1
; jp z,buyPart
	jeq buyPart
; bit 4,c
	lda rC
	and #16
	sta ZF
; ret z
	bne *+3
	rts
; ld a,(sel)
	lda sel
; call setCourse
	jsr setCourse
; ld a,SFX_POD
	lda #<SFX_POD
; call sfx
	jsr x_sfx
action__back
; bit 3,c
	lda rC
	and #8
	sta ZF
; ret nz
	beq *+3
	rts
; ld a,(page)
	lda page
; ld b,a
	sta rB
; xor a
	lda #0
; ld (page),a
	sta page
; ld a,b
	lda rB
; ld (sel),a
	sta sel
; cp PG_MAP
	cmp #<PG_MAP
; call z,outside
	bne *+5
	jsr outside
; jp drawPage
	jmp drawPage
action__main
; bit 4,c
	lda rC
	and #16
	sta ZF
; ret z
	bne *+3
	rts
; ld a,(sel)
	lda sel
; or a
	tax
; jr nz,.page
	jne action__page
; ld a,LV_GO
	lda #<LV_GO
; ld (leave),a
	sta leave
; ret
	rts
action__page
; ld (page),a
	sta page
; xor a
	lda #0
; ld (sel),a
	sta sel
; call drawPage
	jsr drawPage
; ld a,(page)
	lda page
; cp PG_MAP
	cmp #<PG_MAP
; jp z,mapView
	jeq mapView
; ret
	rts
menuKeys
; ld c,0
	ldx #<0
	stx rC
; ld a,(stickY)
	lda stickY
; cp 128
	cmp #<128
; jr nc,.d
	jcs menuKeys__d
; cp 26
	cmp #<26
; jr c,.x
	jcc menuKeys__x
; set 0,c
	lda rC
	ora #1
	sta rC
; jr .x
	jmp menuKeys__x
menuKeys__d
; cp -26
	cmp #<[0-26]
; jr nc,.x
	jcs menuKeys__x
; set 1,c
	lda rC
	ora #2
	sta rC
menuKeys__x
; ld a,(stickX)
	lda stickX
; cp 128
	cmp #<128
; jr nc,.l
	jcs menuKeys__l
; cp 34
	cmp #<34
; jr c,.f
	jcc menuKeys__f
; set 3,c
	lda rC
	ora #8
	sta rC
; jr .f
	jmp menuKeys__f
menuKeys__l
; cp -34
	cmp #<[0-34]
; jr nc,.f
	jcs menuKeys__f
; set 2,c
	lda rC
	ora #4
	sta rC
menuKeys__f
; ld a,(btnNew)
	lda btnNew
; and 1<<BT_FIRE
	and #<[1<<BT_FIRE]
; jr z,.nof
	jeq menuKeys__nof
; ld a,1<<4
	lda #<[1<<4]
; ret
	rts
menuKeys__nof
; ld hl,keyLast
	ldx #<keyLast
	stx rL
	ldx #>keyLast
	stx rH
; ld a,c
	lda rC
; cp (hl)
	ldy #0
	sta tA
	sec
	sbc (rL),y
	sta ZF
	lda tA
; ld (hl),a
	sta (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; jr nz,.new
	ldx ZF
	jne menuKeys__new
; or a
	tax
; ret z
	bne *+3
	rts
; ld a,(dt)
	lda dt
; ld b,a
	sta rB
; ld a,(hl)
	lda (rL),y
; sub b
	sec
	sbc rB
; ld (hl),a
	sta (rL),y
; ld a,0
	lda #<0
; ret nc
	bcc *+3
	rts
; ld (hl),6
	lda #<6
	sta (rL),y
; ld a,c
	lda rC
; ret
	rts
menuKeys__new
; ld (hl),20
	lda #<20
	sta (rL),y
; ld a,c
	lda rC
; ret
	rts
drawPage
; call newLine
	jsr newLine
; ld a,(page)
	lda page
; or a
	tax
; jr nz,.t
	jne drawPage__t
; call sysName
	jsr sysName
; ld a,1
	lda #<1
; call inLine
	jsr inLine
; ld hl,tDocked
	ldx #<tDocked
	stx rL
	ldx #>tDocked
	stx rH
; call copyStr
	jsr copyStr
; jr .bar
	jmp drawPage__bar
drawPage__t
; dec a
	sec
	sbc #1
	sta ZF
; ld hl,tMarket
	ldx #<tMarket
	stx rL
	ldx #>tMarket
	stx rH
; jr z,.tt
	ldx ZF
	jeq drawPage__tt
; dec a
	sec
	sbc #1
	sta ZF
; ld hl,tYard
	ldx #<tYard
	stx rL
	ldx #>tYard
	stx rH
; jr z,.tt
	ldx ZF
	jeq drawPage__tt
; ld hl,tMap
	ldx #<tMap
	stx rL
	ldx #>tMap
	stx rH
; xor a
	lda #0
; call inLine
	jsr inLine
; ld a,(fuel)
	lda fuel
; ld de,LINEBUF+23
	ldx #<[LINEBUF+23]
	stx rE
	ldx #>[LINEBUF+23]
	stx rD
; call putTenths
	jsr putTenths
; jr .bar
	jmp drawPage__bar
drawPage__tt
; xor a
	lda #0
; call inLine
	jsr inLine
drawPage__bar
; ld a,PANEL
	lda #<PANEL
; ld c,UI_BAR
	ldx #<UI_BAR
	stx rC
; call showLine
	jsr showLine
; xor a
	lda #0
drawPage__i
; push af
	pha
	pha
; call drawItem
	jsr drawItem
; pop af
	pla
	pla
; inc a
	clc
	adc #1
; cp 7
	cmp #<7
; jr c,.i
	jcc drawPage__i
; ret
	rts
drawItem
; ld (item),a
	sta item
; cp IT_BACK
	cmp #<IT_BACK
; jp z,.last
	jeq drawItem__last
; call newLine
	jsr newLine
; ld a,(page)
	lda page
; or a
	tax
; jr z,.main
	jeq drawItem__main
; dec a
	sec
	sbc #1
; jp z,.market
	jeq drawItem__market
; dec a
	sec
	sbc #1
; jp z,.yard
	jeq drawItem__yard
; ld a,(item)
	lda item
; call nearPtr
	jsr nearPtr
; ld a,(course)
	lda course
; cp (hl)
	ldy #0
	sta tA
	sec
	sbc (rL),y
	sta ZF
	lda tA
; ld a,(hl)
	lda (rL),y
; jr nz,.nc
	ldx ZF
	jne drawItem__nc
; ld a,'>'
	lda #<62
; ld (LINEBUF),a
	sta LINEBUF
; ld a,(hl)
	lda (rL),y
drawItem__nc
; inc hl
	inc rL
	bne *+4
	inc rH
; ld c,(hl)
	tax
	lda (rL),y
	sta rC
; push bc
	lda rB
	pha
	lda rC
	pha
	txa
; push af
	pha
	pha
; call nameOf
	jsr nameOf
; ld a,1
	lda #<1
; call inLine
	jsr inLine
; pop af
	pla
	pla
; call sysPtr
	jsr x_sysPtr
; ld a,(ix+SY_ECO)
	ldy #[0+SY_ECO]
	lda (rIXL),y
; ld hl,economies
	ldx #<economies
	stx rL
	ldx #>economies
	stx rH
; call word
	jsr word
; ld a,15
	lda #<15
; call inLine
	jsr inLine
; ld a,(ix+SY_DANGER)
	ldy #[0+SY_DANGER]
	lda (rIXL),y
; ld hl,risks
	ldx #<risks
	stx rL
	ldx #>risks
	stx rH
; call word
	jsr word
; ld a,25
	lda #<25
; call inLine
	jsr inLine
; pop bc
	pla
	sta rC
	pla
	sta rB
; ld a,c
	lda rC
; push bc
	tax
	lda rB
	pha
	txa
	pha
	txa
; ld de,LINEBUF+11
	ldx #<[LINEBUF+11]
	stx rE
	ldx #>[LINEBUF+11]
	stx rD
; call putTenths
	jsr putTenths
; pop bc
	pla
	sta rC
	pla
	sta rB
; ld a,(fuel)
	lda fuel
; cp c
	cmp rC
; ld c,UI_ITEM
	ldx #<UI_ITEM
	stx rC
; jp nc,.show
	jcs drawItem__show
; ld a,'!'
	lda #<33
; ld (LINEBUF+31),a
	sta 0+[LINEBUF+31]
; ld c,UI_FAR
	ldx #<UI_FAR
	stx rC
; jp .show
	jmp drawItem__show
drawItem__main
; ld a,(item)
	lda item
; cp 4
	cmp #<4
; jr z,.rating
	jeq drawItem__rating
; jr nc,.way
	jcs drawItem__way
; ld hl,tMenu
	ldx #<tMenu
	stx rL
	ldx #>tMenu
	stx rH
; call word
	jsr word
; ld a,2
	lda #<2
; call inLine
	jsr inLine
; ld c,UI_ITEM
	ldx #<UI_ITEM
	stx rC
; jp .show
	jmp drawItem__show
drawItem__rating
; ld hl,tRating
	ldx #<tRating
	stx rL
	ldx #>tRating
	stx rH
; ld a,2
	lda #<2
; call inLine
	jsr inLine
; call rank
	jsr rank
; ld a,9
	lda #<9
; call inLine
	jsr inLine
; ld hl,tKills
	ldx #<tKills
	stx rL
	ldx #>tKills
	stx rH
; ld a,18
	lda #<18
; call inLine
	jsr inLine
; ld hl,(kills)
	ldx kills
	stx rL
	ldx kills+1
	stx rH
; ld a,24
	lda #<24
; call at
	jsr at
; call putNum
	jsr putNum
; ld c,UI_INFO
	ldx #<UI_INFO
	stx rC
; jp .show
	jmp drawItem__show
drawItem__way
; ld hl,tCourse
	ldx #<tCourse
	stx rL
	ldx #>tCourse
	stx rH
; ld a,2
	lda #<2
; call inLine
	jsr inLine
; ld a,(course)
	lda course
; inc a
	clc
	adc #1
	sta ZF
; ld hl,tNone
	ldx #<tNone
	stx rL
	ldx #>tNone
	stx rH
; jr z,.wn
	ldx ZF
	jeq drawItem__wn
; dec a
	sec
	sbc #1
; call nameOf
	jsr nameOf
drawItem__wn
; ld a,9
	lda #<9
; call inLine
	jsr inLine
; ld a,(course)
	lda course
; inc a
	clc
	adc #1
	sta ZF
; ld c,UI_INFO
	ldx #<UI_INFO
	stx rC
; jp z,.show
	ldx ZF
	jeq drawItem__show
; ld a,(courseLy)
	lda courseLy
; ld de,LINEBUF+18
	ldx #<[LINEBUF+18]
	stx rE
	ldx #>[LINEBUF+18]
	stx rD
; call putTenths
	jsr putTenths
; ex de,hl
	ldx rE
	ldy rL
	stx rL
	sty rE
	ldx rD
	ldy rH
	stx rH
	sty rD
; inc hl
	inc rL
	bne *+4
	inc rH
; ld (hl),'L'
	lda #<76
	ldy #0
	sta (rL),y
; inc hl
	inc rL
	bne *+4
	inc rH
; ld (hl),'Y'
	lda #<89
	sta (rL),y
; ld c,UI_INFO
	ldx #<UI_INFO
	stx rC
; jp .show
	jmp drawItem__show
drawItem__market
; ld a,(item)
	lda item
; call goodPtr
	jsr x_goodPtr
; ld a,1
	lda #<1
; call inLine
	jsr inLine
; ld a,(item)
	lda item
; call pricePtr
	jsr pricePtr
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
; ld a,11
	lda #<11
; call at
	jsr at
; call putNum
	jsr putNum
; ld a,(item)
	lda item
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
; ld l,(hl)
	ldy #0
	lda (rL),y
	sta rL
; ld h,0
	ldx #<0
	stx rH
; ld a,l
; or a
	sta ZF
; ld c,UI_ITEM
	ldx #<UI_ITEM
	stx rC
; jp z,.show
	ldx ZF
	jeq drawItem__show
; ld a,17
	lda #<17
; call at
	jsr at
; call putNum
	jsr putNum
; ld c,#47
	ldx #<$47
	stx rC
; jp .show
	jmp drawItem__show
drawItem__yard
; ld a,(item)
	lda item
; ld hl,tYardItems
	ldx #<tYardItems
	stx rL
	ldx #>tYardItems
	stx rH
; call word
	jsr word
; ld a,1
	lda #<1
; call inLine
	jsr inLine
; ld a,(item)
	lda item
; call partPrice
	jsr partPrice
; jr c,.max
	jcs drawItem__max
; push af
	pha
	pha
; ld a,(item)
	lda item
; cp 3
	cmp #<3
; jr c,.nolv
	jcc drawItem__nolv
; cp 5
	cmp #<5
; jr nc,.nolv
	jcs drawItem__nolv
; pop af
	pla
	pla
; push af
	pha
	pha
; push hl
	tax
	lda rH
	pha
	lda rL
	pha
	txa
; add a,'2'
	clc
	adc #<50
; ld hl,LINEBUF+9
	ldx #<[LINEBUF+9]
	stx rL
	ldx #>[LINEBUF+9]
	stx rH
; ld c,a
	sta rC
; ld a,(item)
	lda item
; cp 3
	cmp #<3
; jr z,.lv
	jeq drawItem__lv
; inc hl
	inc rL
	bne *+4
	inc rH
drawItem__lv
; ld (hl),c
	lda rC
	ldy #0
	sta (rL),y
; pop hl
	pla
	sta rL
	pla
	sta rH
drawItem__nolv
; pop af
	pla
	pla
; ld a,h
	lda rH
; or l
	ora rL
; jr z,.max
	jeq drawItem__max
; ld a,16
	lda #<16
; call at
	jsr at
; call putNum
	jsr putNum
; ld c,UI_ITEM
	ldx #<UI_ITEM
	stx rC
; jr .show
	jmp drawItem__show
drawItem__max
; ld hl,tMax
	ldx #<tMax
	stx rL
	ldx #>tMax
	stx rH
; ld a,16
	lda #<16
; call inLine
	jsr inLine
; ld c,#05
	ldx #<$05
	stx rC
drawItem__show
; ld a,(sel)
	lda sel
; ld b,a
	sta rB
; ld a,(item)
	lda item
; cp b
	cmp rB
; jr nz,.dark
	jne drawItem__dark
; ld c,UI_PICK
	ldx #<UI_PICK
	stx rC
drawItem__dark
; add a,PANEL+1
	clc
	adc #<[PANEL+1]
; jp showLine
	jmp showLine
drawItem__last
; call newLine
	jsr newLine
; ld hl,tCredits
	ldx #<tCredits
	stx rL
	ldx #>tCredits
	stx rH
; xor a
	lda #0
; call inLine
	jsr inLine
; ld hl,(credits)
	ldx credits
	stx rL
	ldx credits+1
	stx rH
; ld a,8
	lda #<8
; call at
	jsr at
; call putNum
	jsr putNum
; ld hl,tCargo
	ldx #<tCargo
	stx rL
	ldx #>tCargo
	stx rH
; ld a,15
	lda #<15
; call inLine
	jsr inLine
; call cargoSum
	jsr x_cargoSum
; ld c,a
	sta rC
; ld a,21
	lda #<21
; call at
	jsr at
; call putCargo
	jsr putCargo
; ld a,PANEL+7
	lda #<[PANEL+7]
; ld c,UI_INFO
	ldx #<UI_INFO
	stx rC
; call showLine
	jsr showLine
; ld a,(page)
	lda page
; or a
	tax
; ret z
	bne *+3
	rts
; ld c,UI_ITEM
	ldx #<UI_ITEM
	stx rC
; ld a,(sel)
	lda sel
; cp IT_BACK
	cmp #<IT_BACK
; jr nz,.b
	jne drawItem__b
; ld c,UI_PICK
	ldx #<UI_PICK
	stx rC
drawItem__b
; ld hl,tBack
	ldx #<tBack
	stx rL
	ldx #>tBack
	stx rH
; ld de,(PANEL+7)*256+28
	ldx #<[[[PANEL+7]*256]+28]
	stx rE
	ldx #>[[[PANEL+7]*256]+28]
	stx rD
; jp printAt
	jmp printAt
rank
; ld hl,rankAt
	ldx #<rankAt
	stx rL
	ldx #>rankAt
	stx rH
; ld de,(kills)
	ldx kills
	stx rE
	ldx kills+1
	stx rD
; ld a,d
	txa
; or a
	sta ZF
; ld a,e
	lda rE
; jr z,.k
	ldx ZF
	jeq rank__k
; ld a,254
	lda #<254
rank__k
; ld c,0
	ldx #<0
	stx rC
rank__l
; cp (hl)
	ldy #0
	cmp (rL),y
; jr c,.f
	jcc rank__f
; inc hl
	inc rL
	bne *+4
	inc rH
; inc c
	inc rC
; jr .l
	jmp rank__l
rank__f
; ld a,c
	lda rC
; ld hl,ranks
	ldx #<ranks
	stx rL
	ldx #>ranks
	stx rH
; jp word
	jmp word
mapView
; xor a
	lda #0
; ld (OBJS+O_TYPE),a
	sta 0+[OBJS+O_TYPE]
; ld a,(sel)
	lda sel
; cp IT_BACK
	cmp #<IT_BACK
; jr nz,.n
	jne mapView__n
; ld a,(sysNo)
	lda sysNo
; jr .s
	jmp mapView__s
mapView__n
; call nearPtr
	jsr nearPtr
; ld a,(hl)
	ldy #0
	lda (rL),y
mapView__s
; call sysPtr
	jsr x_sysPtr
; call loadPlanet
	jsr x_loadPlanet
; ld hl,.pos
	ldx #<mapView__pos
	stx rL
	ldx #>mapView__pos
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
; ld a,46
	lda #<46
; call planetSize
	jsr x_planetSize
; jp planetColors
	jmp x_planetColors
mapView__pos
	dta a(0),a(0),a(16128)
pricePtr
; add a,a
	asl @
; ld e,a
	sta rE
; ld d,0
	ldx #<0
	stx rD
; ld hl,prices
	ldx #<prices
	stx rL
	ldx #>prices
; add hl,de
	clc
	lda rL
	adc rE
	sta rL
	txa
	adc rD
	sta rH
; ret
	rts
trade
; ld a,(sel)
	lda sel
; call pricePtr
	jsr pricePtr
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
; ld a,(sel)
	lda sel
; push de
	tax
	lda rD
	pha
	lda rE
	pha
	txa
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
; pop de
	pla
	sta rE
	pla
	sta rD
; bit 2,c
	lda rC
	and #4
	sta ZF
; jr nz,.sell
	jne trade__sell
; push hl
	lda rH
	pha
	lda rL
	pha
; call cargoSum
	jsr x_cargoSum
; ld hl,holdMax
	ldx #<holdMax
	stx rL
	ldx #>holdMax
	stx rH
; cp (hl)
	ldy #0
	cmp (rL),y
; pop hl
	tax
	pla
	sta rL
	pla
	sta rH
	txa
; jr nc,.no
	jcs trade__no
; push hl
	lda rH
	pha
	lda rL
	pha
; ld hl,(credits)
	ldx credits
	stx rL
	ldx credits+1
; or a
	sec
; sbc hl,de
	lda rL
	sbc rE
	sta rL
	txa
	sbc rD
	sta rH
; jr c,.no1
	jcc trade__no1
; ld (credits),hl
	ldx rL
	stx credits
	ldx rH
	stx credits+1
; pop hl
	pla
	sta rL
	pla
	sta rH
; inc (hl)
	lda (rL),y
	clc
	adc #1
	sta (rL),y
trade__done
; ld a,SFX_POD
	lda #<SFX_POD
; call sfx
	jsr x_sfx
; ld a,(sel)
	lda sel
; call drawItem
	jsr drawItem
; ld a,IT_BACK
	lda #<IT_BACK
; jp drawItem
	jmp drawItem
trade__sell
; ld a,(hl)
	lda (rL),y
; or a
	tax
; jr z,.no
	jeq trade__no
; dec (hl)
	lda (rL),y
	sec
	sbc #1
	sta (rL),y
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
; jr nc,.c
	jcc trade__c
; ld hl,65535
	ldx #<65535
	stx rL
	ldx #>65535
	stx rH
trade__c
; ld (credits),hl
	ldx rL
	stx credits
	ldx rH
	stx credits+1
; jr .done
	jmp trade__done
trade__no1
; pop hl
	pla
	sta rL
	pla
	sta rH
trade__no
; ld a,SFX_NO
	lda #<SFX_NO
; jp sfx
	jmp x_sfx
newPrices
; ld a,(sysNo)
	lda sysNo
; call sysPtr
	jsr x_sysPtr
; ld a,(ix+SY_ECO)
	ldy #[0+SY_ECO]
	lda (rIXL),y
; ld (.eco+1),a
	sta newPrices__eco__imm
; ld ix,goodsTab
	ldx #<goodsTab
	stx rIXL
	ldx #>goodsTab
	stx rIXH
; ld hl,prices
	ldx #<prices
	stx rL
	ldx #>prices
	stx rH
; ld b,6
	ldx #<6
	stx rB
newPrices__g
; push bc
	tax
	lda rB
	pha
	lda rC
	pha
; push hl
	lda rH
	pha
	lda rL
	pha
	txa
; call rnd
	jsr rnd
; ld c,a
	sta rC
; ld a,(ix+9)
	ldy #[0+9]
	lda (rIXL),y
; ld b,15
	ldx #<15
	stx rB
; cp 100
	cmp #<100
; jr nc,.w
	jcs newPrices__w
; ld b,3
	ldx #<3
	stx rB
newPrices__w
; ld a,c
	lda rC
; and b
	and rB
; ld e,a
; srl b
	lsr rB
; sub b
	sec
	sbc rB
; ld e,a
	sta rE
; rla
	jsr flip_carry
	rol @
; sbc a,a
	lda #0
	adc #$FF
	eor #$FF
; ld d,a
	sta rD
; push ix
	lda rIXH
	pha
	lda rIXL
	pha
; pop hl
	pla
	sta rL
	pla
	sta rH
; ld bc,10
	ldx #<10
	stx rC
	ldx #>10
	stx rB
; add hl,bc
	clc
	lda rL
	adc rC
	sta rL
	lda rH
	adc rB
	sta rH
newPrices__eco
; ld c,0
	ldx newPrices__eco__imm
	stx rC
; add hl,bc
	clc
	lda rL
	adc rC
	sta rL
	lda rH
	adc rB
	sta rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; ld l,a
	sta rL
; rla
	rol @
; sbc a,a
	lda #0
	adc #$FF
	eor #$FF
; ld h,a
; add hl,de
	tax
	clc
	lda rL
	adc rE
	sta rL
	txa
	adc rD
	sta rH
; ld e,(ix+9)
	ldy #[0+9]
	lda (rIXL),y
	sta rE
	txa
; ld d,0
	ldx #<0
	stx rD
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
; ld (hl),e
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
; ld bc,GOODS_SIZE
	ldx #<GOODS_SIZE
	stx rC
	ldx #>GOODS_SIZE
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
; pop bc
	pla
	sta rC
	pla
	sta rB
	txa
; djnz .g
	dec rB
	jne newPrices__g
; ret
	rts
partPrice
; or a
	tax
; jr nz,.n0
	jne partPrice__n0
; ld a,(hull)
	lda hull
; sub GMAX
	sec
	sbc #<GMAX
; neg
	eor #$FF
	clc
	adc #1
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
	tax
	clc
	lda rL
	adc rE
	sta rL
	lda rH
	adc rD
	sta rH
	txa
; or a
	clc
; ret
	rts
partPrice__n0
; dec a
	sec
	sbc #1
; jr nz,.n1
	jne partPrice__n1
; ld a,(fuel)
	lda fuel
; sub FUELMAX
	sec
	sbc #<FUELMAX
; neg
	eor #$FF
	clc
	adc #1
; ld l,a
	sta rL
; ld h,0
	ldx #<0
	stx rH
; or a
	clc
; ret
	rts
partPrice__n1
; dec a
	sec
	sbc #1
; jr nz,.n2
	jne partPrice__n2
; ld a,(missiles)
	lda missiles
; cp MISSMAX
	cmp #<MISSMAX
; ccf
; ret c
	bcc *+3
	rts
; ld hl,80
	ldx #<80
	stx rL
	ldx #>80
	stx rH
; ret
	rts
partPrice__n2
; dec a
	sec
	sbc #1
; jr nz,.n3
	jne partPrice__n3
; ld a,(laser)
	lda laser
; ld hl,.lasers
	ldx #<partPrice__lasers
	stx rL
	ldx #>partPrice__lasers
	stx rH
; jr .lev
	jmp partPrice__lev
partPrice__n3
; dec a
	sec
	sbc #1
; jr nz,.n4
	jne partPrice__n4
; ld a,(shieldLv)
	lda shieldLv
; ld hl,.shields
	ldx #<partPrice__shields
	stx rL
	ldx #>partPrice__shields
	stx rH
partPrice__lev
; dec a
	sec
	sbc #1
; cp 2
	cmp #<2
; ccf
; ret c
	bcc *+3
	rts
; ld c,a
	sta rC
; add a,a
	asl @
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
; ld a,c
	lda rC
; or a
	clc
; ret
	rts
partPrice__n4
; ld a,(holdMax)
	lda holdMax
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
; ld hl,.bays
	ldx #<partPrice__bays
	stx rL
	ldx #>partPrice__bays
	stx rH
; jr .lev
	jmp partPrice__lev
partPrice__lasers
	dta a(900),a(2600)
partPrice__shields
	dta a(800),a(2400)
partPrice__bays
	dta a(700),a(1600)
buyPart
; ld a,(sel)
	lda sel
; call partPrice
	jsr partPrice
; jr c,.no
	jcs buyPart__no
; ld a,h
	lda rH
; or l
	ora rL
; jr z,.no
	jeq buyPart__no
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
; or a
	sec
; sbc hl,de
	lda rL
	sbc rE
	sta rL
	txa
	sbc rD
	sta rH
; jr c,.no
	jcc buyPart__no
; ld (credits),hl
	ldx rL
	stx credits
	ldx rH
	stx credits+1
; ld a,(sel)
	lda sel
; or a
	tax
; jr nz,.p1
	jne buyPart__p1
; ld a,GMAX
	lda #<GMAX
; ld (hull),a
	sta hull
; jr .done
	jmp buyPart__done
buyPart__p1
; dec a
	sec
	sbc #1
; jr nz,.p2
	jne buyPart__p2
; ld a,FUELMAX
	lda #<FUELMAX
; ld (fuel),a
	sta fuel
; jr .done
	jmp buyPart__done
buyPart__p2
; dec a
	sec
	sbc #1
	sta ZF
; ld hl,missiles
	ldx #<missiles
	stx rL
	ldx #>missiles
	stx rH
; jr z,.inc
	ldx ZF
	jeq buyPart__inc
; dec a
	sec
	sbc #1
	sta ZF
; ld hl,laser
	ldx #<laser
	stx rL
	ldx #>laser
	stx rH
; jr z,.inc
	ldx ZF
	jeq buyPart__inc
; dec a
	sec
	sbc #1
	sta ZF
; ld hl,shieldLv
	ldx #<shieldLv
	stx rL
	ldx #>shieldLv
	stx rH
; jr z,.inc
	ldx ZF
	jeq buyPart__inc
; ld hl,holdMax
	ldx #<holdMax
	stx rL
	ldx #>holdMax
	stx rH
; ld a,(hl)
	ldy #0
	lda (rL),y
; add a,8
	clc
	adc #<8
; ld (hl),a
	sta (rL),y
; jr .done
	jmp buyPart__done
buyPart__inc
; inc (hl)
	ldy #0
	lda (rL),y
	clc
	adc #1
	sta (rL),y
buyPart__done
; ld a,SFX_POD
	lda #<SFX_POD
; call sfx
	jsr x_sfx
; ld a,(sel)
	lda sel
; call drawItem
	jsr drawItem
; ld a,IT_BACK
	lda #<IT_BACK
; jp drawItem
	jmp drawItem
buyPart__no
; ld a,SFX_NO
	lda #<SFX_NO
; jp sfx
	jmp x_sfx
overPage
; call clearPanel
	jsr clearPanel
; ld hl,tOver
	ldx #<tOver
	stx rL
	ldx #>tOver
	stx rH
; call centred
	jsr centred
; ld a,17
	lda #<17
; ld c,#42
	ldx #<$42
	stx rC
; call showLine
	jsr showLine
; call newLine
	jsr newLine
; ld hl,tRating
	ldx #<tRating
	stx rL
	ldx #>tRating
	stx rH
; ld a,8
	lda #<8
; call inLine
	jsr inLine
; call rank
	jsr rank
; ld a,17
	lda #<17
; call inLine
	jsr inLine
; ld a,19
	lda #<19
; ld c,UI_INFO
	ldx #<UI_INFO
	stx rC
; call showLine
	jsr showLine
; call newLine
	jsr newLine
; ld hl,tKills
	ldx #<tKills
	stx rL
	ldx #>tKills
	stx rH
; ld a,8
	lda #<8
; call inLine
	jsr inLine
; ld hl,(kills)
	ldx kills
	stx rL
	ldx kills+1
	stx rH
; ld a,17
	lda #<17
; call at
	jsr at
; call putNum
	jsr putNum
; ld a,20
	lda #<20
; ld c,UI_INFO
	ldx #<UI_INFO
	stx rC
; call showLine
	jsr showLine
; call newLine
	jsr newLine
; ld hl,tCredits
	ldx #<tCredits
	stx rL
	ldx #>tCredits
	stx rH
; ld a,8
	lda #<8
; call inLine
	jsr inLine
; ld hl,(credits)
	ldx credits
	stx rL
	ldx credits+1
	stx rH
; ld a,17
	lda #<17
; call at
	jsr at
; call putNum
	jsr putNum
; ld a,21
	lda #<21
; ld c,UI_INFO
	ldx #<UI_INFO
	stx rC
; call showLine
	jsr showLine
; ld hl,tFire
	ldx #<tFire
	stx rL
	ldx #>tFire
	stx rH
; call centred
	jsr centred
; ld a,23
	lda #<23
; ld c,#45
	ldx #<$45
	stx rC
; jp showLine
	jmp showLine
