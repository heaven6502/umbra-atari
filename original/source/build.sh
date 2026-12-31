#!/bin/sh
# Draws the graphics, compiles the game and packs it onto a tape. Needs python3 with numpy, and sjasmplus.
set -e
cd "$(dirname "$0")"
for t in gen_tables art marks tunnel sprites; do python3 graphics/$t.py; done
${SJASMPLUS:-sjasmplus} --nologo --sym=umbra.sym main.asm
python3 graphics/tape.py
