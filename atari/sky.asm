; ============================================================================
;  Planets, suns, clouds and fireballs: maps of 64x64 materials (level * 8 + direction of the
;  gradient).  Every 8x8 cell of the screen takes one sample; a table turns it into a dither tile.
;  Discs get a limb that is exact to the pixel.  Bank of the map in the window.
; ============================================================================
TILE_LINE0 = TILES                      ; dither tiles sorted by line: 8 tables of 136 bytes

dk9     rts
draw_sky
        ldy #SO_R
        lda (sky_obj),y
        beq dk9
        ldy #SO_SIZE-1                  ; ---- sky_obj -> body; a copy of its block
dk1     lda (sky_obj),y
        sta body,y
        dey
        bpl dk1
        lda body+SO_R
        clc
        adc #1
        ror @
        sta n0                          ; radius / 2, rounded up
        ; ---- columns it can touch
        lda body+SO_CX
        clc
        adc #128
        sta n1
        lda body+SO_CX+1
        adc #0
        cmp #2
        bcs dk9
        lsr @
        lda n1
        ror @
        sta sky_x_down
        adc #0
        bcs dk9
        sta sky_x_up
        lda sky_x_down
        sec
        sbc n0
        bcc dk9
        tay
        lda DIVS,y
        sta sky_first_col
        lda sky_x_up
        clc
        adc n0
        bcs dk9
        tay
        lda DIVE,y
        sta sky_col_end
        cmp sky_first_col
        beq dk9
        bcc dk9
        ; ---- rows
        lda body+SO_CY
        clc
        adc #128
        sta n1
        lda body+SO_CY+1
        adc #0
        cmp #2
        bcs dk9
        lsr @
        lda n1
        ror @
        sta n2
        adc #0
        bcs dk8
        sta n3
        lda n2
        sec
        sbc n0
        bcc dk8
        tay
        lda DIVS,y
        sta sky_first_row
        lda n3
        clc
        adc n0
        bcs dk8
        tay
        lda DIVE,y
        cmp #VROWS+1
        bcc *+4
        lda #VROWS
        sta sky_row_end
        cmp sky_first_row
        beq dk8
        bcs dk2
dk8     rts
dk2     ; ---- limb table
        lda body+SO_FLAGS
        eor #$FF
        and #8
        asl @
        asl @
        asl @
        asl @
        sta limb_base
        lda body+SO_EXT
        sta ptr1+1
        sta half1+2
        sta half2+2
        sta half3+2
        sta half4+2
        .rept 8,#
        sta half_left:1+2
        sta half_right:1+2
        .endr
        lda body+SO_R
        cmp body+SO_EXTR
        beq dk3
        ldy #SO_EXTR
        sta (sky_obj),y
        jsr build_limb
dk3     lda cur_port
        pha
        ldx body+SO_BANK
        jsr set_bank
        lda body+SO_FLAGS
        sta sky_flags
        and #$F0
        clc
        adc #8
        sta sky_dim
        lda #0
        sta sky_lut
        sta sky_limb_lut
        ldx body+SO_LUT
        stx sky_lut+1
        lda sky_flags
        and #2
        bne *+3
        inx
        stx sky_limb_lut+1

        ; ---- map offset of every column: u in the low byte, v in the high one
        lda sky_first_col
        asl @
        asl @
        asl @
        clc
        adc #4
        sec
        sbc body+SO_CX                  ; pixels from the centre to the middle of the first column
        sta n4
        ldx body+SO_DVX
        ldy body+SO_DVX+1
        jsr mul_step
        lda sky_prod
        sta sky_v
        lda sky_prod+1
        sta sky_v+1
        lda n4
        ldx body+SO_DUX
        ldy body+SO_DUX+1
        jsr mul_step
        lda sky_prod
        clc
        adc #128
        sta sky_u
        lda sky_prod+1
        adc #0
        sta sky_u+1
        ldx sky_first_col
