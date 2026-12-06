"""Enumerate the rank-two determinant witness, including both unused sites."""
from collections import Counter
from itertools import combinations, product


def check():
    cols = ((1, 0), (0, 1), (1, 0), (0, 1), (1, -1), (1, 1))
    cells = Counter()
    for i, j in combinations(range(len(cols)), 2):
        a, b = cols[i]
        c, d = cols[j]
        cells[tuple(int(k in (i, j)) for k in range(2, 6))] += (a*d-b*c)**2
    for z, w in product(range(2), repeat=2):
        coeff = lambda x, y: cells[z, w, x, y]
        assert coeff(0, 0)-coeff(1, 0) == z*w-int(z == w == 0)
        assert coeff(0, 1)-coeff(1, 1) == int(z != w)-2*int(z == w == 0)
    reported = [sum(cells[z, z, x, y] for z in range(2)) for x, y in product(range(2), repeat=2)]
    assert reported == [2, 2, 2, 4]
    print("All 8 signed coefficient identities verified; equality-report cells", reported)


if __name__ == "__main__":
    check()
