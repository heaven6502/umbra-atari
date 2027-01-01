; ============================================================================
;  UMBRA for the Atari 8 bit: black and white, ANTIC mode F, 256x192 pixels, 320 KB (PAL)
;  After "UMBRA 128" for the ZX Spectrum 128 by slvslvslv (MIT licence), github.com/slvslvslv/zx-umbra
;  gen/*.asm is made by tools/translate.py from the Z80 source, everything else is written for the 6502
; ============================================================================
        opt h+f+
        icl 'hardware.asm'
        icl 'zeropage.asm'
        icl 'gen/equates.asm'

bank_ship   = 0
bank_maps_a = 1
bank_maps_b = 2
bank_logic  = 3
bank_game1  = 4
bank_game2  = 5
bank_balls  = 6
bank_hud    = 7
bank_sky    = 7
bank_sound  = 8
bank_art    = 9
bank_image  = 10                        ; $8000-$BFFF as it is at the start
bank_title  = 11
NEED_BANKS  = 12

        icl 'loader.asm'

; ---------------------------------------------------------------- bank SHIP
        org $4000
        ins '../z80/data/persp.bin'
LOGT_   ins '../z80/data/logt.bin'
        ins '../z80/data/shadehull.bin'
        ins '../z80/data/shadedark.bin'
edge_left_table         ins 'gen/edge_left.bin'
edge_right_table        ins 'gen/edge_right.bin'
step_int                ins 'gen/step_int.bin'
step_frac               ins 'gen/step_frac.bin'
column_page             ins 'gen/column_page.bin'
square_lo               ins 'gen/square_lo.bin'
square_hi               ins 'gen/square_hi.bin'
inv_lo                  ins 'gen/inv_lo.bin'
inv_hi                  ins 'gen/inv_hi.bin'
        icl 'polygons.asm'
        icl 'shipmath.asm'
        icl 'gen/models_asm.asm'
        icl 'gen/marks_inc.asm'
        icl 'gen/ship_asm.asm'
        icl 'gen/marks_asm.asm'
ship_end
        .print 'bank ship  ends ', *
        ert *>$8000
        ini store_bank
; ---------------------------------------------------------------- the maps
        org $4000
        ins '../z80/data/maps_a.bin'
        ini store_bank
        org $4000
        ins '../z80/data/maps_b.bin'
        ini store_bank
; ---------------------------------------------------------------- bank LOGIC
        org $4080
        ins '../z80/data/rcs.bin'
        ins '../z80/data/rstep.bin'
        ins '../z80/data/normt.bin'
        icl 'vectors.asm'
        icl 'objects.asm'
        icl 'gen/logic_asm.asm'
        icl 'gen/paths.asm'
        .print 'bank logic ends ', *
        ert *>$8000
        ini store_bank
; ---------------------------------------------------------------- the game
        org $4000
        icl 'common.asm'
common_end
        icl 'gen/game_asm.asm'
        icl 'gen/ai_asm.asm'
        icl 'gen/boom_asm.asm'
        .print 'bank game1 ends ', *
        ert *>$8000
        ini store_bank
        org $4000
        ins 'gen/common.bin'            ; (the same as above)
        ert *<>common_end
        icl 'gen/states_asm.asm'
        icl 'gen/parade_asm.asm'
        icl 'gen/station_asm.asm'
        .print 'bank game2 ends ', *
        ert *>$8000
        ini store_bank
; ---------------------------------------------------------------- balls
        org $4000
        icl 'balls.asm'
        .print 'bank balls ends ', *
        ert *>$8000
        ini store_bank
; ---------------------------------------------------------------- cockpit
        org $4000
        icl 'cockpit.asm'
        icl 'colorset.asm'
        icl 'gen/radar_asm.asm'
        .print 'bank hud   ends ', *
        ini store_bank
; ---------------------------------------------------------------- music
        org $4000
        icl 'gen/musictab_inc.asm'
        icl 'gen/music_asm.asm'
        icl 'gen/music_inc.asm'
insNone = ins_none
        icl 'pokey.asm'
        .print 'bank sound ends ', *
        ini store_bank
; ---------------------------------------------------------------- hyperspace, corridor
        org $4000
        icl 'tunnel.asm'
        icl 'help.asm'
        .print 'bank art   ends ', *
        ini store_bank
; ---------------------------------------------------------------- $8000-$BFFF
        org $4000
        ins 'gen/main8000_atari.bin'
        ini store_bank
; ---------------------------------------------------------------- music of the title
        org $4000
        icl 'title_player.asm'
        icl 'gen/title_tune.asm'
        .print 'bank title ends ', *
        ert *>$8000
        ini store_bank

; ---------------------------------------------------------------- what is always there: loaded to $4000, runs at $0200
        org $4000
        org r:$0200
resident
bank_table      :16 dta 0
        icl 'kernel.asm'
        icl 'colors.asm'
        icl 'flight.asm'
        icl 'sky.asm'
        icl 'gen/stubs.asm'
        icl 'gen/vars.asm'
boot    ldx #255
        txs
        lda bank_table+bank_image       ; $8000-$BFFF
        sta PORTB
        ldy #0
        ldx #$40
bo1     lda $4000,y
        sta $8000,y
        iny
        bne bo1
        inc bo1+2
        inc bo1+5
        dex
        bne bo1
        lda #0                          ; everything behind the ROM and the zero page
        tay
bo2     sta $C000,y
        iny
        bne bo2
        inc bo2+2
        ldx bo2+2
        cpx #$D0
        bne *+7
        ldx #$D8
        stx bo2+2
        cpx #0
        bne bo2
        tax
bo3     sta $00,x
        inx
        bne bo3
        lda #CELL_SKY
bo4     .rept 4,#
        sta $F000+#*$100,x
        .endr
        inx
        bne bo4
        lda #<nmi_handler
        sta $FFFA
        lda #>nmi_handler
        sta $FFFB
        lda #<timer_interrupt_handler   ; (only the title uses it)
        sta $FFFE
        lda #>timer_interrupt_handler
        sta $FFFF
        ldx #7
        lda #0
bo5     sta AUDF1,x
        dex
        bpl bo5
        sta IRQEN
        lda #$3C                        ; no interrupts from the serial bus: a device may have left them on
        sta PACTL
        sta PBCTL
        lda PORTA                       ; (reading clears a pending one)
        lda PORTB
        lda #3
        sta SKCTL
        lda #$50                        ; channel 1 at 1.77 MHz, joined with 2
        sta AUDCTL
        lda #0
        sta COLBK
        sta COLPF2
        sta GRACTL
        sta VDELAY
        ldx #12                         ; no shapes yet: GRAFP0-3, GRAFM
bo6     sta HPOSP0+$0D-8,x
        dex
        cpx #7
        bne bo6
        lda #14
        sta COLPF1
        lda #1
        sta frameTicks
        lda #$31                        ; players in front, 0+1 and 2+3 mix their colours, missiles are a fifth player
        sta PRIOR
        lda #3
        :4 sta SIZEP0+#
        lda #$FF
        sta SIZEM
        lda #0
        tax
bo8     .rept 5,#
        sta PM_MEMORY+$300+#*$100,x
        .endr
        .rept 4,#
        sta PM_MEMORY_2+$400+#*$100,x
        .endr
        inx
        bne bo8
        lda #<view_list_a
        sta DLISTL
        lda #>view_list_a
        sta DLISTH
        ldx #bank_title
        jsr set_bank
        jsr find_tv_system
        ldx #bank_game2
        jsr set_bank
        lda VCOUNT
        cmp #120
        bne *-5
        lda #$21                        ; narrow playfield, display list DMA
        sta DMACTL
        lda #$40
        sta NMIEN
        cli
        jmp game
        .print 'resident code ends ', *
; bars of the title (colors.asm), one entry for every 4 lines from the blank line above the logo to the last line
title_hue               dta $00,$E0,$E0,$F0,$F0,$20,$20,$30,$30,$40,$40,$50
                        :26 dta $00
title_luminance         dta $0E,$0E,$0C,$0C,$0A,$0C,$0A,$0A,$08,$0A,$08,$0A
                        :26 dta $0E
        icl 'help_kernel.asm'
        .print 'help kernel ends ', *
        ert *>$2000

        :[[$400-[*&$3FF]]&$3FF] dta 0
view_list_a
        dta $70,$70,$70
        .rept 128,#
        dta $4F,a($C000+[#/64]*$800+[#&7]*$100+[[#/8]&7]*32)
        .endr
        dta $81,a(cockpit_list)
view_list_b
        dta $70,$70,$70
        .rept 128,#
        dta $4F,a($E000+[#/64]*$800+[#&7]*$100+[[#/8]&7]*32)
        .endr
        dta $81,a(cockpit_list)
tunnel_list
        dta $70,$70,$70,$42,a(TUNNEL_SCREEN)
        :15 dta 2
        dta $81,a(cockpit_list)
        :[[$400-[*&$3FF]]&$3FF] dta 0
cockpit_list
        .rept 64,#
        dta $4F,a($D800+[#&7]*$100+[#/8]*32)
        .endr
        dta $80,$41,a(view_list_a)      ; (the blank line switches the colours off)
        :[[$100-[*&$FF]]&$FF] dta 0
square_sum_low          ins 'gen/square_lo.bin'         ; n*n/4, n = 0..511
square_sum_high         ins 'gen/square_hi.bin'
square_diff_low         ins 'gen/square_diff_lo.bin'    ; (n-255)^2/4
square_diff_high        ins 'gen/square_diff_hi.bin'
turn_square_low         ins '../z80/data/sqlo.bin'      ; n*n/8, n signed, twice
                        ins '../z80/data/sqlo.bin'
turn_square_high        ins '../z80/data/sqhi.bin'
                        ins '../z80/data/sqhi.bin'
        .print 'resident data ends ', *
        ert *>$4000
        :[PLANET_PLACES-*] dta 0
        ins 'gen/planet_places.bin'
help_list       dta $70,$70,$70,$42,a(HELP_SCREEN)
                :23 dta 2
                dta $41,a(help_list)
        ert *>PM_MEMORY+$300             ; shapes of the players: colors.asm
        :[PM_MEMORY_2-*] dta 0
        icl 'title_irq.asm'
        .print 'title interrupts end ', *
        ert *>PM_MEMORY_2+$400
resident_end
        run start_game
