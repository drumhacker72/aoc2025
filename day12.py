#!/usr/bin/python

import fileinput
from multiprocessing import Pool

shapes = []
regions = []
with fileinput.input() as f:
    shape_i = 0
    while True:
        line = f.readline()
        if line.rstrip() != f"{shape_i}:":
            break
        shape = []
        for line in f:
            line = line.rstrip()
            if not line:
                break
            assert len(line) == 3
            shape += [tuple(c == '#' for c in line)]
        assert len(shape) == 3
        shapes += [tuple(shape)]
        shape_i += 1
    for line in [line, *f]:
        line = line.rstrip()
        px = line.find('x')
        pc = line.find(':')
        width = int(line[:px])
        height = int(line[px+1:pc])
        counts = [int(n) for n in line[pc+2:].split(' ')]
        regions += [((width, height), counts)]

sizes = [sum([sum(row) for row in shape]) for shape in shapes]

def t(s):
    return tuple(zip(*s))
def r(s):
    return t(reversed(s))
shapes = [list({s, r(s), r(r(s)), r(r(r(s))), t(s), r(t(s)), r(r(t(s))), r(r(r(t(s))))})
          for s in shapes]

def num_fits(region):
    (w, h), counts = region

    a = {}
    b = {}

    for y in range(h-2):
        for x in range(w-2):
            for si in range(len(shapes)):
                for vi in range(len(shapes[si])):
                    b[((x, y), (si, vi))] = []
                    for dy in range(3):
                        for dx in range(3):
                            if shapes[si][vi][dy][dx]:
                                a.setdefault((x+dx, y+dy), set()).add(((x, y), (si, vi)))
                                b[((x, y), (si, vi))].append((x+dx, y+dy))
    
    # https://www.cs.mcgill.ca/~aassaf9/python/algorithm_x.html
    def solve():
        if sum(counts) == 0:
            return True
        aa = [p for p in a if any([counts[si] for (_, (si, _)) in a[p]])]
        needed = sum([sizes[si] * counts[si] for si in range(len(shapes))])
        if len(aa) < needed:
            return False
        p = min(aa, key=lambda p: len(a[p]))
        for r in list(a[p]):
            _, (si, _) = r
            if counts[si]:
                counts[si] -= 1
                cols = select(r)
                if solve():
                    return True
                deselect(r, cols)
                counts[si] += 1
        return False
    def select(r):
        cols = []
        for j in b[r]:
            for i in a[j]:
                for k in b[i]:
                    if k != j:
                        a[k].remove(i)
            cols.append(a.pop(j))
        return cols
    def deselect(r, cols):
        for j in reversed(b[r]):
            a[j] = cols.pop()
            for i in a[j]:
                for k in b[i]:
                    if k != j:
                        a[k].add(i)
    found = solve()
    print(found)
    return found

with Pool() as p:
    fits = p.map(num_fits, regions)
print(sum(fits))
