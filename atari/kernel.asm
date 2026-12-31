; ============================================================================
;  Resident part: interrupt, calls between the banks, small helpers of the translated code
; ============================================================================
nmi_handler
        bit NMIST
        bpl vertical_blank
color_interrupt                         ; (colorset.asm puts the handler of this screen here)
        jmp cockpit_colors
vertical_blank
        pha
        txa
        pha
        tya
        pha
        cld
        inc ticks
        inc sinceFlip
        jsr watch_help_key
        lda help_is_shown
        beq *+5
        jmp help_frame
        lda flipReq                     ; ---- show the other view when a picture is complete
        beq no_flip
        lda sinceFlip
        cmp minTicks
        bcc no_flip
        sta frameTicks
        lda shown_view
        eor #1
        sta shown_view
        tax
        lda display_list_low,x
        sta show_list+1
        lda display_list_high,x
        sta show_list_high+1
        lda #0
        sta sinceFlip
        sta flipReq
        ldx planet_next
        beq no_flip
        jsr show_planet
no_flip
        lda view_luminance
        sta COLPF1
        lda planet_next
        beq *+5
        jsr planet_top
show_list                               ; the cockpit part always jumps to view A: set it every time
        lda #<view_list_a
        sta DLISTL
show_list_high
        lda #>view_list_a
        sta DLISTH
vertical_blank_music
        jsr title_music_frame           ; (or musicTick)
        lda cur_port
        sta PORTB
        pla
        tay
        pla
        tax
        pla
        rti

display_list_low        dta <view_list_a,<view_list_b
display_list_high       dta >view_list_a,>view_list_b

; ---------------------------------------------------------------- calls between banks
; every such call goes through a stub "x_name", which keeps PORTB on the stack (gen/stubs.asm); it ends here
far_leave                               ; A and all flags survive
        sta far_a
        php
        pla
        sta far_flags
        pla
        sta cur_port
        sta PORTB
        lda far_flags
        pha
        lda far_a
        plp
        rts
set_bank                                ; X = bank, for good
        lda bank_table,x
        sta cur_port
        sta PORTB
        rts
x_clear_radar
        lda cur_port
        pha
        lda bank_table+bank_hud
        sta cur_port
        sta PORTB
        jsr clear_radar
        jmp far_leave

reset_stack                             ; "ld sp,STACK"
        pla
        tax
        pla
        tay
        txa
        ldx #$FF
        txs
        tax
        tya
        pha
        txa
        pha
        rts

wait_frame
        lda ticks
        cmp ticks
        beq *-3
        rts

; ---------------------------------------------------------------- helpers of the translated code
flip_carry                              ; nothing but the carry changes
        bcc *+4
        clc
        rts
        sec
        rts

store_zf                                ; the flags of a native routine are wanted later
        php
        pha
        bne *+6
        lda #0
        beq *+4
        lda #1
        sta ZF
        pla
        plp
        rts

z_ldi   pha                             ; (DE) := (HL), both one further, BC one less
        ldy #0
        lda (rL),y
        sta (rE),y
        inc rL
        bne *+4
        inc rH
        inc rE
        bne *+4
        inc rD
        lda rC
        bne *+4
        dec rB
        dec rC
        pla
        rts

z_ldi_n                                 ; Y times LDI
        sty copy_length
        pha
        ldy #0
zn1     lda (rL),y
        sta (rE),y
        iny
        cpy copy_length
        bne zn1
        lda rC                          ; BC -= Y
        sec
        sbc copy_length
        sta rC
        bcs *+4
        dec rB
zn2     tya                             ; HL += Y, DE += Y
        clc
        adc rL
        sta rL
        bcc *+4
        inc rH
        tya
        clc
        adc rE
        sta rE
        bcc *+4
        inc rD
        pla
        rts

z_ldir  pha                             ; BC bytes from HL to DE; both stand behind them afterwards
        ldy #0
        lda rB
        beq zl2
zl1     lda (rL),y                      ; whole pages
        sta (rE),y
        iny
        bne zl1
        inc rH
        inc rD
        dec rB
        bne zl1
zl2     lda rC
        beq zl4
zl3     lda (rL),y
        sta (rE),y
        iny
        cpy rC
        bne zl3
        lda #0
        sta rC
        beq zn2
zl4     pla
        rts

; HL := A * C / 2, both signed, |A| + |C| < 128
z_mulp  sta tA
        clc
        adc rC
        tax
        lda tA
        sec
        sbc rC
        tay
        sec
        lda SQLO,x
        sbc SQLO,y
        sta rL
        lda SQHI,x
        sbc SQHI,y
        sta rH
        rts
; HL := -A * C / 2
z_muln  sta tA
        clc
        adc rC
        tay
        lda tA
        sec
        sbc rC
        tax
        sec
        lda SQLO,x
        sbc SQLO,y
        sta rL
        lda SQHI,x
        sbc SQHI,y
        sta rH
        rts
