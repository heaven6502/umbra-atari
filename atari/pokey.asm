; ============================================================================
;  The music computes the registers of an AY chip (AYB); here they become POKEY's.
;  The lowest voice gets channels 1+2 (16 bits at 1.77 MHz: exact), the others channels 3 and 4
;  (8 bits at 64 kHz), a voice with noise always one of these two.
;  Test: tools/voice_hops.py
; ============================================================================
pk_bass   = pk
pk_chan   = pk+1
pk_vol    = pk+2
pk_lo     = pk+3
pk_hi     = pk+4
pk_best   = pk+5                        ; 2 bytes
pk_high   = pk+7
pokeyOut
        ldx #2                          ; ---- which voice is the lowest?
        lda #255
        sta pk_bass
        lda #0
        sta pk_best
        sta pk_best+1
po1     lda AYB+8,x
        beq po3
        lda AYB+7
        and tone_bit,x
        bne po3                         ; no tone
        lda AYB+7
        and noise_bit,x
        beq po3                         ; noise
        txa
        asl @
        tay
        lda AYB,y
        cmp pk_best
        lda AYB+1,y
        sbc pk_best+1
        bcc po3
        lda AYB,y
        sta pk_best
        lda AYB+1,y
        sta pk_best+1
        stx pk_bass
po3     dex
        bpl po1
        ; ---- A voice that goes on sounding stays on its channel: every move would be a click.
        ; The lowest one takes channels 1+2 only when it starts a note, or when 8 bits are not enough for it
        ldy bass_voice
        ldx pk_bass
        bmi no_tone_at_all
        cpx bass_voice
        beq channels_known
        lda AYB+8,y
        beq bass_is_free
        lda AYB+7
        and noise_bit,y
        beq change_bass                 ; noise is not possible on 1+2
bass_is_free
        lda last_volume,x
        cmp AYB+8,x
        bcs not_a_new_note
        lda AYB+8,y                     ; louder than before: a new note
        beq change_bass
        lda pk_best
        cmp #<BETTER_16_BITS
        lda pk_best+1
        sbc #>BETTER_16_BITS
        bcs change_bass
not_a_new_note
        lda pk_best
        cmp #<LOWEST_8_BITS
        lda pk_best+1
        sbc #>LOWEST_8_BITS
        bcc channels_known
        lda AYB+8,y
        beq change_bass
        tya
        asl @                           ; two bytes per period
        tay
        lda AYB,y
        cmp #<LOWEST_8_BITS
        lda AYB+1,y
        sbc #>LOWEST_8_BITS
        bcs channels_known              ; the other one needs the 16 bits as well
change_bass                             ; the two voices swap their channels, the third one stays
        ldy bass_voice
        lda voice_channel,x
        sta voice_channel,y
        stx bass_voice
        jmp channels_known
no_tone_at_all
        lda AYB+8,y
        beq channels_known
        lda AYB+7
        and noise_bit,y
        bne channels_known
        ldx #2                          ; noise needs channel 3 or 4: that of a silent voice
find_silent
        lda AYB+8,x
        beq change_bass
        dex
        bpl find_silent
channels_known
        ldx #2
keep_volume
        lda AYB+8,x
        sta last_volume,x
        dex
        bpl keep_volume

        ldx bass_voice                  ; ---- channels 1+2
        lda AYB+7
        and tone_bit,x
        bne po4
        lda AYB+7
        and noise_bit,x
        beq po4
        jsr ay_volume
        beq po4
        ora #$A0
        sta AUDC2
        txa
        asl @
        tay
        lda AYB+1,y
        sta pk_best+1
        lda AYB,y                       ; period * 8 - 7
        .rept 3
        asl @
        rol pk_best+1
        .endr
        sec
        sbc #7
        sta AUDF1
        lda pk_best+1
        sbc #0
        sta AUDF2
        jmp po5
po4     lda #0
        sta AUDC2
po5     ; ---- the other two
        ldx #0
po6     cpx bass_voice
        beq po8
        lda voice_channel,x
        sta pk_chan
        jsr ay_volume
        beq po10
        lda AYB+7
        and noise_bit,x
        bne po7
        lda AYB+6                       ; noise
        and #31
        sta AUDF3,y
        lda pk_vol
        ora #$80
        bne po10
po7     lda AYB+7
        and tone_bit,x
        beq po12
        lda #0
        beq po10
po12    stx pk_best
        txa
        asl @
        tax
        lda AYB,x
        sta pk_lo
        lda AYB+1,x
        and #15
        sta pk_hi
        jsr divide_period
        ldx pk_best
        ldy pk_chan
        sta AUDF3,y
        lda pk_vol
        ora #$A0
po10    sta AUDC3,y
po8     inx
        cpx #3
        bne po6
        rts

LOWEST_8_BITS = 900                     ; from this period on channels 3 and 4 play octaves too high
BETTER_16_BITS = 440                    ; from here on a new note gets them: some bass notes start here and then drop an octave
bass_voice      dta 0                   ; the voice on channels 1+2
voice_channel   dta 0,0,2               ; of the others: 0 = channel 3, 2 = channel 4
last_volume     dta 0,0,0

; A = pk_vol = volume of voice X
ay_volume
        lda AYB+8,x
        cmp #16
        bcc av1
        lda ticks                       ; the envelope: it breathes slowly
        lsr @
        lsr @
        lsr @
        lsr @
        cmp #8
        bcc *+4
        eor #15
av1     tay
        lda volumes,y
        sta pk_vol
        ldy pk_chan
        lda pk_vol                      ; (Z = silent)
        rts
volumes dta 0,1,1,1,1,2,2,3,3,4,5,6,7,8,9,10
tone_bit        dta 1,2,4
noise_bit       dta 8,16,32

; period * 73 / 256 - 1; too low for 8 bits: some octaves higher
divide_period
        lda pk_lo                       ; * 9
        sta pk_best+1
        lda pk_hi
        sta pk_high
        pha
        lda pk_lo
        .rept 3
        asl @
        rol pk_hi
        .endr
        clc
        adc pk_lo
        sta pk_lo
        pla
        adc pk_hi
        sta pk_hi                       ; P * 9 (16 bits)
        lda #0
        .rept 3
        asl pk_lo
        rol pk_hi
        rol @
        .endr                           ; P * 72 (24 bits)
        tay
        lda pk_lo                       ; + P
        clc
        adc pk_best+1
        sta pk_lo
        lda pk_hi
        adc pk_high
        sta pk_hi
        bcc *+3
        iny
        clc
        lda pk_lo                       ; rounded (and the 0.14 * P that are missing)
        adc #163
        bcc dp0
        inc pk_hi
        bne dp0
        iny
dp0     tya
        ldy pk_hi
        sty pk_lo
        tay
        beq dp2
dp1     lsr @
        ror pk_lo
        cmp #0
        bne dp1
dp2     lda pk_lo
        beq *+5
        sec
        sbc #1
        rts
