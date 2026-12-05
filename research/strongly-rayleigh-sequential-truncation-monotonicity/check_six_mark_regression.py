"""Enumerate all increasing tests on three exterior sites after both reports."""
from itertools import combinations
from random import Random

from check_support_exclusive import determinant


def verify(seed, upsets):
    rng = Random(seed)
    units = [tuple(int(i==j) for j in range(6)) for i in range(6)]
    columns = units + [tuple(rng.randrange(-4,5) for _ in range(6)) for _ in range(7)]
    weights = []
    collision = 0
    for basis in combinations(range(len(columns)),6):
        w = determinant([columns[i] for i in basis])**2
        g = all(i in basis for i in range(3))
        h = all(i in basis for i in range(3,6))
        if g and h:
            collision += w
        if w and not (g or h):
            weights.append((set(basis),w))
    assert collision == 1
    checks = 0
    available = set(range(6,13))
    for query in combinations(sorted(available), 3):
        others = sorted(available-set(query))
        for test in combinations(others,3):
            table = [[0]*8 for _ in range(4)]
            for basis,w in weights:
                level = len(basis.intersection(query))
                outcome = sum(1<<j for j,i in enumerate(test) if i in basis)
                table[level][outcome] += w
            totals = list(map(sum,table))
            assert min(totals)>0
            for event in upsets:
                masses = [sum(row[x] for x in event) for row in table]
                for i,j in combinations(range(4),2):
                    assert masses[i]*totals[j] >= masses[j]*totals[i]
                    checks += 1
    return checks


if __name__ == '__main__':
    events = [{x for x in range(8) if mask & (1<<x)} for mask in range(256)]
    upsets = [e for e in events if all((x|y) in e for x in e for y in range(8))]
    total = sum(verify(seed,upsets) for seed in range(4))
    print(f"Verified {total} rank-six nonlinear test comparisons after two colliding full-block reports.")
