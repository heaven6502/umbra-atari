; ============================================================================
;  Solid, lit ships without sorting and without filling a single face: every edge between two
;  faces drops the XOR of their two dither patterns into a small buffer, once, on every line. One
;  running XOR over the line (shipOut) turns all of them into filled, shaded faces.
;  The buffer is stored by columns: page = column, low byte = line.
; ============================================================================

; HL -> list of (face A, face B, FT_Y + vertex P, FT_Y + vertex Q), ends with 255. P to Q is the
; direction in which the outline of face A runs (clockwise when A is visible)
drawEdges
        lda rL
        sta edge_list
        lda rH
        sta edge_list+1
        ldy #0
next_edge
        lda (edge_list),y
        cmp #255
        beq de9
        tax
        lda FTAB,x
        sta n0                          ; pattern of face A
        iny
        lda (edge_list),y
        tax
        lda FTAB,x
        sta n1                          ; pattern of face B
        ora n0
        bne visible_edge
        iny
        iny
        iny
        cpy #250
        bcc next_edge
de1     tya                             ; (the list is longer than a page: move its start)
        clc
        adc edge_list
        sta edge_list
        bcc *+4
        inc edge_list+1
        ldy #0
        beq next_edge
de9     rts

visible_edge
        iny
        lda (edge_list),y
        sta n2                          ; vertex P
        iny
        lda (edge_list),y
        tax                             ; vertex Q
        iny
        sty edge_n                      ; (place in the list)
        ldy n2
        lda n0
        eor n1
        sta edge_xor
        lda FTAB,x
        cmp FTAB,y
        beq level_edge
        bcc going_up
        lda n0
        jmp ve1
going_up
        stx n2                          ; the upper vertex comes first
        tya
        tax
        ldy n2
        lda n1
ve1     sta edge_left
        ; ---- Y = upper vertex, X = lower one
        lda FTAB,x
        sta edge_end
        lda FTAB+64,y
        sta edge_x
        sec
        lda FTAB+64,x
        sbc edge_x
        sta edge_dx
        php                             ; carry clear: to the left
        lda FTAB,y
        sta n3                          ; first line
        lda edge_end
        sec
        sbc n3
        sta n2                          ; number of lines
        cmp #17
        bcs ve2
        plp
        php
        lda edge_dx
        bcs ve3
        cmp #$C0
        bcs ve4
        bcc ve2
ve3     cmp #64
        bcs ve2
ve4
        ldx n2                          ; step in 1/32 pixels per line from the table
        lda slope_page,x
        sta ptr1+1
        lda #0
        sta ptr1
        lda edge_dx
        clc
        adc #64
        ora #$80
        tay
        lda (ptr1),y
        cmp #$80
        beq ve2
        plp
        tax
        lda step_int,x
        sta edge_int
        lda step_frac,x
        sta edge_step
        jmp have_step
ve2     jsr long_step
have_step
        lda #$80
        sta edge_frac
        lda edge_int                    ; two pixels per line or more: the outline needs runs
        clc
        adc #2
        cmp #4
        bcc steep_edge
        jmp shallow_edge

level_edge                              ; one line, inverted from one vertex to the other
        lda FTAB+64,x
        cmp FTAB+64,y
        jeq edge_done
        sta n1
        lda FTAB+64,y
        sta n2
        lda FTAB,x
        sta n3
        lda n1
        jsr le1
        lda n2
        jsr le1
edge_done
        ldy edge_n
        cpy #250
        bcs *+5
        jmp next_edge
        jmp de1
le1     tax
        lda column_page,x
        sta edge_p+1
        clc
        adc #1
        sta edge_q+1
        txa
        and #7
        tax
        lda right_mask,x
        ldy n3
        pha
        eor (edge_p),y
        sta (edge_p),y
        pla
        eor #$FF
        eor (edge_q),y
        sta (edge_q),y
        rts
