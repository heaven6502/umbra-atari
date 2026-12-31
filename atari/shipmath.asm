; ============================================================================
;  Ship maths by hand (bank SHIP): the parts of ship.asm that run for every vertex or face. Same numbers as the Z80 code.
;  FTAB is one page: patterns of the faces, WZ, WY, WX of the vertices (64 bytes each)
; ============================================================================

; ---------------------------------------------------------------- axR, axU, axN = one coordinate of the three axes * C / 2
        .macro scale_axis               ; component, result, sign
        lda :1
        clc
        adc rC
        tax
        lda :1
        sec
        sbc rC
        tay
        sec
        .if :3>0
        lda SQLO,x
        sbc SQLO,y
        sta :2
        lda SQHI,x
        sbc SQHI,y
        .else
        lda SQLO,y
        sbc SQLO,x
        sta :2
        lda SQHI,y
        sbc SQHI,x
        .endif
        sta :2+1
        .endm
scaleX  scale_axis cRx,axR,1
        scale_axis cUx,axU,1
        scale_axis cNx,axN,1
        rts
scaleY  scale_axis cRy,axR,0            ; (y grows downwards)
        scale_axis cUy,axU,0
        scale_axis cNy,axN,0
        rts
scaleZ  scale_axis cRz,axR,1
        scale_axis cUz,axU,1
        scale_axis cNz,axN,1
        rts

; ---------------------------------------------------------------- smallest and largest (D, E) of nbox bytes at HL (in FTAB)
minmax  ldx rL
        ldy nbox
        lda FTAB,x
        sta rD
        sta rE
mm1     lda FTAB,x
        cmp rD
        bcs *+4
        sta rD
        cmp rE
        bcc *+4
        sta rE
        inx
        dey
        bne mm1
        rts

; ---------------------------------------------------------------- x' = x * 192/(192+z), the same for y. The factor comes as
; (f-1)*128 from a table
        .macro one_coordinate           ; its table, the centre
        lda :1,x
        sec
        sbc :2
        sta n2
        clc
        adc n1
        tay
        lda n2
        sec
        sbc n1
        tax
        sec
        lda SQLO,y
        sbc SQLO,x
        sta n3
        lda SQHI,y
        sbc SQHI,x
        asl n3
        rol @
        asl n3
        rol @
        asl n3                          ; round
        adc n2
        clc
        adc :2
        cmp #127                        ; one pixel more, and the edge would reach the tables behind the buffer
        bcc *+4
        lda #126
        ldx n0
        sta :1,x
        .endm
perspective
        ldx nverts
        dex
pe1     ldy WZ,x
        lda PERSPT,y
        beq pe2
        sta n1
        stx n0
        one_coordinate WX,centreX
        one_coordinate WY,centreY
pe2     dex
        jpl pe1
        rts

; ---------------------------------------------------------------- faces: visible? how bright?
; HL -> records: type (0 = end, 1 = plate, 2 = face of a body), corners a, b, c, three entries of the light table, page of the
; material (0 = engine glow), number of the face; plates go on with material and number of the other side
        .macro light_sum
        lda (rL),y
        iny
        tax
        lda FTAB,x
        sta n0
        lda (rL),y
        iny
        tax
        lda FTAB,x
        clc
        adc n0
        sta n0
        lda (rL),y
        iny
        tax
        lda FTAB,x
        clc
        adc n0
        .endm
faces   lda #0
        sta ptr1
fa_next ldy #0
        lda (rL),y
        bne *+3
        rts
        sta n9                          ; type
        iny
        lda (rL),y                      ; corner a
        tax
        lda FTAB,x
        sta n4
        lda FTAB-64,x
        sta n5
        iny
        lda (rL),y                      ; corner b
        tax
        lda FTAB,x
        sec
        sbc n4
        sta rB
        lda FTAB-64,x
        sec
        sbc n5
        sta rE
        iny
        lda (rL),y                      ; corner c
        tax
        lda FTAB,x
        sec
        sbc n4
        sta rC
        lda FTAB-64,x
        sec
        sbc n5
        sta rD
        iny
        jsr winding
        sta n8                          ; how much of it we see
        bcc fa_hidden
        light_sum
        tax
        lda (rL),y
        iny
        cmp #0
        beq fa_glow
        sta ptr1+1
        sty n3
        txa
        tay
        lda (ptr1),y
        ldy n3
fa_put  sta n0
        lda (rL),y
        iny
        tax
        lda n0
        ora hitFlash
        sta FTAB,x
        dec n9
        bne fa_done
        iny                             ; the back of the plate is hidden
        lda (rL),y
        iny
        tax
        lda #0
        sta FTAB,x
        dex
fa_thin lda n8                          ; a plate seen from its edge: a clear line instead of a few dots
        clc
        adc #THIN
        cmp #2*THIN+1
        bcs fa_done
        lda #255
        sta FTAB,x
fa_done tya
        clc
        adc rL
        sta rL
        jcc fa_next
        inc rH
        jmp fa_next
fa_glow lda engine
        jmp fa_put
fa_hidden
        dec n9
        beq fa_back
        iny
        iny
        iny
        iny
        lda (rL),y
        iny
        tax
        lda #0
        sta FTAB,x
        beq fa_done
fa_back light_sum                       ; the other side of a plate: light from the opposite direction
        eor #$FF
        clc
        adc #1
        sta n7
        iny
        lda (rL),y
        iny
        tax
        lda #0
        sta FTAB,x
        lda (rL),y
        iny
        sta ptr1+1
        lda (rL),y
        iny
        tax
        sty n3
        ldy n7
        lda (ptr1),y
        ldy n3
        sta FTAB,x
        jmp fa_thin
