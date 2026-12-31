; ============================================================================
;  Pre-rendered balls, glows and marks. They go straight onto the screen, over the polygons of their
;  ship. List (SPRLIST): kind, x, y in the buffer, radius; for marks: kind, left column, first line,
;  lines and one run per line (first pixel * 8 + last pixel); 255 = end
; ============================================================================
drawBalls
        lda #0
        sta spr_index
db01    ldx spr_index
        lda SPRLIST,x
        cmp #255
        beq db09
        cmp #BK_HOLE
        bcs db02
        jsr draw_ball
        lda #4
        bne db03
db02    jsr stamp
        ldx spr_index
        lda SPRLIST+3,x
        clc
        adc #4
db03    clc
        adc spr_index
        sta spr_index
        jmp db01
db09    rts

draw_ball
        sta ball_kind
        lda SPRLIST+3,x                 ; radius -> number of the picture
        ldy ball_kind
        cpy #BK_SHINE
        bne *+5
        clc
        adc #17
        tay
        lda ball_number,y
        sta n0
        tay
        lda ball_radius,y
        sta ball_size
        lda SPRLIST+1,x
        sec
        sbc ball_size
        sta ball_x                      ; first pixel in the buffer, signed
        and #7
        sta n1                          ; pictures for 8 positions inside a cell
        clc
        adc ball_size
        clc
        adc ball_size
        lsr @
        lsr @
        lsr @
        clc
        adc #1
        sta ball_cols                   ; columns that it touches there
        lda n0
        asl @
        asl @
        asl @
        ora n1
        tay
        lda picture_low,y
        sta ball_mask
        lda picture_high,y
        sta ball_mask+1
        lda ball_size
        asl @
        clc
        adc #1
        sta ball_h                      ; lines of the picture
        lda ball_x
        .rept 3
        cmp #$80
        ror @
        .endr
        clc
        adc pbCol
        sta ball_col                    ; first column on the screen, signed
        ; ---- first line on the screen, 16 bits signed
        lda SPRLIST+2,x
        sec
        sbc ball_size
        sta n2
        ldy #0
        cmp #$80
        bcc *+3
        dey
        sty n3
        lda pbRow
        asl @
        asl @
        asl @
        ldy #0
        ldx pbRow
        bpl *+3
        dey
        clc
        adc n2
        sta n2
        tya
        adc n3
        bmi db_above
        bne db_none
        lda n2
        cmp #VLINES
        bcs db_none
        sta ball_y
        lda #0
        sta ball_top                    ; lines cut off at the top
        lda ball_h
        jmp db11
db_none rts
db_above
        cmp #255
        bne db_none
        lda #0
        sta ball_y
        sec
        sbc n2
        sta ball_top
        lda ball_h
        sec
        sbc ball_top
        bcc db_none
        beq db_none
db11    sta ball_lines
        clc
        adc ball_y
        cmp #VLINES+1
        bcc db12
        lda #VLINES
        sec
        sbc ball_y
        sta ball_lines
db12    ; ---- columns: the picture is stored column by column
        lda #0
        sta n4                          ; columns cut off at the left
        lda ball_col
        bpl db13
        eor #$FF
        clc
        adc #1
        sta n4
        cmp ball_cols
        bcs db_none
        lda ball_cols
        sec
        sbc n4
        sta ball_cols
        lda #0
        sta ball_col
db13    lda #32
        sec
        sbc ball_col
        beq db_none
        bcc db_none
        cmp ball_cols
        bcs *+4
        sta ball_cols
        ldy n4
        beq db15
db14    lda ball_mask
        clc
        adc ball_h
        sta ball_mask
        bcc *+4
        inc ball_mask+1
        dey
        bne db14
db15    jsr ball_cells
        lda ball_kind
        cmp #BK_SHINE
        jeq draw_glow
        ; ---- where the picture lies relative to its mask
        asl @
        tay
        lda ball_mask
        clc
        adc picture_way,y
        sta ball_pic
        lda ball_mask+1
        adc picture_way+1,y
        sta ball_pic+1
        ldy #0                          ; ---- addresses of the columns
db16    ldx ball_operands,y
        lda ball_mask
        sta ball_code+3,x
        clc
        adc ball_h
        sta ball_mask
        lda ball_mask+1
        sta ball_code+4,x
        adc #0
        sta ball_mask+1
        lda ball_pic
        sta ball_code+6,x
        clc
        adc ball_h
        sta ball_pic
        lda ball_pic+1
        sta ball_code+7,x
        adc #0
        sta ball_pic+1
        iny
        cpy ball_cols
        bcc db16
