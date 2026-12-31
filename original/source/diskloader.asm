; Umbra +3DOS loader. The BASIC entry loads this at #BE00 and calls it.
        DEVICE NONE
        ORG #BE00

BANKM       EQU #5B5C
DOS_OPEN    EQU #0106
DOS_CLOSE   EQU #0109
DOS_READ    EQU #0112
DOS_SET1346 EQU #013F
MOTOR_OFF   EQU #019C

        INCLUDE "disklayout.inc"

SCRATCH     EQU #8000
PACKED1     EQU SCRATCH
PACKED7     EQU PACKED1 + SIZE1
PACKED5     EQU PACKED7 + SIZE7
PACKED2     EQU #6000
        ASSERT PACKED5 + SIZE5 < #BD00
        ASSERT PACKED2 + SIZE2 <= #8000
        ASSERT SIZE2 <= #1B00

entry:
        di
        ld sp,#BE00
        call pageDOS

        ; Keep the DOS cache and its minimal RAM disk in page 1 until the
        ; last read. Page 7 remains the DOS workspace until then.
        ld de,#001C
        ld hl,#1C04
        call DOS_SET1346
        jp nc,diskError

        ld hl,dataFile
        ld bc,#0001             ; file 0, exclusive read
        ld de,#0002             ; open at byte zero, fail if missing
        call DOS_OPEN
        jp nc,diskError

        ld hl,#4000
        ld de,6912
        call read

        ld hl,earlyPages
.next:
        ld a,(hl)
        inc hl
        cp #FF
        jr z,.staged
        ld e,(hl)
        inc hl
        ld d,(hl)
        inc hl
        push hl
        push af
        ld hl,SCRATCH
        call read
        di
        pop af
        call pageGame
        ld hl,SCRATCH
        ld de,#C000
        call unpack
        call progress
        call pageDOS
        pop hl
        jr .next

.staged:
        ld hl,PACKED1
        ld de,SIZE1+SIZE7+SIZE5
        call read
        ld hl,PACKED2
        ld de,SIZE2
        call read
        ld b,0
        call DOS_CLOSE
        jp nc,diskError
        call MOTOR_OFF
        di

        ld a,1
        call pageGame
        ld hl,PACKED1
        ld de,#C000
        call unpack
        call progress

        ld a,7
        call pageGame
        ld hl,PACKED7
        ld de,#C000
        call unpack
        call progress

        ; Move the final packed block into page 7's screen before
        ; restoring the fixed pages. Umbra clears both screens at entry.
        ld hl,PACKED2
        ld de,#C000
        ld bc,SIZE2
        ldir
        ld hl,PACKED5
        ld de,#5B00
        call unpack
        call progress
        ld hl,#C000
        ld de,#8000
        call unpack
        call progress

        xor a
        call pageGame
        jp GAME_START

read:
        ld bc,0                 ; file 0, address in a fixed page
        call DOS_READ
        ret c
diskError:
        call MOTOR_OFF
        di
        ld a,2
        out (#FE),a
        halt

pageDOS:
        ld bc,#7FFD
        ld a,#07                ; ROM 2, page 7, screen 5
        ld (BANKM),a
        out (c),a
        ei
        ret

pageGame:
        ld bc,#7FFD
        or #10                  ; ROM 3, screen 5, paging enabled
        out (c),a
        ret

progress:
.bar:   ld hl,#5AE4
        ld b,3
.paint: ld (hl),#46
        inc l
        djnz .paint
        ld (.bar+1),hl
        ret

dataFile:
        DB "A:UMBRA.DAT",#FF
earlyPages:
        DB 0
        DW SIZE0
        DB 3
        DW SIZE3
        DB 4
        DW SIZE4
        DB 6
        DW SIZE6
        DB #FF

        INCLUDE "unpack.inc"
        ASSERT $ < #BFE0