dk4     lda sky_u+1
        sta col_low,x
        cmp #$80                        ; a negative u borrows from the row
        lda sky_v+1
        bcc *+4
        sbc #1
        sta col_high,x
        lda sky_u
        clc
        adc body+SO_DUX
        sta sky_u
        lda sky_u+1
        adc body+SO_DUX+1
        sta sky_u+1
        lda sky_v
        clc
        adc body+SO_DVX
        sta sky_v
        lda sky_v+1
        adc body+SO_DVX+1
        sta sky_v+1
        inx
        cpx sky_col_end
        bcc dk4
        ; ---- the first row: u = -y * dvx, v = y * dux
        lda sky_first_row
        asl @
        asl @
        asl @
        clc
        adc #4
        sec
        sbc body+SO_CY
        sta n4
        ldx body+SO_DUX
        ldy body+SO_DUX+1
        jsr mul_step
        lda sky_prod
        clc
        adc #128
        sta sky_v
        lda sky_prod+1
        adc #0
        clc
        adc body+SO_MAP+1
        sta sky_v+1
        lda n4
        ldx body+SO_DVX
        ldy body+SO_DVX+1
        jsr mul_step
        sec
        lda #0
        sbc sky_prod
        sta sky_u
        lda #0
        sbc sky_prod+1
        sta sky_u+1

        lda sky_first_row
        sta sky_row
        asl @
        asl @
        asl @
        clc
        adc limb_base
        sec
        sbc body+SO_CY
        sta sky_line

        ; ================================================= one row
sky_next_row
        lda sky_flags
        lsr @
        bcs is_disc
        lda sky_line                    ; a glow: cells whose centre is inside the circle
        clc
        adc #4
        tax
half1   lda $FF00,x
        clc
        adc #4
        lsr @
        sta n1
        lda sky_x_up
        clc
        adc #8
        sec
        sbc n1
        tay
        lda DIVE,y
        sta cell_b
        sta cell_d
        lda sky_x_down
        sec
        sbc #8
        clc
        adc n1
        tay
        lda DIVS,y
        sta cell_e
        sta cell_c
        jmp have_cells

is_disc ldx sky_line                    ; half widths of its first and last line
half2   lda $FF00,x
        sta n1
half3   lda $FF07,x
        sta n2
        txa
        clc
        adc #7
        eor sky_line
        bpl id2
        lda n1                          ; the centre is in this row: that is where it is widest
        cmp n2
        bcs *+4
        sta n2
half4   lda $FF80
        sta n1
        jmp id3
id2     lda n1
        cmp n2
        bcs id3
        ldx n2
        sta n2
        stx n1
id3     ; n1 = widest, n2 = narrowest
        lda n2
        cmp #16
        bcs *+4
        lda #16                         ; a line outside of the disc counts as width 0
        lsr @
        sta n2
        inc n1
        lsr n1
        lda sky_x_down
        clc
        adc #8
        sec
        sbc n1
        tay
        lda DIVS,y
        sta cell_b                      ; first cell
        lda sky_x_down
        sec
        sbc #8
        clc
        adc n2
        tay
        lda DIVS,y
        sta cell_c                      ; end of the full cells
        lda sky_x_up
        sec
        sbc #8
        clc
        adc n1
        tay
        lda DIVE,y
        sta cell_e                      ; end
        lda sky_x_up
        clc
        adc #8
        sec
        sbc n2
        tay
        lda DIVE,y
        sta cell_d                      ; first full cell
        cmp cell_c
        bcc have_cells
        sta cell_c

have_cells
        lda skyMode
        beq hc_draw
        ldy sky_row                     ; ---- repair: only cells that were covered
        lda DMG,y
        cmp DMG+16,y
        bcs hc_empty
        ldx #3
hc_max  cmp cell_b,x
        bcc *+4
        sta cell_b,x
        dex
        bpl hc_max
        lda DMG+16,y
        ldx #3
hc_min  cmp cell_b,x
        bcs *+4
        sta cell_b,x
        dex
        bpl hc_min
hc_draw lda cell_b
        cmp cell_e
        bcc *+5
