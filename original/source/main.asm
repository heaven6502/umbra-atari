; ============================================================================
;  UMBRA 128 - main file
; ============================================================================
        DEVICE ZXSPECTRUM128
        INCLUDE "defs.asm"
        INCLUDE "mem.asm"
        INCLUDE "data/pals.inc"

        ORG #8000
startGame:
        BANK GAMEBANK
        jp game

        INCLUDE "cells.asm"
        INCLUDE "poly.asm"
        INCLUDE "balls.asm"
        INCLUDE "math.asm"
        INCLUDE "frame.asm"
        INCLUDE "overlay.asm"

; attributes at DE := A. Entered so many cells before its end; it must not cross a page
MAXRUN      EQU 20              ; no row of cells is wider: the polygon buffer has 17 columns, no body has more
fillCells:
        DUP MAXRUN
        ld (de),a
        inc e
        EDUP
.end:   ret
        ASSERT high fillCells == high $

; for HIBYTE and CROSS (ship.asm): a signed sum was too much for 8 bits, take the largest or smallest number instead
satur:  rla                     ; (its sign is the wrong one)
        ccf
over:   ld a,127                ; carry = it is negative
        ret nc
        inc a
        ret
codeEnd:
        ASSERT $ <= YLO

; ---------------------------------------------------------------- variables
        ORG VARS
skySP:      DW 0
rows:       DW 0
rowcnt:     DB 0
rowno:      DB 0
colend:     DB 0
bufno:      DB 0                ; screen being drawn: 0 = bank 7, 1 = bank 5
dispbit:    DB 0
scrport:    DB P_ROM|7
curbank:    DB P_ROM

pbCol:      DB 0                ; polygon buffer: its place on the screen, part in use
pbRow:      DB 0
pbC0:       DB 0
pbW:        DB 0
pbR0:       DB 0
pbH:        DB 0
dlist:      DW DLIST            ; next free entry of the list of cells to hide

camYaw:     DB 0                ; how far the view turns this frame, 1/512 rad
camPitch:   DB 0
camRoll:    DB 0
pX:         DS 3                ; result of project
pY:         DS 3
pN:         DB 0
pS:         DB 0

nverts:     DB 0
nbox:       DB 0                ; the first ones of them, which the box is made from
curobj:     DW 0
axR:        DW 0                ; the three axes, one coordinate at a time
axU:        DW 0
axN:        DW 0
axO:        DW 0
axT:        DS 16
cNx:        DB 0
cNy:        DB 0
cNz:        DB 0
cUx:        DB 0
cUy:        DB 0
cUz:        DB 0
cRx:        DB 0
cRy:        DB 0
cRz:        DB 0
lightX:     DB 0                ; direction to the sun, length 59
lightY:     DB 0
lightZ:     DB 0
engine:     DB 255              ; pattern of engines and of the station's slot
mdlFaces:   DW 0                ; lists of the model being drawn, in this order
mdlEdges:   DW 0
mdlDet:     DW 0
mdlDots:    DW 0
mdlBalls:   DW 0
dotList2:   DW 0
detail:     DB 1                ; 0 = leave out the painted details
        ASSERT $ < VARS+#80
        ORG VARS+#80
ROWTAB:     DS VROWS*2
sprBase:    DB 0                ; #FF: the hidden screen is at #C000 when bank 7 is there, #7F: at #4000
dustNow:    DB 0                ; 1 = the dust leaves streaks
waySeen:    DB 0                ; size of the mark over the far station, 0 = not in view
wayScr:     DW 0                ; its place: y, x
sfxReq:     DB 0                ; sound to start
musReq:     DB 0                ; song to start
roar:       DB 0                ; roar of the engine, 0..9
fireCol:    DB 0                ; colour of the explosions in LUT_GLOW
; two small parts of the hyperspace effect that found no other place
; 128 numbers from HL to page D and, turned round, to its counterpart: half a turn further
tunNum: ld a,d                  ; page D <-> page D+3 (or D+1, D+2)
        ld c,3
        bit 0,a                 ; TUNNUM's pages start with an odd one
        jr nz,.n1
        ld c,1
.n1:    add a,c
        ld b,a
        ld c,127
.nl:    ld a,(hl)
        inc hl
        ld (de),a
        inc e
        cp HOLE                 ; the hole stays the hole
        jr z,.nt
        push de
        ld d,a
        and 31
        cp BANDS/2
        ld a,d
        jr c,.nc
        sub BANDS
.nc:    add a,BANDS/2
        pop de
