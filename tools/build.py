"""build.py - makes umbra.xex:  python build.py [-t]   (-t: translate the Z80 source again, too)"""
import os, subprocess, sys, pathlib
R = pathlib.Path(__file__).resolve().parent.parent
A, G = R / "atari", R / "atari/gen"
(R / "build").mkdir(exist_ok=True)
MADS = os.environ.get("MADS", str(R.parent.parent / "mads.exe"))
def run(*c, cwd=R / "tools"):
    r = subprocess.run(c, cwd=cwd, capture_output=True, text=True, errors="replace")
    t = r.stdout + r.stderr
    if r.returncode: sys.exit(t[-6000:])
    return t
if "-t" in sys.argv or not (G / "game_asm.asm").exists():
    print(run(sys.executable, "patch_z80.py"), run(sys.executable, "translate.py"))
print(run(sys.executable, "tables.py"))
run("node", "title_tune.js")
print(run(sys.executable, "help_pages.py"))
b = bytearray((R / "z80/main8000.bin").read_bytes())
b[0x800:0x800 + 1088] = (G / "tile_lines.bin").read_bytes()
(G / "main8000_atari.bin").write_bytes(b)
run(MADS, "common_only.asm", "-c", "-o:gen/common.bin", cwd=A)
t = run(MADS, "main.asm", "-c", "-o:../build/umbra_raw.xex", "-l:../build/umbra.lst", "-t:../build/umbra.lab", cwd=A)
print("\n".join(l for l in t.split("\n") if "ends" in l or "warn" in l.lower()))
print(run(sys.executable, "pack.py"))
print("umbra.xex", (R / "umbra.xex").stat().st_size)
