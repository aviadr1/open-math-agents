"""Five distinct triple reports on two adjacent-span families in rank six."""
from collections import Counter
from itertools import combinations
from random import Random

from check_support_exclusive import determinant


def verify(seed):
    unit = [tuple(int(i == j) for j in range(6)) for i in range(6)]
    columns = [unit[i] for i in (0, 1, 2, 0, 1, 3)]
    for t in (1, 2, 3):
        for power, pivot in enumerate((3, 4, 5), 1):
            columns.append(tuple(unit[pivot][i] - t**power * unit[2][i] for i in range(6)))
    rng = Random(seed)
    columns.extend(tuple(rng.randint(-3, 3) for _ in range(6)) for _ in range(5))
    groups = [7 << (3*i) for i in range(5)]
    collisions, masses = Counter(), [[0]*8 for _ in range(3)]
    for selected in combinations(range(len(columns)), 6):
        w = determinant([columns[i] for i in selected])**2
        if not w:
            continue
        mask = sum(1 << i for i in selected)
        failures = [i for i, g in enumerate(groups) if mask & g == g]
        if len(failures) > 1:
            collisions[tuple(failures)] += w
        if not failures:
            exterior = mask >> 15
            masses[(exterior & 3).bit_count()][exterior >> 2] += w
    assert collisions == {(i, j): (1 if i == 0 else (j-1)**2)
                          for i in range(2) for j in range(2, 5)}
    assert all(map(sum, masses))
    checks = 0
    for event in range(256):
        up = {i for i in range(8) if event & (1 << i)}
        if any((i | j) not in up for i in up for j in range(8)):
            continue
        hits = [sum(row[i] for i in up) for row in masses]
        for lo, hi in combinations(range(3), 2):
            assert hits[lo]*sum(masses[hi]) >= hits[hi]*sum(masses[lo])
            checks += 1
    return checks


if __name__ == "__main__":
    assert sum(verify(seed) for seed in range(4)) == 240
    print("All six cross-family collisions and 240 increasing-event comparisons verified.")