db17    ldy ball_cols                   ; the last column is followed by a RTS
        ldx ball_operands,y
        lda #$60
        sta ball_code,x
        stx n5
        ldx ball_top
        lda ball_lines
        sta n6
db18    ldy ball_y
        lda YLO,y
        sta ptr1
        lda YHI,y
        ora view_page
        sta ptr1+1
        ldy ball_col
        jsr ball_code
        inx
        inc ball_y
        dec n6
        bne db18
        ldx n5
        lda #$B1
        sta ball_code,x
        rts
ball_code
        .rept 5,#
        lda (ptr1),y
        and $FFFF,x
        ora $FFFF,x
        sta (ptr1),y
        iny
        .endr
        rts
ball_operands   :6 dta #*11

draw_glow                               ; only adds light
        ldy #0
dg1     ldx glow_operands,y
        lda ball_mask
        sta glow_code+3,x
        clc
        adc ball_h
        sta ball_mask
        lda ball_mask+1
        sta glow_code+4,x
        adc #0
        sta ball_mask+1
        iny
        cpy ball_cols
        bcc dg1
        ldx glow_operands,y
        lda #$60
        sta glow_code,x
        stx n5
        ldx ball_top
        lda ball_lines
        sta n6
dg2     ldy ball_y
        lda YLO,y
        sta ptr1
        lda YHI,y
        ora view_page
        sta ptr1+1
        ldy ball_col
        jsr glow_code
        inx
        inc ball_y
        dec n6
        bne dg2
        ldx n5
        lda #$B1
        sta glow_code,x
        rts
glow_code
        .rept 5,#
        lda (ptr1),y
        ora $FFFF,x
        sta (ptr1),y
        iny
        .endr
        rts
glow_operands   :6 dta #*8

; the cells of a ball: noted for hide_old; what is left there from the old picture is cleared
ball_cells
        lda ball_y
        lsr @
        lsr @
        lsr @
        sta n7                          ; first row
        lda ball_y
        clc
        adc ball_lines
        sec
        sbc #1
        lsr @
        lsr @
        lsr @
        sta n8                          ; last row
        lda ball_col
        clc
        adc ball_cols
        sta n9                          ; end of the columns
bc21    ldx n7
        lda row_attr_low,x
        sta ptr2
        lda row_attr_high,x
        ora view_attr
        sta ptr2+1
        ldy ball_col
bc22    lda (ptr2),y
        cmp #CELL_DIRTY
        bne bc23
        sty n6
        jsr clear_cell
        ldy n6
        lda #CELL_SHIP
        bne bc24
bc23    cmp #CELL_BODY                  ; over a sun or a planet: that stays visible around it
        beq bc25
        cmp #CELL_LIT
        beq bc25
        lda #CELL_SHIP
        bne bc24
bc25    lda #CELL_LIT
bc24
        sta (ptr2),y
        iny
        cpy n9
        bcc bc22
        lda dlist
        sta ptr3
        lda dlist+1
        sta ptr3+1
        ldy #0
        txa
        ora #$C0
        sta (ptr3),y
        iny
        lda ball_col
        sta (ptr3),y
        iny
        lda ball_cols
        sta (ptr3),y
        lda #3
        jsr list_grows
        inc n7
        lda n8
        cmp n7
        bcs bc21
        rts

; ---------------------------------------------------------------- mark at SPRLIST + spr_index. Left out when it is not
; completely between the left and the right edge
stamp   ldx spr_index
        and #1
        sta n9                          ; 1 = bright spot, 0 = hole
        lda SPRLIST+1,x
        sta n0
        lsr @
        lsr @
        lsr @
        clc
        adc pbCol
        cmp #31
        jcs st9
        sta n1                          ; column
        lda n0
        and #3
        lsr @
        ror @
        ror @
        sta n2                          ; position inside the cell -> part of the table
        lda n0
        and #4
        lsr @
        clc
        adc #>RUNS
        sta ptr2+1
        adc #1
        sta ptr3+1
        lda #0
        sta ptr2
        sta ptr3
        lda pbRow
        asl @
        asl @
        asl @
        clc
        adc SPRLIST+2,x
        sta n3                          ; first line, 128..255 = outside
        lda SPRLIST+3,x
        sta n4
        txa
        clc
        adc #4
        tax                             ; X -> runs
        lda n3
        bpl st1
        clc                             ; lines above the view
        adc n4
        bmi st9
        beq st9
        sta n5
        txa
        clc
        adc n4
        sec
        sbc n5
        tax
        lda n5
        sta n4
        lda #0
        sta n3
