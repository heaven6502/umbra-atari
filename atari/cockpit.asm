; ============================================================================
;  Cockpit, text and lookup tables of the sky (bank HUD). Rows 0..15 are the view (text goes to both
;  views), rows 16..23 the cockpit, which exists only once
; ============================================================================
HUD_SCREEN = $D800

; one letter: A, row rD, column rE, colour rC. A paper brighter than the ink: inverted
        .proc putChar
        sta n0
        lda #0
        asl n0
        rol @
        asl n0
        rol @
        asl n0
        rol @
        clc
        adc #>[FONT-$100]
        sta ptr1+1
        lda n0
        sta ptr1
        lda rC
        and #$3F
        tax
        lda paper_wins,x
        sta n1
        lda rD
        cmp #PANEL
        bcs panel
        tax
        lda row_attr_low,x
        ora rE
        sta ptr2
        sta ptr3
        lda row_attr_high,x
        sta ptr2+1
        ldy #0
        lda #CELL_SHIP
        sta (ptr2),y                    ; what is in this cell now: not open sky
        inc ptr2+1
        inc ptr2+1
        sta (ptr2),y
        lda ptr3
        sta ptr2
        cpx #8
        lda #$C0
        bcc *+4
        lda #$C8
        sta ptr2+1
        ora #$20
        sta ptr3+1
        ldx #0
        ldy #0
line    lda (ptr1),y
        eor n1
        sta (ptr2,x)
        sta (ptr3,x)
        inc ptr2+1
        inc ptr3+1
        iny
        cpy #8
        bne line
        rts
panel   and #7
        tax
        lda row_attr_low,x
        ora rE
        sta ptr2
        lda #>HUD_SCREEN
        sta ptr2+1
        ldx #0
        ldy #0
line2   lda (ptr1),y
        eor n1
        sta (ptr2,x)
        inc ptr2+1
        iny
        cpy #8
        bne line2
        rts
        .endp
