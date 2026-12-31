; ============================================================================
;  Hyperspace, and the corridor of a station: 50 pictures per second (bank ART)
;  The view becomes 32x16 characters whose letters are the dither tiles (16 densities x 8 directions).
;  Every cell has a depth and a direction; all movement comes from the table depth -> density
; ============================================================================
TUNNEL_FONT   = $E000
TUNNEL_SCREEN = $E400
glow_table    = $BE00                   ; density * 8 for every depth, for this picture
tn_time  = n0
tn_speed = n2
tn_left  = n3
tn_fade  = n4
tn_mode  = n5

whirl   lda #2
        bne tn1
corridor                                ; A = 0: out, 1: in
tn1     sta tn_mode
        jsr wait_frame                  ; both views black, then the letters
        jsr clear_views
        ldx #0
tn2     .rept 4,#
        lda tunnel_letters+#*$100,x
        sta TUNNEL_FONT+#*$100,x
        .endr
        inx
        bne tn2
        jsr wait_frame
        lda #<tunnel_list
        sta show_list+1
        lda #>tunnel_list
        sta show_list_high+1
        lda #>TUNNEL_FONT
        sta CHBASE
        lda #0
        sta tn_time
        sta tn_time+1
        sta tn_fade
        ldx tn_mode
        lda tn_pictures,x
        sta tn_left
        lda tn_first_speed,x
        sta tn_speed
tn3     lda tn_time
        clc
        adc tn_speed
        sta tn_time
        bcc *+4
        inc tn_time+1
        ldx tn_mode
        lda ticks
        and #1
        bne tn4
        lda tn_speed
        clc
        adc tn_gain,x
        sta tn_speed
tn4     jsr make_glow
        jsr wait_frame
        ldx tn_mode
        cpx #2
        bne tn6
        ldy #0
tn5     .rept 2,#
        ldx whirl_depth+#*$100,y
        lda glow_table,x
        ora whirl_way+#*$100,y
        sta TUNNEL_SCREEN+#*$100,y
        .endr
        iny
        bne tn5
        beq tn8
tn6     ldy #0
tn7     .rept 2,#
        ldx corridor_depth+#*$100,y
        lda glow_table,x
        ora corridor_way+#*$100,y
        sta TUNNEL_SCREEN+#*$100,y
        .endr
        iny
        bne tn7
tn8     inc tn_fade
        dec tn_left
        bne tn3
        jsr wait_frame                  ; ---- leave everything as the space scenes expect it
        ldx #15
        lda #0
        ldx shown_view
        lda display_list_low,x
        sta show_list+1
        lda display_list_high,x
        sta show_list_high+1
        jsr wait_frame
        jsr x_clear_radar
        jmp clear_views
tn_pictures     dta 110,130,150
tn_first_speed  dta 40,230,60
tn_gain         dta 3,<[0-2],1

; glow_table: pattern of the wall, moved by the time; darker in the depth; it fades in and out
make_glow
        lda tn_fade
        cmp tn_left
        bcc *+4
        lda tn_left
        lsr @
        cmp #15
        bcc *+4
        lda #15
        sta n6                          ; brightest density now
        ldx tn_mode
        lda pattern_low,x
        sta ptr1
        lda pattern_high,x
        sta ptr1+1
        ldx #0
        lda tn_time+1                   ; whole steps of the way
        sta n7
        lda tn_time
        .rept 3
        asl @
        rol n7
        .endr
mg1     txa                             ; X = depth, 0 = far away
        clc
        eor #$FF
        adc n7
        and #63
        tay
        lda (ptr1),y
        sec
        sbc far_dark,x
        bcs *+4
        lda #0
        cmp n6
        bcc *+4
        lda n6
        asl @
        asl @
        asl @
        sta glow_table,x
        inx
        cpx #128
        bne mg1
        rts
pattern_low     dta <corridor_pattern,<corridor_pattern,<whirl_pattern
pattern_high    dta >corridor_pattern,>corridor_pattern,>whirl_pattern
        icl 'gen/tunnel_tables.asm'

; both views and what is in their cells, lists, polygon buffer
clear_views
        ldx #0
        txa
cv1     .rept 16,#
        sta $C000+#*$100,x
        sta $E000+#*$100,x
        .endr
        inx
        bne cv1
        lda #CELL_SKY
cv2     .rept 4,#
        sta $F000+#*$100,x
        .endr
        inx
        bne cv2
        lda #0
        sta DLIST
        sta DLIST+512
        sta starCnt
        sta starCnt+1
        ldx #127
cv3     .rept 17,#
        sta POLYBUF+#*$100,x
        .endr
        dex
        bpl cv3
        rts
