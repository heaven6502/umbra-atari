# the four fights at once: benches.sh [profile]
(python bench.py $1 & UMBRA_EMU=2 python bench.py $1 & UMBRA_EMU=3 python bench.py $1 & UMBRA_EMU=4 python bench.py $1 & wait) 2>&1
