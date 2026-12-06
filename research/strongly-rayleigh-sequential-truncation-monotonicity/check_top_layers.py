"""Compare top-layer formulas with exact configuration masses of rank-four pencils."""
from itertools import combinations
from random import Random

from check_single_cap import det


def gram(columns):
    return [[sum(v[i] * v[j] for v in columns) for j in range(4)] for i in range(4)]


def adj(matrix):
    return [[(-1)**(i+j) * det([row[:i] + row[i+1:] for l, row in enumerate(matrix) if l != j])
             for j in range(4)] for i in range(4)]


def pairing(left, right):
    return sum(left[i][j] * right[j][i] for i in range(4) for j in range(4))


def check(seed):
    rng = Random(seed)
    vectors = [tuple(rng.randrange(-3, 4) for _ in range(4)) for _ in range(16)]
    # Three capped groups of size four, two unused sites, then the two exterior bits.
    groups = [set(range(i, i + 4)) for i in (0, 4, 8)]
    all_sites = range(len(vectors))
    base = gram(vectors[:-2])
    u, v = gram(vectors[-2:-1]), gram(vectors[-1:])
    entries = [(frozenset(s), det([list(vectors[i]) for i in s])**2)
               for s in combinations(all_sites, 4)]
    group_matrices = [gram([vectors[i] for i in g]) for g in groups]
    assert det(base) > 0
    for how_many in (1, 2, 3):
        for chosen in combinations(range(3), how_many):
            cells = [0] * 4
            full = [0] * 4
            for sites, weight in entries:
                index = int(14 in sites) + 2 * int(15 in sites)
                full[index] += weight
                if all(len(sites & groups[i]) <= 2 for i in chosen):
                    cells[index] += weight
            matrices = [group_matrices[i] for i in chosen]
            adjugates = [adj(matrix) for matrix in matrices]
            total = [[sum(m[i][j] for m in adjugates) for j in range(4)] for i in range(4)]
            pure = sum(det(matrix) for matrix in matrices)
            assert full[0] == det(base)
            assert cells == [full[0] - pairing(total, base) + 3*pure,
                             full[1] - pairing(total, u),
                             full[2] - pairing(total, v), full[3]]
            assert det(total) >= pure**3
            a, b, c, d = cells
            assert b*c >= a*d


if __name__ == "__main__":
    for seed in range(12):
        check(seed)
    print("84 exact four-cell and determinant comparisons across 12 rank-four pencils")