paper_wins                              ; 255 = the paper is brighter than the ink
        .rept 64,#
      .if [#/8]>[#&7]
        dta 255
      .else
        dta 0
      .endif
        .endr

; the text at HL (ends with 0) at row D, column E in colour C
print   ldy #0
        lda (rL),y
        beq pr9
        inc rL
        bne *+4
        inc rH
        jsr putChar
        inc rE
        bne print
pr9     rts

; ---------------------------------------------------------------- message display: types the message in MSGBUF letter by
; letter. It stands in the edge of the console and makes room for the whole text
msgTick lda msgPos
        cmp #MSGLEN
        bcs pr9
        cmp #0
        bne mt3
        lda MSGBUF                      ; a new message: the old one goes at once
        cmp #NOTEXT
        beq mt3
        ldx #MSGLEN-1
mt1     lda #$FF
        sta HUD_SCREEN+4,x
        lda #0
        .rept 7,#
        sta HUD_SCREEN+[#+1]*$100+4,x
        .endr
        dex
        bpl mt1
mt3     jsr mt4
mt4     ldx msgPos
        cpx #MSGLEN
        bcs pr9
        inc msgPos
        lda MSGBUF,x
        cmp #NOTEXT
        php
        sta n0
        lda #0
        asl n0
        rol @
        asl n0
        rol @
        asl n0
        rol @
        clc
        adc #>[FONT-$100]
        sta ptr1+1
        lda n0
        sta ptr1
        plp
        beq mt5
        lda #0
        beq *+4
mt5     lda #$FF
        sta HUD_SCREEN+4,x
        ldy #0
        .rept 7,#
        lda (ptr1),y
        sta HUD_SCREEN+[#+1]*$100+4,x
        iny
        .endr
        rts

; ---------------------------------------------------------------- bar of a gauge: A = length 0..44, D, E = row, column
gauge   clc
        adc #2
        sta n0
        lda rD
        and #7
        tax
        lda row_attr_low,x
        ora rE
        tax
        ldy #6
ga1     stx n1
        ldx n0
        lda MASKR,x
        cpy #6
        bne *+6
        and #$1F
        ora #$40
        cpy #1
        bne *+6
        and #$FC
        ora #$01
        ldx n1
        sta HUD_SCREEN+$200,x
        sta HUD_SCREEN+$300,x
        sta HUD_SCREEN+$400,x
        inx
        lda n0
        sec
        sbc #8
        bcs *+4
        lda #0
        sta n0
        dey
        bne ga1
        rts

; ---------------------------------------------------------------- pictures
drawCockpit
        ldx #0
        jsr panelColors
        lda #<hud_picture
        ldx #>hud_picture
        sta ptr1
        stx ptr1+1
        ldx #0                          ; row
dc21    lda #>HUD_SCREEN
        sta ptr2+1
        lda row_attr_low,x
        sta ptr2
        lda #8
        sta n0
dc22    ldy #31
dc23    lda (ptr1),y
        sta (ptr2),y
        dey
        bpl dc23
        lda ptr1
        clc
        adc #32
        sta ptr1
        bcc *+4
        inc ptr1+1
        inc ptr2+1
        dec n0
        bne dc22
        inx
        cpx #8
        bne dc21
        rts

drawLogo
        jsr clear_cockpit
        ldx #1
        jsr panelColors
        lda #<logo_picture
        ldx #>logo_picture
        sta ptr1
        stx ptr1+1
        ldx #0
dl1     lda #>HUD_SCREEN
        sta ptr2+1
        lda row_attr_low,x
        ora #1
        sta ptr2
        lda #8
        sta n0
dl2     ldy #29
dl3     lda (ptr1),y
        sta (ptr2),y
        dey
        bpl dl3
        lda ptr1
        clc
        adc #30
        sta ptr1
        bcc *+4
        inc ptr1+1
        inc ptr2+1
        dec n0
        bne dl2
        inx
        cpx #6
        bne dl1
        rts
clear_cockpit
        lda #0
        tax
cl21    .rept 8,#
        sta HUD_SCREEN+#*$100,x
        .endr
        inx
        bne cl21
        rts
hud_picture     ins 'gen/hud_mono.bin'
logo_picture    ins 'gen/logo_mono.bin'

; the radar without anything on it: every tunnel leads into another space
clear_radar
        lda #<hud_picture
        ldx #>hud_picture
        sta ptr1
        stx ptr1+1
        ldx #0
cr1     lda #>HUD_SCREEN
        sta ptr2+1
        lda row_attr_low,x
        sta ptr2
        lda #8
        sta n0
cr2     cpx #0                          ; (the first row belongs to the messages)
        beq cr4
        ldy #RADAR_END-1
cr3     lda (ptr1),y
        sta (ptr2),y
        dey
        cpy #RADAR_START
        bcs cr3
cr4     lda ptr1
        clc
        adc #32
        sta ptr1
        bcc *+4
        inc ptr1+1
        inc ptr2+1
        dec n0
        bne cr2
        inx
        cpx #8
        bne cr1
        rts
RADAR_START     = 9                     ; columns
RADAR_END       = 23

; ---------------------------------------------------------------- lookup tables of the bodies in the sky: material - 8 -> tile.
; A = number of the palette, D = page. buildLut6: the next page is for the limb cells
buildLut6
        pha
        jsr buildLut3
        inc rD
        pla
        jsr palette_address
        lda ptr1
        clc
        adc #32
        sta ptr1
        bcc bl21
        inc ptr1+1
        bne bl21
buildLut3
        jsr palette_address
bl21    lda rD
        sta ptr2+1
        lda #0
        sta ptr2
        sta n0                          ; level
        ldx #248                        ; material - 8
bl22    ldy n0
        lda (ptr1),y
        asl @
        asl @
        asl @
        sta n1
bl23    txa
        and #7
        ora n1
        cpy #0
        pha
        txa
        tay
        pla
        sta (ptr2),y
        inx
        txa
        and #7
        bne bl23
        inc n0
        cpx #248
        bne bl22
        rts
palette_address                         ; * 64
        sta ptr1+1
        lda #0
        lsr ptr1+1
        ror @
        lsr ptr1+1
        ror @
        clc
        adc #<palettes
        sta ptr1
        lda ptr1+1
        adc #>palettes
        sta ptr1+1
        rts
palettes        ins 'gen/palettes.bin'
