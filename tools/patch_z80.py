"""patch_z80.py - makes ../z80 (the source tree for the translator) from ../original/source.
Every change of the game logic for the Atari is listed here; everything else stays as slvslvslv wrote it."""
import shutil, pathlib, re
R = pathlib.Path(__file__).resolve().parent.parent
Z = R / "z80"
Z.mkdir(exist_ok=True)
for q in Z.iterdir():
    shutil.rmtree(q) if q.is_dir() else q.unlink()
shutil.copytree(R / "original" / "source", Z, dirs_exist_ok=True)
for f in "diskloader loader start cells poly balls math frame overlay edges corridor tunnel hud luts input sunlit corner cornerset firecol invert".split():
    (Z / (f + ".asm")).unlink()
for f in ("unpack.inc", "build.sh"): (Z / f).unlink()
shutil.rmtree(Z / "graphics")

def edit(fn, *pairs):
    p = Z / fn
    s = p.read_text(encoding="utf8")
    for a, b in pairs:
        assert s.count(a) == 1, (fn, s.count(a), a)
        s = s.replace(a, b)
    p.write_text(s, encoding="utf8", newline="\n")

def cut(fn, a, b, new=""):
    p = Z / fn
    s = p.read_text(encoding="utf8")
    i = s.index(a); j = s.index(b, i)
    p.write_text(s[:i] + new + s[j:], encoding="utf8", newline="\n")

for f in ("mem.asm", "main.asm", "natives.asm", "macros.asm", "radar.asm"):
    shutil.copy(R / "tools" / "z80_atari" / f, Z / f)

edit("gamevars.asm", ("groupT:     DB 0                ; ticks until", "invY:       DB 0                ; 255 = up and down are exchanged\ngroupT:     DB 0                ; ticks until"))

# ---- ships: no colours; the shot has no colour either
edit("ship.asm",
     ("        ld a,(iy+O_FLASH)       ; just hit: white\n        or a\n        ld a,(iy+O_STYLE)\n        jr z,.col\n        dec (iy+O_FLASH)\n        ld a,#47\n.col:   LITON\n",
      "        ld a,(iy+O_FLASH)       ; just hit: white (here: all of its faces)\n        or a\n        jr z,.col\n        dec (iy+O_FLASH)\n        ld a,255\n.col:   ld (hitFlash),a\n"),
     ("        ld a,(iy+O_STYLE)\n        ld (polyBlit.attr+1),a\n        ld ix,SPRLIST\n", "        ld ix,SPRLIST\n"),
     ('        INCLUDE "marks.asm"\n        INCLUDE "data/marks.inc"\n', ""),
     (".put:   ld e,(hl)\n        inc hl\n        ld (de),a\n        ex af,af'", ".put:   ld e,(hl)\n        inc hl\n        ld c,a\n        ld a,(hitFlash)\n        or c\n        ld (de),a\n        ex af,af'"),
     )
# the size of a model comes from a small table of its own (the models are in another bank)
src = (Z / "data" / "models.asm").read_text(encoding="utf8")
names = re.findall(r"DW (M_\w+)", src[src.index("modelTab:"):])
heads = [re.search(r"^%s:\n\s+DB (\d+),\d+,(\d+)" % n, src, re.M).groups() for n in names]
edit("logic.asm",
     ("        add a,low modelTab\n        ld l,a\n        ld h,high modelTab\n        jr nc,.mt\n        inc h\n.mt:    ld e,(hl)\n        inc hl\n        ld d,(hl)\n        ld a,(de)               ; lattice step = 2016 >> m\n        inc de\n        inc de\n        dec a\n        ld b,a\n        ld a,(de)\n",
      "        add a,low modelHead\n        ld l,a\n        ld h,high modelHead\n        ld a,(hl)               ; lattice step = 2016 >> m\n        inc l\n        dec a\n        ld b,a\n        ld a,(hl)\n"),
     ("LODSCALE    EQU 22 ", "        ALIGN 32\nmodelHead:                      ; of every model: m, largest scale\n        DB " + ",".join("%s,%s" % h for h in heads) + "\nLODSCALE    EQU 22 "))
edit("data/marks.inc", ("        IF (low $) > 130\n        ALIGN 256\n        ENDIF\n", "        ALIGN 256\n"), ("        IF (low $) > 77\n        ALIGN 256\n        ENDIF\n", "        ALIGN 256\n"))
edit("data/music.inc", ("        IF low $ > 256-24\n        ALIGN 256\n        ENDIF\n", "        ALIGN 32\n"))