hc_empty
        jmp row_done
        ; ---- note the cells for hide_old
        lda dlist
        sta ptr3
        lda dlist+1
        sta ptr3+1
        ldy #0
        lda sky_row
        ora #$C0
        sta (ptr3),y
        iny
        lda cell_b
        sta (ptr3),y
        iny
        lda cell_e
        sec
        sbc cell_b
        sta (ptr3),y
        lda dlist
        clc
        adc #3
        sta dlist
        bcc *+5
        inc dlist+1
        ; ---- sample the map
        lda sky_v+1
        bit sky_u+1                     ; a negative u borrows from the row
        bpl *+5
        sec
        sbc #1
        sta n2
        lda sky_u+1
        clc
        adc body+SO_MAP                 ; column of the map's centre entry
        sta n1
        bcc *+4
        inc n2
        ; ---- addresses of this row
        ldx sky_row
        lda row_attr_low,x
        sta row_low
        lda row_attr_high,x
        ora view_attr
        sta fill_attr+2
        sta limb_attr_left+2
        sta limb_attr_right+2
        sta dark_attr+2
        cpx #8
        lda #$C0
        bcc *+4
        lda #$C8
        ora view_page
        cmp fill0+2
        beq same_pages
        .rept 8,#
        sta fill:1+2
        sta mask_left:1+2
        sta mask_right:1+2
        sta dark:1+2
        clc
        adc #1
        .endr
same_pages
        ldx cell_b
        cpx cell_d
        bcs full_cells
        ; ---- limb cells on the left: covered pixels = half width + 8 * column + 8 - cx
        txa
        asl @
        asl @
        asl @
        sec
        sbc body+SO_CX
        sec
        sbc #8
        sta sky_cover
rl1     stx n3
        jsr limb_cell_left
        lda sky_cover
        clc
        adc #8
        sta sky_cover
        ldx n3
        inx
        cpx cell_d
        bcc rl1
full_cells
        ldx cell_d
        cpx cell_c
        jcs right_cells
        ; ---- cells inside
        lda row_low
        .rept 8,#
        sta fill:1+1
        .endr
        sta fill_attr+1
        ldy #0
fc1     lda n1                          ; sample the map
        clc
        adc col_low,x
        sta ptr1
        lda n2
        adc col_high,x
        sta ptr1+1
        lda (ptr1),y
        sec
        sbc sky_dim
        jcc fc_dark
        tay
        lda (sky_lut),y
        tay
        .rept 8,#
        lda TILE_LINE0+:1*136,y
fill:1  sta $FF00,x
        .endr
        lda #CELL_BODY
fill_attr
        sta $FF00,x
        ldy #0
fc2     inx
        cpx cell_c
        bcc fc1
right_cells
        ldx cell_c
        cpx cell_e
        bcs row_done
        ; ---- limb cells on the right: half width + cx - 8 * column
        txa
        asl @
        asl @
        asl @
        eor #$FF
        sec
        adc body+SO_CX
        sec
        sbc #16
        sta sky_cover
rr1     stx n3
        jsr limb_cell_right
        lda sky_cover
        sec
        sbc #8
        sta sky_cover
        ldx n3
        inx
        cpx cell_e
        bcc rr1
row_done
        lda sky_u                       ; ---- next row: u -= dvx, v += dux
        sec
        sbc body+SO_DVX
        sta sky_u
        lda sky_u+1
        sbc body+SO_DVX+1
        sta sky_u+1
        lda sky_v
        clc
        adc body+SO_DUX
        sta sky_v
        lda sky_v+1
        adc body+SO_DUX+1
        sta sky_v+1
        lda sky_line
        clc
        adc #8
        sta sky_line
        inc sky_row
        lda sky_row
        cmp sky_row_end
        bcs *+5
        jmp sky_next_row
        pla
        sta cur_port
        sta PORTB
        rts

fc_dark lda sky_flags                   ; a hole in a glow: whatever is behind stays
        lsr @
        bcc fc2
        stx n3
        jsr dark_cell
        ldx n3
        ldy #0
        jmp fc2

dark_cell                               ; night side: black
        txa
        ora row_low
        tax
        lda #0
        .rept 8,#
dark:1  sta $FF00,x
        .endr
dark_attr
        sta $FF00,x
        rts

limb_cell_left
        ldy #0
        lda n1                          ; sample the map
        clc
        adc col_low,x
        sta ptr1
        lda n2
        adc col_high,x
        sta ptr1+1
        lda (ptr1),y
        sec
        sbc sky_dim
        jcc dark_cell
        tay
        lda (sky_limb_lut),y
        sta n4
        txa
        ora row_low
        sta n5
        tax
        ldy n4
        lda #CELL_BODY
