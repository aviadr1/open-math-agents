"""Exact checks for arbitrary-rank exterior regression and query rotations."""
from itertools import combinations
from random import Random

from check_support_exclusive import determinant


def squared_volume(rows):
    # Real block representation of a Gaussian-integer matrix.
    x = [[v[0] for v in row] for row in rows]
    y = [[v[1] for v in row] for row in rows]
    return determinant([a+[-v for v in b] for a,b in zip(x,y)] +
                       [b+a for a,b in zip(x,y)])


def compare(rank, seed, events):
    rng = Random(seed)
    columns = [[(int(i == j), 0) for i in range(rank)] for j in range(7)]
    columns += [[(rng.randrange(-2,3), rng.randrange(-2,3)) for _ in range(rank)]
                for _ in range(7)]
    masses = []
    collision = 0
    for basis in combinations(range(len(columns)), rank):
        w = squared_volume([columns[i] for i in basis])
        g, h = set(range(3)) <= set(basis), set(range(3,7)) <= set(basis)
        if g and h:
            collision += w
        if w and not(g or h):
            masses.append((set(basis)-set(range(7)),w))
    assert collision > 0
    checked = 0
    for query in combinations(range(7,14),3):
        others = set(range(7,14))-set(query)
        for test in combinations(sorted(others),3):
            table = [[0]*8 for _ in range(4)]
            for basis,w in masses:
                pattern = sum(1<<j for j,i in enumerate(test) if i in basis)
                table[len(basis.intersection(query))][pattern] += w
            total = list(map(sum,table))
            for lo,hi in combinations(range(4),2):
                if not total[lo]*total[hi]:
                    continue
                for event in events:
                    assert sum(table[lo][x] for x in event)*total[hi] >= sum(table[hi][x] for x in event)*total[lo]
                    checked += 1
    return checked


def check_rotation():
    # A two-site real query rotated by (1,i)/sqrt(2) and (1,-i)/sqrt(2).
    # At count one the two new weights coincide for each fixed exterior basis.
    rng = Random(31)
    n = 7
    cols = [[rng.randrange(-3,4) for _ in range(n)] for _ in range(12)]
    plus = list(zip(cols[0], cols[1]))
    minus = [(x,-y) for x,y in plus]
    count = 0
    for outside in combinations(range(2,12),n-1):
        real = [cols[i] for i in outside]
        lifted = [[(a,0) for a in row] for row in real]
        unchanged = sum(determinant(real+[q])**2 for q in cols[:2])
        # sqrt(2) is omitted, so each computed weight is twice its true value.
        assert squared_volume(lifted+[plus]) == squared_volume(lifted+[minus]) == unchanged
        count += 1
    return count


if __name__ == '__main__':
    subsets = [{x for x in range(8) if mask & (1<<x)} for mask in range(256)]
    events = [s for s in subsets if all((x|y) in s for x in s for y in range(8))]
    total = sum(compare(rank, rank, events) for rank in (7,8))
    print(f"Verified {total} rank-seven/eight comparisons and {check_rotation()} query-rotation identities.")
