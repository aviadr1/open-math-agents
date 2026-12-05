"""Exact path and best-response checks on a small cyclic graph (lengths 1 and 2)."""
from collections import Counter, defaultdict
from fractions import Fraction
from itertools import product

N = 7
S = {3, 4, 6}
T = {0, 1, 3}
BONUS = Fraction(1, 16)
PAIRS = [(c, d) for c, d in product(range(N), repeat=2) if (d-c) % N in S]


def forward(x, y):
    return Fraction(int((y[0]-x[1]) % N in T and (y[1]-y[0]) % N in S), len(T)*len(S))


def physical(x, y):
    return Fraction(int((x[0]-y[1]) % N in T and (y[1]-y[0]) % N in S), len(T)*len(S))


def payoff(current_c, c1, d1, c2):
    if current_c != c1:
        return -1
    if (d1-c1) % N not in S:
        return 1
    if (c2-d1) % N not in T:
        return -1
    return BONUS


def row_check():
    rows = {x: [physical(x, y) for y in PAIRS] for x in product(range(N), repeat=2)}
    assert all(sum(row) == 1 for row in rows.values())
    assert all(sum(physical(x, y) for x in PAIRS) == 1 for y in PAIRS)
    assert all(physical(x, y) == forward(y, x) for x, y in product(PAIRS, repeat=2))
    tv = max(sum(abs(a-b) for a, b in zip(left, right))/2
             for left, right in product(rows.values(), repeat=2))
    assert tv == Fraction(2, 3)
    return tv


def check_game():
    # Physical time runs from the older to the current pair.
    long = defaultdict(Counter)
    long_mass = Counter()
    for older, current in product(PAIRS, repeat=2):
        mass = physical(older, current) / len(PAIRS)
        if not mass:
            continue
        c1, d1 = current
        c2, d2 = older
        long_mass[d1, d2] += mass
        for report in range(N):
            long[d1, d2][report] += mass * payoff(c1, c1, report, c2)
    assert sum(long_mass.values()) == 1
    lower = sum(min(responses.values()) for responses in long.values())
    assert lower == BONUS

    short = defaultdict(Counter)
    for c1, d1 in PAIRS:
        for report in product(range(N), repeat=2):
            short[c1][report] += Fraction(payoff(c1, report[0], d1, report[1]), len(PAIRS))
    upper = sum(max(responses.values()) for responses in short.values())
    assert upper == -Fraction(7, 24)
    return lower, upper


if __name__ == '__main__':
    tv = row_check()
    lower, upper = check_game()
    print(f'{len(PAIRS)} stationary pairs, row distance {tv}')
    print(f'truthful security at lengths 2 and 1: lower {lower}, upper {upper}, gap >= {lower-upper}')
