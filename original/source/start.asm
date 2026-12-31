; ============================================================================
;  Start (bank 5). This code runs once and lies where later the lists of the stars are
; ============================================================================
start:
        di
        ld sp,STACK
        call initSystem
        call testBus
        jp startGame

; does this machine have a floating bus? Look at it in the middle of the picture
testBus:
        ei
        halt
        ld hl,hasJoy            ; the beam is still above the picture: a port with nothing
        in a,(31)               ; behind it reads #FF
        cp 32
        sbc a,a
        ld (hl),a
        inc hl                  ; hasMouse
        ld a,#FB
        in a,(#DF)
        ld e,a
        ld (mouseX),a
        ld a,#FF
        in a,(#DF)
        ld (mouseY),a
        and e
        inc a
        ld (hl),a
        ld bc,1100              ; 26 T each: line 125
.w:     dec bc
        ld a,b
        or c
        jr nz,.w
        call beamOut
        ld a,(beamSeen)
        ld (busOK),a
        ret

; ---------------------------------------------------------------- start up
initSystem:
        ld hl,IM2TAB            ; interrupt mode 2
        ld (hl),high IM2JP
        ld de,IM2TAB+1
        ld bc,256
        ldir
        ld a,#C3
        ld (IM2JP),a
        ld hl,isr
        ld (IM2JP+1),hl
        ld a,high IM2TAB
        ld i,a
        im 2
clearScreens:
        ld a,(dispbit)
        or P_ROM|7
        PAGEIN
        ld hl,SCR
        call .one
        ld hl,#4000
.one:   ld d,h
        ld e,l
        inc e
        ld bc,6143
        ld (hl),0
        ldir
        inc hl
        inc de
        ld bc,767
        ld (hl),SKY
        ldir
        xor a
        ld (DLIST),a
        ld (DLIST+512),a
        ld (starCnt),a
        ld (starCnt+1),a
        ret

