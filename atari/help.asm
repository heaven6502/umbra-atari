; ============================================================================
;  Help pages (bank ART): the key HELP stops the game, whatever it does, and shows text/help.txt.
;  readInput calls this, so the game just waits. Letters and screen lie in view A; what was there comes back afterwards
; ============================================================================
help    lda ticks                       ; no time passes
        pha
        lda sinceFlip
        pha
        lda roar                        ; the engine is quiet, the music plays on
        pha
        lda #0
        sta roar
        ldx #3
hp1     lda ptr1,x
        pha
        dex
        bpl hp1
        lda #HELP_BLACK
        sta help_is_shown
        jsr wait_frame
        ldx #0
hp2     .rept 8,#
        lda HELP_FONT+#*$100,x
        sta help_saved+#*$100,x
        .endr
        inx
        bne hp2
hp3     .rept 2,#
        lda help_letters+#*$100,x
        sta HELP_FONT+#*$100,x
        .endr
        inx
        bne hp3
        stx help_page_now
        lda #KEY_HELP                   ; (still held down)
        sta help_last_key
        jsr help_draw
        lda #HELP_PAGE
        sta help_is_shown
help_loop
        jsr wait_frame
        jsr read_input_only
        lda key_code
        cmp help_last_key
        sta help_last_key
        beq hp4
        cmp #KEY_HELP
        beq help_close
        cmp #KEY_ESC
        beq help_close
hp4     lda btnNew
        and #$10
        bne help_close
        ldx help_page_now
        lda btnNew
        and #%0101                      ; right, down
        bne help_next
        lda btnNew
        and #%1010                      ; left, up
        beq help_loop
        dex
        bpl help_turn
        ldx #HELP_PAGES-1
        bne help_turn
help_next
        inx
        cpx #HELP_PAGES
        bcc help_turn
        ldx #0
help_turn
        stx help_page_now
        jsr help_draw
        jmp help_loop

help_close
        lda #HELP_BLACK
        sta help_is_shown
hp5     jsr wait_frame                  ; the game must not see the key that closed the page
        jsr read_input_only
        lda SKSTAT
        and #4
        beq hp5
        lda btn
        bne hp5
        tax
hp6     .rept 8,#
        lda help_saved+#*$100,x
        sta HELP_FONT+#*$100,x
        .endr
        inx
        bne hp6
hp7     pla
        sta ptr1,x
        inx
        cpx #4
        bne hp7
        pla
        sta roar
        jsr wait_frame
        lda #0
        sta help_wanted
        pla
        sta sinceFlip
        pla
        sta ticks
        lda #HELP_LEAVE
        sta help_is_shown
        rts

help_draw                               ; page help_page_now to the screen
        lda help_page_now               ; * 768
        asl @
        adc help_page_now
        adc #>help_pages
        sta ptr1+1
        lda #<help_pages
        sta ptr1
        lda #<HELP_SCREEN
        sta ptr2
        lda #>HELP_SCREEN
        sta ptr2+1
        ldx #3
        ldy #0
hd1     lda (ptr1),y
        sta (ptr2),y
        iny
        bne hd1
        inc ptr1+1
        inc ptr2+1
        dex
        bne hd1
        rts

        icl 'gen/help_count.asm'
help_letters    ins '../z80/data/font.bin'
help_pages      ins 'gen/help_pages.bin'
help_saved      = *                     ; 2 KB, behind the program
        ert help_saved+$800>$8000
