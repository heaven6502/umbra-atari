# four autopilots at once, $1 seconds
(python pilot.py $1 1 & UMBRA_EMU=2 python pilot.py $1 2 & UMBRA_EMU=3 python pilot.py $1 3 mortal & UMBRA_EMU=4 python pilot.py $1 4 & wait) 2>&1 | cut -c1-1200
