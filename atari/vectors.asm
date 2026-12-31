; ============================================================================
;  3D maths (bank LOGIC). Camera space: x right, y up, z into the screen, 16 bits signed. Everything
;  that exists is simply turned around the pilot by three small angles (1/512 rad), with n*n/8 tables
; ============================================================================

; camYaw, camPitch, camRoll -> low bytes of the tables in rotVec. Z = the view does not turn at all.
; The tables hold n*n/8 twice, so that (angle + coordinate) needs no addition: it is a table that starts at the angle
setTurn .rept 3,#
        lda camYaw+#
        sta turn_a:1xl+1
        sta turn_a:1xh+1
        sta turn_a:1yl+1
        sta turn_a:1yh+1
        eor #$FF
        clc
        adc #1
        sta turn_s:1xl+1
        sta turn_s:1xh+1
        sta turn_s:1yl+1
        sta turn_s:1yh+1
        .endr
        lda camYaw
        ora camPitch
        ora camRoll
        rts

; turn the vector at HL (x, y, z)
vec = n4                                ; its copy in the zero page: 6 bytes
rotVec  ldy #5
        .rept 5,#
        lda (rL),y
        sta vec+5-#
        dey
        .endr
        lda (rL),y
        sta vec
        ; ---- yaw:   x -= a * z, z += a * x
        lda turn_a0xl+1
        beq rv0
        lda vec+4                       ; rounded high byte
        asl @
        lda vec+4+1
        adc #0
        tay
        sec
turn_s0xl lda turn_square_low,y
turn_a0xl sbc turn_square_low,y
        sta n0
turn_s0xh lda turn_square_high,y
turn_a0xh sbc turn_square_high,y
        sta n1
        lda vec+0
        clc
        adc n0
        sta vec+0
        lda vec+0+1
        adc n1
        sta vec+0+1
        lda vec+0                       ; rounded high byte
        asl @
        lda vec+0+1
        adc #0
        tay
        sec
turn_a0yl lda turn_square_low,y
turn_s0yl sbc turn_square_low,y
        sta n0
turn_a0yh lda turn_square_high,y
turn_s0yh sbc turn_square_high,y
        sta n1
        lda vec+4
        clc
        adc n0
        sta vec+4
        lda vec+4+1
        adc n1
        sta vec+4+1
rv0
        ; ---- pitch: y -= a * z, z += a * y
        lda turn_a1xl+1
        beq rv1
        lda vec+4                       ; rounded high byte
        asl @
        lda vec+4+1
        adc #0
        tay
        sec
turn_s1xl lda turn_square_low,y
turn_a1xl sbc turn_square_low,y
        sta n0
turn_s1xh lda turn_square_high,y
turn_a1xh sbc turn_square_high,y
        sta n1
        lda vec+2
        clc
        adc n0
        sta vec+2
        lda vec+2+1
        adc n1
        sta vec+2+1
        lda vec+2                       ; rounded high byte
        asl @
        lda vec+2+1
        adc #0
        tay
        sec
turn_a1yl lda turn_square_low,y
turn_s1yl sbc turn_square_low,y
        sta n0
turn_a1yh lda turn_square_high,y
turn_s1yh sbc turn_square_high,y
        sta n1
        lda vec+4
        clc
        adc n0
        sta vec+4
        lda vec+4+1
        adc n1
        sta vec+4+1
rv1
        ; ---- roll:  x -= a * y, y += a * x
        lda turn_a2xl+1
        beq rv2
        lda vec+2                       ; rounded high byte
        asl @
        lda vec+2+1
        adc #0
        tay
        sec
turn_s2xl lda turn_square_low,y
turn_a2xl sbc turn_square_low,y
        sta n0
turn_s2xh lda turn_square_high,y
turn_a2xh sbc turn_square_high,y
        sta n1
        lda vec+0
        clc
        adc n0
        sta vec+0
        lda vec+0+1
        adc n1
        sta vec+0+1
        lda vec+0                       ; rounded high byte
        asl @
        lda vec+0+1
        adc #0
        tay
        sec
turn_a2yl lda turn_square_low,y
turn_s2yl sbc turn_square_low,y
        sta n0
turn_a2yh lda turn_square_high,y
turn_s2yh sbc turn_square_high,y
        sta n1
        lda vec+2
        clc
        adc n0
        sta vec+2
        lda vec+2+1
        adc n1
        sta vec+2+1
rv2
        ldy #5
        .rept 5,#
        lda vec+5-#
        sta (rL),y
        dey
        .endr
        lda vec
        sta (rL),y
        rts

; ---------------------------------------------------------------- HL := DE (signed) * C / 256, rounded down, with the tables
; (a+b)^2/4 and (a-b)^2/4: they start at C and at 255-C
mulS    lda rC
        jsr set_factor
