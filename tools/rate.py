"""rate.py <frames> - pictures per second now (flips of the shown view)"""
import sys
from run import *
def rate(a, n=200):
    c = 0; o = a.peek(LAB['shown_view'])[0]; steps = []; last = 0
    for i in range(n):
        a.frame(1); v = a.peek(LAB['shown_view'])[0]
        if v != o: c += 1; o = v; steps.append(i - last); last = i
    return c * 50 / n, steps
if __name__ == '__main__':
    with connect() as a: print(rate(a, int(sys.argv[1])))
