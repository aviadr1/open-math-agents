"""Certify the exterior pair odds inequality over all positive site weights."""
from collections import Counter
from itertools import combinations


def mask(sites):
    return sum(1 << i for i in sites)


def rayleigh_coefficients(bases, left, right, i, j):
    cells = [[] for _ in range(4)]
    for basis in bases:
        if basis & left == left or basis & right == right:
            continue
        category = int(bool(basis & i)) + 2 * int(bool(basis & j))
        cells[category].append(basis & ~(i | j))

    coefficients = Counter()
    for sign, first, second in [(1, 1, 2), (-1, 0, 3)]:
        for x in cells[first]:
            for y in cells[second]:
                # Exponents are 0, 1, or 2. Union and intersection determine all six.
                coefficients[x | y, x & y] += sign
    return coefficients


def main():
    sites = range(8)
    nonbases = ("1234", "1256", "1278", "3456", "5678")
    excluded = {mask(int(d)-1 for d in row) for row in nonbases}
    bases = {mask(s) for s in combinations(sites, 4)} - excluded
    assert len(bases) == 65
    checked = 0
    for i, j in combinations(sites, 2):
        rest = set(sites) - {i, j}
        for triple in combinations(sorted(rest), 3):
            left, right = mask(triple), mask(rest.difference(triple))
            if left > right:
                continue
            coefficients = rayleigh_coefficients(bases, left, right, 1 << i, 1 << j)
            assert all(c >= 0 for c in coefficients.values()), (i, j, triple)
            assert any(c > 0 for c in coefficients.values())
            checked += 1
    assert checked == 280
    print(f"{checked} partitions have a nonzero, coefficientwise nonnegative odds difference")


if __name__ == "__main__":
    main()
