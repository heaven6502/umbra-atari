; ============================================================================
;  Everything thin or small that lies over the scene: dots, dust, crosshair,
;  target brackets, laser bolts. The back buffer must be paged in.
; ============================================================================

; ---------------------------------------------------------------- one dot
; E = line 0..127, A = x. On open sky the dot is noted in the star list. Over an object or a
; planet it sets the pixel and notes the cell for hideOld, or it is left out: .over = 0 or
; #C9 (RET), set by the caller.                                             ~230 T
plot:   ld c,a
        rrca
        rrca
        rrca
        and 31
        ld b,a
        ld a,c
        and 7
        ld l,a
        ld h,high BITS
        ld c,(hl)
; E = line, B = column, C = pixels
.mask:  ld h,high YLO
        ld l,e
        ld a,(hl)
        add a,b
        inc h
        ld d,(hl)               ; page of the pixel line
        inc h
        ld h,(hl)
        ld l,a
        ld a,(hl)
        cp SKY
        jr z,.sky
        cp DIRTY
        jr nz,.over
.dirty: ld b,d
        call cleanCell
.sky:   ld h,d
        ld a,(hl)
        or a
        jr nz,.over             ; a star, or the bright edge of a planet: not open sky
        ld (hl),c
        ex de,hl
        ld hl,(dotPtr)
        dec hl
        ld (hl),d
        dec hl
        ld (hl),e
        ld (dotPtr),hl
        ret
.night: ex de,hl                ; the night side of a planet is as black as the sky, but a star
        push hl                 ; must not shine through it: it has to be drawn again
        call noteCell
        pop hl
        ex de,hl
        jr .dirty
.over:  nop
        or a
        jr z,.night
        ld h,d
        ld a,(hl)
        or c
        ld (hl),a
.note:  nop                     ; or RET: these marks stay where they are
        ex de,hl
        ld a,d
        rrca
        rrca
        rrca
        and 3
        or ATTRHI
        ld d,a
; one cell for hideOld, DE -> its colours
noteCell:
        ld hl,(dlist)
        ld (hl),d
        inc hl
        ld (hl),e
        inc hl
        ld (hl),1
        inc hl
        ld (dlist),hl
        ret

