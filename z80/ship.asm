; ============================================================================
;  Ship pipeline: object record -> lit polygons and pre-rendered balls (bank 0)
;
;  The hull is a set of points on a small integer lattice, so all vertices come
;  from adding the ship's three axis vectors along a precomputed path (one pass
;  per coordinate). Everything else are short lists.
; ============================================================================

WX          EQU FTAB+FT_X       ; screen coordinates of the vertices, +128
WY          EQU FTAB+FT_Y
WZ          EQU FTAB+64

; signed high byte of a word at HL, rounded, -64..63; HL += 2
    MACRO HIBYTE dest
        ld a,(hl)
        inc l
        rla
        ld a,(hl)
        inc l
        adc a,0
        add a,a                 ; while a ship turns, its axes are up to a tenth too long: that would be
        call pe,over            ; too much for the tables
        rra
        ld (dest),a
    ENDM

; dest = (m1*m2 - m3*m4) / 64, -64..63 (without the limit the right axis would point to the left now and then,
; and the ship would be drawn mirrored)
    MACRO CROSS dest,m1,m2,m3,m4
        ld a,(m3)
        ld c,a
        ld a,(m4)
        MUL7
        ld d,a
        ld a,(m1)
        ld c,a
        ld a,(m2)
        MUL7
        sub d
        call pe,satur
        sra a
        ld (dest),a
    ENDM

    MACRO SCALEP comp,dest      ; axis = comp * scale / 2, 8.8 pixels per lattice step
        ld a,(comp)
        MUL16
        ex de,hl
        or a
        sbc hl,de
        ld (dest),hl
    ENDM
    MACRO SCALEN comp,dest
        ld a,(comp)
        MUL16
        or a
        sbc hl,de
        ld (dest),hl
    ENDM

; light on one axis: (l . axis) / 4
    MACRO LIGHT c0,c1,c2
        ld a,(lightX)
        ld c,a
        ld a,(c0)
        MUL7
        ld d,a
        ld a,(lightY)
        ld c,a
        ld a,(c1)
        MUL7
        add a,d
        ld d,a
        ld a,(lightZ)
        ld c,a
        ld a,(c2)
        MUL7
        add a,d
        sra a
        sra a
    ENDM

; multiples -4..4 of the light on one axis (A) for the faces, HL -> table
lightTab:
        ld c,a
        add a,a
        add a,a
        neg
        DUP 8
        ld (hl),a
        inc l
        add a,c
        EDUP
        ld (hl),a
        inc l
        ret

DETSCALE    EQU 26              ; smaller ships do without the painted details
THIN        EQU 4               ; the two products of the winding test are nearly equal (18 = twice as much)

; IY -> object with O_SCALE, O_SX, O_SY set. Draws it.
drawShip:
        ld a,(iy+O_FLASH)       ; just hit: white (here: all of its faces)
        or a
        jr z,.col
        dec (iy+O_FLASH)
        ld a,255
.col:   ld (hitFlash),a
        ld a,(iy+O_DRAW)
        add a,a
        add a,low modelTab
        ld l,a
        ld h,high modelTab
        jr nc,.mt
        inc h
.mt:    ld e,(hl)
        inc hl
        ld d,(hl)
        ex de,hl
        inc hl
        ld a,(hl)
        ld (nverts),a
        inc hl
        inc hl
        ld a,(hl)
        ld (nbox),a
        inc hl
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld (.path+1),de
        ld (.path2+1),de
        ld (.path3+1),de
        ld de,mdlFaces
        ld bc,10
        ldir

        ; ---- axes: nose and up are stored, right = up x nose
        push iy
        pop hl
        ld a,l
        add a,O_NOSE
        ld l,a
        HIBYTE cNx
        HIBYTE cNy
        HIBYTE cNz
        inc l
        inc l
        HIBYTE cUx
        HIBYTE cUy
        HIBYTE cUz
        ld h,high SQ8
        CROSS cRx,cUy,cNz,cUz,cNy
        CROSS cRy,cUz,cNx,cUx,cNz
        CROSS cRz,cUx,cNy,cUy,cNx

        ; ---- light in the ship's own axes
        LIGHT cRx,cRy,cRz
        ld hl,FTAB+LTAB
        call lightTab
        ld h,high SQ8
        LIGHT cUx,cUy,cUz
        ld hl,FTAB+LTAB+9
        call lightTab
        ld h,high SQ8
        LIGHT cNx,cNy,cNz
        ld hl,FTAB+LTAB+18
        call lightTab

        ; ---- x coordinates
        ld c,(iy+O_SCALE)
        call scaleX
        ld l,(iy+O_SX)          ; the centre goes to 64 + (x & 7) in the buffer
        ld a,(iy+O_SX+1)
        and 7
        add a,64
        ld (centreX),a
        ld h,a
        ld de,128
        add hl,de
        ld (axO),hl
        ld ix,WX
        push bc
