; ============================================================================
;  One picture of the flight, and everything thin or small that lies over the scene
; ============================================================================
CELL_SKY   = SKY                        ; open sky: clean, may hold stars
CELL_DIRTY = DIRTY                      ; pixels of the last picture, nobody has drawn here yet
CELL_NIGHT = NIGHT                      ; black: night side of a planet
CELL_SHIP  = $42                        ; ships, fires, balls
CELL_LIT   = $43                        ; ball or glow over a planet or sun
CELL_BODY  = $78                        ; planets, suns, clouds

flightFrame
        lda cur_port
        pha
        ldx #bank_game2
        jsr set_bank
        jsr run_state
        jsr x_worldLogic
        jsr next_view
        jsr x_keepSky                   ; carry = planets and clouds can stay as they are
        php
        jsr hide_old
        jsr erase_stars
        plp
        bcc *+5
        jmp same_sky
        lda viewFlags
        lsr @
        bcs *+5
        jsr hide_cross
        ldx #SB_GALAXY-SKYOBJ
        jsr draw_body
        ldx #SB_NEB-SKYOBJ
        jsr draw_body
        ldx #SB_SUN-SKYOBJ
        jsr draw_body
        lda SB_SUN+SO_R
        beq night
        lda SB_SUN+SB_SKIP
        bne night
        jsr x_prepSun                   ; its white-hot middle
        jsr x_drawBalls
night   ldx #SB_PLANET-SKYOBJ
        jsr draw_body
        lda skyMode
        beq new_sky
        lda #0
        sta skyMode
same_sky                                ; what was repaired is in the list already
        lda skyEnd
        sta dlist
        lda skyEnd+1
        sta dlist+1
        jmp ff1
new_sky lda dlist
        sta skyEnd
        lda dlist+1
        sta skyEnd+1
ff1     lda #0
        sta order_at
next_object
        ldx order_at
        lda ORDER+2,x
        beq objects_done
        sta curobj+1
        sta rIYH
        lda ORDER+1,x
        sta curobj
        sta rIYL
        inx
        inx
        inx
        stx order_at
        ldy #O_TYPE
        lda (rIYL),y
        cmp #OT_MODEL
        beq a_model
        cmp #OT_SHOT
        beq a_shot
        jsr x_prepBoom
        bcs ff2
        lda rIXL
        sta sky_obj
        lda rIXH
        sta sky_obj+1
        jsr draw_sky
ff2     jsr x_drawBalls
        jmp next_object
a_shot  jsr x_drawShot
        jmp next_object
a_model jsr x_drawShip
        jmp next_object
objects_done
        jsr sweep
        jsr draw_stars
        lda viewFlags
        and dustMask
        beq *+5
        jsr draw_dust
        lda boltPic+1
        beq ff3
        ldx boltPic
        jsr draw_cells
ff3     lda boltPic+3
        beq ff4
        ldx boltPic+2
        jsr draw_cells
ff4     lda viewFlags
        lsr @
        bcc ff5
        jsr crosshair
        lda brkSize
        beq ff5
        jsr brackets
ff5     lda dlist                       ; end of the list
        sta ptr1
        lda dlist+1
        sta ptr1+1
        ldy #0
        tya
        sta (ptr1),y
        jsr x_sunlit
        lda border                      ; the frame flashes when we are hit
        beq *+4
        lda #6
        sta COLBK
        lda planet_wanted
        ora planet_other                ; docked, a new planet: its colours from the finished picture
        beq *+5
        jsr x_planetShapes
        lda #1
        sta flipReq
        pla
        sta cur_port
        sta PORTB
        rts
order_at        dta 0

run_state
        jmp (state)

draw_body
        lda SKYOBJ+SB_SKIP,x
        bne db1
        stx sky_obj
        lda #>SKYOBJ
        sta sky_obj+1
        jmp draw_sky
db1     rts

; ---------------------------------------------------------------- wait until the finished picture is on the screen,
; then work on the other one
next_view
        lda flipReq
        bne next_view
        lda #2
        sta minTicks
        lda shown_view
        eor #1
        sta bufno
        asl @
        sta view_attr
        asl @
        asl @
        asl @
        asl @
        sta view_page
        rts

; ---------------------------------------------------------------- all cells of the last picture on this view become dirty
hide_old
        ldx #15
        lda #255
