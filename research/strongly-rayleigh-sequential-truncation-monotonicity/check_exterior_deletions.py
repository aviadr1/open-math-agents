"""Full-regression certificate for a fifteen-site rank-six basis law."""
from collections import Counter
from itertools import combinations
from random import Random

from check_support_exclusive import determinant


def verify():
    e = [[int(i == j) for j in range(3)] for i in range(3)]
    groups = [v+[0,0,0] for v in e]
    groups += [v+[(i+1)*x for x in v] for i,v in enumerate(e)]
    groups += [v+[-v[k]+2*v[(k+1)%3] for k in range(3)] for v in e]
    rng = Random(23)
    cols = groups+[[rng.randint(-3,3) for _ in range(6)] for i in range(6)]
    table, collisions = Counter(), set()
    for basis in combinations(range(len(cols)), 6):
        w = determinant([cols[i] for i in basis])**2
        fail = tuple(i for i in range(3) if all(3*i+j in basis for j in range(3)))
        if w and len(fail) == 2:
            collisions.add(fail)
        if not fail:
            table[sum(1 << (i-9) for i in basis if i >= 9)] += w
    assert len(collisions) == 3
    gaps = []
    for i,j in combinations(range(6),2):
        test = (1 << i) | (1 << j)
        for deleted in range(64):
            if test & deleted:
                continue
            cells = [0]*4
            for pattern,w in table.items():
                if not pattern & deleted:
                    cell = ((pattern >> i)&1)+2*((pattern >> j)&1)
                    cells[cell] += w
            a,b,c,d = cells
            assert b*c > a*d
            gaps.append(b*c-a*d)
    assert len(gaps) == 240
    print("All 240 deletion gaps strictly positive; minimum unnormalized gap:", min(gaps))


if __name__ == "__main__":
    verify()