.nt:    ld (bc),a
        dec c
        jp p,.nl
        ld e,0
        inc d
        ret
; the colours of both views := A
viewFill:
        ld hl,#5800
        call .one
        ld hl,SCR+#1800
.one:   ld d,h
        ld e,l
        inc de
        ld bc,VROWS*32-1
        ld (hl),a
        ldir
        ret
        ASSERT $ <= #9F00

        ORG GVARS
ticks:      DB 0                ; frame counter; the two must stay neighbours
sinceFlip:  DB 0                ; frames since the last flip
flipReq:    DB 0                ; 1 = the new picture is complete
frameTicks: DB 1                ; how many frames the last picture was shown
busOK:      DB 0                ; the floating bus works
tick0:      DB 0
beamSeen:   DB 0                ; the beam was in the picture since the last interrupt
quick:      DB 0                ; pictures in a row that took less than a frame
minTicks:   DB 2                ; and how many it has to be shown at least
isrHL:      DW 0
starCnt:    DB 0,0
dotPtr:     DW 0
msgPos:     DB MSGLEN           ; next letter of the message
msgCol:     DB #47
radarNo:    DB 0
boltPic:    DW 0,0              ; laser bolts of this picture
skyEnd:     DW 0                ; end of the sky's cells in the list of this picture
viewFlags:  DB VF_CROSS|VF_DUST
dustMask:   DB VF_DUST          ; 0 = an explosion is in sight: no time for dust
border:     DB 0
brkPos:     DW 0                ; brackets: y, x, size
brkSize:    DB 0
starGroups: DB STARGRP
seed:       DW #1234
hasJoy:     DB 0                ; a Kempston joystick is there
hasMouse:   DB 0                ; a Kempston mouse is there
mouseX:     DB 0
mouseY:     DB 0
vstX:       DB 0
vstY:       DB 0
stX:        DB 0
stY:        DB 0
btn:        DB 0
btnNew:     DB 0
dt:         DB 1
turning:    DB 0
rateX:      DW 0                ; turning, 8.8 units per tick
rateY:      DW 0
bank_:      DW 0
accX:       DW 0
accY:       DW 0
accR:       DW 0
speed:      DB 0
ownStep:    DW 0
litSet:     DB 0                ; inks of the ships and fires of this picture, one bit each (LITON in balls.asm)
            DB 0                ; (unused)
wayDir:     DW 0,0,0
ORDER:      DS NOBJ*3+3
        ASSERT $ <= SPRLIST
        ORG SKYOBJ
        DS 128                  ; nebula, sun, planet, galaxy (logic.asm)
boomSO:     DW 0,0              ; explosions: a block for drawSky
            DB 0,3,MAPS_A
            DW #C000+32*256+224
            DB high LUT_GLOW
            DW 0,0
            DB high EXT_FIRE,0
        INCLUDE "corner.asm"
        ASSERT $ <= STARS
        ORG STARS
        DS STARGRP*4
        INCLUDE "cornerset.asm"
        ASSERT $ <= STARS+128
        ORG STARS+128
STAROFS:    INCBIN "data/starofs.bin"
        ORG DLIST
        DB 0
        ORG DLIST+512
        DB 0

; ---------------------------------------------------------------- tables
        ; entry of an unrolled loop of 32 lines, 24 bytes each, for the last n lines
        ORG EDGEENT
en=0
        DUP 33
        ORG EDGEENT+en
        DB low (linesXor+(32-en)*24)
        ORG EDGEENT+en+64
        DB low (linesOr+(32-en)*24)
        ORG EDGEENT+en+128
        DB high (linesXor+(32-en)*24)
        ORG EDGEENT+en+192
        DB high (linesOr+(32-en)*24)
en=en+1
        EDUP
        INCLUDE "invert.asm"            ; (in the gaps between these entries)
sp_=0
        DUP 17
        ORG SLOPES+sp_*256+128
        INCBIN "data/slopes.bin",sp_*128,128
