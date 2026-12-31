; ============================================================================
;  Memory map of the Atari version.  Only data is really at these places; the addresses of the code
;  in this Z80 tree mean nothing, the translator uses its labels.
;
;  $0200 code that is always there       $4000 window of the extended banks
;  $8000 tables and variables (this file) $C000 view A   $D800 cockpit   $E000 view B
;  $F000 colours -> "what is in this cell" of both views, $F400 lists of cells to hide
; ============================================================================
MAPWIN      EQU #4000           ; the maps of the planets are seen through the window
LUT_PLANET  EQU #8000           ; material -> tile: low bytes, at +128 high bytes; full cells, then the limb
LUT_GLOW    EQU #8200
LUT_NEBULA  EQU #8300
LUT_FIRE    EQU #8400
TILES       EQU #8800           ; 17 densities x 8 directions x 8 bytes
DUST        EQU #8C40           ; the grains, 4 bytes each
MSGBUF      EQU #8C80           ; message on the console
BLIPS       EQU #8CA0           ; radar blips, 4 bytes each
LINEBUF     EQU #8CC0           ; text being composed, 33 bytes
EXT_PLANET  EQU #8D00           ; limb tables
EXT_FIRE    EQU #8E00
EXT_CLOUD   EQU #8F00
STARLST     EQU #9000           ; addresses of stars and dots, 256 bytes per view
FONT        EQU #9200
BOLTS       EQU #9400
DUSTK       EQU #9600
DUSTSQ      EQU #9700
GAMEVARS    EQU #9800           ; variables of the game
DLIST       EQU #F400           ; cells to hide, 512 bytes per view: row | #C0, column, number
YLO         EQU #9900           ; line -> address in the view, low
YHI         EQU #9A00           ;                          page (of view A; view B: + #20)
YAT         EQU #9B00
OBJS        EQU #9C00
BITS        EQU #9E00
VARS        EQU #9E08
FTAB        EQU #9F00
FT_LAMP     EQU 48
POLYBUF     EQU #A100           ; 17 columns: page = column, 0..127 = line
SLOPES      EQU #A100           ; upper halves
DIVS        EQU #B200
DIVE        EQU #B300
SQLO        EQU #B400
SQHI        EQU #B500
SQ8         EQU #B600
MASKL       EQU #B700
MASKR       EQU #B800
FMASK       EQU #B900
SKYOBJ      EQU #BA00
STARS       EQU #BB00
DMG         EQU #BBC0
ROWBUF      EQU #BC00
GVARS       EQU #BC20
SPRLIST     EQU #BC98           ; balls and marks of the ship being drawn (up to $BDFF)
STACK       EQU #C000
FT_Y        EQU 128
FT_X        EQU 192

PERSPT      EQU #4000           ; bank SHIP
LOGT        EQU #4100
shadeHull   EQU #4200
shadeDark   EQU #4300
RCS         EQU #4000           ; bank LOGIC: upper half 24576/n
RSTEP       EQU #4100
NORMT       EQU #4100

MAPS_A      EQU 1               ; numbers of the banks of the maps
MAPS_B      EQU 2

; from the renderers that are native now
SO_CX       EQU 0
SO_CY       EQU 2
SO_R        EQU 4
SO_FLAGS    EQU 5
SO_BANK     EQU 6
SO_MAP      EQU 7
SO_LUT      EQU 9
SO_DUX      EQU 10
SO_DVX      EQU 12
SO_EXT      EQU 14
SO_EXTR     EQU 15
SO_SIZE     EQU 16
STARGRP     EQU 6
STARSPG     EQU 4
NDUST       EQU 7
VF_CROSS    EQU 1
VF_DUST     EQU 2
MSGLEN      EQU 24
NOTEXT      EQU 92
EDGECOL     EQU #45
PANEL       EQU 16
BK_TANK     EQU 0
BK_BONE     EQU 1
BK_SHINE    EQU 3
BK_HOLE     EQU 4
BK_SPOT     EQU 5
BK_SKULL    EQU 8
BK_EYE      EQU 9
BK_HUB      EQU 10
