; ============================================================================
;  Music of the title: player of the Hardbass tracker (hardbass_tracker/programming/player), here in two parts.
;  Channels 1+2: lead with the pulse of a SID; channel 3: hats, claps; channel 4: kick, snare and bass as 4 bit samples.
;  Changed: samples are copied from the bank into two buffers, one frame ahead; no OPTION key; PAL or NTSC is found out once.
;  The song: music/umbra_title.json.hbs, it can be opened in the tracker
; ============================================================================
; This part is always there: interrupts, output, start and stop
WITH_SID_PULSE                      = 1
WITH_CHANNEL_3_TONES                = 0
SHORTEST_HALF_WAVE                  = 600                   ; cycles; an interrupt may have to wait for the one of the colours, 2 lines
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
        lda music_is_due                                    ; see title_music_frame
        beq end_of_sample_interrupt
        jmp play_overdue_frame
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
        lda music_is_due
        bne play_overdue_frame
        pla
        rti
load_second_half_wave_low
        lda #0
        sta AUDF1
load_second_half_wave_high
        lda #0
        sta AUDF1+2
        lda music_is_due
        bne play_overdue_frame
        pla
        rti
play_overdue_frame                                          ; the vertical blank came in the middle of an interrupt, its work is done here
        lda #0
        sta music_is_due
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
music_is_due                        .byte 0
music_is_calculating                .byte 0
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
        .ifdef TEST_NO_TITLE_MUSIC      ; tools/real_atari.py
        beq no_title_music
        .endif
        lda bank_table+bank_sound                           ; the song before does not go on
        sta PORTB
        sty musNow
        sty music_is_due
        sty music_is_calculating
        ldx title_music_is_on
        bne no_new_song
        inc title_music_is_on
        lda bank_table+bank_title
        sta PORTB
        jmp music_initialize
no_new_song
        lda title_music_is_on
        beq no_title_music
        lda music_is_calculating                            ; the last frame is not ready: leave this one out
        bne frame_without_music
        tsx                                                 ; did this vertical blank come in the middle of another interrupt?
        lda $0106,x                                         ; (its I flag)
        and #4
        beq play_and_calculate
        lda music_runs_on_ntsc
        bne calculate_only
        inc music_is_due                                    ; then the music interrupt does the work when it is over, or the next one
frame_without_music
        rts
play_and_calculate
        inc music_is_calculating
        lda #39                                             ; (PAL: nobody counts them)
        sta samples_until_next_tick
        jsr music_output_frame
        cli                                                 ; samples and pulse go on while the next frame is calculated
        jsr calculate_only
        sei
        lda #0
        sta music_is_calculating
        rts
calculate_only
        lda bank_table+bank_title
        sta PORTB
        jmp music_calculate_frame