sp_=sp_+1
        EDUP
        ORG DIVS
        INCBIN "data/divs.bin"
        INCBIN "data/dive.bin"
        ORG SQLO
        INCBIN "data/sqlo.bin"
        INCBIN "data/sqhi.bin"
        INCBIN "data/sq8.bin"
        INCBIN "data/maskl.bin"
        INCBIN "data/maskr.bin"
        INCBIN "data/fmask.bin"
        ORG YLO
        INCBIN "data/ylo.bin"
        INCBIN "data/yhi.bin"
        INCBIN "data/yat.bin"
        ORG BITS
        DB 128,64,32,16,8,4,2,1
        ORG TILES
        INCBIN "data/tiles.bin"
        ORG DUSTK
        INCBIN "data/dustk.bin"
        ORG DUSTSQ
        INCBIN "data/dustsq.bin"
        ORG DUST
        DUP NDUST
        DB 0,1,0,0
        EDUP
        ORG STARLST
        INCLUDE "start.asm"
        ASSERT $ <= FONT
        ORG FONT
        INCBIN "data/font.bin"
        ORG BOLTS
        INCBIN "data/bolts.bin"
        ASSERT $ <= DLIST
        ORG HUDCODE
        INCLUDE "hud.asm"
        INCLUDE "tunnel.asm"
hudEnd: ASSERT $ <= DUSTSQ

        SLOT 3
        PAGE 0
        ORG #C000
        INCBIN "data/persp.bin"
        INCBIN "data/logt.bin"
        INCBIN "data/shadehull.bin"
        INCBIN "data/shadedark.bin"
        ORG RCPT
        INCBIN "data/rcpt.bin"
        ORG RCS+128
        INCBIN "data/rcs.bin"
        INCBIN "data/expand.bin"
        ORG SINE
        INCBIN "data/sin.bin"
        ORG RSTEP
        INCBIN "data/rstep.bin"
        INCBIN "data/normt.bin"
        INCLUDE "data/models.asm"
        INCLUDE "ship.asm"
        INCLUDE "edges.asm"
        INCLUDE "logic.asm"
        ASSERT linesXor.end == linesXor+32*24 && linesOr.end == linesOr+32*24
bank0End:
        PAGE MAPS_B
        ORG #C000
        INCBIN "data/maps_b.bin"
        PAGE MAPS_A
        ORG #C000
        INCBIN "data/maps_a.bin"
        PAGE ARTBANK
        ORG TILES2
        INCBIN "data/tiles.bin"
        INCLUDE "data/musictab.inc"
        INCLUDE "music.asm"
musicEnd:
artHud: INCBIN "data/hud.bin"
artLogo: INCBIN "data/logo.bin"
artWhirl: INCBIN "data/whirl.bin"
        INCLUDE "data/whirl.inc"
; colours for the hyperspace near system A
artRamp:
        and 3
        ld e,a                  ; * 18
        add a,a
        add a,a
        add a,a
        add a,e
        add a,a
        ld e,a
        ld d,0
        ld hl,artRamps
        add hl,de
        ld de,TUNSET
        ld bc,BANDS
        ldir
        ld a,#40
        ld (TUNPAIR+HOLE),a
        ret
artCorTab: INCBIN "data/corridor.bin"
artCor: INCLUDE "corridor.asm"
artCorEnd:
artEnd:
        PAGE 6
        ORG #C000
PALS:   INCBIN "data/pals.bin"
        INCLUDE "luts.asm"
        INCLUDE "input.asm"
        INCLUDE "states.asm"
        INCLUDE "parade.asm"
        INCLUDE "game.asm"
        INCLUDE "ai.asm"
        INCLUDE "boom.asm"
        INCLUDE "station.asm"
        INCLUDE "texts.asm"
        INCLUDE "gamevars.asm"
        ALIGN 32
        INCLUDE "data/bolts.inc"
        INCLUDE "data/world.inc"
sin6:   INCBIN "data/sin.bin"
gameEnd:
        ORG goodsEnd
        INCLUDE "firecol.asm"
        ASSERT $ <= invTab
        PAGE 7
        ORG BALLART
        INCLUDE "data/sprites.inc"
spriteEnd:
        ASSERT $ > ballPtr
        ALIGN 256
MIRROR:                         ; bytes with their bits in the opposite order
mi=0
        DUP 256
        DB ((mi&1)<<7)|((mi&2)<<5)|((mi&4)<<3)|((mi&8)<<1)|((mi&16)>>1)|((mi&32)>>3)|((mi&64)>>5)|((mi&128)>>7)
mi=mi+1
        EDUP
        INCLUDE "sunlit.asm"
sunEnd: ASSERT $ > ballPtr
        PAGE 0
        SAVESNA "umbra.sna",start
        DISPLAY "kernel ends at ",/H,codeEnd,", bank 0 at ",/H,bank0End,", sprites at ",/H,spriteEnd,", game at ",/H,gameEnd,", cockpit code at ",/H,hudEnd,", music at ",/H,musicEnd,", art at ",/H,artEnd