; ---------------------------------------------------------------- crosshair
; Three cells around the middle of the view. On open sky the marks simply stay there (a
; star may take a pixel with it, so they are repeated). Over a planet the cell becomes flat
; with white marks; on a ship or a cloud they take its colour and get dark edges.  ~500 T
CROW        EQU VROWS/2         ; the middle: row 8, between columns 15 and 16
CPIX        EQU SCR+((CROW&#18)<<8)+((CROW&7)<<5)+16
CPIX1       EQU SCR+(((CROW-1)&#18)<<8)+(((CROW-1)&7)<<5)+16
CATT        EQU #D800+CROW*32+16
crosshair:
        ld hl,CATT-32           ; upper mark
        call .cell
        ld hl,CPIX1
        jr z,.u1
        res 6,(hl)
        inc h
        res 6,(hl)
        inc h
        res 6,(hl)
        ld h,high CPIX1
.u1:    set 7,(hl)
        inc h
        set 7,(hl)
        inc h
        set 7,(hl)
        ld hl,CATT              ; right and lower mark
        call .cell
        ld hl,CPIX+#500
        jr z,.r1
        ld hl,CPIX+#100
        ld a,(hl)
        and #F0
        ld (hl),a
        ld hl,CPIX+#500
        res 6,(hl)
        inc h
        res 6,(hl)
        inc h
        res 6,(hl)
        ld h,high (CPIX+#500)
.r1:    set 7,(hl)
        inc h
        set 7,(hl)
        inc h
        set 7,(hl)
        ld hl,CPIX
        ld a,(hl)
        or #0F
        ld (hl),a
        ld hl,CATT-1            ; left mark
        call .cell
        ld hl,CPIX-1
        jr z,.l1
        inc h
        ld a,(hl)
        and #0F
        ld (hl),a
        dec h
.l1:    ld a,(hl)
        or #F0
        ld (hl),a
        ret
.cell:  ld a,(hl)               ; Z = open sky
        cp SKY
        ret z
        or a
        jr z,.clean             ; the night side of a planet is as black as the sky
        cp DIRTY
        jr z,.clean
        ld b,a
        call .page
        ld a,b
        and #38
        jr nz,.flat
        ld a,b                  ; on black the marks take the colour that is there
        and 7
        dec a
        ret nz
        ld a,#41                ; a blue cloud: at least a bright blue
        ld (de),a
        or a
        ret                     ; NZ
.flat:  or 7
        ld h,a
        ld a,b
        and #40
        or h
        ld (de),a
        ld h,c
        jr .wipe
.page:  ld d,h                  ; DE = attribute, C = page of the pixels
        ld e,l
        ld a,h
        add a,a
        add a,a
        add a,a
        and #18
        or high SCR
        ld c,a
        ret
.clean: call .page
        ld b,c
        jp cleanCell
.wipe:  xor a
        DUP 7
        ld (hl),a
        inc h
        EDUP
        ld (hl),a
        ret                     ; Z

; ---------------------------------------------------------------- brackets round the target
; D = x, E = y, C = half size. Three dots per corner, corners off the view are left out
brackets:
        xor a
        ld (plot.over),a
        ld a,d
        sub c
        jr c,.right
        ld b,a
        ld a,1
        call .pair
.right: ld a,d
        add a,c
        ret c
        ld b,a
        ld a,-1
.pair:  ld (.dx+1),a            ; B = x of two corners
        ld a,e
        sub c
        jr c,.low
        ld l,1
        call .corner
.low:   ld a,e
        add a,c
        cp VLINES
        ret nc
        ld l,-1
.corner:                        ; A = y, B = x, L = direction up/down
        push de
        push bc
        ld e,a
        ld d,b
        push de
        push hl
        ld a,b
        call plot
        pop hl
        pop de
        push de
        ld a,e
        add a,l
        add a,l
        ld e,a
        ld a,d
        call plot
        pop de
        ld a,(.dx+1)
        add a,a
        add a,d
        call plot
        pop bc
        pop de
.dx:    ld a,0
        ret

; ---------------------------------------------------------------- cells drawn in advance
; HL -> number, then address (2) and 8 bytes each; C = colour. On open sky the cell takes
; the colour, on an object only the pixels are added.
drawCells:
        ld b,(hl)
        inc hl
.cell:  ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push bc
        push de
        ld a,d
        rrca
        rrca
        rrca
        and 3
        or ATTRHI
        ld d,a
        push hl
        call noteCell
        pop hl
        ld a,(de)
        cp SKY
        jr nz,.other
        ld a,(litSet)
        rrca
        jr nc,.free             ; open sky
        pop af                  ; or something white: a look at the pixels
        push af
        ex de,hl
        push de
        ld d,a                  ; D = page of the first line
        ld e,c
        call litCell.white
        pop hl
        jr .add
.other: cp DIRTY
        jr z,.free
        or a
        jr z,.free
.add:   pop de
        DUP 8
        ld a,(de)
        or (hl)
        ld (de),a
        inc hl
        inc d
        EDUP
        pop bc
        djnz .cell
        ret
.free:  ld a,c
        ld (de),a
        pop de
        ld a,e
        DUP 8
        ldi
        ld e,a
        inc d
        EDUP
        pop bc
        dec b
        jp nz,.cell
        ret

; ---------------------------------------------------------------- dust flying by
; A grain keeps its direction a, b and comes nearer; its place is the direction times a
; magnification that only depends on the depth. In a turn the whole field drifts
; sideways. Grains: depth, depth at which it leaves the view, a, b
NDUST       EQU 7
drawDust:
        ld a,#C9
        ld (plot.over),a
        ld a,(dustNow)          ; streaks when we are fast
        ld (.streak+1),a
        ld hl,(rateX)           ; in a turn everything seems to come from that side
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,h
        ld (.driftX+1),a
        ld hl,(rateY)
        add hl,hl
        add hl,hl
        add hl,hl
        ld a,h
        neg
        ld (.driftY+1),a
        ld a,(ownStep)          ; way of this picture
        ld c,a
        ld a,(ownStep+1)
        rra
        rr c
        rra
        rr c
        srl c
        inc c
        ld a,c
        ld (.step+1),a
        ld hl,DUST
        ld a,(frameTicks)       ; fewer of them when there is much to draw
        cp 3
        ld b,NDUST
        jr c,.next
        ld b,NDUST/2
.next:  push bc
        ld a,(hl)
.step:  sub 0
        jr c,.new
        inc l
        cp (hl)
        jr c,.new2
        dec l
        ld (hl),a
        call .dot
.streak: ld a,0                 ; the place it comes from, too
        dec a
        jp m,.one
        ld a,(.step+1)
        srl a
        add a,(hl)
        call p,.dot
.one:
.skip:  ld bc,4
        add hl,bc
        pop bc
        djnz .next
        ret
.new2:  dec l
.new:   push hl                 ; a new one far away
        call rnd
        pop hl
        ld c,a
        and 31
        add a,90
        ld (hl),a
        push hl
        call rnd
        pop hl
        ld b,a
        inc l
        inc l
        ld a,c                  ; direction, not too close to the middle
        rrca
        rrca
        call .dir
        ld (hl),a
        inc l
        ld a,b
        sra a
        sra a
        ld (hl),a
        call .abs
        add a,192
        ld e,a
        ld d,high DUSTK
        ld a,(de)
        ld c,a
        dec l
        ld a,(hl)
        call .abs
        add a,128
        ld e,a
        ld a,(de)
        cp c
        jr nc,.far
        ld a,c
.far:   dec l
        ld (hl),a
        dec l
        jr .skip
.dir:   sra a
        or 5
        ret
.abs:   or a
        ret p
        neg
        ret
; HL -> grain, A = depth: one or two pixels
.dot:   push hl
        ld e,a
        ld d,high DUSTK
        ld a,(de)
        ld c,a                  ; C = magnification
        inc l
        inc l
        ld b,(hl)
        inc l
        ld a,(hl)
        ld h,high DUSTSQ
        ld d,a
        add a,c
        ld l,a
        ld e,(hl)
        ld a,d
        sub c
        ld l,a
        ld a,e
        sub (hl)
.driftY: add a,0
        add a,VLINES/2
        ld d,a                  ; line
        ld a,b
        add a,c
        ld l,a
        ld e,(hl)
        ld a,b
        sub c
        ld l,a
        ld a,e
        sub (hl)
.driftX: add a,0
        add a,128
        ld e,d
        bit 7,e
        jr nz,.no
        ld b,a                  ; near ones are two pixels wide
        and 7
        ld l,a
        ld h,high BITS
        ld a,c
        cp 24
        ld a,(hl)
        jr c,.thin
        ld c,a
        rrca
        or c
        cp 129
        jr nz,.thin
        ld a,c
.thin:  ld c,a
        ld a,b
        rrca
        rrca
        rrca
        and 31
        ld b,a
        call plot.mask
.no:    pop hl
        ret
