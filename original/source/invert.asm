; ============================================================================
;  Key I: up and down change places while we fly, not in the menus. The game's bank is full,
;  so this (and the version number) lives in the four gaps of 31 bytes between the entries of the edge loops
; ============================================================================
        ORG EDGEENT+33
flyInput:
        call readInput
        ld a,#DF                ; P O I U Y
        in a,(#FE)
        ld hl,invKey
        and 4
        cp (hl)
        ld (hl),a
        call c,invFlip          ; carry: 0 now, 4 before = pressed just now
        ld a,(invY)
        or a
        ret z
        ld hl,stY
        xor a
        sub (hl)
        ld (hl),a
        ret
        ASSERT $ <= EDGEENT+64

        ORG EDGEENT+97
invFlip:
        ld hl,invY
        ld a,(hl)
        cpl
        ld (hl),a
        or a
        ld hl,mInverted
        jr nz,.say
        ld hl,mNormal
.say:   ld c,#45
        jp say
        ASSERT $ <= EDGEENT+128

        ORG EDGEENT+161
mInverted:  DB "Y AXIS INVERTED",0
mNormal:    DB "Y AXIS NORMAL",0
        ASSERT $ <= EDGEENT+192

        ORG EDGEENT+225
invKey:     DB 4
invY:       DB 0                ; 255 = inverted
; the last line of the title page
titleText:
        ld hl,tFire
        ld de,#170B
        ld c,#45
        call printAt
        ld hl,tVersion
        ld de,#171B
        ld c,#43
        jp printAt
tVersion:   DB "V1.1",0
        ASSERT $ <= EDGEENT+256