ho1     sta dirty_first,x
        dex
        bpl ho1
        lda #0
        ldx #15
ho2     sta dirty_end,x
        dex
        bpl ho2
        lda dlist
        sta ptr1
        lda dlist+1
        sta ptr1+1
        ldy #0
ho3     lda (ptr1),y
        beq ho9
        and #15
        tax
        iny
        lda (ptr1),y
        sta n0                          ; first column
        cmp dirty_first,x
        bcs *+5
        sta dirty_first,x
        clc
        iny
        adc (ptr1),y
        iny
        sty n1
        cmp dirty_end,x
        bcc *+5
        sta dirty_end,x
        tay
        lda row_attr_low,x
        sta ptr2
        lda row_attr_high,x
        ora view_attr
        sta ptr2+1
        lda #CELL_DIRTY
ho4     dey
        sta (ptr2),y
        cpy n0
        bne ho4
        ldy n1
        cpy #252
        bcc ho3
        tya                             ; go on in the list
        clc
        adc ptr1
        sta ptr1
        bcc *+4
        inc ptr1+1
        ldy #0
        beq ho3
ho9     rts
dirty_first     :16 dta 255
dirty_end       :16 dta 0
row_attr_low    :16 dta <[#*32]
row_attr_high   :16 dta $F0+[#/8]

; what nobody has drawn over by now is cleaned: open sky
sweep   ldx #15
sw1     lda dirty_first,x
        cmp dirty_end,x
        bcs sw5
        tay
        lda dirty_end,x
        sta n3                          ; behind the last cell
        lda row_attr_low,x
        sta ptr2
        lda row_attr_high,x
        ora view_attr
        sta ptr2+1
        lda view_page                   ; the lines of this third in this view
        beq *+4
        lda #2
        cpx #8
        adc #0
        stx n2
        tax
        lda sweep_low,x
        sta sw7+1
        lda sweep_high,x
        sta sw7+2
        sty n1
        ldy n3                          ; a dirty cell behind the last one ends the search
        lda (ptr2),y
        sta n4
        lda #CELL_DIRTY
        sta (ptr2),y
        ldy n1
        dey
sw4     lda #CELL_DIRTY
sw2     iny
        cmp (ptr2),y
        beq sw3
        iny
        cmp (ptr2),y
        beq sw3
        iny
        cmp (ptr2),y
        beq sw3
        iny
        cmp (ptr2),y
        bne sw2
sw3     cpy n3
        bne sw6
        lda n4
        sta (ptr2),y
        ldx n2
sw5     dex
        bpl sw1
        rts
sw6     lda #CELL_SKY
        sta (ptr2),y
        tya
        ora ptr2
        tax
        lda #0
sw7     jmp sweep_0
        .rept 4,#,[[#/2]*$20]+[[#&1]*8]+$C0
sweep_:1
        .rept 8,#,:2
        sta :2*$100+#*$100,x
        .endr
        jmp sw4
        .endr
sweep_low       dta <sweep_0,<sweep_1,<sweep_2,<sweep_3
sweep_high      dta >sweep_0,>sweep_1,>sweep_2,>sweep_3

; clear the 8 lines of cell Y in row X (column 0..31)
clear_cell
        tya
        ora row_attr_low,x
        tay
        lda view_page
        bne cc2
        cpx #8
        lda #0
        bcs cc1
        .rept 8,#
        sta $C000+#*$100,y
        .endr
        rts
cc1
        .rept 8,#
        sta $C800+#*$100,y
        .endr
        rts
cc2     cpx #8
        lda #0
        bcs cc3
        .rept 8,#
        sta $E000+#*$100,y
        .endr
        rts
cc3
        .rept 8,#
        sta $E800+#*$100,y
        .endr
        rts

hide_cross                              ; the marks of the crosshair do not stay when it is switched off
        lda #CELL_DIRTY
        ldx view_attr
        bne hc1
        sta $F000+7*32+16
        sta $F000+8*32+15
        sta $F000+8*32+16
        jmp hc2
hc1     sta $F200+7*32+16
        sta $F200+8*32+15
        sta $F200+8*32+16
hc2     lda #15
        cmp dirty_first+8
        bcs *+5
        sta dirty_first+8
        lda #16
        cmp dirty_first+7
        bcs *+5
        sta dirty_first+7
        lda #17
        cmp dirty_end+7
        bcc *+5
        sta dirty_end+7
        cmp dirty_end+8
        bcc *+5
        sta dirty_end+8
        rts

; ---------------------------------------------------------------- stars. List per view: 128 low bytes, 128 high bytes
erase_stars
        ldx bufno
        lda starCnt,x
        beq es9
        pha
        lda #0
        sta starCnt,x
        tay
        pla
        cpx #0
        bne es2
        tax
es1     lda STARLST-1,x
        sta ptr1
        lda STARLST+127,x
        sta ptr1+1
        tya
        sta (ptr1),y
        dex
        bne es1
es9     rts
es2     tax
es3     lda STARLST+$FF,x
        sta ptr1
        lda STARLST+$17F,x
        sta ptr1+1
        tya
        sta (ptr1),y
        dex
        bne es3
        rts

; note the pixel byte at ptr1 + Y = 0
note_star
        ldx bufno
        beq ns1
        ldx starCnt+1
        bmi ns9
        inc starCnt+1
        lda ptr1
        sta STARLST+$100,x
        lda ptr1+1
        sta STARLST+$180,x
ns9     rts
ns1     ldx starCnt
        bmi ns9
        inc starCnt
        lda ptr1
        sta STARLST,x
        lda ptr1+1
        sta STARLST+$80,x
        rts

draw_stars
        lda starGroups
        sta n0
        ldy #0
        sty n1                          ; group
        sty n2                          ; star
ds1     lda #STARSPG
        sta n3
        ldx n1
        lda STARS+1,x
        sta n4
        lda STARS+3,x
        sta n5
ds2     ldx n2
        lda STAROFS,x
        clc
        adc n5
        and #127
        sta dot_line
        lda STAROFS+1,x
        clc
        adc n4
        sta n6                          ; x
        inx
        inx
        stx n2
        ldx dot_line
        lsr @
        lsr @
        lsr @
        ora YLO,x
        sta ptr1
        sta ptr2
        lda line_attr_high,x
        ora view_attr
        sta ptr2+1
        ldy #0
        lda (ptr2),y
        cmp #CELL_SKY
        bne ds3
        lda YHI,x
        ora view_page
        sta ptr1+1
        lda (ptr1),y
        bne ds3
        lda n6
        and #7
        tax
        lda BITS,x
        sta (ptr1),y
        ldx bufno                       ; (as in note_star)
        beq ds4
        ldx starCnt+1
        bmi ds3
        inc starCnt+1
        lda ptr1
        sta STARLST+$100,x
        lda ptr1+1
        sta STARLST+$180,x
        dec n3
        bne ds2
        beq ds5
ds4     ldx starCnt
        bmi ds3
        inc starCnt
        lda ptr1
        sta STARLST,x
        lda ptr1+1
        sta STARLST+$80,x
ds3     dec n3
        jne ds2
ds5     lda n1
        clc
        adc #4
        sta n1
        dec n0
        jne ds1
        rts
line_attr_high  :64 dta $F0
                :64 dta $F1

; ---------------------------------------------------------------- one dot at dot_line, A = x. On open sky it is noted in the
; list of the stars. Over an object it sets the pixel and notes the cell, or it is left out (dot_over)
plot    tax
        and #7
        tay
        lda BITS,y
        sta dot_bits
        txa
        lsr @
        lsr @
        lsr @
        sta dot_col
plot_mask
        ldx dot_line
        lda YLO,x
        ora dot_col
        sta ptr1
        sta ptr2
        lda YHI,x
        ora view_page
        sta ptr1+1
        lda line_attr_high,x
        ora view_attr
        sta ptr2+1
        ldy #0
        lda (ptr2),y
        cmp #CELL_SKY
        beq pl_sky
        cmp #CELL_DIRTY
        bne pl_over
        txa                             ; an old picture that was hidden: clean the cell first
        lsr @
        lsr @
        lsr @
        tax
        lda #CELL_SKY
        sta (ptr2),y
        ldy dot_col
        jsr clear_cell
        ldy #0
pl_sky  lda (ptr1),y
        bne pl_over
        lda dot_bits
        sta (ptr1),y
        jmp note_star
pl_over lda dot_over
        bne pl9
        lda (ptr1),y
        ora dot_bits
        sta (ptr1),y
        lda plotNote
        bne pl9
        lda dot_line
        lsr @
        lsr @
        lsr @
        tax
        ldy dot_col
; one cell for hide_old: row X, column Y
note_cell
        lda dlist
        sta ptr3
        lda dlist+1
        sta ptr3+1
        tya
        ldy #1
        sta (ptr3),y
        dey
        txa
        ora #$C0
        sta (ptr3),y
        ldy #2
        lda #1
        sta (ptr3),y
        lda #3
; the list grew by A bytes
list_grows
        clc
        adc dlist
        sta dlist
        bcc *+5
        inc dlist+1
pl9     rts

; ---------------------------------------------------------------- crosshair: four marks round the middle of the view.
; Over an object they get a black edge
CROSS_ROW = 8
crosshair
        lda view_page
        jne ch2
        .rept 2,#
      .if #=1
ch2
      .endif
        ldx #0                          ; upper mark: row 7, column 16, lines 0-2
        lda $F000+#*$200+7*32+16
        cmp #CELL_SKY
        beq *+4
        ldx #$40
        stx n0
        .rept 3,#,:1
        lda $C000+:2*$2000+#*$100+7*32+16
        ora n0
        eor n0
        ora #$80
        sta $C000+:2*$2000+#*$100+7*32+16
        .endr
        ldx #0                          ; right and lower mark: row 8, column 16
        lda $F000+#*$200+8*32+16
        cmp #CELL_SKY
        beq *+4
        ldx #$40
        stx n0
        .rept 3,#,:1
        lda $C800+:2*$2000+[#+5]*$100+16
        ora n0
        eor n0
        ora #$80
        sta $C800+:2*$2000+[#+5]*$100+16
        .endr
        lda n0
        beq *+10
        lda $C900+#*$2000+16
        and #$F0
        sta $C900+#*$2000+16
        lda $C800+#*$2000+16
        ora #$0F
        sta $C800+#*$2000+16
        lda $F000+#*$200+8*32+15        ; left mark
        cmp #CELL_SKY
        beq *+10
        lda $C900+#*$2000+15
        and #$0F
        sta $C900+#*$2000+15
        lda $C800+#*$2000+15
        ora #$F0
        sta $C800+#*$2000+15
        rts
        .endr

; ---------------------------------------------------------------- brackets round the target: brkPos = y, x, brkSize = half size.
; Three dots per corner, corners off the view are left out
brackets
        lda #0
        sta dot_over
        lda brkPos+1
        sec
        sbc brkSize
        bcc br1
        sta n0                          ; x of two corners
        lda #1
        jsr br_pair
br1     lda brkPos+1
        clc
        adc brkSize
        bcs br9
        sta n0
        lda #255
br_pair sta n1                          ; way to the middle in x
        lda brkPos
        sec
        sbc brkSize
        bcc br2
        ldx #1
        jsr br_corner
br2     lda brkPos
        clc
        adc brkSize
        bcs br9
        cmp #VLINES
        bcs br9
        ldx #255
br_corner
        cmp #VLINES
        bcs br9
        sta n2
        stx n3
        sta dot_line
        lda n0
        jsr plot
        lda n2
        clc
        adc n3
        clc
        adc n3
        sta dot_line
        bmi br3
        lda n0
        jsr plot
br3     lda n2
        sta dot_line
        lda n1
        asl @
        clc
        adc n0
        jmp plot
br9     rts

; ---------------------------------------------------------------- cells drawn in advance (laser bolts): A, X -> number, then
; address (2) and 8 bytes each. On open sky the cell is taken over, on an object the pixels are added
draw_cells
        sta ptr4+1
        stx ptr4
        ldy #0
        lda (ptr4),y
        sta n0
        inc ptr4
        bne dc1
        inc ptr4+1
dc1     ldy #1                          ; address as the Spectrum has it: $C000 + third, line, row, column
        lda (ptr4),y
        and #$1F
        ora #$C0
        ora view_page
        sta ptr1+1
        and #8
        sta n1
        dey
        lda (ptr4),y
        sta ptr1
        sta ptr2
        lsr @
        lsr @
        lsr @
        lsr @
        lsr @
        ora n1
        tax
        lda ptr1
        and #31
        tay
        jsr note_cell
        lda n1
        lsr @
        lsr @
        lsr @
        ora #$F0
        ora view_attr
        sta ptr2+1
        ldy #0
        lda (ptr2),y
        tax
        lda #CELL_SHIP
        sta (ptr2),y
        lda ptr4
        clc
        adc #2
        sta ptr4
        bcc *+4
        inc ptr4+1
        cpx #CELL_DIRTY
        bne dc3
        lda ptr1+1                      ; an old picture: overwrite it
        sta ptr3+1
        lda ptr1
        sta ptr3
        ldx #8
        tya
dc2     sta (ptr3),y
        inc ptr3+1
        dex
        bne dc2
dc3     ldx #0
dc4     txa
        tay
        lda (ptr4),y
        ldy #0
        ora (ptr1),y
        sta (ptr1),y
        inc ptr1+1
        inx
        cpx #8
        bne dc4
        lda ptr4
        clc
        adc #8
        sta ptr4
        bcc *+4
        inc ptr4+1
        dec n0
        bne dc1
        rts

; ---------------------------------------------------------------- dust flying by. A grain keeps its direction a, b and comes
; nearer; its place is the direction times a magnification that only depends on the depth.
; Grains: depth, depth at which it leaves the view, a, b
draw_dust
        lda #255
        sta dot_over
        lda rateX                       ; in a turn everything seems to come from that side
        sta n0
        lda rateX+1
        .rept 3
        asl n0
        rol @
        .endr
        sta n4                          ; drift x
        lda rateY
        sta n0
        lda rateY+1
        .rept 3
        asl n0
        rol @
        .endr
        eor #$FF
        clc
        adc #1
        sta n5                          ; drift y
        lda ownStep                     ; way of this picture
        sta n0
        lda ownStep+1
        lsr @
        ror n0
        lsr @
        ror n0
        lsr n0
        inc n0
        lda n0
        sta n6                          ; step
        lda #NDUST
        ldx frameTicks                  ; fewer of them when there is much to draw
        cpx #6
        bcc *+4
        lda #NDUST/2
        sta n7
        ldx #0
dd1     stx n8
        lda DUST,x
        sec
        sbc n6
        bcc new_grain
        cmp DUST+1,x
        bcc new_grain
        sta DUST,x
        jsr dust_dot
        lda dustNow                     ; streaks when we are fast: the place it comes from, too
        beq dd2
        lda n6
        lsr @
        ldx n8
        clc
        adc DUST,x
        bmi dd2
        jsr dust_dot
dd2     lda n8
        clc
        adc #4
        tax
        dec n7
        bne dd1
        rts
new_grain
        jsr rnd
        sta n9
        and #31
        clc
        adc #90
        ldx n8
        sta DUST,x
        lda n9                          ; direction, not too close to the middle
        ror @
        ror @
        cmp #$80
        ror @
        ora #5
        sta DUST+2,x
        jsr rnd
        ldx n8
        cmp #$80
        ror @
        cmp #$80
        ror @
        sta DUST+3,x
        bpl *+7
        eor #$FF
        clc
        adc #1
        ora #192
        tay
        lda DUSTK,y
        sta n9
        lda DUST+2,x
        bpl *+7
        eor #$FF
        clc
        adc #1
        ora #128
        tay
        lda DUSTK,y
        cmp n9
        bcs *+4
        lda n9
        sta DUST+1,x
        jmp dd2
; grain n8, A = depth
dust_dot
        tay
        lda DUSTK,y
        sta dust_k
        ldx n8
        lda DUST+3,x
        sta dust_b
        lda DUST+2,x
        sta dust_a
        lda dust_b
        clc
        adc dust_k
        tax
        lda dust_b
        sec
        sbc dust_k
        tay
        sec
        lda DUSTSQ,x
        sbc DUSTSQ,y
        clc
        adc n5
        clc
        adc #VLINES/2
        bmi dd9
        sta dot_line
        lda dust_a
        clc
        adc dust_k
        tax
        lda dust_a
        sec
        sbc dust_k
        tay
        sec
        lda DUSTSQ,x
        sbc DUSTSQ,y
        clc
        adc n4
        clc
        adc #128
        sta dust_a
        and #7
        tax
        lda BITS,x
        ldy dust_k                      ; near ones are two pixels wide
        cpy #24
        bcc dd3
        cpx #7
        beq dd3
        lsr @
        ora BITS,x
dd3     sta dot_bits
        lda dust_a
        lsr @
        lsr @
        lsr @
        sta dot_col
        jmp plot_mask
dd9     rts
