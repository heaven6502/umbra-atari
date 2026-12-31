; ============================================================================
;  Music of the title: player of the Hardbass tracker (hardbass_tracker/programming/player), here in two parts.
;  Channels 1+2: lead with the pulse of a SID; channel 3: hats, claps; channel 4: kick, snare and bass as 4 bit samples.
;  Changed: samples are copied from the bank into two buffers, one frame ahead; no OPTION key; PAL or NTSC is found out once.
;  The song: music/umbra_title.json.hbs, it can be opened in the tracker
; ============================================================================
; This part is always there: interrupts, output, start and stop
WITH_SID_PULSE                      = 1
WITH_CHANNEL_3_TONES                = 0
SHORTEST_HALF_WAVE                  = 600                   ; cycles; beside the logo a half wave waits up to 5 lines (title_kernel.asm)
SAMPLE_TIMER_START_VCOUNT           = 130                   ; line / 2 where timer 4 starts
bass_pattern_pointer                = pk                    ; the variables of pokey.asm: that music is silent now
lead_pattern_pointer                = pk+2
drum_pattern_pointer                = pk+4
volume_curve_pointer                = pk+6
sample_source_pointer               = pk+8
sample_buffer_a                     :39 dta $18                  ; (both in one page)
sample_buffer_b                     :39 dta $18
                                    dta $18                 ; (one more, should a sample ever come twice)
sample_interrupt
        pha                                                 ; every 8 scanlines, 46 cycles
sample_address                      = *+1                   ; word inside of the code: address of the next sample
        lda $FFFF                                           ; it changes all the time
        sta AUDC4                                           ; volume only: the value goes straight to the loudspeaker
        inc sample_address                                  ; the 39 samples of a frame never cross a page
timer_4_confirm_value_1             = *+1                   ; the two values that confirm timer 4: 0, 4 or with the pulse on 2, 6
        lda #0                                              ; confirm the interrupt
        sta IRQEN
timer_4_confirm_value_2             = *+1
        lda #4
        sta IRQEN
end_of_sample_interrupt
        pla                                                 ; NTSC: music_initialize writes dec samples_until_next_tick over these three bytes
        rti
        .byte 0
        beq start_next_tick                                 ; from here on only NTSC, up to the variables
        pla
        rti
start_next_tick
        lda #39
        sta samples_until_next_tick
        txa
        pha
        .if WITH_CHANNEL_3_TONES
        lda pokey_values_next_frame+5                       ; the first instruction of music_output_frame: there is a rts now
        .else
        lda next_sample_address_low
        .endif
        jsr music_output_frame+3                            ; (always there, no bank needed)
        inc ticks_to_calculate
        pla
        tax
        pla
        rti
calculate_if_needed
        lda #0                                              ; music_calculate_frame jumps to here: there is work in five of six frames
        sta music_has_moved
        lda ticks_to_calculate
        beq nothing_to_calculate
        dec ticks_to_calculate
        inc music_has_moved
        dec step_frames_left                                ; the first instruction of music_calculate_frame: there is a jmp now
        jmp music_calculate_frame+3
nothing_to_calculate
        rts
samples_until_next_tick             .byte 39
ticks_to_calculate                  .byte 0
* ---- for your program
music_runs_on_ntsc                  .byte 0                 ; 1 = NTSC
music_has_moved                     .byte 1                 ; 1 = music_calculate_frame has calculated a new frame. PAL: always; NTSC: 0 in one of six frames
* ---- variables of the player, 23 bytes
note_frame_counter                  .byte 0                 ; frames since the note started
step_frames_left                    .byte 0                 ; frames left in this step
current_step                        .byte 0                 ; step 0-15
current_bar                         .byte 0
sample_frames_left                  .byte 0                 ; frames of samples left ...
next_sample_frame                   .byte 0                 ; ... and the next one
lead_pitch_index                    .byte 0                 ; place in the pitch table, or in the chords
volume_curve_position               .byte 0                 ; place in the volume curve
noise_table_position                .byte 0                 ; place in the noise table
pokey_values_next_frame             .byte 0,0,0,0,0,0       ; 6 values for AUDF1..AUDC3 in the next frame
next_sample_address_low             .byte 0                 ; samples of the next frame
next_sample_address_high            .byte 0
lead_instrument                     .byte 0                 ; instrument of the lead
current_period                      .byte 0,0               ; word: pitch now, for the glide
music_temporary_value               .byte 0
        .if WITH_SID_PULSE
IRQST                               = $D20E
timer_interrupt_handler
        pha                                                 ; which timer?
        lda IRQST
        and #2
        beq pulse_interrupt
        jmp sample_interrupt+1
pulse_interrupt
        lda #4                                              ; timer 2 = a half wave of the lead has ended. The next one is already loaded, set the one after it
        sta IRQEN
        lda #6
        sta IRQEN
        .ifdef PULSE_INTERRUPT_COUNTER
        inc PULSE_INTERRUPT_COUNTER
        .endif
switch_half_wave
        lda #0
        eor #$80
        sta switch_half_wave+1
        bmi load_second_half_wave_low
load_first_half_wave_low
        lda #0
        sta AUDF1
