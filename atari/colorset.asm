; ============================================================================
;  Colour for the lower 64 lines, part 2 (bank HUD): what drawCockpit, drawLogo and the text pages switch
; ============================================================================
; no colours: wait until the beam is below the cockpit (the interrupt has switched the players off there)
panelPlain
        lda VCOUNT
        cmp #END_VCOUNT+2
        bcc panelPlain
        cmp #123                        ; (the vertical blank must not come in between)
        bcs panelPlain
        lda #$40
        sta NMIEN
        lda #0                          ; ---- and none on the planet
        sta planet_next
        sta GRACTL
        lda #$21
        sta DMACTL
        lda #>PM_MEMORY
        sta PMBASE
        lda #VIEW_LUMINANCE
        sta view_luminance
        sta COLPF1
        lda #0
        sta planet_wanted
        sta planet_other
        jsr no_view_interrupts
        lda #64+4*24
        sta HPOSP3
        lda #64                         ; missiles in columns 0-3 and 23-26 (the title moves them)
        sta HPOSM0
        lda #64+4*2
        sta HPOSM0+1
        lda #64+4*23
        sta HPOSM0+2
        lda #64+4*25
        sta HPOSM0+3
        rts

; display list interrupts in the view: none in both of them
no_view_interrupts
        ldx #2
        lda #0
        jsr view_interrupts
        ldx #2
        lda #$20
        bne view_interrupts
; the ones this planet needs, in the view being drawn
planet_interrupts
        ldx planet_wanted
        dex
        lda view_page
; X = 0 beside the station, 1 star map, 2 none; A = 0: view A, $20: view B
view_interrupts
        tay
        lda #<[view_list_a+3+3]         ; line 1
        sta ptr1
        lda #>[view_list_a+3+3]
        sta ptr1+1
        tya
        beq vi0
        lda #<[view_list_b+3+3]
        sta ptr1
        lda #>[view_list_b+3+3]
        sta ptr1+1
vi0     lda steps_low,x
        sta ptr2
        lda steps_high,x
        sta ptr2+1
        ldy #0
vi1     lda (ptr2),y                    ; $4F or $CF
        ldx #0
        sta (ptr1,x)
        lda ptr1
        clc
        adc #6
        sta ptr1
        bcc *+4
        inc ptr1+1
        iny
        cpy #63
        bne vi1
        rts
steps_low       dta <planet_steps_0,<planet_steps_1,<planet_steps_2
steps_high      dta >planet_steps_0,>planet_steps_1,>planet_steps_2
        icl 'gen/planet_steps.asm'

; there is a new planet beside the station or in the star map: the next picture colours it
planetColors
        ldx #1
        lda page
        cmp #PG_MAP
        bne *+3
        inx
        stx planet_wanted
        rts

; the picture with the new planet is complete, but not on the screen yet: make the players from it.
; They go into the set of shapes that is not in use; both change at the same time (kernel.asm)
planetShapes
        lda planet_wanted
        bne ps_new
        ldx planet_other                ; only the interrupts are missing in this view
        dex
        sta planet_other
        lda view_page
        jmp view_interrupts
ps_new  sta planet_other                ; (the other view: with its next picture)
        jsr planet_interrupts
        lda planet_next
        bne ps1
        lda #$40                        ; ---- the first time: interrupts for this screen
        sta NMIEN
        lda #<docked_colors
        sta color_interrupt+1
        lda #>docked_colors
        sta color_interrupt+2
        ldx #95                         ; the cockpit has gone from the first set
        lda #0
ps0     .rept 4,#
        sta PM_MEMORY+$400+#*$100+160,x
        .endr
        dex
        bpl ps0
        lda #$C0
        sta NMIEN
ps1     lda planet_memory
        eor #>[PM_MEMORY^PM_MEMORY_2]
        sta planet_memory
        ldx planetPal                   ; ---- colours
        lda planet_first,x
        sta planet_color_1
        lda planet_second,x
        sta planet_color_2
        lda planet_limit_2,x
        sta n0
        lda planet_limit_3,x
        sta n1
        lda planet_mix,x                ; players for dark, middle and light: 2 bits each
        sta n2
        lda planet_wanted               ; ---- place
        cmp #2
        beq ps2
        jsr classify_0
        lda #<ask_0
        ldx #>ask_0
        ldy #44                         ; pairs of lines
        jmp ps3
ps2     jsr classify_1
        lda #<ask_1
        ldx #>ask_1
        ldy #46
ps3     sta ptr1
        stx ptr1+1
        sty n3
        lda planet_memory               ; ---- where the shapes go: player 0..3
        clc
        adc #4
        sta shape_0+2
        sta clear_0+2
        adc #1
        sta shape_1+2
        sta clear_1+2
        adc #1
        sta shape_2+2
        sta clear_2+2
        adc #1
        sta shape_3+2
        sta clear_3+2
        ldx #127
        lda #0
clear_0 sta PM_MEMORY+$400+32,x
clear_1 sta PM_MEMORY+$500+32,x
clear_2 sta PM_MEMORY+$600+32,x
clear_3 sta PM_MEMORY+$700+32,x
        dex
        bpl clear_0
        inx
        stx n4                          ; line of the disc
ps4     ldy #0                          ; ---- 2 lines: 8 bits of the left pair, 8 of the right one
ps5     lda (ptr1),y
        tax
        lda cell_player_1,x
        asl @
        rol n5
        lda cell_player_2,x
        asl @
        rol n6
        iny
        cpy #8
        bne ps5
