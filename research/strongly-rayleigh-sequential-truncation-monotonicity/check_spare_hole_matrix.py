"""Exact field-wise test for two four-site hands requiring two holes apiece."""
from collections import Counter
from itertools import combinations
from random import Random

from check_support_exclusive import determinant


def basis_patterns():
    patterns = []
    for sites in combinations(range(12), 6):
        left = sum(i < 4 for i in sites) - 2
        right = sum(4 <= i < 8 for i in sites) - 2
        if min(left, right) >= 0:
            power = (sum(i >= 10 for i in sites), left, right)
            cell = int(8 in sites) + 2 * int(9 in sites)
            patterns.append((sites, power, cell))
    return patterns


def odds_matrix(columns, patterns):
    cells = [Counter() for _ in range(4)]
    for sites, power, cell in patterns:
        cells[cell][power] += determinant([columns[i] for i in sites])**2
    a, b, c, d = cells
    linear = [tuple(int(i == k) for k in range(3)) for i in range(3)]
    result = []
    for i, ei in enumerate(linear):
        row = []
        for j, ej in enumerate(linear):
            pair = tuple(x+y for x, y in zip(ei, ej))
            row.append(b[ei]*c[ej] + b[ej]*c[ei]
                       - (1 + int(i == j))*d[0, 0, 0]*a[pair])
        result.append(row)
    # Twice the odds-difference matrix, so every entry is integral.
    return result, sum(sum(cell.values()) for cell in cells), bool(d[0, 0, 0] and sum(a.values()))


def adjugate_row_sums(matrix):
    def cofactor(i, j):
        minor = [[matrix[r][c] for c in range(3) if c != j]
                 for r in range(3) if r != i]
        return (-1)**(i+j) * determinant(minor)
    return [sum(cofactor(j, i) for j in range(3)) for i in range(3)]


def reversal(matrix):
    return determinant(matrix) < 0 and min(adjugate_row_sums(matrix)) > 0


def main(trials):
    assert trials >= 0
    patterns = basis_patterns()
    control = [[3 if i == j else -2 for j in range(3)] for i in range(3)]
    assert reversal(control)
    assert sum(map(sum, control)) < 0
    counts = Counter()
    for seed in range(trials):
        rng = Random(seed)
        columns = [[rng.choice((-1, 0, 0, 0, 1)) for _ in range(6)] for _ in range(12)]
        matrix, mass, diagonal_support = odds_matrix(columns, patterns)
        counts["feasible"] += mass > 0
        counts["diagonal support"] += diagonal_support
        for i, j in combinations(range(3), 2):
            assert min(matrix[i][i], matrix[j][j]) >= 0
            assert matrix[i][j] >= 0 or matrix[i][i]*matrix[j][j] >= matrix[i][j]**2
        if seed == 3:
            assert matrix == [[135028, -3586, -16820], [-3586, 3000, 5624], [-16820, 5624, 9664]]
            assert adjugate_row_sums(matrix) == [-32285616, 262976664, -276564012]
        counts["indefinite"] += determinant(matrix) < 0
        counts["negative cross term"] += any(matrix[i][j] < 0 for i, j in combinations(range(3), 2))
        if reversal(matrix):
            raise AssertionError((seed, columns, matrix, adjugate_row_sums(matrix)))
    print(f"{trials} inputs, {counts['feasible']} feasible, {counts['diagonal support']} with both diagonal cells positive, {counts['indefinite']} negative determinants, "
          f"{counts['negative cross term']} with a negative cross term, zero strict reversals.")


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--trials", type=int, default=128)
    main(parser.parse_args().trials)