z_mulp_alt
        sta tA
        clc
        adc rC2
        tax
        lda tA
        sec
        sbc rC2
        tay
        sec
        lda SQLO,x
        sbc SQLO,y
        sta rL2
        lda SQHI,x
        sbc SQHI,y
        sta rH2
        rts
; A := A * C / 32
z_mul7  sta tA
        clc
        adc rC
        tax
        lda tA
        sec
        sbc rC
        tay
        sec
        lda SQ8,x
        sbc SQ8,y
        rts
z_mul7_alt
        sta tA
        clc
        adc rC2
        tax
        lda tA
        sec
        sbc rC2
        tay
        sec
        lda SQ8,x
        sbc SQ8,y
        rts
; rounded high byte of the word at HL, -64..63; HL += 2
z_hibyte
        ldy #0
        lda (rL),y
        inc rL
        asl @
        lda (rL),y
        inc rL
        adc #0
        cmp #64
        bcc zh1
        cmp #$C0
        bcs zh1
        cmp #$80
        lda #63
        bcc zh1
        lda #$C0
zh1     rts
; (mulC * mulD - mulA * mulB) / 64
z_cross lda mulB
        clc
        adc mulA
        tax
        lda mulB
        sec
        sbc mulA
        tay
        sec
        lda SQ8,x
        sbc SQ8,y
        sta tA
        lda mulD
        clc
        adc mulC
        tax
        lda mulD
        sec
        sbc mulC
        tay
        sec
        lda SQ8,x
        sbc SQ8,y
        sec
        sbc tA
        bvc zc1
        bmi zc2                         ; too much for 8 bits: take the largest number of the right sign
        lda #$C0
        rts
zc2     lda #63
        rts
zc1     cmp #$80
        ror @
        rts
; light on one axis: (light . axis) / 4
z_light
        .rept 3,#
        lda mulA+#
        clc
        adc lightX+#
        tax
        lda mulA+#
        sec
        sbc lightX+#
        tay
        sec
        lda SQ8,x
        sbc SQ8,y
      .if #>0
        clc
        adc tA
      .endif
      .if #<2
        sta tA
      .endif
        .endr
        cmp #$80
        ror @
        cmp #$80
        ror @
        rts

rnd     lda seed+1                      ; random byte
        lsr @
        lda seed
        ror @
        eor seed+1
        sta seed+1
        lda seed
        lsr @
        lda seed+1
        ror @
        eor seed
        sta seed
        eor seed+1
        sta seed+1
        rts

; ---------------------------------------------------------------- stick, keys and buttons
; stX, stY = -52, 0, 52 (right, up); btn = right, left, down, up, fire, rocket, boost, jump (bits 0..7)
readInput
        lda help_wanted                 ; the key HELP: the game waits in here (help.asm)
        beq read_input_only
        jsr x_help
read_input_only
        lda PORTA
        and #15
        tax
        lda stick_bits,x
        sta n0
        lda TRIG0
        bne *+8
        lda #$10
        ora n0
        sta n0
        lda CONSOL                      ; START = jump, SELECT = rocket, OPTION = boost
        eor #7
        and #7
        tax
        lda console_bits,x
        ora n0
        sta n0
        lda #0
        sta key_code
        lda SKSTAT                      ; a key is held down?
        and #4
        bne no_key
        lda KBCODE
        and #$3F
        sta key_code
        ldx #key_count-1
ri1     cmp key_table,x
        beq ri2
        dex
        bpl ri1
        bmi no_key
ri2     lda key_bits,x
        ora n0
        sta n0
no_key  lda btn
        eor #$FF
        and n0
        sta btnNew
        lda n0
        sta btn
        ldx #0
        lsr @
        bcc *+4
        ldx #52
        lsr @
        bcc *+4
        ldx #<[0-52]
        stx stX
        ldx #0
        lsr @
        bcc *+4
        ldx #<[0-52]
        lsr @
        bcc *+4
        ldx #52
        stx stY
        rts
stick_bits      dta 0,0,0,0, 0,%0101,%1001,%0001, 0,%0110,%1010,%0010, 0,%0100,%1000,0
console_bits    dta 0,$80,$20,$A0,$40,$C0,$60,$E0
key_table       dta $0A,$08,$2F,$3F,$21, $07,$06,$0E,$0F, $25, $15,$0C, $01,$39     ; P O Q A SPACE, cursor, M, B RETURN, J H
key_bits        dta $01,$02,$08,$04,$10, $01,$02,$08,$04, $20, $40,$40, $80,$80
key_count = key_bits-key_table

invertKey                               ; carry = I was pressed just now
        lda key_code
        cmp #$0D
        beq ik1
        lda #0
        sta ik_last
        clc
        rts
ik1     lda ik_last
        bne ik2
        inc ik_last
        sec
        rts
ik2     clc
        rts
ik_last dta 0
