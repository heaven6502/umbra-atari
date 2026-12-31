; ============================================================================
;  Colour for the lower 64 lines: players and missiles lie over the bitmap (resident part: the interrupt).
;  In GR.8 a player gives its hue to the lit pixels; their luminance is that of COLPF1. The black around them gets
;  the hue at luminance 0, a faint tint, so the shapes follow the picture (tools/tables.py: pm_hud, pm_title).
;  All objects have fourfold width: one bit of a player or missile = one column of characters.
;  The four missiles are one more colour (fifth player, COLPF3). The DMA runs in these 64 lines only
; ============================================================================
PM_MEMORY       = $3000                 ; one line resolution; only $3300-$37FF is used
COLOR_LINE      = 161                   ; first line of the cockpit = first byte of the shapes that shows
FIRST_VCOUNT    = [COLOR_LINE-1]/2      ; the blank line above it
END_VCOUNT      = FIRST_VCOUNT+32       ; the blank line below
HUE_CYAN        = $90
HUE_GREEN       = $B0
HUE_RED         = $20
HUE_YELLOW      = $E0
HUE_MAGENTA     = $40
HUE_WHITE       = $00
HUD_LUMINANCE   = $0A
VIEW_LUMINANCE  = $0E

; every 8 lines, on the last (empty) line of a row of characters: colours of the next row
cockpit_colors
        pha
        txa
        pha
        lda VCOUNT                      ; it says which row this is: nothing to count, nothing to lose
        lsr @
        lsr @
        tax
        lda left_hue-FIRST_VCOUNT/4,x
        sta COLPM0
        lda right_hue-FIRST_VCOUNT/4,x
        sta COLPM3
        lda row_job-FIRST_VCOUNT/4,x
        bne cockpit_job
color_exit
        pla
        tax
        pla
        rti
cockpit_job
        bmi cockpit_frame
        lsr @
        bcs cockpit_radar
        lsr @
        bcs cockpit_target
        lsr @
        bcs cockpit_course
colors_end                              ; below the last line: everything as the view needs it
        lda #0
        sta GRACTL
        lda #$21
        sta DMACTL
        lda #VIEW_LUMINANCE
        sta COLPF1
        bne color_exit
cockpit_frame                           ; above the first row: the edge of the console, all in one colour
        lda #$3D
        sta DMACTL
        lda #3
        sta GRACTL
        lda #HUD_LUMINANCE
        sta COLPF1
        lda #HUE_CYAN
        sta COLPM1
        sta COLPM2
        sta COLPF3
        lda #64+4*3                     ; the gauges begin in column 3
        sta HPOSP0
        bne color_exit
cockpit_radar
        lda #HUE_GREEN
        sta COLPM1
        sta COLPM2
        bne color_exit
cockpit_target                          ; name and hull of the target begin in column 0
        lda #64
        sta HPOSP0
        bne color_exit
cockpit_course
        lda #HUE_YELLOW
        sta COLPF3
        bne color_exit
; row               0 console   1 shield   2 hull      3 heat     4 fuel      5 range    6 target    7 its hull  end
left_hue        dta HUE_CYAN,   HUE_CYAN,  HUE_GREEN,  HUE_RED,   HUE_YELLOW, HUE_RED,   HUE_YELLOW, HUE_RED,    0
right_hue       dta HUE_CYAN,   HUE_GREEN, HUE_YELLOW, HUE_YELLOW,HUE_WHITE,  HUE_WHITE, HUE_YELLOW, HUE_YELLOW, 0
row_job         dta $80,        1,         0,          0,         0,          0,         2,          4,          8

; the title. Interrupt 1, the blank line above: the DMA, nothing else, it must be over before the next one. Interrupt 2 stays for the whole logo: title_kernel.asm
FIRST_BAND      = FIRST_VCOUNT/2        ; VCOUNT / 2 in band 1
title_colors
        pha
        lda VCOUNT                      ; the blank line below has an interrupt, too: nothing to do there
        cmp #END_VCOUNT
        bcs title_colors_end
        lda #$3D
        sta DMACTL
        lda #3
        sta GRACTL
        lda #<title_kernel              ; the next interrupt goes straight there: it has no cycle to lose
        sta color_interrupt+1
        lda #>title_kernel
        sta color_interrupt+2
title_colors_end
        pla
        rti

; docked: two pairs of overlaid players lie on the halves of the planet. Every 2 lines they move along its edge;
; the text below the view gets its full brightness back
docked_colors
        pha
        txa
        pha
        tya
        pha
        ldx VCOUNT                      ; 16 = before line 2 of the view
places_left
        lda PLANET_PLACES-15,x          ; (never crosses a page: always the same time)
places_right
        ldy PLANET_PLACES+$40-15,x
        sta WSYNC
        sta HPOSP0
        sta HPOSP0+1
        sty HPOSP0+2
        sty HPOSP0+3
        cpx #FIRST_VCOUNT
        bcc docked_exit
        lda #VIEW_LUMINANCE
        sta COLPF1
docked_exit
        pla
        tay
        pla
        tax
        pla
        rti
; called by the vertical blank together with the change of the view: planet and colours change in the same moment
show_planet
        lda planet_memory
        sta PMBASE
        ldx planet_next                 ; 1 beside the station, 2 star map
        lda planet_table-1,x
        sta planet_top_left+1
        sec
        sbc #15
        sta places_left+1
        clc
        adc #$40
        sta places_right+1
        adc #15
        sta planet_top_right+1
        lda planet_color_1
        sta COLPM0
        sta COLPM2
        lda planet_color_2
        sta COLPM1
        sta COLPM3
        lda #DOCKED_LUMINANCE
        sta view_luminance
        lda #2                          ; players only
        sta GRACTL
        lda #$39
        sta DMACTL
        rts
; every vertical blank: back to the top of the disc
planet_top
planet_top_left
        lda PLANET_PLACES
        sta HPOSP0
        sta HPOSP0+1
planet_top_right
        lda PLANET_PLACES+$40
        sta HPOSP0+2
        sta HPOSP0+3
        rts
planet_table    dta <PLANET_PLACES,<[PLANET_PLACES+$80]
DOCKED_LUMINANCE = $0C
PLANET_PLACES   = $3110                 ; left, right beside the station, left, right in the star map: one byte per 2 lines
PM_MEMORY_2     = $3800                 ; a second set of shapes: $3C00-$3FFF
planet_next     dta 0                   ; what the next picture shows, 0 = no planet to colour
planet_wanted   dta 0                   ; the same, but its shapes are not made yet
planet_other    dta 0                   ; the view that is not drawn now still needs the interrupts of this planet
planet_memory   dta >PM_MEMORY          ; page of its shapes
planet_color_1  dta 0
planet_color_2  dta 0
view_luminance  dta VIEW_LUMINANCE