load_first_half_wave_high
        lda #0
        sta AUDF1+2
        pla
        rti
load_second_half_wave_low
        lda #0
        sta AUDF1
load_second_half_wave_high
        lda #0
        sta AUDF1+2
end_of_pulse_interrupt
        pla
        rti
next_half_waves                     .byte 0,$FF,0,0         ; the two half waves of the next frame; $FF = no pulse
pulse_movement_position             .byte 0                 ; place in the movement of the width
half_wave_difference                .byte 0,0
        .endif

* ---- once per frame, first thing in the vertical blank: everything that was prepared one frame ago
        .if WITH_CHANNEL_3_TONES
channel_3_note_pitch                .byte 0                 ; pitch of the note on channel 3
        .endif
music_output_frame
        .if WITH_CHANNEL_3_TONES
        lda pokey_values_next_frame+5                       ; tone = slow clock for channel 3, noise = fast clock
        and #$20
        eor #$71
        sta AUDCTL
        .endif
        lda next_sample_address_low
        sta sample_address
        lda next_sample_address_high
        sta sample_address+1
        .if WITH_SID_PULSE
        lda next_half_waves+1
        cmp #$FF
        beq output_without_pulse
        sta load_first_half_wave_high+1
        lda next_half_waves
        sta load_first_half_wave_low+1
        lda next_half_waves+2
        sta load_second_half_wave_low+1
        lda next_half_waves+3
        sta load_second_half_wave_high+1
        ldx #2                                              ; the pitch is set by the interrupt
output_other_channels_loop
        lda pokey_values_next_frame+3,x
        sta AUDF1+3,x
        dex
        bpl output_other_channels_loop
        lda timer_4_confirm_value_2
        cmp #6
        beq output_is_done
        lda next_half_waves                                 ; the pulse begins
        sta AUDF1
        lda next_half_waves+1
        sta AUDF1+2
        lda #0
        sta switch_half_wave+1
        lda #2
        sta timer_4_confirm_value_1
        lda #6
        sta timer_4_confirm_value_2
        sta IRQEN
output_is_done
        rts
output_without_pulse
        lda #0
        sta timer_4_confirm_value_1
        lda #4
        sta timer_4_confirm_value_2
        sta IRQEN
        .endif
        ldx #5
output_all_channels_loop
        lda pokey_values_next_frame,x
        sta AUDF1,x
        dex
        bpl output_all_channels_loop
        rts


; ---------------------------------------------------------------- called by every vertical blank
title_music_is_on                   dta 0
title_music_frame
        lda musReq
        beq no_new_song
        cmp #MUS_TITLE
        beq start_title_music
        lda title_music_is_on                               ; another song: give the sound chip back
        beq no_title_music
        lda #0
        sta IRQEN
        sta title_music_is_on
        ldx #7
silence_loop
        sta AUDF1,x
        dex
        bpl silence_loop
        lda #$50                                            ; as in main.asm
        sta AUDCTL
no_title_music
        lda bank_table+bank_sound
        sta PORTB
        jmp musicTick
start_title_music
        ldy #0
        sty musReq
        lda bank_table+bank_sound                           ; the song before does not go on
        sta PORTB
        sty musNow
        ldx title_music_is_on
        bne no_new_song
        inc title_music_is_on
        lda bank_table+bank_title
        sta PORTB
        jmp music_initialize
no_new_song
        lda title_music_is_on
        beq no_title_music
        tsx                                                 ; did this vertical blank come in the middle of a music interrupt?
        lda $0106,x
        and #4
        beq play_and_calculate
        lda music_runs_on_ntsc
        bne calculate_only
        lda $0107,x                                         ; then let it end first: it returns to music_after_interrupt
        sta sample_source_pointer                           ; instead of the program. Is the A of the interrupt on the stack?
        lda $0108,x
        sta sample_source_pointer+1
        ldy #0
        lda (sample_source_pointer),y
        cmp #$48                                            ; not yet: the next instruction is pha
        beq return_address_found
        cmp #$40                                            ; not any more: it is rti
        beq return_address_found
        inx
return_address_found
        lda $0109,x
        sta interrupted_flags
        and #$FB
        sta $0109,x
        lda $010A,x
        sta interrupted_address
        lda $010B,x
        sta interrupted_address+1
        lda #<music_after_interrupt
        sta $010A,x
        lda #>music_after_interrupt
        sta $010B,x
        rts
play_and_calculate
        lda #39                                             ; (PAL: nobody counts them, see title_kernel.asm)
        sta samples_until_next_tick
        jsr music_output_frame
        cli                                                 ; samples and pulse go on while the next frame is calculated
calculate_only
        lda bank_table+bank_title
        sta PORTB
        jmp music_calculate_frame

music_after_interrupt                                       ; looks like an interrupt of the program, too
        sta interrupted_a
        lda interrupted_address+1
        pha
        lda interrupted_address
        pha
        lda interrupted_flags
        pha
        lda interrupted_a
        pha
        txa
        pha
        tya
        pha
        cld
        jsr play_and_calculate
        lda cur_port
        sta PORTB
        pla
        tay
        pla
        tax
        pla
        rti
interrupted_a       dta 0
interrupted_flags   dta 0
interrupted_address dta 0,0