.path:  call 0
        pop bc
        ; ---- y coordinates
        call scaleY
        ld l,(iy+O_SY)
        ld a,(iy+O_SY+1)
        and 7
        add a,64
        ld (centreY),a
        ld h,a
        ld de,128
        add hl,de
        ld (axO),hl
        ld ix,WY
        push bc
.path2: call 0
        pop bc
        ; ---- big ones get true perspective (the station is flat, nobody misses it there)
        ld a,c
        cp PERSPMIN
        jr c,.flat
        ld a,(iy+O_MODEL)
        cp MD_STATION
        jr z,.flat
        push bc
        call scaleZ
        ld hl,#8080
        ld (axO),hl
        ld ix,WZ
.path3: call 0
        call perspective
        pop bc
.flat:
        ; ---- the balls: place and radius of each one
        ld a,255
        ld (SPRLIST),a
        ld hl,(mdlBalls)
        ld a,h
        or l
        call nz,balls
        ; ---- box in the buffer and on the screen
        ld hl,WY
        call minmax
        ld iy,(curobj)
        ld l,(iy+O_SY+1)
        ld h,(iy+O_SY+2)
        call boxY
        push af
        ld hl,WX
        call minmax
        ld l,(iy+O_SX+1)
        ld h,(iy+O_SX+2)
        call boxX
        jp nc,.noX
        pop af
        jp nc,drawBalls         ; no edge in view: maybe a ball at the end of a wing is

        ; ---- faces: visible? how bright?
        ld hl,(mdlFaces)
        call faces
        ; ---- details: more points, patterns of the decals
        ld hl,0
        ld a,(iy+O_SCALE)
        cp DETSCALE
        jr c,.nodet
        ld a,(detail)
        or a
        jr z,.nodet
        ld hl,(mdlDet)
        ld a,h
        or a
        call nz,details
.nodet: push hl
        ld hl,(mdlEdges)
        call drawEdges
        ld hl,(mdlDots)
        call drawDots
        pop hl
        ld a,h
        or a
        jr z,.out
        call drawEdges
        ld hl,(dotList2)
        call drawDots
.out:   jp shipOut
.noX:   pop af
        jp drawBalls

; ---------------------------------------------------------------- faces
; ---------------------------------------------------------------- painted details
; HL -> points halfway between two others (a, b; 0 = end), then patterns of decals: host,
; AND, XOR, number (0 = end), then the address of their edges. Result: HL -> edges
details:
        ld a,(nverts)
        add a,FT_Y
        ld ixl,a
        ld d,high FTAB
.mid:   ld a,(hl)
        inc hl
        or a
        jr z,.ops
        ld e,a
        ld a,(de)
        ld c,a
        res 6,e
        ld a,(de)
        ld b,a
        ld e,(hl)
        inc hl
        ld a,(de)
        add a,c
        rra
        ld c,a
        res 6,e
        ld a,(de)
        add a,b
        rra
        ld e,ixl
        ld (de),a
        set 6,e
        ld a,c
        ld (de),a
        inc ixl
        jp .mid
.ops:   ld a,(hl)
        inc hl
        or a
        jr z,.end
        ld e,a
        ld a,(de)
        or a
        jr z,.zero              ; the host is not visible
        and (hl)
        inc hl
        xor (hl)
        inc hl
.store: ld e,(hl)
        inc hl
        ld (de),a
        jr .ops
.zero:  inc hl
        inc hl
        jr .store
.end:   ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        ld (dotList2),hl
        ex de,hl
        ret

; ---------------------------------------------------------------- balls
; HL -> number, then vertex, radius, kind, host face for each one: from the nose to the tail,
; and once more the other way round. C = scale. Writes the list for drawBalls.
; Glows need their host to be visible; that is only known from the axes here (tail first).
balls:  ld b,(hl)
        inc hl
        ld a,(cNz)
        rla
        jr nc,.order
        ld a,b                  ; we see the nose: begin with the tail
        add a,a
        add a,a
        add a,l
        ld l,a
        jr nc,.order
        inc h
