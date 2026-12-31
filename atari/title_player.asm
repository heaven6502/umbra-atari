; ============================================================================
;  Music of the title: player of the Hardbass tracker (hardbass_tracker/programming/player), here in two parts.
;  Channels 1+2: lead with the pulse of a SID; channel 3: hats, claps; channel 4: kick, snare and bass as 4 bit samples.
;  Changed: samples are copied from the bank into two buffers, one frame ahead; no OPTION key; PAL or NTSC is found out once.
;  The song: music/umbra_title.json.hbs, it can be opened in the tracker
; ============================================================================
; This part is in the bank with the song: start, and the calculation of the next frame
find_tv_system                                              ; once, before the interrupts are on
wait_for_last_lines_loop
        lda VCOUNT                                          ; PAL or NTSC? VCOUNT goes up to 155 with PAL, only to 130 with NTSC
        cmp #120
        bcc wait_for_last_lines_loop
find_tv_system_loop
        lda VCOUNT
        cmp #140
        bcs tv_system_is_known                              ; PAL: nothing to change
        cmp #100
        bcs find_tv_system_loop
        lda #$CE                                            ; dec samples_until_next_tick
        sta end_of_sample_interrupt
        lda #<samples_until_next_tick
        sta end_of_sample_interrupt+1
        lda #>samples_until_next_tick
        sta end_of_sample_interrupt+2
        lda #$60                                            ; rts
        sta music_output_frame
        lda #$4C                                            ; jmp calculate_if_needed
        sta music_calculate_frame
        lda #<calculate_if_needed
        sta music_calculate_frame+1
        lda #>calculate_if_needed
        sta music_calculate_frame+2
        lda #1
        sta music_runs_on_ntsc
tv_system_is_known
        rts

music_initialize
        .if WITH_SID_PULSE
        lda #0                                              ; no pulse at the start, also when the song starts again
        sta timer_4_confirm_value_1
        lda #4
        sta timer_4_confirm_value_2
        lda #$FF
        sta next_half_waves+1
        .endif
        ldx #music_temporary_value-note_frame_counter
        lda #0
clear_music_variables_loop
        sta note_frame_counter,x
        dex
        bpl clear_music_variables_loop
        inc step_frames_left
        lda #15                                             ; the first step begins with a new bar: number 0
        sta current_step
        lda #$FF                                            ; one before bar 0, also when the loop starts later
        sta current_bar
load_silent_noise_position
        lda #SILENT_NOISE_POSITION                          ; silence
        sta noise_table_position
        lda instrument_volume_curve_low                     ; curve 0 = silence
        sta volume_curve_pointer
        lda instrument_volume_curve_high
        sta volume_curve_pointer+1
        lda #$18                                            ; both buffers: silence
        ldx #38
clear_sample_buffers_loop
        sta sample_buffer_a,x
        sta sample_buffer_b,x
        dex
        bpl clear_sample_buffers_loop
        lda #<sample_buffer_a
        sta next_sample_address_low
        sta sample_address
        lda #>sample_buffer_a
        sta next_sample_address_high
        sta sample_address+1
        lda #39
        sta samples_until_next_tick
        lda #0
        sta ticks_to_calculate
        lda #0
        sta SKCTL
        ldx #7
clear_pokey_loop
        sta AUDF1,x
        dex
        bpl clear_pokey_loop
        lda #3
        sta SKCTL
        lda #$71                                            ; 1 and 3 with 1.77 MHz, 1+2 joined, 4 with 15.6 kHz = one step per scanline
        sta AUDCTL
        lda #7                                              ; timer 4: 8 scanlines
        sta AUDF1+6
        lda #SAMPLE_TIMER_START_VCOUNT                      ; at a fixed line: the samples fall between the colour interrupts of the logo
        cmp VCOUNT
        bne *-3
        sta WSYNC                                           ; one line later
        sta WSYNC                                           ; one line later
        sta WSYNC                                           ; one line later
        sta STIMER
        lda #4
        sta IRQEN
        rts

* ---- and then calculate the next frame
music_calculate_frame
        dec step_frames_left
        beq *+5
        jmp calculate_next_frame
load_frames_per_step
        lda #MUSIC_FRAMES_PER_STEP                          ; next step
        sta step_frames_left
        ldy current_step
        iny
        cpy #16
        bcc read_step
        ldx current_bar                                     ; next bar: three patterns
        inx
compare_with_bar_count
        cpx #MUSIC_BAR_COUNT
        bcc *+4
