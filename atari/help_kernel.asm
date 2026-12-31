; ============================================================================
;  Help pages, resident part: the key HELP, the vertical blank while a page is shown, the way into the bank
; ============================================================================
KEY_HELP        = $11
KEY_ESC         = $1C
HELP_PATIENCE   = 25                    ; frames: how long a short press waits for the game to ask (it asks once per picture)
HELP_FONT       = $C000                 ; 2 KB of view A are lent and given back
HELP_SCREEN     = $C400
HELP_BLACK      = 1                     ; help_is_shown: 0 = the game, black, a page, and one frame to go back to the game
HELP_PAGE       = 2
HELP_LEAVE      = 3
help_is_shown   dta 0
help_wanted     dta 0
help_page_now   dta 0
help_last_key   dta 0

watch_help_key                          ; every vertical blank
        lda SKSTAT
        and #4
        bne wh1
        lda KBCODE
        and #$3F
        cmp #KEY_HELP
        bne wh1
        lda #HELP_PATIENCE
        sta help_wanted
        rts
wh1     lda help_wanted
        beq *+5
        dec help_wanted
        rts

help_frame                              ; A = help_is_shown. The flags of the game (flipReq, planet_next) are not touched
        cmp #HELP_LEAVE
        beq help_frame_leave
        cmp #HELP_PAGE
        beq help_frame_page
        lda #0
        sta DMACTL
        sta GRACTL
        ldx #4                          ; GRAFP0-3, GRAFM
hf1     sta HPOSP0+$0D,x
        dex
        bpl hf1
        jmp vertical_blank_music
help_frame_page
        lda #<help_list
        sta DLISTL
        lda #>help_list
        sta DLISTH
        lda #>HELP_FONT
        sta CHBASE
        lda #2
        sta CHACTL
        lda #VIEW_LUMINANCE
        sta COLPF1
        lda #$21
        sta DMACTL
        jmp vertical_blank_music
help_frame_leave
        lda #0
        sta help_is_shown
        ldx #$21                        ; the interrupts of the cockpit and of the title do the rest themselves
        ldy planet_next
        beq hf2
        ldx #$39                        ; docked: the players are on in the whole picture (show_planet)
        lda #2
hf2     stx DMACTL
        sta GRACTL
        jmp no_flip

x_help  lda cur_port
        pha
        lda bank_table+bank_art
        sta cur_port
        sta PORTB
        jsr help
        jmp far_leave
