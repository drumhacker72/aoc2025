#!/usr/bin/python

import fileinput
import re
from z3 import *

count1 = 0
count2 = 0
for line in fileinput.input():
    m = re.search(r'\[([.#]+)\]', line)
    indicators = [1 if c == '#' else 0 for c in m[1]]
    buttons = []
    for m in re.finditer(r'\((\d(?:,\d)*)\)', line):
        buttons += [[int(n) for n in m[1].split(',')]]
    m = re.search(r'\{(\d+(?:,\d+)*)\}', line)
    joltages = [int(n) for n in m[1].split(',')]

    n = len(indicators)
    assert n == len(joltages)

    presses = [Int(f"P_{b+1}") for b in range(len(buttons))]
    wirings = [Sum([presses[b]
                    for b in range(len(buttons))
                    if i in buttons[b]])
               for i in range(n)]

    o1 = Optimize()
    o1.add([p >= 0 for p in presses])
    o1.add([wirings[i] % 2 == indicators[i] for i in range(n)])
    o1.minimize(Sum(presses))
    o1.check()
    count1 += o1.model().eval(Sum(presses)).as_long()

    o2 = Optimize()
    o2.add([p >= 0 for p in presses])
    o2.add([wirings[i] == joltages[i] for i in range(n)])
    o2.minimize(Sum(presses))
    o2.check()
    count2 += o2.model().eval(Sum(presses)).as_long()
print(count1)
print(count2)