load_loop_bar
        ldx #MUSIC_LOOP_BAR                                 ; after the last bar
        stx current_bar
        ldy bar_bass_pattern,x
        lda pattern_address_low,y
        sta bass_pattern_pointer
        lda pattern_address_high,y
        sta bass_pattern_pointer+1
        ldy bar_lead_pattern,x
        lda pattern_address_low,y
        sta lead_pattern_pointer
        lda pattern_address_high,y
        sta lead_pattern_pointer+1
        ldy bar_drum_pattern,x
        lda pattern_address_low,y
        sta drum_pattern_pointer
        lda pattern_address_high,y
        sta drum_pattern_pointer+1
        ldy #0
read_step
        sty current_step
        lda (bass_pattern_pointer),y                        ; kick or bass
        beq read_lead_event
        tax
        lda sound_first_frame,x
        sta next_sample_frame
        lda sound_frame_count,x
        sta sample_frames_left
read_lead_event
        lda (lead_pattern_pointer),y                        ; lead
        beq read_channel_3_event
        tax
        dex
        beq release_note                                    ; 1 = note off
        ldy #0
        sty volume_curve_position
        sty note_frame_counter
        .if WITH_SID_PULSE
        sty pulse_movement_position
        .endif
        lda lead_event_note-1,x
        sta lead_pitch_index
        ldy lead_event_instrument-1,x
        sty lead_instrument
        lda instrument_volume_curve_low,y
        sta volume_curve_pointer
        lda instrument_volume_curve_high,y
        sta volume_curve_pointer+1
        bne reload_step_number                              ; always
release_note
        ldx lead_instrument                                 ; note off: on to the release, or to the end of the curve
        ldy instrument_release_position,x
        lda pokey_values_next_frame+3                       ; from the volume it has now
find_release_volume_loop
        cmp (volume_curve_pointer),y
        bcs store_volume_curve_position
        iny
        bne find_release_volume_loop
store_volume_curve_position
        sty volume_curve_position
reload_step_number
        ldy current_step
read_channel_3_event
        lda (drum_pattern_pointer),y                        ; hi-hat or clap
        beq calculate_next_frame
        tax
        lda channel_3_event_start,x
        sta noise_table_position
        .if WITH_CHANNEL_3_TONES
        lda channel_3_event_note,x
        sta channel_3_note_pitch
        .endif
calculate_next_frame
        ldx #0                                              ; samples of the next frame, 0 = silence
        lda sample_frames_left
        beq set_next_sample_address
        dec sample_frames_left
        ldx next_sample_frame
        inc next_sample_frame
set_next_sample_address
        lda sample_frame_address_low,x                      ; they are in this bank, the interrupt needs them outside: copy them
        sta sample_source_pointer
        lda sample_frame_address_high,x
        sta sample_source_pointer+1
        lda #>sample_buffer_a
        sta next_sample_address_high
        lda next_sample_address_low                         ; into the buffer that is not playing
        eor #<sample_buffer_a^<sample_buffer_b
        sta next_sample_address_low
        ldy #38
        cmp #<sample_buffer_a
        bne copy_samples_to_b_loop
copy_samples_to_a_loop
        lda (sample_source_pointer),y
        sta sample_buffer_a,y
        dey
        bpl copy_samples_to_a_loop
        bmi samples_are_copied
copy_samples_to_b_loop
        lda (sample_source_pointer),y
        sta sample_buffer_b,y
        dey
        bpl copy_samples_to_b_loop
samples_are_copied
        ldy volume_curve_position
        lda (volume_curve_pointer),y                        ; waveform and volume, 0 = end, 1 = hold the one before until note off
        cmp #1
        beq hold_volume
        bcc store_lead_volume
        inc volume_curve_position
        bcs store_lead_volume
hold_volume
        dey
        lda (volume_curve_pointer),y
store_lead_volume
        sta pokey_values_next_frame+3
        ldy lead_instrument
        ldx lead_pitch_index
        lda instrument_arpeggio_or_glide,y
        bpl check_glide
        lsr @                                               ; arpeggio: another one of four notes in every frame, or every second
        lda note_frame_counter
        bcc *+3
        lsr @
        and #3
        ora lead_pitch_index
        tax
        lda chord_notes,x
        tax
        jmp set_pitch_at_once
check_glide
        and #$3F
        beq set_pitch_at_once
        tay                                                 ; glide: a part of the way in every frame, 1/2 to 1/32
        lda lead_period_low,x
        sec
        sbc current_period
        sta music_temporary_value
        lda lead_period_high,x
        sbc current_period+1
halve_pitch_distance_loop
        cmp #$80
        ror @
        ror music_temporary_value
        dey
        bne halve_pitch_distance_loop
        tay
        ora music_temporary_value
        beq set_pitch_at_once                               ; close enough
        lda music_temporary_value
        clc
        adc current_period
        sta current_period
        tya
        adc current_period+1
        sta current_period+1
        jmp calculate_vibrato
