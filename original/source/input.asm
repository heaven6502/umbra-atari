; ---------------------------------------------------------------- stick and buttons
; stX, stY = -63..63 (right, up), btn = bit 0 fire
readInput:
        ld a,(hasMouse)
        or a
        jr z,.nomouse
        ld a,(mouseX)           ; Kempston mouse: a virtual stick that follows the hand
        ld c,a
        ld a,#FB
        in a,(#DF)
        ld (mouseX),a
        sub c
        ld hl,vstX
        call .follow
        ld a,(mouseY)
        ld c,a
        ld a,#FF
        in a,(#DF)
        ld (mouseY),a
        sub c
        inc l
        call .follow
.nomouse:
        ld b,0                  ; B = up, down, left, right, fire as Kempston bits
        ld a,(hasJoy)
        or a
        jr z,.nojoy
        in a,(31)
        and 31
        ld b,a
.nojoy: ld a,#DF                ; P O
        in a,(#FE)
        rra
        jr c,.k1
        set 0,b
.k1:    rra
        jr c,.k2
        set 1,b
.k2:    ld a,#FB                ; Q
        in a,(#FE)
        rra
        jr c,.k3
        set 3,b
.k3:    ld a,#FD                ; A
        in a,(#FE)
        rra
        jr c,.k4
        set 2,b
.k4:    ld a,#7F                ; space
        in a,(#FE)
        rra
        jr c,.k5
        set 4,b
.k5:    ld a,#EF                ; 6 7 8 (cursor keys), 0
        in a,(#FE)
        ld c,a
        bit 2,c
        jr nz,.k6
        set 0,b
.k6:    bit 4,c
        jr nz,.k7
        set 2,b
.k7:    bit 3,c
        jr nz,.k8
        set 3,b
.k8:    bit 0,c
        jr nz,.k9
        set 4,b
.k9:    ld a,#F7                ; 5
        in a,(#FE)
        bit 4,a
        jr nz,.ka
        set 1,b
.ka:    ld a,#FA                ; mouse button (0 = pressed)
        in a,(#DF)
        cpl
        and 3
        jr z,.kb
        cp 3                    ; both at once: this is not a mouse
        jr z,.kb
        ld a,(hasMouse)
        or a
        jr z,.kb
        set 4,b
.kb:    ld a,#7F                ; M = rocket, B = boost
        in a,(#FE)
        bit 2,a
        jr nz,.kc
        set 5,b
.kc:    bit 4,a
        jr nz,.kd
        set 6,b
.kd:    ld a,#BF                ; ENTER = boost, J or H = jump
        in a,(#FE)
        bit 0,a
        jr nz,.ke
        set 6,b
.ke:    and #18
        cp #18
        jr z,.kf
        set 7,b
.kf:    ld hl,btn
        ld a,(hl)
        ld (hl),b
        cpl
        and b
        ld (btnNew),a           ; pressed just now
        ld a,(vstX)
        bit 0,b
        jr z,.d1
        ld a,52
.d1:    bit 1,b
        jr z,.d2
        ld a,-52
.d2:    ld (stX),a
        ld a,(vstY)
        bit 3,b
        jr z,.d3
        ld a,52
.d3:    bit 2,b
        jr z,.d4
        ld a,-52
.d4:    ld (stY),a
        ret
.follow:                        ; (HL) += A, limited to +-63
        ld e,a
        rla
        sbc a,a
        ld d,a
        ld a,(hl)
        ld c,a
        rla
        sbc a,a
        ld b,a
        ld a,c
        add a,e
        ld c,a
        ld a,b
        adc a,d
        jr z,.fp                ; sum 0..255
        ld a,c                  ; negative
        cp -63
        jr nc,.fs
        ld a,-63
        jr .fs
.fp:    ld a,c
        cp 64
        jr c,.fs
        ld a,63
.fs:    ld (hl),a
        ret

