; ============================================================================
;  Interrupt, page flip, stars
; ============================================================================

; ---------------------------------------------------------------- interrupt
; The renderer reads tables through SP with interrupts on. The return address then
; lands on two bytes that were just read (or right in front of a table); they are
; put back from second copies, and the way back is a jump instead of a RET.
isr:
        ld (isrHL),hl
        pop hl
        ld (.back+1),hl
        ld (.sp+1),sp
        ld sp,ISRSTK
        push af
        push bc
        push de
        ld hl,(.sp+1)
        dec hl
        dec hl
        ld a,h
        cp high COLTAB
        jr nz,.nocol
        ld d,h
        ld e,l
        set 6,l
        ldi
        ldi
.nocol:
        ; ---- show the other screen when a frame is complete
        ld hl,ticks
        inc (hl)
        inc l
        inc (hl)                ; frames since the last flip
        ld a,(flipReq)
        or a
        jr z,.noflip
        ld a,(minTicks)
        dec a
        cp (hl)
        jr nc,.noflip
        bit 7,(hl)
        jr nz,.noflip
        call doFlip
.noflip:
        xor a
        ld (beamSeen),a
        ld a,(dispbit)
        or P_ROM|ARTBANK
        out (#FD),a
        ld hl,(.sp+1)
        dec hl
        dec hl
        ld a,h
        sub high TILES
        cp 5
        jr nc,.notile
        ld d,h
        ld e,l
        add a,high TILES2
        ld h,a
        ldi
        ldi
.notile:
        call musicTick
        ld a,(curbank)
        out (#FD),a
        pop de
        pop bc
        pop af
        ld hl,(isrHL)
.sp:    ld sp,0
        ei
.back:  jp 0

; carry = the beam is not drawing the view. An unattached port reads what the ULA is just
; fetching (the floating bus): #FF all the time above and below the picture, and the dark green
; of the radar, which exists nowhere else, when the beam has got down to the cockpit. The access
; to the slow memory waits for the ULA; the same time later it always fetches the colours of an
; odd column (or nothing, one time in eight), never pixels, which could look like that green.
beamOut:
        ld hl,SCR&#3FFF|#4000
        ld b,6                  ; more than one line without anything
.l:     cp (hl)
        nop
        ld a,0
        in a,(#FF)
        inc a
        jr nz,.in
        djnz .l
        scf
        ret
.in:    sub 1+RADGREEN
        sub 1
        ld a,1
        ld (beamSeen),a
        ret

; Show the finished picture as soon as it is possible without tearing. The interrupt does
; that at the start of a frame, but any moment while the beam draws the border is as good.
tryFlip:
        ld a,(flipReq)
        or a
        ret z
        ld a,(busOK)
        or a
        ret z
        ld hl,sinceFlip
        bit 7,(hl)
        ret nz
        ld a,(minTicks)
        dec a
        cp (hl)
        ret nc                  ; too early, keep the rhythm
        call beamOut
        ret nc
        di
        ld a,(flipReq)          ; an interrupt may have done it in the meantime
        or a
        jr z,.top
        ld hl,sinceFlip
        call doFlip
        ld a,(beamSeen)         ; below the picture: this frame does not count any more
        or a
        jr z,.top
        ld a,-1
        ld (sinceFlip),a
.top:
        ld a,(curbank)
        out (#FD),a
        ei
        ret

; HL -> sinceFlip
doFlip: ld a,(hl)
        ld (hl),0
        or a
        jr nz,.t
        inc a
.t:     ld (frameTicks),a       ; how long the last picture was shown
        xor a
        ld (flipReq),a
        ld a,(curbank)
        xor 8
        ld (curbank),a
        ld a,(dispbit)
        xor 8
        ld (dispbit),a
        ret

; wait until the finished picture is on the screen, then work on the other one
nextScreen:
        ; ---- rhythm: 50 pictures per second after a series of quick ones, otherwise 25
        ld hl,quick
        ld a,(sinceFlip)        ; 0, or -1 when the flip was below the picture
        inc a
        cp 2
        jr nc,.late
        ld a,(flipReq)
        or a
        jr z,.late
        inc (hl)
        ld a,(hl)
        cp 12
        jr c,.wait
        dec (hl)
        ld a,1
        jr .rate
.late:  ld (hl),0
        ld a,2
.rate:  ld (minTicks),a
.wait:  ld a,(flipReq)
        or a
        jr z,.go
        call tryFlip
        jr .wait
.go:
        ld a,(dispbit)          ; 0: bank 5 is shown, draw in 7; 8: the other way round
        or a
        ld bc,P_ROM|7
        ld a,#FF
        jr z,.s
        ld bc,#100+(P_ROM|8|5)
        ld a,#7F
.s:     ld (sprBase),a
        ld a,c
        ld (scrport),a
        PAGEIN
        ld a,b
        ld (bufno),a
        ret

; ---------------------------------------------------------------- stars
; The sky is 256 x 128 pixels and wraps around. Groups of four stars move together:
; turning is a shift, rolling a rotation of the group's centre around the middle of
; the view.  STARS: per group x, y (8.8)
STARGRP     EQU 6
STARSPG     EQU 4

; HL = shift per frame in x, DE = in y (8.8); camRoll = roll
moveStars:
        ld (.sx+1),hl
        ld (.sy+1),de
        ld a,(starGroups)
        ld b,a
        ld a,(camRoll)
        ld (.r1+1),a
        or a
        ld ix,STARS
        jr nz,.roll
.shift: ld l,(ix+0)
        ld h,(ix+1)
        ld de,(.sx+1)
        add hl,de
        ld (ix+0),l
        ld (ix+1),h
        ld l,(ix+2)
        ld h,(ix+3)
        ld de,(.sy+1)
        add hl,de
        call .wrap
        ld de,4
        add ix,de
        djnz .shift
        ret
.roll:  push bc
.r1:    ld c,0
        ld a,(ix+3)             ; x += roll * (y-64)
        and 127
        sub VLINES/2
        sra a
        MUL16
        ex de,hl
        or a
        sbc hl,de
        add hl,hl
.sx:    ld de,0
        add hl,de
        ld e,(ix+0)
        ld d,(ix+1)
        add hl,de
        ld (ix+0),l
        ld (ix+1),h
        ld a,d                  ; y -= roll * (x-128)
        sub 128
        sra a
        MUL16
        or a
        sbc hl,de
        add hl,hl
.sy:    ld de,0
        add hl,de
        ld e,(ix+2)
        ld d,(ix+3)
        add hl,de
        call .wrap
        ld de,4
        add ix,de
        pop bc
        djnz .roll
        ret
.wrap:  ld (ix+2),l
        ld (ix+3),h             ; (the tables ignore bit 7)
        ret

; remove the stars and dots of the last picture on this screen
eraseStars:
        ld a,(bufno)
        ld hl,starCnt
        add a,l
        ld l,a
        ld a,(hl)
        or a
        ret z
        ld (.sp+1),sp
        ld b,a                  ; list: 256 bytes per screen, the last star lies lowest
        add a,a
        neg
        ld l,a
        ld a,(bufno)
        add a,high STARLST
        ld h,a
        ld sp,hl
        xor a
.l:     pop hl
        ld (hl),a
        djnz .l
.sp:    ld sp,0
        ret

; plot all groups; the screen must be paged in. 192 T per visible star
drawStars:
        ld (.sp+1),sp
        ld a,(bufno)
        add a,high STARLST+1
        ld h,a
        ld l,0
        ld sp,hl
        ld iy,STARS
        ld hl,STAROFS
        ld d,high YLO
        ld a,(starGroups)
.group: ld (.cnt+1),a
        ld a,(iy+1)
        ld ixh,a
        ld a,(iy+3)
        ld ixl,a
        ld bc,4
        add iy,bc
        DUP STARSPG
        ld a,(hl)
        inc l
        add a,ixl
        ld e,a
        ld a,(hl)
        inc l
        add a,ixh
        ld c,a
        rrca
        rrca
        rrca
        and 31
        ex de,hl
        add a,(hl)
        inc h
        ld b,(hl)               ; page of the pixel line
        inc h
        ld h,(hl)               ; page of the attributes
        ld l,a
        ld a,(hl)
        cp SKY
        call nz,.other
        jr nz,1F
        ld h,b
        ld a,(hl)               ; the bright edge of a planet has the colour of open sky
        or a
        jr nz,1F
        ld a,c
        and 7
        ld c,a
        ld b,high BITS
        ld a,(bc)
        ld (hl),a
        push hl
1:      ex de,hl
        ld d,high YLO
        EDUP
.cnt:   ld a,0
        dec a
        jp nz,.group
        ld (dotPtr),sp          ; single dots are added to the list by plot
.sp:    ld sp,0
        ret
; number of entries in the finished list
endStars:
        ld a,(dotPtr)
        neg
        rrca
        and 127
        ld c,a
        ld a,(bufno)
        ld hl,starCnt
        add a,l
        ld l,a
        ld (hl),c
        ret
drawStars.other:
        cp DIRTY                ; an old picture that was hidden: clean the cell first
        ret nz
cleanCell:
        ld (hl),SKY
        ld a,b
        and #F8
        ld h,a
        xor a
        DUP 7
        ld (hl),a
        inc h
        EDUP
        ld (hl),a
        or a
        ret                     ; Z

; 512 attributes at DE from the numbers at HL (four half pages) and the colours at TUNPAIR
tunFill:
        ld b,high TUNPAIR
        ld ixl,4
.part:  ld l,0
        ld ixh,16
.eight: DUP 8
        ld c,(hl)
        ld a,(bc)
        ld (de),a
        inc l
        inc de
        EDUP
        dec ixh
        jp nz,.eight
        inc h
        dec ixl
        jr nz,.part
        ret

; ---------------------------------------------------------------- random byte in A (HL lost)
rnd:    ld hl,(seed)
        ld a,h
        rra
        ld a,l
        rra
        xor h
        ld h,a
        ld a,l
        rra
        ld a,h
        rra
        xor l
        ld l,a
        xor h
        ld h,a
        ld (seed),hl
        ret

; ---------------------------------------------------------------- one picture
; viewFlags: what lies over the scene
VF_CROSS    EQU 1               ; crosshair and brackets
VF_DUST     EQU 2

flightFrame:
        call tryFlip
        call gameBank
        call gameLogic
        call tryFlip
        BANK 0
        call worldLogic
        call nextScreen
        call gameBank
        call keepSky            ; carry = planets and clouds can stay as they are
        push af
        ld a,(scrport)
        PAGEIN
        call hideOld
        call eraseStars
        pop af
        jr c,.sameSky
        ld a,(viewFlags)
        rra
        call nc,hideCross
        ld ix,SB_GALAXY
        call .sky
        ld ix,SB_NEB
        call .sky
        ld ix,SB_SUN
        call .sky
        ld a,(SB_SUN+SO_R)
        or a
        jr z,.night
        ld a,(SB_SUN+SB_SKIP)
        or a
        jr nz,.night
        call gameBank
        call prepSun            ; its white-hot middle
        call drawBalls
.night:
        ld ix,SB_PLANET
        call .sky
        ld hl,drawSky.mode+1
        ld a,(hl)
        ld (hl),0
        or a
        ld hl,(dlist)
        jr z,.newSky
.sameSky:                       ; what was repaired is in the list already
        ld hl,(skyEnd)
        ld (dlist),hl
.newSky:
        ld (skyEnd),hl
        ld a,(ticks)
        ld (tick0),a
        ld hl,ORDER+1
.obj:   ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        inc hl
        ld a,d
        or a
        jr z,.objEnd
        push hl
        BANK 0
        ld (curobj),de
        ld iyl,e
        ld iyh,d
        ld a,(iy+O_TYPE)
        dec a
        jr z,.model
        dec a
        jr z,.shot
        call gameBank
        call prepBoom
        call nc,drawSky
        call drawBalls
        jr .next
.shot:  call drawShot
        jr .next
.model: call drawShip
.next:  pop hl
        jr .obj
.objEnd:
        ld a,(scrport)
        PAGEIN
        ld a,(viewFlags)
        ld hl,dustMask
        and (hl)
        push af
        jr z,.nd
        ld a,(ticks)
        ld (tick0),a
.nd:    call drawStars
        pop af
        call nz,drawDust
        ld hl,(boltPic)
        ld a,h
        or a
        ld c,#46
        call nz,drawCells
        ld hl,(boltPic+2)
        ld a,h
        or a
        ld c,#46
        call nz,drawCells
        ld a,(viewFlags)
        rra
        jr nc,.nocross
        call crosshair
        ld de,(brkPos)
        ld a,(brkSize)
        ld c,a
        or a
        call nz,brackets
.nocross:
        call endStars
        call endList
        BANK 7
        call sunlit             ; ships before the sun
        ld a,(ticks)            ; no interrupt since the stars: we are certainly past the upper
        ld hl,tick0             ; border, so the beam is in the picture or below it
        cp (hl)
        ld a,1
        jr nz,.below
        ld (beamSeen),a
.below: ld (flipReq),a
        ld a,(border)           ; the frame flashes when we are hit
        out (#FE),a
        jp gameBank
.sky:   ld a,(ix+SB_SKIP)
        or a
        ret nz
        jp drawSky

hideCross:                      ; the marks of the crosshair do not stay when it is switched off
        ld a,DIRTY
        ld (CATT-32),a
        ld (CATT-1),a
        ld (CATT),a
        ret