# ---- hot routines of the logic that are written by hand now (../atari/objects.asm)
cut("logic.asm", "; position += nose * speed\n", "; tumbling rocks turn")
cut("logic.asm", "; ---------------------------------------------------------------- everything turns around us", "turnWorld:")
cut("logic.asm", ".curve: ; A -> HL = rate in 8.8 units per tick", "turnWorld:")
cut("logic.asm", ".tick:  push bc\n        ld hl,(rateX)", "        ; whole units turn the view", "        call steerTicks\n")
edit("logic.asm", ("        ld (.tgX+1),hl\n", "        ld (axT),hl\n"), ("        ld (.tgY+1),hl\n        ld a,(dt)\n        ld b,a\n", "        ld (axT+2),hl\n"))
p = Z / "logic.asm"; s = p.read_text(encoding="utf8")
i = s.index("moveObjs:"); j = s.index(".still:", i)     # (our rotVec leaves IY alone)
p.write_text(s[:i] + s[i:j].replace("        ld iy,(curobj)\n", "") + s[j:], encoding="utf8", newline="\n")
s = p.read_text(encoding="utf8"); i = s.index("; list of visible objects in ORDER")
assert s.index("sortObjs:") - i < 200 and "\nsortObjs" in s
p.write_text(s[:i], encoding="utf8", newline="\n")

s = (Z / "logic.asm").read_text(encoding="utf8")
assert s.count("        call .curve\n") == 2
(Z / "logic.asm").write_text(s.replace("        call .curve\n", "        call stickCurve\n"), encoding="utf8", newline="\n")
# ---- hot routines of the ships (../atari/shipmath.asm)
cut("ship.asm", "; HL -> records: type (0 = end, 1 = plate", "; ---------------------------------------------------------------- painted details")
cut("ship.asm", "minmax: ld a,(nbox)", "PERSPMIN    EQU 40")
edit("ship.asm", ("        ld (perspective.bx1+1),a\n        ld (perspective.bx2+1),a\n", "        ld (centreX),a\n"),
     ("        ld (perspective.by1+1),a\n        ld (perspective.by2+1),a\n", "        ld (centreY),a\n"))
for f in ("ship.asm", "marks.asm"):
    s = (Z / f).read_text(encoding="utf8")
    for c in "xyz":
        s = re.sub(r"        SCALE[PN] cR%s,axR\n        SCALE[PN] cU%s,axU\n        SCALE[PN] cN%s,axN\n" % (c, c, c), "        call scale%s\n" % c.upper(), s)
    assert "SCALEP cR" not in s and "SCALEN cR" not in s, f
    (Z / f).write_text(s, encoding="utf8", newline="\n")

# ---- explosions
edit("boom.asm",
     ("        call fireColour\n        LITON\n", ""),
     ("        ld a,(LUT_GLOW+#100+14*8)\n        and #47\n        ld (polyBlit.attr+1),a\n", ""))
cut("boom.asm", "        ld a,(polyBlit.attr+1)  ; its colour", ".cell:  ld a,l ", "        or a\n        ret\n")

# ---- the sky that stands still: the list has row | #C0, column, number of cells
edit("game.asm",
     ("        ld (plot.note),a\n        call .cover", "        ld (plotNote),a\n        call .cover"),
     ("        ld a,#C9\n        ld (plot.note),a\n        xor a", "        ld a,#C9\n        ld (plotNote),a\n        xor a"),
     ("        ld a,#C9                ; they stand in the corners of their box\n        ld (.round),a", "        ld a,#C9                ; they stand in the corners of their box\n        ld (roundBox),a"),
     ("        xor a\n        ld (.round),a\n", "        xor a\n        ld (roundBox),a\n"),
     (".round: ret                     ; or NOP: the box is round, so are planets and suns\n        ld l,a\n",
      "        ld l,a\n        ld a,(roundBox)         ; <> 0: a box, 0: it is round, so are planets and suns\n        or a\n        scf\n        ret nz\n"),
     ("        ld a,drawSky.fix-drawSky.draw\n        ld (drawSky.mode+1),a\n", "        ld a,1\n        ld (skyMode),a\n"),
     (".hurt:  ld (.sp+1),sp           ; 16 rows: first column, last + 1\n        ld sp,DMG+32\n        ld hl,0\n        DUP 8\n        push hl\n        EDUP\n        dec hl\n        DUP 8\n        push hl\n        EDUP\n.sp:    ld sp,0\n",
      ".hurt:  ld hl,DMG               ; 16 rows: first column, last + 1\n        ld b,16\n        ld a,255\n.h1:    ld (hl),a\n        inc l\n        djnz .h1\n        ld b,16\n        xor a\n.h2:    ld (hl),a\n        inc l\n        djnz .h2\n"),
     (".run:   ld a,(de)               ; page of the colours: #D8 or #D9\n        or a\n        jr z,.found\n        inc de\n        ld h,a\n        ld a,(de)\n        inc de\n        ld l,a\n        and 31\n        ld c,a                  ; first column\n        add hl,hl\n        add hl,hl\n        add hl,hl\n        ld l,h                  ; #C0 + row\n",
      ".run:   ld a,(de)               ; #C0 + row\n        or a\n        jr z,.found\n        inc de\n        ld l,a\n        ld a,(de)\n        inc de\n        ld c,a                  ; first column\n"),
     )
