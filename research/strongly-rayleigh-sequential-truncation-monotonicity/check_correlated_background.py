"""Exact finite checks for CorrelatedBackgroundReports.md (Python standard library)."""

from collections import Counter
from fractions import Fraction
from itertools import combinations, product
from math import comb


def masks_within(sites):
    return [mask for mask in range(sites + 1) if mask & sites == mask]


def multiply_counts(g, h):
    result = Counter()
    for (s, t), mass in g.items():
        for (u, v), weight in h.items():
            result[s + u, t + v] += mass * weight
    return result


def likelihoods(max_count):
    for lo in range(max_count + 1):
        for hi in range(lo, max_count + 1):
            yield [int(lo <= i <= hi) for i in range(max_count + 1)]
    yield [comb(max_count, i) for i in range(max_count + 1)]


def check_rectangles():
    # The folded bivariate factors each satisfy b*c >= a*d, including
    # a fixed-total pair, a positive dependent pair and an independent pair.
    factors = [{(1, 0): 1, (0, 1): 1},
               {(0, 0): 1, (1, 0): 2, (0, 1): 2, (1, 1): 1},
               {(0, 0): 2, (1, 0): 1, (0, 1): 4, (1, 1): 2}]
    checks = strict = 0
    for first, second in combinations(range(3), 2):
        background = multiply_counts(factors[first], factors[second])
        for u, v in product(likelihoods(4), repeat=2):
            table = [[sum(mass * u[s+i] * v[t+j]
                          for (s, t), mass in background.items())
                      for j in range(3)] for i in range(3)]
            for (i, k), (j, l) in product(combinations(range(3), 2), repeat=2):
                gap = table[i][l] * table[k][j] - table[i][j] * table[k][l]
                assert gap >= 0
                checks += 1
                strict += gap > 0
    return checks, strict


def triple_example():
    cells = Counter()
    fullness = Counter()
    joint_overflow = 0
    pair_weight = [[1, 2], [2, 1]]
    for s, t, extra in product(range(2), repeat=3):
        mass = pair_weight[s][t]
        fullness[s, t * extra] += mass
        for active in range(8):
            i, j = (active & 3).bit_count(), active >> 2
            left, right = s + i, t + extra + j
            if left == right == 3:
                joint_overflow += mass
            if left <= 2 and right <= 2:
                cells[7 ^ active] += mass

    total = sum(fullness.values())
    a = sum(m for (h, _), m in fullness.items() if h == 0)
    b = sum(m for (_, k), m in fullness.items() if k == 0)
    c = fullness[0, 0]
    assert (total, a, b, c) == (12, 6, 9, 4)
    table = [[total, b], [total, b], [a, c]]
    assert joint_overflow == 1
    for active in range(8):
        i, j = (active & 3).bit_count(), active >> 2
        compressed = sum(m for (h, k), m in fullness.items() if h + i <= 2 and k + j <= 1)
        assert compressed == cells[7 ^ active] == table[i][j]

    x = Fraction(-1, 2)
    u = total * (1 + 2*x) + a*x*x
    v = b * (1 + 2*x) + c*x*x
    witness = (2*total + 2*a*x) * v - u * (2*b + 2*c*x)
    assert witness == -(a*b - total*c) / Fraction(2) == -3
    return cells, witness


def check_one_background_bit():
    g = multiply_counts({(0, 0): 1, (1, 0): 2, (0, 1): 2, (1, 1): 1},
                        {(0, 0): 1, (0, 1): 1})
    reports = list(likelihoods(3))
    checks = strict = pairs = 0
    for v in reports:
        n = [[sum(m * v[t+j] for (s, t), m in g.items() if s == h)
              for j in range(2)] for h in range(2)]
        assert n[0][0]*n[1][1] >= n[0][1]*n[1][0]
        for u in reports:
            cells = Counter()
            for active in range(8):
                i, j = (active & 3).bit_count(), active >> 2
                direct = sum(m * u[i+s] * v[j+t] for (s, t), m in g.items())
                assert direct == sum(u[i+h] * n[h][j] for h in range(2))
                if direct:
                    cells[7 ^ active] = direct
            if cells:
                count, strict_count = check_regression(cells)
                pairs += 1
                checks += count
                strict += strict_count
    return pairs, checks, strict


def check_regression(cells):
    comparisons = strict = 0
    for query in range(1, 8):
        rest = masks_within(7 ^ query)
        # All increasing events on the Boolean lattice of remaining sites.
        for flags in product(range(2), repeat=len(rest)):
            event = dict(zip(rest, flags))
            if any(event[s] > event[t] for s in rest for t in rest if s & t == s):
                continue
            masses, accepted = Counter(), Counter()
            for pattern, mass in cells.items():
                level = (pattern & query).bit_count()
                masses[level] += mass
                accepted[level] += mass * event[pattern & (7 ^ query)]
            for low, high in combinations(sorted(masses), 2):
                gap = accepted[low] * masses[high] - accepted[high] * masses[low]
                assert gap >= 0
                comparisons += 1
                strict += gap > 0
    return comparisons, strict


if __name__ == '__main__':
    minors, strict_minors = check_rectangles()
    cells, witness = triple_example()
    checks, strict_checks = check_regression(cells)
    print(f'{minors} likelihood minors ({strict_minors} strict)')
    print(f'{len(cells)} exterior cells agree, mass {sum(cells.values())}, signed derivative {witness}')
    print(f'{checks} increasing-event comparisons ({strict_checks} strict)')
    reports, comparisons, strict = check_one_background_bit()
    print(f'{reports} report pairs with one background bit, {comparisons} comparisons ({strict} strict)')
