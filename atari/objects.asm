; ============================================================================
;  Flight logic by hand (bank LOGIC): the parts of logic.asm that run many times per picture.
;  They give exactly the numbers of the Z80 routines that are quoted in tools/patch_z80.py
; ============================================================================

; ---------------------------------------------------------------- the ship's own turning: nose and up change by a constant step
; per tick. All ticks at once: step * dt
        .macro add_steps                ; ticks (1..4)
        .rept 12
        .if [#&1]=0
        ldy #O_DN+#
        lda (rIYL),y
        sta n0
        .if :1=3
        sta n2
        .endif
        iny
        lda (rIYL),y
        .if :1=2
        asl n0
        rol @
        .endif
        .if :1=4
        asl n0
        rol @
        asl n0
        rol @
        .endif
        .if :1=3
        sta n3
        asl n0
        rol @
        tax
        lda n0
        clc
        adc n2
        sta n0
        txa
        adc n3
        .endif
        sta n1
        ldy #O_NOSE+#+[#/6]*2           ; (up follows two bytes behind nose)
        lda (rIYL),y
        clc
        adc n0
        sta (rIYL),y
        iny
        lda (rIYL),y
        adc n1
        sta (rIYL),y
        .endif
        .endr
        rts
        .endm
turnObj lda dt
        cmp #4
        jcs turn_4_ticks
        cmp #2
        jcc turn_1_tick
        jeq turn_2_ticks
        add_steps 3
turn_4_ticks
        add_steps 4
turn_2_ticks
        add_steps 2
turn_1_tick
        add_steps 1

; ---------------------------------------------------------------- position += nose * speed. A = speed
flyObj  sta n0
        lda #0
        ldx dt
fo1     clc
        adc n0
        dex
        bne fo1
        sta n2                          ; at most 64
        ldy #O_FAST
        lda (rIYL),y
        lsr @
        jcs fly_fast
        .rept 3,#
        ldy #O_NOSE+1+#*2
        lda (rIYL),y
        clc
        adc n2
        tax
        lda (rIYL),y
        sec
        sbc n2
        tay
        sec
        lda SQLO,x
        sbc SQLO,y
        sta n0
        lda SQHI,x
        sbc SQHI,y
        .rept 3
        asl n0
        rol @
        .endr
        ldx #0                          ; /32: the high byte, with its sign
        cmp #$80
        bcc *+3
        dex
        ldy #O_POS+#*2
        clc
        adc (rIYL),y
        sta (rIYL),y
        iny
        txa
        adc (rIYL),y
        sta (rIYL),y
        .endr
        rts
fly_fast                                ; four times as much
        .rept 3,#
        ldy #O_NOSE+1+#*2
        lda (rIYL),y
        clc
        adc n2
        tax
        lda (rIYL),y
        sec
        sbc n2
        tay
        sec
        lda SQLO,x
        sbc SQLO,y
        sta n0
        lda SQHI,x
        sbc SQHI,y
        .rept 3
        cmp #$80
        ror @
        ror n0
        .endr
        sta n1
        ldy #O_POS+#*2
        lda (rIYL),y
        clc
        adc n0
        sta (rIYL),y
        iny
        lda (rIYL),y
        adc n1
        sta (rIYL),y
        .endr
        rts

; ---------------------------------------------------------------- the rates follow the stick, dt ticks. axT, axT+2 = rates the
; stick asks for. A turn banks the ship: bank = 20 * rate, the difference to the bank we have fades by 1/8 per tick
        .macro eighth                   ; A, :1 = 16 bits / 8
        .rept 3
        cmp #$80
        ror @
        ror :1
        .endr
        .endm
        .macro follow                   ; goal, rate, sum of the rates
        sec
        lda :1
        sbc :2
        sta n0
        lda :1+1
        sbc :2+1
        eighth n0
        sta n1
        lda n0
        clc
        adc :2
        sta :2
        sta n2
        lda n1
        adc :2+1
        sta :2+1
        sta n3
        lda n2
        clc
        adc :3
        sta :3
        lda n3
        adc :3+1
        sta :3+1
        .endm
steerTicks
        lda dt
        sta n4
steer_tick
        follow axT,rateX,accX
        lda n3
        asl n2
        rol @
        asl n2
        rol @
        sta n3
        lda n2
        clc
        adc rateX
        sta n2
        lda n3
        adc rateX+1
        asl n2
        rol @
        asl n2
        rol @
        sta n3
        lda n2
        sec
        sbc bank_
        sta n0
        lda n3
        sbc bank_+1
        eighth n0
        sta n1
        lda n0
        clc
        adc bank_
        sta bank_
        lda n1
        adc bank_+1
        sta bank_+1
        lda n0
        clc
        adc accR
        sta accR
        lda n1
        adc accR+1
        sta accR+1
        follow axT+2,rateY,accY
        dec n4
        jne steer_tick
        rts

; ---------------------------------------------------------------- list of the visible objects in ORDER, farthest first: key,
; address low, high; ends with 255,0,0
sortObjs
        lda #<OBJS
        sta rIYL
        lda #>OBJS
        sta rIYH
        lda #0
        sta n0                          ; length of the list
        lda #NOBJ
        sta n1
so1     ldy #O_TYPE
        lda (rIYL),y
        beq so_skip
        ldy #O_SCALE
        lda (rIYL),y
        beq so_skip
        ldy #O_ZKEY
        lda (rIYL),y
        sta n2
        ldx n0
        beq so_put
so2     lda ORDER-3,x
        cmp n2
        bcs so_put                      ; that one is farther away: stay behind it
        sta ORDER,x
        lda ORDER-2,x
        sta ORDER+1,x
        lda ORDER-1,x
        sta ORDER+2,x
        dex
        dex
        dex
        bne so2
so_put  lda n2
        sta ORDER,x
        lda rIYL
        sta ORDER+1,x
        lda rIYH
        sta ORDER+2,x
        lda n0
        clc
        adc #3
        sta n0
so_skip lda rIYL
        clc
        adc #O_SIZE
        sta rIYL
        bcc *+4
        inc rIYH
        dec n1
        bne so1
        ldx n0
        lda #255
        sta ORDER,x
        lda #0
        sta ORDER+1,x
        sta ORDER+2,x
        ; ---- only the nearest ship is worth the full model (unless the others are large as well), and none of them while
        ; there is an explosion
        lda dustMask
        eor #VF_DUST
        .rept 3
        asl @
        adc #0
        .endr
        clc
        adc #1
        sta n1
so_lod  ldx n0
        beq so9
        dex
        dex
        dex
        stx n0
        lda ORDER+1,x
        sta rIYL
        lda ORDER+2,x
        sta rIYH
        ldy #O_TYPE
        lda (rIYL),y
        cmp #1
        bne so_lod
        dec n1
        beq so_lod
        ldy #O_SCALE
        lda (rIYL),y
        cmp #LODSCALE2
        bcs so_lod
        ldy #O_MODEL
        lda (rIYL),y
        cmp #MD_STATION
        beq so_lod
        adc #1                          ; (carry is clear for every model below the station)
        ldy #O_DRAW
        sta (rIYL),y
        jmp so_lod
so9     rts

; ---------------------------------------------------------------- stick -> rate that it asks for, 8.8 units per tick:
; HL = A * (24 + |A|) / 2, so small moves are fine. |A| * (24 + |A|) = (2|A| + 24)^2 / 4 - 144. |A| < 104
stickCurve
        sta n0
        asl @
        bcc *+6
        eor #$FF
        adc #0                          ; (carry is set)
        clc
        adc #24
        tax
        lda square_sum_low,x
        sec
        sbc #144
        sta rL
        lda square_sum_high,x
        sbc #0
        sta rH
        bit n0
        bpl cu1
        sec
        lda #0
        sbc rL
        sta rL
        lda #0
        sbc rH
        sta rH
cu1     lda rH
        cmp #$80
        ror rH
        ror rL
        rts