.order: ld ix,SPRLIST
.next:  push bc
        ld e,(hl)
        inc hl
        ld d,high FTAB
        ld a,(de)
        ld (ix+1),a
        res 6,e
        ld a,(de)
        ld (ix+2),a
        ld a,(hl)               ; radius * scale / 128
        inc hl
        push hl
        MUL16
        ex de,hl
        or a
        sbc hl,de
        ld de,32
        add hl,de
        add hl,hl
        add hl,hl
        ld a,h
        cp 13                   ; the largest pictures: 12, tanks 16
        pop hl
        jr c,.fits
        ld a,(hl)
        cp BK_SKULL
        jr z,.r12
        cp BK_EYE
        jr z,.r12
        cp BK_BONE
        ld a,16
        jr nz,.fits
.r12:   ld a,12
.fits:  ld (ix+3),a
        ld a,(hl)
        inc hl
        ld (ix+0),a
        cp BK_SHINE
        ld a,(hl)
        inc hl
        jr c,.take
        jr nz,.face
        cp 61
        jr z,.shine
        ld a,(cNz)              ; engines only from behind
        cp 8
        jr c,.skip
        rla
        jr c,.skip
.shine: ld a,(ticks)            ; they flicker
        rrca
        and 1
        add a,(ix+3)
        ld (ix+3),a
        cp 9
        jr c,.take
        ld (ix+3),8
.take:  ld bc,4
        add ix,bc
.skip:  pop bc
        djnz .next
        ld (ix+0),255
        ret
.face:  push hl
        ld a,(ix+0)
        cp BK_EYE
        call c,skull
        call z,eye
        call nz,.hub
        pop hl
        jr .skip
.hub:   cp BK_HUB
        jp z,hub
        ret

; D..E = columns in use (pixels), HL = centre on the screen; carry = visible
boxX:   ld bc,128
        add hl,bc
        call cell8
        ld (pbCol),a
        ld b,a
        ld a,d
        dec a                   ; a long edge may bend out by one pixel
        rrca
        rrca
        rrca
        and #1F
        ld (pbC0),a
        ld c,a
        ld a,e
        rrca
        rrca
        rrca
        and #1F
        ld d,a
        sub c
        add a,2                 ; one more for the right part of the last pattern
        ld (pbW),a
        ld a,b                  ; anything on the screen?
        add a,d
        jp m,.no
        ld a,b
        add a,c
        jp m,.yes
        cp 32
        ret                     ; carry = it starts left of the right edge
.yes:   scf
        ret
.no:    or a
        ret
boxY:   ld bc,VLINES/2
        add hl,bc
        call cell8
        ld (pbRow),a
        ld b,a
        ld a,d
        rrca
        rrca
        rrca
        and #1F
        ld (pbR0),a
        ld c,a
        ld a,e                  ; (level edges draw their outline on the last line + 1)
        rrca
        rrca
        rrca
        and #1F
        ld d,a
        sub c
        inc a
        ld (pbH),a
        ld a,b
        add a,d
        jp m,boxX.no
        ld a,b
        add a,c
        jp m,boxX.yes
        cp VROWS
        ret
cell8:  DUP 5                   ; HL / 8 - 8
        add hl,hl
        EDUP
        ld a,h
        sub 8
        ret

; ---------------------------------------------------------------- plasma ball, missile (IY)
drawShot:
        ld ix,SPRLIST
        ld a,(iy+O_SX+1)
        and 7
        add a,64
        ld (ix+1),a
        ld l,(iy+O_SX+1)
        ld h,(iy+O_SX+2)
        ld bc,128
        add hl,bc
        call cell8
        ld (pbCol),a
        ld a,(iy+O_SY+1)
        and 7
        add a,64
        ld (ix+2),a
        ld l,(iy+O_SY+1)
        ld h,(iy+O_SY+2)
        ld bc,VLINES/2
        add hl,bc
        call cell8
        ld (pbRow),a
        ld a,(iy+O_SCALE)
        ld (ix+3),a
        ld (ix+0),BK_SHINE
        ld (ix+4),255
        jp drawBalls

; smallest (D) and largest (E) of the vertex coordinates at HL
PERSPMIN    EQU 40