st1     lda #VLINES                     ; and below
        sec
        sbc n3
        cmp n4
        bcs *+4
        sta n4
st2     ldy n3
        lda YLO,y
        sta ptr1
        lda YHI,y
        ora view_page
        sta ptr1+1
        lda SPRLIST,x
        ora n2
        tay
        lda (ptr2),y
        sta n6
        lda (ptr3),y
        sta n7
        ldy n1
        lda n9
        bne st3
        lda (ptr1),y
        and n6
        sta (ptr1),y
        iny
        lda (ptr1),y
        and n7
        sta (ptr1),y
        jmp st4
st3     lda n6
        eor #$FF
        ora (ptr1),y
        sta (ptr1),y
        iny
        lda n7
        eor #$FF
        ora (ptr1),y
        sta (ptr1),y
st4     inx
        inc n3
        dec n4
        bne st2
st9     rts

; ---------------------------------------------------------------- ships in front of the sun: a dark figure before the bright disc.
; The cells of ships (list from skyEnd on) that lie completely inside the disc are inverted
sunlit  lda SB_SUN+SO_R
        beq st9
        lda viewFlags                   ; (nothing of the kind on the title page)
        and #VF_CROSS
        beq st9
        lda skyEnd
        sta ptr3
        lda skyEnd+1
        sta ptr3+1
sl1     ldy #0
        lda (ptr3),y
        beq st9
        and #15
        sta n0                          ; row
        asl @
        asl @
        asl @
        clc
        adc #4
        sec
        sbc SB_SUN+SO_CY
        sta n1
        lda #0
        sbc SB_SUN+SO_CY+1
        beq sl7
        cmp #255
        jne sl8
sl7
        lda n1
        bpl *+7
        eor #$FF
        clc
        adc #1
        cmp #16
        jcs sl8
        tax
        lda sun_core,x
        sta n2                          ; half width of the solid part
        iny
        lda (ptr3),y
        sta n3                          ; column
        iny
        lda (ptr3),y
        sta n4                          ; cells
        ldx n0
        lda row_attr_low,x
        sta ptr2
        lda row_attr_high,x
        ora view_attr
        sta ptr2+1
sl2     lda n3
        asl @
        asl @
        asl @
        clc
        adc #4
        sec
        sbc SB_SUN+SO_CX
        sta n5
        lda #0
        sbc SB_SUN+SO_CX+1
        beq *+6
        cmp #255
        bne sl3
        lda n5
        bpl *+7
        eor #$FF
        clc
        adc #1
        cmp n2
        bcs sl3
        ldy n3
        lda (ptr2),y
        cmp #CELL_SHIP
        bne sl3
        lda #CELL_NIGHT                 ; (once is enough)
        sta (ptr2),y
        tya
        ora ptr2
        sta ptr1
        cpx #8
        lda #$C0
        bcc *+4
        lda #$C8
        ora view_page
        sta ptr1+1
        ldy #0
        .rept 8
        lda (ptr1),y
        eor #$FF
        sta (ptr1),y
        inc ptr1+1
        .endr
sl3     inc n3
        dec n4
        jne sl2
sl8     lda ptr3
        clc
        adc #3
        sta ptr3
        bcs *+5
        jmp sl1
        inc ptr3+1
        jmp sl1
sun_core        dta 17,17,17,17,16,16,16,15,15,14,14,13,12,11,10,8

; ---------------------------------------------------------------- pictures
        icl 'gen/ball_ptr.asm'
ball_number     dta 0,0,0,1,2,3,4,4,5,5,6,6,7,7,7,8,8
                dta 9,9,9,10,11,12,13,13,14,14,14,14,14,14,14,14,14
ball_radius     dta 2,3,4,5,6,8,10,12,16, 2,3,4,5,6,8
picture_way     dta a(2356),a(4052)
        .align $100,0
RUNS    ins '../z80/data/runs.bin'
BALL_PICTURES
        ins '../z80/data/sprites.bin'
