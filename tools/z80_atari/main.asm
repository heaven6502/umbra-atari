; ============================================================================
;  UMBRA for the Atari - tables, variables and the game logic, for the translator
; ============================================================================
        DEVICE ZXSPECTRUM128
        INCLUDE "defs.asm"
        INCLUDE "mem.asm"
        INCLUDE "data/pals.inc"
        INCLUDE "data/whirl.inc"
        INCLUDE "macros.asm"
    MACRO LITON
    ENDM
        ORG VARS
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
dlist:      DW 0                ; next free entry of the list of cells to hide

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
hitFlash:   DB 0                ; 255: the ship was hit, all of its faces shine
plotNote:   DB 0                ; <> 0: marks over the sky are not noted
roundBox:   DB 0
skyMode:    DB 0                ; 1 = repair: only cells that were covered
ballNo:     DB 0
skullBack:  DB 0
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
            DW MAPWIN+32*256+224
            DB high LUT_FIRE
            DW 0,0
            DB high EXT_FIRE,0
        ORG STARS
        DS STARGRP*4
        ORG STARS+128
STAROFS:    INCBIN "data/starofs.bin"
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
        ORG FONT
        INCBIN "data/font.bin"
        ORG BOLTS
        INCBIN "data/bolts.bin"
        ORG GAMEVARS
        INCLUDE "gamevars.asm"
        ASSERT $ <= #9900
        SAVEBIN "main8000.bin",#8000,#4000

; ---- from here on only the listing counts
        ORG #4000
        INCLUDE "natives.asm"
        ORG #4400
        INCLUDE "data/models.asm"
        INCLUDE "data/marks.inc"
        ORG #8000
        INCLUDE "ship.asm"
        INCLUDE "marks.asm"
        INCLUDE "logic.asm"
        ORG #C000
        INCLUDE "data/musictab.inc"
        INCLUDE "music.asm"
        INCLUDE "radar.asm"
        ORG #C000
        INCLUDE "game.asm"
        INCLUDE "ai.asm"
        INCLUDE "boom.asm"
        ORG #C000
        INCLUDE "states.asm"
        INCLUDE "parade.asm"
        INCLUDE "station.asm"
        ORG #C000
sin6:   INCBIN "data/sin.bin"
        INCLUDE "data/world.inc"
        INCLUDE "data/bolts.inc"
        INCLUDE "texts.asm"
