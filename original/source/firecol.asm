; ============================================================================
;  The colour of a fire (bank 6, in the gap behind the table of goods): white at first, then yellow, then
;  red. The colour of the sun is left out while this can be seen, light in light would turn black there
; ============================================================================
; IY = explosion -> A
fireColour:
        ld a,(iy+O_AGE)
        ld b,#47
        cp 9
        jr c,.col
        dec b
        cp 34
        jr c,.col
        ld b,#42
.col:   ld a,(SB_SUN+SO_R)
        or a
        ld a,b
        ret z
        ld a,(LUT_GLOW+#100+13*8)
        xor b
        and 7
        ld a,b
        ret nz
        cp #42
        ld a,#46                ; it stays yellow
        ret z
        inc a                   ; it stays white
        ret
