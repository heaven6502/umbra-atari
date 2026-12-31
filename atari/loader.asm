; ============================================================================
;  Loader: finds the banks, unpacks a piece of up to 16K into each of them, then starts the game.
;  The operating system stays alive while loading; no DOS functions are used.
; ============================================================================
        org $2000
find_banks
        lda #0                          ; own screen
        sta 559
        lda PORTB                       ; BASIC off
        ora #2
        sta PORTB
        lda #$FF
        sta $3F8
        jsr interrupts_off
        ldx #31                         ; every candidate writes its number, survivors are real banks
fb1     lda bank_candidates,x
        sta PORTB
        stx $4000
        dex
        bpl fb1
        lda #$FF
        sta PORTB
        sta $4000
        ldx #0
        ldy #0
fb2     lda bank_candidates,x
        sta PORTB
        cpx $4000
        bne fb3
        cpy #16
        bcs fb3
        sta found_banks,y
        iny
fb3     inx
        cpx #32
        bne fb2
        sty found
        jsr interrupts_on
        lda #<loader_list
        sta 560
        lda #>loader_list
        sta 561
        lda #0
        sta 710
        sta 712
        lda #14
        sta 709
        lda #$36                        ; the name
        sta 708
        sta COLPF0
        lda #$22
        sta 559
        lda #<loader_list               ; (no shadow copy while the disk is busy)
        sta DLISTL
        lda #>loader_list
        sta DLISTH
        lda #0
        sta COLPF2
        sta COLBK
        lda #14
        sta COLPF1
        ldx #0                          ; own characters: the ROM is off while a bank is unpacked
fb10    .rept 4,#
        lda $E000+#*$100,x
        sta loader_characters+#*$100,x
        .endr
        inx
        bne fb10
        lda #>loader_characters
        sta 756
        sta CHBASE
        lda found
        cmp #NEED_BANKS
        bcs fb9
        ldx #39
fb7     lda memory_text,x
        sta loader_line2,x
        dex
        bpl fb7
fb8     jmp fb8
fb9     rts

interrupts_off
        sei
        lda #0
        sta NMIEN
        rts
interrupts_on
        lda #$FF
        sta PORTB
        lda #$40
        sta NMIEN
        cli
        rts

unpack_bank                             ; the packed piece at $8000 -> $4000-$7FFF in the next bank (tools/pack.py puts input_pointer behind it)
store_bank                              ; (main.asm marks the end of every piece with "ini store_bank")
        jsr interrupts_off
        cld
        lda #$FF                        ; the last piece is the resident part: it waits in the main memory
        ldx next_bank
        cpx #NEED_BANKS
        bcs *+5
        lda found_banks,x
        sta PORTB
        jsr decrunch
        ldx next_bank
        lda #$80
        sta loader_line3+14,x
        inc next_bank
        jmp interrupts_on
        icl 'exodecrunch3.inc'

start_game
        jsr interrupts_off
        sta DMACTL
        lda #$FE                        ; no ROM, no BASIC
        sta PORTB
        ldx #15                         ; bank numbers into the resident part (their bit 0 is 0: no ROM)
sg1     lda found_banks,x
        sta $4000,x
        dex
        bpl sg1
        ldx #copy_end-copy_code         ; the copy routine must not overwrite itself
sg2     lda copy_code-1,x
        sta a:$FF,x
        dex
        bne sg2
        ldy #0
        ldx #$3E
        jmp $100
copy_code
        lda $4000,y
        sta $0200,y
        iny
        bne copy_code
        inc $100+2
        inc $100+5
        dex
        bne copy_code
        jmp boot
copy_end

next_bank       dta 0
found           dta 0
found_banks     :32 dta 0
bank_candidates :32 dta $82-$80+[[#&1]*4]+[[[#/2]&1]*8]+[[[#/4]&1]*32]+[[[#/8]&1]*64]+[[[#/16]&1]*128]
loader_list     dta $70,$70,$47,a(loader_line1),$70,$42,a(loader_credits)
                :15 dta 2
                dta $70,$42,a(loader_line2),2,2,$41,a(loader_list)
loader_line1    dta d'       UMBRA        '
loader_credits                          ; (the same in text/help.txt, last page)
        dta d'          A SPACE FLIGHT GAME           '
        dta d'                                        '
        dta d' Original game for the ZX Spectrum 128  '
        dta d'  by slvslvslv, (c) 2026, MIT licence   '
        dta d'     github.com/slvslvslv/zx-umbra      '
        dta d'                                        '
        dta d'          Atari XL/XE version           '
        dta d'         by Heaven, with Claude         '
        dta d'                                        '
        dta d'Title music: Hardbass tracker by Heaven,'
        dta d'   based on the bass routine by HARD    '
        dta d'                                        '
        dta d'     Docking music: The Blue Danube     '
        dta d'           by Johann Strauss            '
        dta d'                                        '
        dta d'  Unpacker: Exomizer 3 by Magnus Lind   '
loader_line2    dta d'                loading                 '
loader_line3    dta d'                                        '
                dta d'     In the game: HELP shows the keys    '
memory_text     dta d'     THIS GAME NEEDS 320 KB MEMORY      '
        ert *>$2700
DECRUNCH_TABLE  = $2700                 ; 156 bytes
loader_characters = $2800               ; 1 KB
        ini find_banks
