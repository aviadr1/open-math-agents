"""Enumerate the six-mark complete failure graph and check its joint volumes."""
from collections import Counter
from itertools import combinations

from check_support_exclusive import determinant


def verify(parameters):
    columns = []
    for z in parameters:
        columns.extend([(1, z, 1, 0, 0, 0), (0, 0, 1, 0, z, 0), (0, 0, 0, 1, 0, z)])
    columns.extend([int(i == j) for j in range(6)] for i in range(6))
    probe_start = len(columns)
    probes = [[sum(col[k]*col[j] for col in columns) for j in range(6)] for k in (0, 1)]
    columns.extend(probes)
    masses = [0]*4
    collisions = Counter()
    for selection in combinations(range(len(columns)), 6):
        w = determinant([columns[i] for i in selection])**2
        if not w:
            continue
        selected = set(selection)
        failures = [i for i in range(len(parameters)) if set(range(3*i, 3*i+3)) <= selected]
        cell = int(probe_start in selected) + 2*int(probe_start+1 in selected)
        if not failures:
            masses[cell] += w
        if len(failures) >= 2:
            assert len(failures) == 2 and cell == 0
            collisions[tuple(failures)] += w
    for i, j in combinations(range(len(parameters)), 2):
        assert collisions[i, j] == (parameters[j]-parameters[i])**6
    a, b, c, d = masses
    assert min(masses) > 0 and b*c >= a*d
    print(f"{parameters}: {len(collisions)} colliding pairs, exact odds sign checked.")


if __name__ == "__main__":
    verify((0, 1, 2, 3))
    verify((-2, -1, 1, 4))
