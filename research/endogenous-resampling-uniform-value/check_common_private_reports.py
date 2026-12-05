"""Enumerate the positive-factor preparation example using exact integer weights."""

from fractions import Fraction
from itertools import combinations, product

BITS = (0, 1)
PAIRS = tuple(product(BITS, repeat=2))
STATES = tuple(product(PAIRS, BITS, BITS))


def channel(x, y):
    return 3 if x == y else 1


def factor(old, new, report):
    return channel(old, new) * channel(new, report)


def transition(old, new):
    _, u, v = old
    (r, s), a, b = new
    return factor(u, a, r) * factor(v, b, s)


def stationary_weight(state):
    (r, s), a, b = state
    return channel(a, r) * channel(b, s)


def endpoints(start, reports):
    masses = [int(start == i) for i in BITS]
    for r in reports:
        masses = [sum(w * factor(i, j, r) for i, w in enumerate(masses))
                  for j in BITS]
    return masses


def path_weight(start, path, reports):
    w = 1
    for new, report in zip(path, reports):
        w *= factor(start, new, report)
        start = new
    return w


def check_kernel():
    rows = [[transition(old, new) for new in STATES] for old in STATES]
    assert all(sum(row) == 256 for row in rows)
    diameter = max(sum(abs(a-b) for a, b in zip(x, y)) for x, y in product(rows, repeat=2))
    assert Fraction(diameter, 512) == Fraction(1, 2)
    assert sum(map(stationary_weight, STATES)) == 64 and min(map(stationary_weight, STATES)) == 1
    for new in STATES:
        assert sum(stationary_weight(old)*transition(old, new) for old in STATES) == 256*stationary_weight(new)
    minors = 0
    for old_z, new_z in product(PAIRS, repeat=2):
        table = [[transition((old_z, u, v), (new_z, a, b)) for v, b in PAIRS] for u, a in PAIRS]
        assert min(map(min, table)) > 0
        for (i, j), (k, l) in product(combinations(range(4), 2), repeat=2):
            assert table[i][k]*table[j][l] == table[i][l]*table[j][k]
            minors += 1
    print(f"{minors} zero minors, stationary minimum 1/64, row diameter 1/2")


def check_filters():
    # Directly enumerate the joint trajectories at a fixed full responding path.
    cases = 0
    for length in range(1, 4):
        paths = list(product(BITS, repeat=length))
        for word in product(PAIRS, repeat=length):
            for seat in BITS:
                own_reports = [z[seat] for z in word]
                for initial in PAIRS:
                    expected = endpoints(initial[seat], own_reports)
                    for other_path in paths:
                        actual = [0, 0]
                        for own_path in paths:
                            old = ((0, 0), *initial)
                            mass = 1
                            for z, x, y in zip(word, own_path, other_path):
                                new = (z, x, y) if seat == 0 else (z, y, x)
                                mass *= transition(old, new)
                                old = new
                            actual[own_path[-1]] += mass
                        assert min(actual) > 0 and actual[0]*expected[1] == actual[1]*expected[0]
                        cases += 1
    for length in range(1, 9):
        for reports in product(BITS, repeat=length):
            a, b = [endpoints(start, reports) for start in BITS]
            p, q = [[Fraction(x, sum(v)) for x in v] for v in (a, b)]
            assert p != q
            for x, y in zip(p, q):
                assert min(x, y) >= Fraction(1, 18)
                assert abs(x-y)/min(x, y) <= 18*Fraction(8, 9)**length
    print(f"{cases} exact joint-path comparisons; relative bounds verified through eight reports")


def posterior(reports):
    weights = [sum(channel(h[0], reports[0]) * path_weight(h[0], h[1:], reports[1:])
                   for h in product(BITS, repeat=len(reports)) if h[-1] == j)
               for j in BITS]
    return Fraction(weights[1], sum(weights))


if __name__ == "__main__":
    check_kernel()
    check_filters()
    assert [posterior(w) for w in [(1,), (1, 1), (0, 1)]] == [
        Fraction(3, 4), Fraction(5, 6), Fraction(9, 14)]
    print("Stationary endpoint posteriors 3/4, 5/6 and 9/14")
