; ---------------------------------------------------------------- lookup tables of the sky objects (bank 6)
; A = palette number, D = first of 6 pages: full cells (tile lo, attr, tile hi),
; then the same three for limb cells. C = octant the picture is rolled by. The index is the
; material - 8: level 0 has no entries, drawSky finds it by the borrow of that subtraction.
buildLut6:
        call palPtr
        push de
        push bc
        call buildLut3.go
        pop bc
        pop de
        inc d
        inc d
        inc d
        jr buildLut3.go         ; HL already points at the limb half
buildLut3:
        call palPtr
.go:    ld a,c
        ld (rotLut.oct+1),a
        push hl
        push de
        ld e,-8                 ; E = material - 8
.lev:   ld b,(hl)               ; colour pair
        inc hl
        ld a,(hl)               ; density: 64 bytes of tiles each
        inc hl
        rrca
        rrca
        and #3F
        add a,high TILES
        ld c,a
        inc d
        DUP 8
        ld a,b
        ld (de),a
        inc d
        ld a,c
        ld (de),a
        dec d
        inc e
        EDUP
        dec d
        ld a,e
        cp -8
        jr nz,.lev
        pop de
        pop hl
        ; falls into rotLut and returns HL behind the 32 entries

; rewrite only the low bytes for another octant: DE = page, HL -> 32 ramp entries
rotLut:
        inc hl
        ld e,-8
.lev:   ld a,(hl)
        inc hl
        inc hl
        rrca
        rrca
        and #C0
        ld b,a                  ; low byte of the density's first tile
.oct:   ld a,0
        DUP 8
        and 7
        ld c,a
        add a,a
        add a,a
        add a,a
        add a,b
        ld (de),a
        inc e
        ld a,c
        inc a
        EDUP
        ld a,e
        cp -8
        jr nz,.lev
        dec hl
        ret

palPtr: ld l,a                  ; A = palette -> HL, 128 bytes each
        ld h,0
        ld b,7
.m:     add hl,hl
        djnz .m
        ld a,l
        add a,low PALS
        ld l,a
        ld a,h
        adc a,high PALS
        ld h,a
        ret