limb_attr_left
        sta $FF00,x
        .rept 8,#
        ldx sky_line
half_left:1 lda $FF00+#,x
        clc
        adc sky_cover
        tax
        lda MASKL,x                     ; covered pixels -> mask
        and TILE_LINE0+:1*136,y
        ldx n5
mask_left:1 sta $FF00,x
        .endr
        rts

limb_cell_right
        ldy #0
        lda n1                          ; sample the map
        clc
        adc col_low,x
        sta ptr1
        lda n2
        adc col_high,x
        sta ptr1+1
        lda (ptr1),y
        sec
        sbc sky_dim
        jcc dark_cell
        tay
        lda (sky_limb_lut),y
        sta n4
        txa
        ora row_low
        sta n5
        tax
        ldy n4
        lda #CELL_BODY
limb_attr_right
        sta $FF00,x
        .rept 8,#
        ldx sky_line
half_right:1 lda $FF00+#,x
        clc
        adc sky_cover
        tax
        lda MASKR,x                     ; covered pixels -> mask
        and TILE_LINE0+:1*136,y
        ldx n5
mask_right:1 sta $FF00,x
        .endr
        rts

limb_base       dta 0
col_low         :32 dta 0
col_high        :32 dta 0

; ---------------------------------------------------------------- sky_prod := A (signed) * YX (signed) / 8
mul_step
        stx sky_factor
        sty sky_factor+1
        sta sky_count
        eor sky_factor+1
        sta n7                          ; sign of the product
        lda sky_count
        bpl *+7
        eor #$FF
        clc
        adc #1
        sta sky_count
        lda sky_factor+1
        bpl ms1
        sec
        lda #0
        sbc sky_factor
        sta sky_factor
        lda #0
        sbc sky_factor+1
        sta sky_factor+1
ms1     lda sky_count                   ; |A| * low byte, |A| * high byte with the tables of squares
        sta ms2+1
        sta ms4a+1
        sta ms6+1
        sta ms8+1
        eor #$FF
        sta ms3+1
        sta ms5+1
        sta ms7+1
        sta ms9+1
        ldy sky_factor
        sec
ms2     lda square_sum_low,y
ms3     sbc square_diff_low,y
        sta sky_prod
ms4a    lda square_sum_high,y
ms5     sbc square_diff_high,y
        sta sky_prod+1
        ldy sky_factor+1
        beq ms_small
        sec
ms6     lda square_sum_low,y
ms7     sbc square_diff_low,y
        tax
ms8     lda square_sum_high,y
ms9     sbc square_diff_high,y
        tay
        txa
        clc
        adc sky_prod+1
        sta sky_prod+1
        tya
        adc #0
        dta $2C                         ; (skips the next instruction)
ms_small
        lda #0
        .rept 3
        lsr @
        ror sky_prod+1
        ror sky_prod
        .endr
        bit n7
        bpl ms4
        sec
        lda #0
        sbc sky_prod
        sta sky_prod
        lda #0
        sbc sky_prod+1
        sta sky_prod+1
ms4     rts

; ---------------------------------------------------------------- limb table at ptr1 for the radius A
; table[base+y] = 16 + half width of the disc on line y (0 = the first one below the centre), 0 = outside
build_limb
        sta n0                          ; half width
        lda limb_base
        sta n1                          ; line y
        sec
        sbc #1
        sta n2                          ; its mirror image
        lda #0
        sta ptr1
        sta n3                          ; error: R*R - (y*y+y) - (x*x-x)
        lda #2
        sta n4
bl1     lda n0
        clc
        adc #16
        ldy n1
        sta (ptr1),y
        ldy n2
        sta (ptr1),y
        inc n1
        dec n2
        lda n3
        sec
        sbc n4
        sta n3
        inc n4                          ; (carry unchanged)
        inc n4
        bcs bl1
bl2     dec n0
        beq bl4
        clc
        adc n0
        bcs bl3
        adc n0
        bcc bl2
        sta n3
        bcs bl1
bl3     clc
        adc n0
        sta n3
        jmp bl1
bl4     ldx #10
        lda #0
bl5     ldy n1
        sta (ptr1),y
        ldy n2
        sta (ptr1),y
        inc n1
        dec n2
        dex
        bne bl5
        rts