right_mask      dta $FF,$7F,$3F,$1F,$0F,$07,$03,$01
slope_page      :17 dta >[POLYBUF+#*$100]

; ---------------------------------------------------------------- steep edge
steep_edge
        ldx #0                          ; the outline goes to the empty side
        lda edge_left
        bne *+4
        ldx #$80
        stx n0
        lda edge_xor
        lsr @
        and #$78
        ora n0
        sta even_left+1
        sta even_right+1
        lda edge_xor
        and #15
        asl @
        asl @
        asl @
        ora n0
        sta odd_left+1
        sta odd_right+1
        lda edge_end
        sta even_end+1
        sta odd_end+1
        ldy edge_x
        lda column_page,y
        sta edge_p+1
        clc
        adc #1
        sta edge_q+1
        tya
        and #7
        tax                             ; X = pixel inside the byte
        ldy n3                          ; Y = line
        tya
        lsr @
        bcs odd_line
even_line
even_left
        lda edge_left_table,x
        eor (edge_p),y
        sta (edge_p),y
even_right
        lda edge_right_table,x
        eor (edge_q),y
        sta (edge_q),y
        iny
even_end
        cpy #0
        jeq edge_done
        lda edge_frac
        clc
        adc edge_step
        sta edge_frac
        txa
        adc edge_int
        tax
        cmp #8
        bcs even_column
odd_line
odd_left
        lda edge_left_table,x
        eor (edge_p),y
        sta (edge_p),y
odd_right
        lda edge_right_table,x
        eor (edge_q),y
        sta (edge_q),y
        iny
odd_end cpy #0
        jeq edge_done
        lda edge_frac
        clc
        adc edge_step
        sta edge_frac
        txa
        adc edge_int
        tax
        cmp #8
        bcc even_line
        bmi oc1                         ; into another column
        and #7
        tax
        inc edge_p+1
        inc edge_q+1
        bne even_line
oc1     and #7
        tax
        dec edge_p+1
        dec edge_q+1
        bne even_line
even_column
        bmi ec1
        and #7
        tax
        inc edge_p+1
        inc edge_q+1
        bne odd_line
ec1     and #7
        tax
        dec edge_p+1
        dec edge_q+1
        bne odd_line

; ---------------------------------------------------------------- flat edge: on every line the outline covers the run from
; x(i) to x(i+1). One end of the run gets a full pattern, the other one the inverted XOR
shallow_edge
        lda edge_xor
        eor #$FF
        tax
        and #$F0                        ; the same for even and for odd lines
        sta n0
        lsr @
        lsr @
        lsr @
        lsr @
        ora n0
        sta edge_even
        txa
        and #$0F
        sta n0
        asl @
        asl @
        asl @
        asl @
        ora n0
        sta edge_odd
        lda edge_left
        cmp #1                          ; carry clear: left side empty
        lda #0
        bcs *+4
        lda #$FF
        eor edge_int
        sta n1                          ; bit 7: open with the full pattern, close with the other one
        ldy n3
sh1     ldx edge_even
        tya
        lsr @
        bcc *+4
        ldx edge_odd
        stx n2
        bit n1
        bpl sh2
        ldx #$FF
sh2     stx n4                          ; pattern that opens
        ldx edge_x
        lda column_page,x
        sta edge_p+1
        clc
        adc #1
        sta edge_q+1
        txa
        and #7
        tax
        lda right_mask,x
        and n4
        eor (edge_p),y
        sta (edge_p),y
        lda right_mask,x
        eor #$FF
        and n4
        eor (edge_q),y
        sta (edge_q),y
        lda edge_frac
        clc
        adc edge_step
        sta edge_frac
        lda edge_x
        adc edge_int
        sta edge_x
        ldx n2
        bit n1
        bmi *+4
        ldx #$FF
        stx n4                          ; pattern that closes
        ldx edge_x
        lda column_page,x
        sta edge_p+1
        clc
        adc #1
        sta edge_q+1
        txa
        and #7
        tax
        lda right_mask,x
        and n4
        eor (edge_p),y
        sta (edge_p),y
        lda right_mask,x
        eor #$FF
        and n4
        eor (edge_q),y
        sta (edge_q),y
        iny
        cpy edge_end
        bne sh1
        jmp edge_done

; ---------------------------------------------------------------- step = dx / lines for what the table does not cover
; stack: flags (carry clear = dx is negative), n2 = lines
long_step
        pla                             ; way back
        tax
        pla
        tay
        plp
        php
        tya
        pha
        txa
        pha
        lda edge_dx
        bcs *+6
        eor #$FF
        adc #1
        sta n4                          ; |dx|
        ldx n2
        cpx #1
        bne ls1
        sta edge_int
        lda #0
        sta edge_step
        jmp ls2
ls1     lda inv_lo,x
        jsr mul_dx
        sta n5
        ldx n2
        lda inv_hi,x
        jsr mul_dx                      ; A = high byte, n6 = low byte
        tax
        lda n6
        clc
        adc n5
        sta edge_step
        txa
        adc #0
        sta edge_int
ls2     pla
        tax
        pla
        tay
        plp
        php
        bcs ls3
        sec
        lda #0
        sbc edge_step
        sta edge_step
        lda #0
        sbc edge_int
        sta edge_int
ls3     plp
        tya
        pha
        txa
        pha
        rts
; A * n4 -> A = high byte, n6 = low byte
mul_dx  sta n7
        clc
        adc n4
        tax
        bcs md1
        lda square_lo,x
        sta n6
        lda square_hi,x
        jmp md2
md1     lda square_lo+256,x
        sta n6
        lda square_hi+256,x
md2     sta n8
        lda n7
        sec
        sbc n4
        bcs *+6
        eor #$FF
        adc #1
        tax
        lda n6
        sec
        sbc square_lo,x
        sta n6
        lda n8
        sbc square_hi,x
        rts

; ---------------------------------------------------------------- single lit pixels (lamps)
; HL -> list of (face, lamp, FT_Y + point), ends with 255. A dot flips its pixel
drawDots
        lda rL
        sta edge_list
        lda rH
        sta edge_list+1
dd01    ldy #0
        lda (edge_list),y
        cmp #255
        beq dd09
        tax
        lda FTAB,x                      ; its face is turned away
        beq dd02
        iny
        lda (edge_list),y
        tax
        lda FTAB,x                      ; the lamp is off
        beq dd02
        iny
        lda (edge_list),y
        tay
        lda FTAB,y
        sta n3
        ldx FTAB+64,y
        lda column_page,x
        sta edge_p+1
        clc
        adc #1
        sta edge_q+1
        txa
        and #7
        tax
        lda BITS,x
        tax
        ldy n3
        eor (edge_p),y
        sta (edge_p),y
        txa
        eor (edge_q),y
        sta (edge_q),y
dd02    lda edge_list
        clc
        adc #3
        sta edge_list
        bcc dd01
        inc edge_list+1
        bne dd01
dd09    rts

; ---------------------------------------------------------------- which way does a face look?
; corners a, b, c on the screen: B = bx-ax, E = by-ay, C = cx-ax, D = cy-ay. Carry = visible (B*D > C*E);
; the products are compared by their logarithms. A = difference
winding
        lda rB
        eor rD
        sta n0                          ; sign of B*D
        eor rC
        eor rE
        bmi wi2
        ldx rC
        lda LOGT,x
        ldx rE
        clc
        adc LOGT,x
        sta n1
        ldx rB
        lda LOGT,x
        ldx rD
        clc
        adc LOGT,x
        sta n2
        bit n0
        bmi wi1
        lda n1
        sec
        sbc n2                          ; C*E < B*D
        jmp flip_carry
wi1     sec                             ; both negative: the smaller product wins
        sbc n1
        jmp flip_carry
wi2     lda n0                          ; B*D is the positive one: visible
        eor #$FF
        asl @
        lda #64
        rts

; ============================================================================
;  Buffer -> screen. pbCol, pbRow = screen cell of the buffer's first cell (signed). pbC0, pbW = first
;  column in use and their number (including the spare one), pbR0, pbH = the same for the rows
; ============================================================================
shipOut jsr blit
        jmp x_drawBalls

blit    lda pbR0
        sta blit_row
        lda pbH
        sta blit_rows
        beq bl09
        lda pbC0
        clc
        adc pbW
        sec
        sbc #1
        sta blit_last                   ; the spare column
bl01    lda blit_row
        asl @
        asl @
        asl @
        sta blit_line
        lda pbRow
        clc
        adc blit_row
        cmp #VROWS
        bcs bl_wipe
        jsr blit_one_row
bl02    inc blit_row
        dec blit_rows
        bne bl01
bl09    rts
bl_wipe lda pbC0                        ; not in the view: empty the whole width of the box
        sta blit_first
        lda blit_last
        jsr clear_columns
        jmp bl02

; clear 8 lines of the columns blit_first .. A
clear_columns
        tax
        lda clear_entry_low+1,x
        sta ptr1
        lda clear_entry_high+1,x
        sta ptr1+1
        ldx blit_first
        lda clear_entry_low,x
        sta cl1+1
        lda clear_entry_high,x
        sta cl1+2
        ldy #0
        lda #$60                        ; RTS behind the last column
        sta (ptr1),y
        ldx blit_line
        tya
cl1     jsr $FFFF
        lda #$9D                        ; (STA abs,X again)
        sta (ptr1),y
        rts
        .rept 17,#
clear_column:1
        sta POLYBUF+:1*$100,x
        sta POLYBUF+:1*$100+1,x
        sta POLYBUF+:1*$100+2,x
        sta POLYBUF+:1*$100+3,x
        sta POLYBUF+:1*$100+4,x
        sta POLYBUF+:1*$100+5,x
        sta POLYBUF+:1*$100+6,x
        sta POLYBUF+:1*$100+7,x
        .endr
clear_column17
        dta $9D
        rts
clear_entry_low         :18 dta <clear_column:1
clear_entry_high        :18 dta >clear_column:1

blit_one_row
        sta n0                          ; row on the screen
        ldx pbC0                        ; ---- first column with something in it
        ldy blit_line
br01    lda column_test_low,x
        sta ptr1
        lda column_test_high,x
        sta ptr1+1
        jsr call_ptr1
        bne br02
        inx
        cpx blit_last
        bcc br01
        beq br01
        rts                             ; nothing at all
br02    stx blit_first
        ldx blit_last                   ; ---- last one. It only closes the last face: its pixels are always blank
br03    lda column_test_low,x
        sta ptr1
        lda column_test_high,x
        sta ptr1+1
        jsr call_ptr1
        bne br04
        dex
        bpl br03
br04    stx n1
        txa
        sec
        sbc blit_first
        sta blit_cols                   ; columns to draw
        ldx n0
        lda row_attr_low,x
        sta ptr2
        lda row_attr_high,x
        ora view_attr
        sta ptr2+1
        lda blit_cols
        cmp #1
        bne bc00
        jsr one_cell                    ; perhaps only a lamp
        bcs hide_row
bc00
        lda pbCol                       ; ---- does it cross the left or right edge of the view?
        clc
        adc blit_first
        sta n2                          ; first column on the screen
        bmi bc01
        cmp #32
        bcs hide_row
        adc blit_cols
        cmp #33
        bcs bc01
        jmp row_fits
hide_row
        lda n1
        jmp clear_columns
bc01    ; ---- it does: the columns that cannot be seen only take part in the XOR
        lda #0
        sta blit_left
        lda n2
        bpl bc02
        eor #$FF
        clc
        adc #1
        cmp blit_cols
        bcs hide_row
        sta blit_left                   ; hidden on the left
        lda #0
        sta n2
bc02    lda blit_cols
        sec
        sbc blit_left
        sta blit_vis
        lda #32
        sec
        sbc n2
        cmp blit_vis
        bcs *+4
        sta blit_vis
        ldx n0
        jsr row_address
        ldx #8
        stx blit_count
bc03    lda blit_first
        clc
        adc #>POLYBUF
        sta ptr1+1
        lda #0
        sta ptr1
        sta n3                          ; running XOR
        ldy blit_line
        ldx blit_left
        beq bc05
bc04    lda n3
        eor (ptr1),y
        sta n3
        inc ptr1+1
        dex
        bne bc04
bc05    lda n2
        sta n4
        ldx blit_vis
bc06    ldy blit_line
        lda n3
        eor (ptr1),y
        sta n3
        ldy n4
        sta (blit_scr),y
        inc n4
        inc ptr1+1
        dex
        bne bc06
        inc blit_scr+1
        inc blit_line
        dec blit_count
        bne bc03
        lda blit_line
        sec
        sbc #8
        sta blit_line
        lda n1
        jsr clear_columns
        lda blit_vis
        sta blit_cols
        jmp row_colours

row_fits
        ldx n0
        jsr row_address
        ldx blit_first
        lda blit_entry_low,x
        sta br10+1
        lda blit_entry_high,x
        sta br10+2
        ldx n1
        lda blit_entry_low,x
        sta ptr1
        lda blit_entry_high,x
        sta ptr1+1
        ldy #0
        lda #$60                        ; RTS behind the last column
        sta (ptr1),y
        ldx blit_line
        lda #8
        sta blit_count
br09    ldy n2
        lda #0
br10    jsr $FFFF
        inx
        inc blit_scr+1
        dec blit_count
        bne br09
        ldy #0
        lda #$5D                        ; (EOR abs,X again)
        sta (ptr1),y
        lda n1
        jsr clear_columns
row_colours
        ldy n2
        ldx blit_cols
        beq rc9
        lda #CELL_SHIP
rc1     sta (ptr2),y
        iny
        dex
        bne rc1
        ldy #0
        lda dlist
        sta ptr3
        lda dlist+1
        sta ptr3+1
        lda n0
        ora #$C0
        sta (ptr3),y
        iny
        lda n2
        sta (ptr3),y
        iny
        lda blit_cols
        sta (ptr3),y
        lda #3
        jmp list_grows
rc9     rts

row_address                             ; row X -> blit_scr
        lda row_attr_low,x
        sta blit_scr
        cpx #8
        lda #$C0
        bcc *+4
        lda #$C8
        ora view_page
        sta blit_scr+1
        rts

; a row with a single cell. If there is only a lamp in it and a planet or a cloud behind, it is left out: it would cut
; a black cell into that. Carry = leave it out
one_cell
        lda pbCol
        clc
        adc blit_first
        bmi oc9
        cmp #32
        bcs oc9
        tay
        lda (ptr2),y
        cmp #CELL_BODY
        bne oc9
        lda blit_first
        clc
        adc #>POLYBUF
        sta ptr1+1
        lda #0
        sta ptr1
        ldy blit_line
        ldx #0
        lda #8
        sta n3
oc02    lda (ptr1),y
        beq *+3
        inx
        iny
        dec n3
        bne oc02
        cpx #3
        bcs oc9
        sec
        rts
oc9     clc
        rts

call_ptr1
        jmp (ptr1)
        .rept 17,#
column_test:1
        lda POLYBUF+:1*$100,y
        ora POLYBUF+:1*$100+1,y
        ora POLYBUF+:1*$100+2,y
        ora POLYBUF+:1*$100+3,y
        ora POLYBUF+:1*$100+4,y
        ora POLYBUF+:1*$100+5,y
        ora POLYBUF+:1*$100+6,y
        ora POLYBUF+:1*$100+7,y
        rts
        .endr
column_test_low         :17 dta <column_test:1
column_test_high        :17 dta >column_test:1
        .rept 17,#
blit_column:1
        eor POLYBUF+:1*$100,x
        sta (blit_scr),y
        iny
        .endr
blit_column17
        rts
blit_entry_low          :18 dta <blit_column:1
blit_entry_high         :18 dta >blit_column:1
