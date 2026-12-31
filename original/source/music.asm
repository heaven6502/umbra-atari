; ============================================================================
;  Sound (bank 4): called by the interrupt, 50 times per second
;
;  Three voices play songs. Every voice has its own list of
;  patterns, so the lists may have different lengths and drift against each other.
;  An instrument is a little program, one step per frame: volume and flags, the noise
;  if it has any, semitones up or down. Effects take over the third voice.
;  IX, IY and the second register set belong to whoever was interrupted.
; ============================================================================
CH_ROWS     EQU 0               ; rows until the next note
CH_PTR      EQU 1               ; place in the pattern
CH_LIST     EQU 3               ; place in the list of patterns
CH_LOOP     EQU 5               ; where that list begins again
CH_TRANS    EQU 7
CH_LEN      EQU 8
CH_START    EQU 9               ; first step of the instrument
CH_STEP     EQU 11              ; this step
CH_NOTE     EQU 13
CH_SIZE     EQU 14
ENVSLOW     EQU 12000           ; 1.7 seconds up, 1.7 down

    MACRO VOICE n,ch
        ld hl,(ch+CH_STEP)
1:   ld a,(hl)
        inc hl
        or a
        jp p,2F
        and 127                 ; back to the start of the loop
        ld e,a
        ld d,0
        sbc hl,de
        jr 1B
2:   ld c,a
        and 15
        ld (AYB+8+n),a
        bit 4,c                 ; with noise
        jr z,3F
        res 3+n,b
        ld a,(hl)
        inc hl
        ld (AYB+6),a
3:      bit 5,c                 ; without tone; without both the envelope of the chip is meant
        jr z,5F
        bit 4,c
        jr nz,4F
        ld a,16
        ld (AYB+8+n),a
        jr 5F
4:      set n,b
5:   ld a,(ch+CH_NOTE)
        add a,(hl)
        inc hl
        ld (ch+CH_STEP),hl
        add a,a
        add a,low noteTab
        ld l,a
        ld h,high noteTab
        ld e,(hl)
        inc l
        ld d,(hl)
        bit 6,c
        call nz,vibrato
        ld (AYB+2*n),de
    ENDM

musicTick:
        ld a,(musReq)
        or a
        call nz,startSong
.count: ld a,1                  ; ---- a new row every few frames
        dec a
        jr nz,.same
        push ix
        ld ix,chA
        call row
        ld ix,chB
        call row
        ld ix,chC
        call row
        pop ix
.speed: ld a,6
.same:  ld (.count+1),a
        ld b,#38                ; B = mixer
        VOICE 0,chA
        VOICE 1,chB
        VOICE 2,chC
        ld a,b
        ld (AYB+7),a
        ; ---- effects
        ld a,(sfxReq)
        or a
        call nz,startFx
        ld a,(fxLeft)
        or a
        jr z,.engine
        call effect
        jr .chip
.engine:
        ld a,(roar)             ; no effect: the third voice may roar
        or a
        jr z,.chip
        ld c,a
        add a,3
        ld (AYB+10),a
        ld a,24
        sub c
        sub c
        ld (AYB+6),a
        ld a,(AYB+7)
        or %100
        and %011111
        ld (AYB+7),a
        ; ---- to the chip
.chip:
        ld hl,AYB
        ld de,#FFBF
        ld c,#FD
reg_=0
        DUP 11
        ld b,d
        ld a,reg_
        out (c),a
        ld b,e
        inc b
        outi
reg_=reg_+1
        EDUP
        ret

; DE = period: a slow swing around it
vibrato:
        ld a,(ticks)
        rrca
        and 3
        ld l,a
        ld a,e                  ; (table: 0, 1, 0, -1 -> two frames each)
        dec l
        jr nz,.n1
        add a,2
        jr nc,.ok
        inc d
        jr .ok
.n1:    dec l
        dec l
        jr nz,.ok
        sub 2
        jr nc,.ok
        dec d
.ok:    ld e,a
        ret

; the next row of voice IX
row:    dec (ix+CH_ROWS)
        ret nz
        ld l,(ix+CH_PTR)
        ld h,(ix+CH_PTR+1)
.next:  ld a,(hl)
        inc hl
        cp 96
        jr c,.note
        cp 112
        jr c,.ins
        cp 176
        jr c,.len
        jr nz,.end
        ld de,insNone           ; 176 = rest
        jr .play
.len:   sub 111                 ; 112..175: length of the following notes
        ld (ix+CH_LEN),a
        jr .next
.ins:   add a,a                 ; 96..111: instrument
        add a,low (insTab-192)
        ld e,a
        ld d,high insTab
        ld a,(de)
        ld (ix+CH_START),a
        inc e
        ld a,(de)
        ld (ix+CH_START+1),a
        jr .next
.note:  add a,(ix+CH_TRANS)
        ld (ix+CH_NOTE),a
        ld e,(ix+CH_START)
        ld d,(ix+CH_START+1)
.play:  ld (ix+CH_STEP),e
        ld (ix+CH_STEP+1),d
        ld a,(ix+CH_LEN)
        ld (ix+CH_ROWS),a
        ld (ix+CH_PTR),l
        ld (ix+CH_PTR+1),h
        ret
        ; ---- end of the pattern: what does the list say?
.end:   ld l,(ix+CH_LIST)
        ld h,(ix+CH_LIST+1)
.list:  ld a,(hl)
        inc hl
        cp 128
        jr c,.pattern
        cp 254
        jr nc,.loop
        sub 160                 ; 128..191: transpose
        ld (ix+CH_TRANS),a
        jr .list
