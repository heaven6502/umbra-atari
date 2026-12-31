import sys, re, run, play as P
L=run.LAB; L.clear()
for l in open(run.U + 'build/before/umbra.lab'):
    m = re.match(r'([0-9A-F]+)\s+([0-9A-F]+)\s+(\S+)', l)
    if m: L[m[3]] = int(m[2], 16)
P.U = run.U + 'build/before/'
s=open('systems.py').read().replace("'sys%d.png'","'old%d.png'"); exec(s)