ps6     lda (ptr1),y
        tax
        lda cell_player_1,x
        asl @
        rol n7
        lda cell_player_2,x
        asl @
        rol n8
        iny
        cpy #16
        bne ps6
        jsr shape_line
        jsr shape_line
        lda ptr1
        clc
        adc #16
        sta ptr1
        bcc *+4
        inc ptr1+1
        dec n3
        bne ps4
        lda planet_wanted
        sta planet_next
        lda #0
        sta planet_wanted
        rts

shape_line                              ; the bits that lie on the disc in this line
        ldy n4
        ldx planet_wanted
        cpx #2
        beq shape_map
        lda mask_right_0,y
        sta n9
        lda mask_left_0,y
        ldx #32                         ; first line of the disc in the player
        bne shape_mask
shape_map     lda mask_right_1,y
        sta n9
        lda mask_left_1,y
        ldx #32+18
shape_mask     pha
        txa
        clc
        adc n4
        tax
        pla
        pha
        and n5
shape_0 sta PM_MEMORY+$400,x
        pla
        and n6
shape_1 sta PM_MEMORY+$500,x
        lda n9
        and n7
shape_2 sta PM_MEMORY+$600,x
        lda n9
        and n8
shape_3 sta PM_MEMORY+$700,x
        inc n4
        rts

; every full cell of the disc: count its pixels, dark - middle - light, players of this colour (bit 7)
        .macro CLASSIFY
        ldx #0
cy1     lda cell_low_:1,x
        sta ptr2
        lda cell_high_:1,x
        ora view_page
        sta ptr2+1
        lda #0
        sta n3
        .rept 8
        ldy #0
        lda (ptr2),y
        tay
        lda lit_pixels,y
        clc
        adc n3
        sta n3
        inc ptr2+1
        .endr
        cmp n0                          ; below the first limit: dark = bits 0-1
        lda n2
        bcc cy2
        lsr @
        lsr @
        ldy n3
        cpy n1
        bcc cy2                         ; middle = bits 2-3
        lsr @
        lsr @                           ; light = bits 4-5
cy2     lsr @
        ror cell_player_1,x
        lsr @
        ror cell_player_2,x
        inx
        cpx planet_cells_:1
        beq *+5
        jmp cy1
        rts
        .endm
        .proc classify_0
        CLASSIFY 0
        .endp
        .proc classify_1
        CLASSIFY 1
        .endp
; ocean, lava, violet, jungle, gold, rose, ice, acid, teal. Both players together: the hues are ORed. No player: white
planet_first    dta $80,$20,$70,$90,$20,$20,$70,$B0,$90
planet_second   dta $90,$D0,$40,$C0,$E0,$40,$90,$E0,$A0
planet_mix      dta %001001,%101101,%001001,%111001,%001001,%001001,%001001,%001001,%001001    ; light, middle, dark
        icl 'gen/planet_tables.asm'
cell_player_1   :128 dta 0
cell_player_2   :128 dta 0

; X = 0: cockpit, 1: title
panelColors
        txa
        pha
        jsr panelPlain
        pla
        tax
        lda color_handler_low,x
        sta color_interrupt+1
        lda color_handler_high,x
        sta color_interrupt+2
        lda position_1,x
        sta HPOSP1
        lda position_2,x
        sta HPOSP2
        lda #64                         ; (the cockpit moves player 0 while it is drawn)
        sta HPOSP0
        lda shapes_low,x
        sta ptr1
        lda shapes_high,x
        sta ptr1+1
        lda interrupt_lines,x
        sta n0
        txa
        asl @
        sta n1                          ; the title: two lines before a new band
        lda #<[PM_MEMORY+$300+COLOR_LINE]
        sta ptr2
        lda #>[PM_MEMORY+$300]
        sta ptr2+1
        ldx #5                          ; missiles, player 0..3
pc1     ldy #63
pc2     lda (ptr1),y
        sta (ptr2),y
        dey
        bpl pc2
        lda ptr1
        clc
        adc #64
        sta ptr1
        bcc *+4
        inc ptr1+1
        inc ptr2+1
        dex
        bne pc1
        lda #<cockpit_list              ; ---- on which lines the interrupt comes
        sta ptr2
        lda #>cockpit_list
        sta ptr2+1
        ldx #0
pc3     inx                             ; number of the next line
        txa
        clc
        adc n1
        and n0
        cmp #1                          ; carry clear: a multiple of 8 or, for the title, of 4
        lda #$4F
        bcs *+4
        lda #$CF
        ldy #0
        sta (ptr2),y
        cpx #2                          ; the title: only the first one, it stays for the whole logo
        bne *+10
        lda n1
        beq *+6
        lda #$FF
        sta n0
        lda ptr2
        clc
        adc #3
        sta ptr2
        cpx #62                         ; (never on the last two: the blank line below has its own)
        bne pc3
pc4     lda VCOUNT                      ; start below the cockpit, too
        cmp #END_VCOUNT+2
        bcc pc4
        lda #$C0
        sta NMIEN
        rts
color_handler_low       dta <cockpit_colors,<title_colors
color_handler_high      dta >cockpit_colors,>title_colors
position_1              dta 64+4*9,64+4*8
position_2              dta 64+4*17,64+4*16
shapes_low              dta <shapes_hud,<shapes_title
shapes_high             dta >shapes_hud,>shapes_title
interrupt_lines         dta 7,3
shapes_hud              ins 'gen/pm_hud.bin'
shapes_title            ins 'gen/pm_title.bin'
