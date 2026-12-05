"""Exact six-mark full-block inclusion-exclusion and exterior odds."""
from itertools import combinations
from random import Random

from check_support_exclusive import determinant


def gram(columns):
    return [[sum(v[i]*v[j] for v in columns) for j in range(6)] for i in range(6)]


def check(seed, bridges, aligned=False):
    rng = Random(seed)
    units = [tuple(int(j == i) for j in range(6)) for i in range(6)]
    extras = [tuple(rng.randrange(1, 4) if j//3 == side else 0 for j in range(6))
              for side in [0, 1, 0, 1]]
    for i in range(bridges):
        extras.append(tuple(int(j == i or j == 3+i) for j in range(6)))
    u, v = [[rng.randrange(-3, 4) for _ in range(6)] for _ in range(2)]
    base = units + extras
    S = gram(base)
    if aligned:
        # After whitening, the plane meets both complementary ranges:
        # G* S^{-1} S e4 = 0 and H* S^{-1} S e1 = 0.
        left = [r[3] for r in S]
        right = [r[0] for r in S]
        u = [a + 2*b for a,b in zip(left,right)]
        v = [2*a - b for a,b in zip(left,right)]
    assert sum(S[i][j+3] != 0 for i in range(3) for j in range(3)) == bridges
    x, y = len(base), len(base)+1
    columns = base + [u, v]
    direct = [0]*4
    collision = 0
    for basis in combinations(range(len(columns)), 6):
        w = determinant([columns[i] for i in basis])**2
        g = all(i in basis for i in (0, 1, 2))
        h = all(i in basis for i in (3, 4, 5))
        if g and h:
            collision += w
        if not (g or h):
            direct[int(x in basis) + 2*int(y in basis)] += w
    assert collision == 1
    values = []
    for mask in range(4):
        matrix = gram(base + ([u] if mask & 1 else []) + ([v] if mask & 2 else []))
        left = [r[:3] for r in matrix[:3]]
        right = [r[3:] for r in matrix[3:]]
        values.append(determinant(matrix)-determinant(left)-determinant(right)+1)
    accumulated = [sum(w for bit,w in enumerate(direct) if bit & mask == bit)
                   for mask in range(4)]
    assert values == accumulated
    if bridges <= 2 or aligned:
        a,b,c,d = direct
        assert min(direct) > 0 and b*c >= a*d


if __name__ == '__main__':
    for seed in range(6):
        for bridges in (1, 2, 3):
            check(seed, bridges)
            check(seed, bridges, aligned=True)
    print("Verified 144 determinant evaluations and 30 positive-collision odds checks.")
