"""Check all increasing three-bit tests on rank-six and rank-seven basis laws."""
from itertools import combinations
from random import Random


def determinant(rows):
    a = [list(row) for row in rows]
    scale = sign = 1
    for j in range(len(a) - 1):
        pivot = next((i for i in range(j, len(a)) if a[i][j]), None)
        if pivot is None:
            return 0
        if pivot != j:
            a[j], a[pivot] = a[pivot], a[j]
            sign *= -1
        for i in range(j+1, len(a)):
            for k in range(j+1, len(a)):
                a[i][k] = (a[i][k]*a[j][j] - a[i][j]*a[j][k]) // scale
        scale = a[j][j]
    return sign*a[-1][-1]


def verify(dim, seed, events):
    rng = Random(seed)
    vectors = [[int(i == j) for j in range(dim)] for i in (0, 1, 2, 2, 3, 4)]
    vectors += [[rng.randint(-3, 3) for _ in range(dim)] for _ in range(7)]
    weights = [[0]*8 for _ in range(3)]
    groups = [set(range(i, i+3)) for i in (0, 3, 6, 9)]
    count_support = set()
    bases = []
    for basis in combinations(range(len(vectors)), dim):
        mass = determinant([vectors[i] for i in basis])**2
        if not mass:
            continue
        bases.append((frozenset(basis), mass))
        counts = tuple(len(g.intersection(basis)) for g in groups)
        count_support.add(counts)
        if max(counts[:2]) <= 2:
            q = sum(i in basis for i in (6, 7))
            exterior = sum((1 << j) for j,i in enumerate((8, 9, 10)) if i in basis)
            weights[q][exterior] += mass
    for i, j in combinations(range(len(groups)), 2):
        pairs = {(a[i], a[j]) for a in count_support}
        for ki in range(1, 4):
            for kj in range(1, 4):
                allowed = (max(a for a,b in pairs) >= ki and max(b for a,b in pairs) >= kj
                           and max(a+b for a,b in pairs) >= ki+kj)
                assert allowed == any(a >= ki and b >= kj for a,b in pairs)
    assert max(a[0]+a[1] for a in count_support) == 5
    assert min(map(sum, weights)) > 0
    for event in events:
        masses = [sum(row[x] for x in event) for row in weights]
        for lo, hi in combinations(range(3), 2):
            assert masses[lo]*sum(weights[hi]) >= masses[hi]*sum(weights[lo])

    if dim == 6:
        genuine = 0
        for g, h in combinations(groups, 2):
            outside = sorted(set(range(len(vectors))) - g - h)
            for x, y in combinations(outside, 2):
                cells = [0]*4
                base = lost_g = lost_h = collision = 0
                for basis, mass in bases:
                    cell = int(x in basis) + 2*int(y in basis)
                    vg, vh = g <= basis, h <= basis
                    if not cell:
                        base += mass
                        lost_g += vg*mass
                        lost_h += vh*mass
                    if vg and vh:
                        assert not cell
                        collision += mass
                    if not vg and not vh:
                        cells[cell] += mass
                a, b, c, d = cells
                assert (a-collision)*d <= b*c
                assert collision*base <= lost_g*lost_h
                genuine += int(collision > 0 and min(cells) > 0)
        assert genuine > 0


if __name__ == '__main__':
    events = [{x for x in range(8) if mask & (1 << x)} for mask in range(256)]
    increasing = [e for e in events if all((x|y) in e for x in e for y in range(8))]
    assert len(increasing) == 20
    for dimension in (6, 7):
        for seed in range(4):
            verify(dimension, seed, increasing)
    print("Verified 432 support-rank comparisons, 480 increasing-test comparisons and 504 six-mark collision bounds.")
