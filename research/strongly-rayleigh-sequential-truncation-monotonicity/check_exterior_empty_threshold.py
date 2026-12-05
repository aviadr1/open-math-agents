"""Exact all-field regression threshold for a two-hole exterior with stable comparison."""
from fractions import Fraction as F
from itertools import combinations, product
from math import prod

from two_count_sdp import solve_unique
from vamos_two_caps import mask


def thresholds(b, d):
    """Return the absolute regression threshold and its minimizing pair and fields.

    Inputs are the singleton and pair masses. A nonzero quadratic part and a
    real stable comparison with these nonempty coefficients are assumed.
    """
    b = list(map(F, b))
    d = [list(map(F, row)) for row in d]
    n = len(b)
    best = None
    for i, j in combinations(range(n), 2):
        pair = d[i][j]
        if not pair:
            continue
        outside = [k for k in range(n) if k not in (i, j)]
        slope = [(b[i]*d[j][k]+b[j]*d[i][k])/pair-b[k] for k in outside]
        hessian = [[(d[i][k]*d[j][l]+d[j][k]*d[i][l])/pair-d[k][l]
                    for l in outside] for k in outside]
        m = len(outside)
        found = False
        for size in range(m+1):
            for face in combinations(range(m), size):
                # Among minimizers choose one of smallest positive support.
                # A singular face Hessian would permit sliding to a smaller face.
                try:
                    free = solve_unique([[hessian[k][l] for l in face] for k in face],
                                        [-slope[k] for k in face]) if face else []
                except ValueError:
                    continue
                x = [F(0)]*m
                for k, value in zip(face, free):
                    x[k] = value
                grad = [s + sum(h*t for h, t in zip(row, x)) for s, row in zip(slope, hessian)]
                if any(t < 0 for t in x+grad):
                    continue
                fields = dict(zip(outside, x))
                # At stationarity x.H.x = -slope.x, so the minimized polynomial simplifies.
                a = b[i]*b[j]/pair + sum(s*t for s, t in zip(slope, x))/2
                if best is None or a < best[0]:
                    best = (a, (i, j), fields)
                found = True
                break
            if found:
                break
        assert found, "the table must have a stable comparison"
    if best is None:
        raise ValueError("the threshold is infinite for affine data")
    return best


def vamos_example():
    nonbases = {mask(int(d)-1 for d in s) for s in ("1234", "1256", "1278", "3456", "5678")}
    bases = [mask(s) for s in combinations(range(8), 4) if mask(s) not in nonbases]
    hands = [mask(s) for s in ((0,2,8,11), (1,4,9,13), (3,6,10,14))]
    visible = (5,7,12,15)
    cells = {}
    for first, second in product(bases, repeat=2):
        holes = first | (second << 8)
        if any((hand & holes).bit_count() < 2 for hand in hands):
            continue
        key = tuple(i for i, site in enumerate(visible) if holes & (1 << site))
        cells[key] = cells.get(key, 0) + prod(i%3+1 for i in range(16) if holes & (1 << i))
    b = [cells[i,] for i in range(4)]
    d = [[cells.get(tuple(sorted((i, j))), 0) for j in range(4)] for i in range(4)]
    v = solve_unique(d, b)
    stable = sum(x*y for x, y in zip(v, b))/2
    reg, pair, field = thresholds(b, d)
    assert (cells[()], stable, reg) == (24156, F(318411141958008,10332317669), F(12385242,307))
    print("Three-cap Vamos table: empty", cells[()], "stability", stable, "regression", reg,
          "pair", pair, "outside fields", list(map(str,field.values())))


if __name__ == "__main__":
    d = [[int(i != j) for j in range(4)] for i in range(4)]
    assert thresholds([1,1,1,3], d) == (F(3,4), (0,1), {2:F(0), 3:F(1,2)})
    # A singular quadratic with duplicate directions.
    split = [0,1,2,3,3]
    assert thresholds([1,1,1,3,3], [[d[i][j] for j in split] for i in split])[0] == F(3,4)
    for weights in product(range(1,4), repeat=3):
        p, q, r = weights
        matrix = [[0,p,q],[p,0,r],[q,r,0]]
        for v in product(range(-1,3), repeat=3):
            b = [sum(a*y for a,y in zip(row,v)) for row in matrix]
            stable = F(sum(x*y for x,y in zip(b,v)), 2)
            if min(b) < 0 or stable < 0:
                continue
            reg = thresholds(b, matrix)[0]
            assert reg == stable + min(F(matrix[i][k]*matrix[j][k],matrix[i][j])*max(v[k],0)**2
                                       for i,j,k in ((0,1,2),(0,2,1),(1,2,0)))
    for n in range(2, 9):
        complete = [[int(i != j) for j in range(n)] for i in range(n)]
        assert thresholds([1]*n, complete)[0] == 1
        v = solve_unique(complete, [1]*n)
        assert sum(v)/2 == F(n, 2*(n-1))
    vamos_example()