s = (Z / "game.asm").read_text(encoding="utf8")
s = s.replace("        DW #C000+32*256", "        DW MAPWIN+32*256")
s += '''
; ---------------------------------------------------------------- key I: up and down change places
flyInput:
        call readInput
        call invertKey          ; carry: pressed just now
        call c,invFlip
        ld a,(invY)
        or a
        ret z
        ld hl,stY
        xor a
        sub (hl)
        ld (hl),a
        ret
invFlip:
        ld hl,invY
        ld a,(hl)
        cpl
        ld (hl),a
        or a
        ld hl,mInverted
        jr nz,.say
        ld hl,mNormal
.say:   ld c,#45
        jp say
'''
(Z / "game.asm").write_text(s, encoding="utf8", newline="\n")
edit("game.asm", ("gameLogic:\n        ld hl,(state)\n        jp (hl)\n", ""))
edit("texts.asm", ("mLost:      DB", 'mInverted:  DB "Y AXIS INVERTED",0\nmNormal:    DB "Y AXIS NORMAL",0\nmLost:      DB'),
     ('tOver:      DB', 'tVersion:   DB "ATARI",0\ntOver:      DB'),
     ('mJump:      DB "HYPERSPACE', 'mJump:      DB "HYPERSPACE'))

# ---- pictures come from another bank
edit("states.asm",
     ("        ld hl,artHud\n        ld de,PANEL*256\n        ld bc,#0820\n        call putBlock\n", "        call drawCockpit\n"),
     ("clearPanel:\n", "clearPanel:\n        call panelPlain\n"),
     ("        ld hl,artLogo\n        ld de,PANEL*256+1\n        ld bc,#061E\n        call putBlock\n", "        call drawLogo\n"),
     # the range is shown inverse when the laser reaches it (it was green)
     ("        ld c,#44\n        jr c,.pr\n        ld c,#42\n", "        ld c,#70\n        jr c,.pr\n        ld c,#42\n"),
     )
s = (Z / "states.asm").read_text(encoding="utf8")
s += '''
; the last line of the title page
titleText:
        ld hl,tFire
        ld de,#170B
        ld c,#45
        call printAt
        ld hl,tVersion
        ld de,#171B
        ld c,#43
        jp printAt
'''
(Z / "states.asm").write_text(s, encoding="utf8", newline="\n")
# a star that is too far away was red; it gets a mark
edit("station.asm", ("        call outside\n        call drawPage\n", "        call panelPlain         ; the menus stand where the cockpit was\n        call outside\n        call drawPage\n"),
     ("        ld a,44\n        jp planetSize\n", "        ld a,44\n        call planetSize\n        jp planetColors\n"),
     ("        ld a,46\n        jp planetSize\n", "        ld a,46\n        call planetSize\n        jp planetColors\n"),
     ("        ld c,UI_FAR             ; too far for this tank\n", "        ld a,'!'                ; too far for this tank (this was a red line)\n        ld (LINEBUF+31),a\n        ld c,UI_FAR\n"))

# ---- what several banks use lies in the memory that is always there
edit("marks.asm", ("ballNo: DB 0\n", ""), ("skullBack: DB 0\n", ""))
edit("game.asm", ("dStation: DB OT_MODEL,MD_STATION,ST_STATION,#47,255,AI_NONE,0,0,0,#81\n", ""))
edit("texts.asm", ("mLost:      DB", "dStation: DB OT_MODEL,MD_STATION,ST_STATION,#47,255,AI_NONE,0,0,0,#81\nmLost:      DB"))
edit("music.asm", ("        ld de,fxVol\n        ld bc,8\n        ldir\n", "        ld de,fxVol\n        ld b,8\n1:      ld a,(hl)\n        ld (de),a\n        inc hl\n        inc de\n        djnz 1B\n"))

# ---- music: the registers go to pokey.asm instead of the AY
cut("music.asm", "        ld hl,AYB\n        ld de,#FFBF", "; DE = period: a slow swing", "        jp pokeyOut\n\n")
cut("music.asm", "        ld de,ENVSLOW", "        ld a,(hl)\n        inc hl\n        ld (musicTick.speed+1),a")
for f in Z.glob("*.asm"):           # "jr nc,$+3" gets a label
    out = []
    n = 0
    lines = f.read_text(encoding="utf8").split("\n")
    want = 0
    for l in lines:
        if want == 1:
            want = 2
        elif want == 2:
            assert l[0].isspace(), l
            out.append("9:")
            want = 0
        if re.search(r"jr \w+,\$\+3", l):
            l = l.replace("$+3", "9F")
            want = 1
        out.append(l)
    f.write_text("\n".join(out), encoding="utf8", newline="\n")
print("z80 tree written")
