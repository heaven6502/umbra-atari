; the radar: from hud.asm of the original, without colours and for one screen
RADX        EQU 127
RADY        EQU 164
radar:  ld a,(radarNo)
        inc a
        and NOBJ-1
        ld (radarNo),a
        ld l,a
        add a,a
        add a,a
        add a,low BLIPS
        ld ixl,a
        ld ixh,high BLIPS
        ld h,0                  ; IY -> object
        DUP 6
        add hl,hl
        EDUP
        ld a,h
        add a,high OBJS
        ld iyh,a
        ld a,l
        ld iyl,a
        ld a,(ix+3)
        or a
        jr z,.new
        call .draw
        ld (ix+3),0
.new:   ld a,(iy+O_TYPE)
        or a
        jr nz,.there
        ld a,(radarNo)          ; number 0 is the station: also when it is far away
        or a
        jr nz,.out
.there:
        ld a,(iy+O_BLIP)
        or a
        jr z,.out
        ld h,high SQ8           ; inside the disc?
        ld l,(iy+O_POS+1)
        ld a,(hl)
        ld l,(iy+O_POS+5)
        add a,(hl)
        cp 27
        jr nc,.out
        ld a,(iy+O_POS+1)       ; x * 13/16
        ld c,a
        sra a
        sra a
        ld b,a
        sra a
        sra a
        add a,c
        sub b
        add a,RADX
        ld (ix+0),a
        ld a,(iy+O_POS+5)       ; z * 3/8
        ld c,a
        sra a
        add a,c
        sra a
        sra a
        neg
        add a,RADY
        ld (ix+2),a
        ld c,a
        ld a,(iy+O_POS+3)       ; height * 1/4, at most 10
        sra a
        sra a
        cp 11
        jr c,.hp
        cp -10
        jr nc,.hp
        rla
        ld a,10
        jr nc,.hp
        ld a,-10
.hp:    neg
        add a,c
        cp 190
        jr c,.hq
        ld a,190
.hq:    ld (ix+1),a
        ld a,(iy+O_BLIP)
        ld (ix+3),a
        call .draw
.out:   ret
.draw:  ; ---- XOR the blip IX on both screens, colour A
        ld a,(ix+0)
        ld l,a
        and 7
        ld e,a
        ld d,high BITS
        ld a,(de)
        ld c,a                  ; C = pixel
        ld a,l
        rrca
        rrca
        rrca
        and 31
        ld (.cx+1),a
        ld a,(ix+1)             ; ---- the head, two lines of two pixels
        call .addr
        ld a,c
        rrca
        jr nc,.w
        xor a                   ; (does not cross into the next cell)
.w:     or c
        ld b,a
        call .xor
        ld a,(ix+1)
        inc a
        call .addr
        call .xor
        ld b,c                  ; ---- the stalk down (or up) to the plane
        ld a,(ix+2)
        ld d,(ix+1)
        cp d
        ret z
        jr c,.up
        sub d
        sub 2
        ret c
        ret z
        ld e,a
        inc d
        inc d
        jr .st
.up:    ld e,a
        ld a,d
        ld d,e
        sub e
        ld e,a
.st:    ld a,d
        call .addr
        call .xor
        inc d
        dec e
        jr nz,.st
        ret
.xor:   ld a,(hl)
        xor b
        ld (hl),a
        ret
.addr:  ld h,a                  ; line A (in the last third) -> HL, column from .cx
        and #38
        add a,a
        add a,a
.cx:    or 0
        ld l,a
        ld a,h
        and 7
        or #D8
        ld h,a
        ret
