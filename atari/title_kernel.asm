; ============================================================================
;  Colours of the logo (always there, in the free memory behind title_irq.asm). Five letters, five objects. The letters lean:
;  every 4 lines the objects move along and the colour changes. This routine keeps the processor for the 44 lines of the logo and
;  serves the title music at fixed lines, because its interrupts would not find enough time beside these changes:
;  line 1  U, M, B and R move when the beam has started them (last line of the old band)
;  line 2  in the border the colours, then the A before the beam gets there
;  line 3  a half wave of the lead, if one has ended. So none waits longer than 4 lines (SHORTEST_HALF_WAVE)
;  line 4  a sample, every second time
; ============================================================================
TITLE_WAIT      = 5                     ; tools/logo_test.py: which values give a clean picture
title_kernel
        pha
        txa
        pha
        tya
        pha
        tsx
        lda $0106,x
        cmp #>timer_interrupt_handler
        beq title_finish_pulse
        sta WSYNC
        ldx #0
        jmp title_band
title_finish_pulse                      ; this came in the middle of a pulse interrupt: do its work now, all of it. Its rest is skipped at the end
        sta WSYNC
        lda $0105,x
        cmp #<timer_interrupt_handler
        bcc title_finish_nothing        ; (a sample interrupt: that just goes on)
        cmp #<load_first_half_wave_low-2        ; has it changed sides already? (bmi)
        lda switch_half_wave+1
        bcs *+7
        eor #$80
        sta switch_half_wave+1
        bmi title_finish_second         ; (sta and bcs leave the flag of lda or eor alone)
        lda load_first_half_wave_low+1
        sta AUDF1
        lda load_first_half_wave_high+1
        sta AUDF2
        jmp title_finish_confirm
title_finish_second
        lda load_second_half_wave_low+1
        sta AUDF1
        lda load_second_half_wave_high+1
        sta AUDF2
title_finish_confirm
        lda #4
        sta IRQEN
        lda #6
        sta IRQEN
title_finish_nothing
        ldx #0
title_band
        sta WSYNC                       ; ---- line 1
        ldy title_luminance,x
        bit n0
        :TITLE_WAIT nop                 ; (the beam must have started the U)
        lda title_place_u,x
        sta HPOSP0
        lda title_place_m,x
        sta HPOSP1
        lda title_place_b,x
        sta HPOSP2
        lda title_place_r,x
        sta HPOSP3
        lda title_hue,x
        sta WSYNC                       ; ---- line 2
        sta COLPM0
        sta COLPM1
        sta COLPM2
        sta COLPM3
        sta COLPF3
        sty COLPF1
        lda title_place_a0,x
        sta HPOSM0
        lda title_place_a1,x
        sta HPOSM0+1
        lda title_place_a2,x
        sta HPOSM0+2
        inx
        sta WSYNC                       ; ---- line 3
title_poll
        lda IRQST
        and #2
        bne title_pulse_is_done
        lda #4                          ; the same as pulse_interrupt
        sta IRQEN
        lda #6
        sta IRQEN
        lda switch_half_wave+1
        eor #$80
        sta switch_half_wave+1
        bmi title_second_half_wave
        lda load_first_half_wave_low+1
        sta AUDF1
        lda load_first_half_wave_high+1
        sta AUDF2
        jmp title_pulse_is_done
title_second_half_wave
        lda load_second_half_wave_low+1
        sta AUDF1
        lda load_second_half_wave_high+1
        sta AUDF2
title_pulse_is_done
        sta WSYNC                       ; ---- line 4
        lda IRQST
        and #4
        bne title_sample_is_done
        dec samples_until_next_tick     ; (only NTSC counts them)
        beq title_last_sample
        ldy sample_address
        lda sample_buffer_a&$FF00,y
title_sample_write
        sta AUDC4
        inc sample_address
        lda #2
        sta IRQEN
        lda timer_4_confirm_value_2
        sta IRQEN
title_sample_is_done
        cpx #TITLE_BANDS
        bcs title_logo_ends
        jmp title_band
title_last_sample                       ; the interrupt itself must do this one, it begins the next frame of the music
        inc samples_until_next_tick
        bne title_sample_is_done
title_logo_ends
        lda #VIEW_LUMINANCE             ; the text begins
        ldx #0
        sta WSYNC
        sta COLPF1
        stx GRACTL
        tsx
        lda $0106,x                     ; (see title_finish_pulse: go on at pla, rti)
        cmp #>timer_interrupt_handler
        bne title_kernel_ends
        lda $0105,x
        cmp #<timer_interrupt_handler
        bcc title_kernel_ends
        sta sample_source_pointer
        lda #>timer_interrupt_handler
        sta sample_source_pointer+1
        ldy #0
        lda (sample_source_pointer),y
        cmp #$40                        ; it was at its rti already
        beq title_kernel_ends
        ldy #<end_of_pulse_interrupt
        cmp #$48                        ; its pha has not run
        bne *+3
        iny
        tya
        sta $0105,x
title_kernel_ends
        lda #<title_colors
        sta color_interrupt+1
        lda #>title_colors
        sta color_interrupt+2
        pla
        tay
        jmp colors_end
        ert >title_place_u<>>title_tables_end   ; (a table over a page boundary would need one cycle more)
