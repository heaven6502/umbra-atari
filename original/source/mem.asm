; ============================================================================
;  Memory map
;
;  bank 5  #4000 screen A   #5B00 free RAM (contended, fine for tables)
;  bank 2  #8000 kernel code, hot tables, polygon buffer, stack (never contended)
;  #C000   paged: back buffer (5/7), models and flight (0), art (4), game (6), balls (7),
;          maps (1/3). Code sits in the even banks: the ULA slows the odd ones down
;          (on a +2A and +3 it slows banks 4 to 7 down: that costs about the same)
; ============================================================================

; ---- bank 5 behind the screen
DUSTK       EQU #5B00           ; depth -> magnification; at +128 and +192: where a grain leaves the view
LUT_PLANET  EQU #5C00           ; 6 pages
LUT_GLOW    EQU #6200           ; 3 pages, fire and suns
LUT_NEBULA  EQU #6500           ; 3 pages
TILES       EQU #6800           ; 17 densities x 8 directions x 8 bytes
DUST        EQU #6C40           ; the grains, 4 bytes each
MSGBUF      EQU #6C80           ; message on the console
BLIPS       EQU #6CA0           ; radar blips, 4 bytes each
LINEBUF     EQU #6CC0           ; text being composed, 33 bytes
EXT_PLANET  EQU #6D00           ; limb tables
EXT_FIRE    EQU #6E00           ; explosions
EXT_CLOUD   EQU #6F00           ; suns; nebulae and galaxies have theirs in the same page, it begins at 0
STARLST     EQU #7000           ; addresses of stars and dots, 256 bytes per screen, filled downwards
FONT        EQU #7200           ; our own letters, 32..95
BOLTS       EQU #7400           ; laser bolts, cells drawn in advance
DLIST       EQU #7600           ; cells to hide, 512 bytes per screen
HUDCODE     EQU #7A00
DUSTSQ      EQU #7F00           ; n*n/32

; ---- bank 2
YLO         EQU #9900           ; line -> screen address, low
YHI         EQU #9A00           ;                         page
YAT         EQU #9B00           ;                         attribute page
OBJS        EQU #9C00           ; objects, 64 bytes each
BITS        EQU #9E00           ; single pixels
VARS        EQU #9E08           ; variables
FTAB        EQU #9F00           ; faces and vertices of the object being drawn
FT_LAMP     EQU 48              ; lamps 0..5; the 7th is face number 61 = always visible
EDGEENT     EQU #A000           ; entries of the unrolled edge loops by number of lines
POLYBUF     EQU #A100           ; 17 columns: page = column, 0..127 = line
SLOPES      EQU #A100           ; upper halves: page + lines, 192 + dx -> dx*32/lines
DIVS        EQU #B200           ; (x+128)/2 -> x/8 clipped to 0..32
DIVE        EQU #B300           ; the same, rounded up
SQLO        EQU #B400           ; n*n/8, signed index
SQHI        EQU #B500
SQ8         EQU #B600           ; n*n/128
MASKL       EQU #B700           ; n covered pixels, right aligned (n clamped to 0..8)
MASKR       EQU #B800           ; n covered pixels, left aligned
FMASK       EQU #B900           ; x fraction (top 3 bits) -> pixels from x to the right
SKYOBJ      EQU #BA00           ; sky objects and the stars
STARS       EQU #BB00
DMG         EQU #BBC0           ; covered cells of the 16 rows: first column; last + 1. The low byte counts
ROWBUF      EQU #BC00           ; 32 bytes, page aligned
GVARS       EQU #BC20           ; more variables
SPRLIST     EQU #BC98           ; balls and marks of the ship being drawn
COLTAB      EQU #BD00           ; 64 bytes, page aligned, second copy at +64
IM2JP       EQU #BDBD
IM2TAB      EQU #BE00           ; 257 bytes of #BD
ISRSTK      EQU #BE00           ; 64 bytes below the interrupt table
STACK       EQU #C000

GAMEBANK    EQU 6

; ---- bank 0
PERSPT      EQU #C000           ; perspective factor by depth offset
LOGT        EQU #C100           ; logarithm of |n|
shadeHull   EQU #C200           ; light -> dither pattern
shadeDark   EQU #C300
RCS         EQU #C400           ; upper half: 24576/n
RCPT        EQU #C400           ; lower half: lines of an edge -> 1024, 2048 or 4096 / lines
EXPAND      EQU #C500           ; packed pattern -> byte for even lines, odd lines, even lines
SINE        EQU #C800           ; 63 * sin
RSTEP       EQU #C900           ; radius -> scale of a planet's map (128 bytes)
NORMT       EQU #C900           ; upper half: 128 / length

; ---- bank 7, behind the second screen: pre-rendered balls (the ones that can be reached
;      together with either screen)
BALLART     EQU #DB00

; ---- bank 4
ARTBANK     EQU 4
TILES2      EQU #C000           ; copy of the tiles for repairs by the interrupt routine

MAPS_A      EQU 1               ; banks of the maps
MAPS_B      EQU 3