.loop:  jr nz,.again
        ld (ix+CH_LOOP),l       ; 254: it goes on from here
        ld (ix+CH_LOOP+1),h
        jr .list
.again: ld l,(ix+CH_LOOP)       ; 255
        ld h,(ix+CH_LOOP+1)
        jp .list
.pattern:
        ld (ix+CH_LIST),l
        ld (ix+CH_LIST+1),h
        ld l,a
        ld h,0
        add hl,hl
        ld de,patTab
        add hl,de
        ld a,(hl)
        inc hl
        ld h,(hl)
        ld l,a
        jp .next

; A = number of the song
startSong:
        ld c,a
        xor a
        ld (musReq),a
        ld a,c
        ld hl,musNow            ; it is playing already
        cp (hl)
        ret z
        ld (hl),a
        ld l,a
        ld h,0
        ld d,h
        ld e,l
        add hl,hl
        add hl,de
        add hl,hl
        add hl,de               ; * 7
        ld de,songs-7
        add hl,de
        ld de,ENVSLOW           ; the envelope breathes slowly
        ld bc,#FFFD
        ld a,11
        out (c),a
        ld b,#BF
        out (c),e
        ld b,#FF
        inc a
        out (c),a
        ld b,#BF
        out (c),d
        ld b,#FF
        inc a
        out (c),a
        ld b,#BF
        ld a,14                 ; up and down for ever
        out (c),a
        ld a,(hl)
        inc hl
        ld (musicTick.speed+1),a
        ld a,1
        ld (musicTick.count+1),a
        ld de,chA
        ld b,3
.ch:    push bc
        ld c,(hl)
        inc hl
        ld b,(hl)
        inc hl
        push hl
        ex de,hl
        ld (hl),1               ; rows
        inc hl
        ld de,patEnd            ; pattern
        ld (hl),e
        inc hl
        ld (hl),d
        inc hl
        ld (hl),c               ; list, twice
        inc hl
        ld (hl),b
        inc hl
        ld (hl),c
        inc hl
        ld (hl),b
        inc hl
        ld (hl),0               ; transposition, length
        inc hl
        ld (hl),1
        inc hl
        inc hl
        inc hl
        ld de,insNone
        ld (hl),e
        inc hl
        ld (hl),d
        inc hl
        inc hl
        ex de,hl
        pop hl
        pop bc
        djnz .ch
        ret
patEnd: DB 255

; ---------------------------------------------------------------- effects
; A = number. The more important one wins
startFx:
        ld c,a
        xor a
        ld (sfxReq),a
        ld a,c
        add a,a
        add a,low (fxTab-2)
        ld l,a
        ld h,high fxTab
        ld a,(hl)
        inc l
        ld h,(hl)
        ld l,a                  ; HL -> rank, then the parts
        ld a,(fxLeft)
        or a
        ld a,(hl)
        inc hl
        jr z,.go
        ld c,a
        ld a,(fxRank)
        cp c
        ret z                   ; (the same or a lesser one starts anew only when it is over)
        ret nc
        ld a,c
.go:    ld (fxRank),a
        ld (fxNext),hl
        ld a,1
        ld (fxLeft),a
        ret

; parts: frames, volume * 16 + flags (1 = tone, 2 = noise), loss of volume per frame (4.4),
; period, its change per frame, noise * 8, its change. 0 = end
effect: dec a
        ld (fxLeft),a
        jr nz,.run
        ld hl,(fxNext)          ; next part
        ld a,(hl)
        or a
        ret z
        inc a
        ld (fxLeft),a
        inc hl
        ld de,fxVol
        ld bc,8
        ldir
        ld (fxNext),hl
        ld a,(fxVol)            ; the flags stay, the volume gets a fraction
        and 15
        ld (fxFlags),a
.run:   ld hl,fxVol
        ld a,(hl)
        rrca
        rrca
        rrca
        rrca
        and 15
        ld (AYB+10),a
        ld a,(hl)
        inc hl
        bit 7,(hl)              ; a negative loss makes it louder
        jr nz,.up
        sub (hl)
        jr nc,.v
        xor a
        jr .v
.up:    sub (hl)
        jr c,.v
        ld a,255
.v:     dec hl
        ld (hl),a
        ld hl,(fxPer)
        ld de,(fxSlide)
        ld a,h
        and 15
        ld h,a
        ld (AYB+4),hl
        add hl,de
        ld (fxPer),hl
        ld a,(AYB+7)
        or %100100              ; voice C off
        ld b,a
        ld a,(fxFlags)
        rra
        jr nc,.nt
        res 2,b
.nt:    rra
        jr nc,.nn
        res 5,b
        ld hl,fxNoise
        ld a,(hl)
        ld c,a
        rrca
        rrca
        rrca
        and 31
        ld (AYB+6),a
        ld a,c
        inc hl
        add a,(hl)
        dec hl
        ld (hl),a
.nn:    ld a,b
        ld (AYB+7),a
        ret

fxLeft:  DB 0
fxRank:  DB 0
fxNext:  DW 0
fxFlags: DB 0
fxVol:   DB 0,0                 ; these eight are one block
fxPer:   DW 0
fxSlide: DW 0
fxNoise: DB 0,0
musNow:  DB 0
AYB:     DS 14                  ; what the chip gets
chA:     DB 1
         DW patEnd,listNone,listNone
         DB 0,1
         DW insNone,insNone
         DB 0
chB:     DB 1
         DW patEnd,listNone,listNone
         DB 0,1
         DW insNone,insNone
         DB 0
chC:     DB 1
         DW patEnd,listNone,listNone
         DB 0,1
         DW insNone,insNone
         DB 0
        INCLUDE "data/music.inc"
