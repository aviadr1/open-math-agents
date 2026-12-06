"""Symbolic odds certificate for arbitrary fields and independent deletions on Vámos."""
from collections import Counter
from itertools import combinations
from math import comb

from vamos_two_caps import mask


def certify(bases, left, right, i, j):
    cell = [[] for _ in range(4)]
    for basis in bases:
        category = bool(basis & i) + 2 * bool(basis & j)
        cell[category].append((basis & ~(i | j), int(basis & left == left),
                               int(basis & right == right)))
    raw = Counter()
    for sign, k, l in [(1, 1, 2), (-1, 0, 3)]:
        for x, a, b in cell[k]:
            for y, c, d in cell[l]:
                raw[x | y, x & y, a + c, b + d] += sign
    cleared = Counter()
    for (union, intersection, a, b), coefficient in raw.items():
        for u in range(a, 3):
            for v in range(b, 3):
                cleared[union, intersection, u, v] += (
                    coefficient * comb(2 - a, u - a) * comb(2 - b, v - b))
    return cleared


def main():
    sites = range(8)
    excluded = {mask(int(d) - 1 for d in row)
                for row in ("1234", "1256", "1278", "3456", "5678")}
    bases = {mask(s) for s in combinations(sites, 4)} - excluded
    partitions = coefficients = 0
    for i, j in combinations(sites, 2):
        remaining = set(sites) - {i, j}
        for triple in combinations(sorted(remaining), 3):
            left, right = mask(triple), mask(remaining.difference(triple))
            if left > right:
                continue
            cleared = certify(bases, left, right, 1 << i, 1 << j)
            assert all(c >= 0 for c in cleared.values()), (i, j, triple, min(cleared.values()))
            assert any(c > 0 for c in cleared.values())
            partitions += 1
            coefficients += len(cleared)
    assert partitions == 280
    print(f"{partitions} partitions; {coefficients} integer coefficient checks")


if __name__ == "__main__":
    main()