set_pitch_at_once
        lda lead_period_low,x
        sta current_period
        lda lead_period_high,x
        sta current_period+1
calculate_vibrato
        ldy lead_instrument                                 ; vibrato
        lda note_frame_counter
        cmp instrument_vibrato_delay,y
        lda #128
        bcc add_vibrato
        lda note_frame_counter
        and #15
        ora instrument_vibrato_table,y
        tay
        lda vibrato_table,y
add_vibrato
        clc
        adc current_period
        sta pokey_values_next_frame
        lda current_period+1
        adc #0
        sta pokey_values_next_frame+2
        lda pokey_values_next_frame                         ; the table is 128 too high
        sec
        sbc #128
        sta pokey_values_next_frame
        bcs vibrato_is_added
        dec pokey_values_next_frame+2
vibrato_is_added
        .if WITH_SID_PULSE
        ldy lead_instrument
        lda instrument_pulse_movement,y                     ; 0 = no pulse, else 32 + speed + 64 * table
        beq no_pulse_in_next_frame
        lda pokey_values_next_frame+3
        beq no_pulse_in_next_frame
        lda pokey_values_next_frame+2                       ; from D-6 on a plain square: too many interrupts
        cmp #3
        bcs calculate_pulse_width
no_pulse_in_next_frame
        lda #$FF
        sta next_half_waves+1
        jmp pulse_is_calculated
calculate_pulse_width
        lda instrument_pulse_movement,y
        and #$1F
        clc
        adc pulse_movement_position
        sta pulse_movement_position
        lsr @
        lsr @
        sta music_temporary_value
        lda instrument_pulse_movement,y
        and #$C0
        ora music_temporary_value
        tax
        lda pulse_width_table,x                             ; 0 = 50 percent, 128 = 25, 240 = 3
        sta music_temporary_value
        lda #0                                              ; half wave * this / 256
        sta half_wave_difference
        ldx #8
multiply_pulse_width_loop
        lsr music_temporary_value
        bcc pulse_width_bit_is_zero
        tay
        lda half_wave_difference
        clc
        adc pokey_values_next_frame
        sta half_wave_difference
        tya
        adc pokey_values_next_frame+2
pulse_width_bit_is_zero
        ror @
        ror half_wave_difference
        dex
        bne multiply_pulse_width_loop
        sta half_wave_difference+1
        lda pokey_values_next_frame                         ; one half wave shorter ...
        sec
        sbc half_wave_difference
        sta next_half_waves
        lda pokey_values_next_frame+2
        sbc half_wave_difference+1
        cmp #>SHORTEST_HALF_WAVE                            ; the interrupt needs time, and colour interrupts may be in the way
        bcc half_wave_is_too_short
        bne store_first_half_wave
        ldx next_half_waves
        cpx #<SHORTEST_HALF_WAVE
        bcs store_first_half_wave
half_wave_is_too_short
        lda #<SHORTEST_HALF_WAVE
        sta next_half_waves
        lda #>SHORTEST_HALF_WAVE
store_first_half_wave
        sta next_half_waves+1
        lda pokey_values_next_frame                         ; ... the other one longer: the pitch stays
        asl @
        sta next_half_waves+2
        lda pokey_values_next_frame+2
        rol @
        sta next_half_waves+3
        lda next_half_waves+2
        sec
        sbc next_half_waves
        sta next_half_waves+2
        lda next_half_waves+3
        sbc next_half_waves+1
        sta next_half_waves+3
pulse_is_calculated
        .endif
        inc note_frame_counter
        lda note_frame_counter
        cmp #248
        bne read_channel_3_frame
        lda #232
        sta note_frame_counter
read_channel_3_frame
        ldx noise_table_position
        .if WITH_CHANNEL_3_TONES
        lda channel_3_volume,x
        and #$20
        beq read_noise_pitch
        lda channel_3_pitch,x                               ; tone: own pitch, or 0 = pitch of the note
        bne store_channel_3_pitch
        lda channel_3_note_pitch
        jmp store_channel_3_pitch
read_noise_pitch
        lda channel_3_pitch,x
store_channel_3_pitch
        sta pokey_values_next_frame+4
        lda channel_3_volume,x
        and #$EF
        sta pokey_values_next_frame+5
        beq channel_3_is_done
        eor channel_3_volume,x                              ; bit 4 = hold until the next one
        bne channel_3_is_done
        inc noise_table_position
channel_3_is_done
        rts
        .else
        lda channel_3_pitch,x
        sta pokey_values_next_frame+4
        lda channel_3_volume,x
        sta pokey_values_next_frame+5
        beq channel_3_is_done
        inc noise_table_position
channel_3_is_done
        rts
        .endif
