; A * C / 2 = DE - HL (both signed, |A|+|C| < 128)                      71 T
    MACRO MUL16
        ld d,a
        add a,c
        ld l,a
        ld h,high SQLO
        ld e,(hl)
        inc h
        ld a,d
        ld d,(hl)
        sub c
        ld l,a
        ld a,(hl)
        dec h
        ld l,(hl)
        ld h,a
    ENDM

; A = A * C / 32, H = high SQ8, uses B, E, L                            42 T
    MACRO MUL7
        ld b,a
        add a,c
        ld l,a
        ld e,(hl)
        ld a,b
        sub c
        ld l,a
        ld a,e
        sub (hl)
    ENDM