mul_by_factor
        ldy rE                          ; low byte: only the high byte of its product counts
ms_a    lda square_sum_low,y
ms_b    cmp square_diff_low,y
ms_c    lda square_sum_high,y
ms_d    sbc square_diff_high,y
        tax
        ldy rD
        sec
ms_e    lda square_sum_low,y
ms_f    sbc square_diff_low,y
        sta rL
ms_g    lda square_sum_high,y
ms_h    sbc square_diff_high,y
        cpy #$80                        ; negative: the high byte counted 256 too much
        bcc *+4
        sbc rC
        sta rH
        txa
        clc
        adc rL
        sta rL
        bcc *+4
        inc rH
        rts
set_factor
        sta ms_a+1
        sta ms_c+1
        sta ms_e+1
        sta ms_g+1
        eor #$FF
        sta ms_b+1
        sta ms_d+1
        sta ms_f+1
        sta ms_h+1
        rts

; ---------------------------------------------------------------- projection. HL -> x, y, z. Carry = in front of the camera
; and not far outside of the view: pX, pY = position on the screen relative to its centre (8.8 in 24 bits, y down),
; pS = reciprocal mantissa, pN = shift; size of an object = pS << pN
project ldy #5
        lda (rL),y                      ; z first: is it in front of us?
        sta vec+5
        sec
        sbc #1
        cmp #63
        bcc *+4
        clc                             ; behind, or closer than 256
        rts
        .rept 4,#
        dey
        lda (rL),y
        sta vec+4-#
        .endr
        dey
        lda (rL),y
        sta vec
        .rept 2,#                       ; |x| < z and |y| < z ?
        sec
        lda vec+4
        sbc vec+:1*2
        lda vec+5
        sbc vec+:1*2+1
        bmi pj_out
        clc
        lda vec+4
        adc vec+:1*2
        lda vec+5
        adc vec+:1*2+1
        bmi pj_out
        .endr
        ldx #0
        lda vec+5
        jmp pj3
pj2     inx                             ; scale up until z is in 8192..16383
        asl vec+4
        rol @
        asl vec
        rol vec+1
        asl vec+2
        rol vec+3
pj3     cmp #$20
        bcc pj2
        stx pN
        asl vec+4
        rol @
        asl vec+4
        rol @
        tax
        lda RCS,x
        sta pS
        sta rC
        jsr set_factor
        lda vec
        sta rE
        lda vec+1
        sta rD
        jsr mul_by_factor                     ; x * s / 256 is in 1/32 pixels
        ldx #0
        jsr pj_fix
        sec                             ; screen y grows downwards
        lda #0
        sbc vec+2
        sta rE
        lda #0
        sbc vec+3
        sta rD
        jsr mul_by_factor
        ldx #pY-pX
        jsr pj_fix
        sec
        rts
pj_out  clc
        rts
pj_fix  lda rH                          ; 1/32 pixels -> 24 bits
        cmp #$80
        lda #0
        bcc *+4
        lda #$FF
        .rept 3
        asl rL
        rol rH
        rol @
        .endr
        sta pX+2,x
        lda rL
        sta pX,x
        lda rH
        sta pX+1,x
        rts

; ---------------------------------------------------------------- stars. HL = shift per picture in x, DE = in y (8.8), camRoll
moveStars
        lda starGroups
        sta n9
        ldx #0
mv1     stx n8
        lda camRoll
        sta rC
        beq mv2
        lda rL
        pha
        lda rH
        pha
        lda STARS+3,x                   ; x += roll * (y - 64)
        and #127
        sec
        sbc #VLINES/2
        cmp #$80
        ror @
        jsr z_mulp
        ldx n8
        asl rL
        rol rH
        lda STARS,x
        clc
        adc rL
        sta STARS,x
        lda STARS+1,x
        adc rH
        sta STARS+1,x
        pla
        sta rH
        pla
        sta rL
        jsr mv_add_x
        lda STARS+1,x                   ; y -= roll * (x - 128)
        sec
        sbc #128
        cmp #$80
        ror @
        sta n7
        lda rL
        pha
        lda rH
        pha
        lda n7
        jsr z_muln
        ldx n8
        asl rL
        rol rH
        lda STARS+2,x
        clc
        adc rL
        sta STARS+2,x
        lda STARS+3,x
        adc rH
        sta STARS+3,x
        pla
        sta rH
        pla
        sta rL
        jmp mv3
mv2     jsr mv_add_x
mv3     lda STARS+2,x
        clc
        adc rE
        sta STARS+2,x
        lda STARS+3,x
        adc rD
        sta STARS+3,x
        txa
        clc
        adc #4
        tax
        dec n9
        jne mv1
        rts
mv_add_x
        lda STARS,x
        clc
        adc rL
        sta STARS,x
        lda STARS+1,x
        adc rH
        sta STARS+1,x
        rts
