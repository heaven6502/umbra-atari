; HL -> packed data, DE -> target. Bit 0: a byte as it is. Bit 1: length - 1, distance
; (a byte; if its top bit is set, more of it follows). Numbers are Elias gamma codes
unpack: ld a,#80
.byte:  ldi
.item:  add a,a
        call z,.fill
        jr nc,.byte
        call .gamma
        ret c                   ; a length beyond 16 bits marks the end
        push bc
        ld c,(hl)
        inc hl
        ld b,0
        bit 7,c
        jr z,.near
        res 7,c
        push bc
        call .gamma             ; high * 128 + low
        ex (sp),hl
        push hl                 ; low part
        ld h,b
        ld l,c
        DUP 7
        add hl,hl
        EDUP
        pop bc
        add hl,bc
        ld b,h
        ld c,l
        pop hl
.near:  ex (sp),hl              ; HL = length - 1, BC = distance - 1
        push de
        ex de,hl
        scf
        sbc hl,bc               ; source = target - distance
        ld b,d
        ld c,e
        inc bc
        pop de
        ldir
        pop hl
        jr .item
.gamma: ld bc,1
.g:     add a,a
        call z,.fill
        ccf
        ret nc                  ; 1 = that was all
        add a,a
        call z,.fill
        rl c
        rl b
        jr nc,.g
        ret
.fill:  ld a,(hl)
        inc hl
        rla
        ret
