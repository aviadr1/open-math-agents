"""Exact public certificates for the three-state private-game application."""
from fractions import Fraction as Q
from itertools import permutations, product


STATES = range(3)
HOLD = (Q(0), Q(1, 3), Q(1, 2))


def row(s, a, b):
    choices = set(STATES) - {a, b}
    return tuple(HOLD[s] * (j == s) + (1-HOLD[s]) * (j in choices) / len(choices)
                 for j in STATES)


def move_value(s, a, b, x):
    return sum(t * v for t, v in zip(row(s, a, b), x))


def verify():
    all_rows = [row(s, a, b) for s, a, b in product(STATES, repeat=3)]
    assert all(min(p) >= 0 and sum(p) == 1 for p in all_rows)
    assert all(min(p[j] for p in all_rows) == 0 for j in STATES)
    for s in STATES:
        a, b = [j for j in STATES if j != s]
        assert row(s, a, b)[s] == 1
        for anchor in set(STATES) - {s}:
            assert all(row(s, anchor, opponent)[anchor] == 0 for opponent in STATES)
            assert all(row(s, opponent, anchor)[anchor] == 0 for opponent in STATES)

    dominions = []
    for mask in range(1, 8):
        members = {s for s in STATES if mask & (1 << s)}
        if all(any(all(sum(row(s, a, b)[j] for j in members) == 1 for b in STATES)
                   for a in STATES) for s in members):
            dominions.append(members)
    # The kernel is symmetric in the vetoes.
    assert len(dominions) == 4 and all(a & b for a, b in product(dominions, repeat=2))

    margins = []
    for low, middle, high in permutations(STATES):
        a, b = 1-HOLD[low], 1-HOLD[high]
        balanced = 2*b/(a+b)
        margins.append(a * balanced)
        for median in [Q(0), Q(1, 3), Q(1), balanced, Q(2)]:
            x = [0]*3
            x[low], x[middle], x[high] = 0, median, 2
            residual = []
            for s in STATES:
                target = HOLD[s]*x[s] + (1-HOLD[s])*median
                assert all(move_value(s, low, j, x) >= target for j in STATES)
                assert all(move_value(s, i, high, x) <= target for i in STATES)
                residual.append(abs(target-x[s]))
            assert max(residual) >= a*balanced
            if median == balanced:
                assert max(residual) == a*balanced
    assert min(margins) == Q(4, 7)
    print("27 transition rows, four intersecting dominions, all six orderings; kappa = 4/7.")


if __name__ == "__main__":
    verify()
