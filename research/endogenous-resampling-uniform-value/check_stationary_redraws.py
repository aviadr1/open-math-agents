"""Exact stationary-pair, stream and fixed-period checks for the two-state game."""
from collections import defaultdict
from fractions import Fraction as F
from itertools import product


def distribution(entries):
    result = defaultdict(F)
    for state, mass in entries:
        result[state] += mass
    return dict(result)


def private_row(old, accepting=F(1, 4)):
    entries = []
    for x, j in product(range(2), repeat=2):
        entries.append(((x, j, j ^ old, "letter"), F(1, 16)))
        for new, prob in enumerate((1-accepting, accepting)):
            z = j ^ new
            entries.append(((x, j, z, "reset"), prob/8))
            for bit in range(2):
                emission = int(bit == x) if old else F(1, 2)
                entries.append(((x, j, z, "t" + str(bit)), prob*emission/16))
    return distribution(entries)


def marginal(state, seat):
    return state[:2] if seat == 0 else state[2:]


def stream(seat, boundary, ordinary, fresh):
    paths = {((), None): F(1)}
    for stage in range(3):
        entries = []
        for (history, old), mass in paths.items():
            row = fresh if stage == 0 or stage in boundary else ordinary[old]
            for state, prob in row.items():
                new = state[1] ^ state[2]
                entries.append(((history + (marginal(state, seat),), new), mass*prob))
        paths = distribution(entries)
    return distribution((history, prob) for (history, _), prob in paths.items())


def main():
    e = F(1, 4)
    rows = [private_row(old, e) for old in (0, 1)]
    stationary = distribution((state, mass*p) for row, mass in zip(rows, (1-e, e))
                              for state, p in row.items())
    assert sum(stationary.values()) == 1 and min(stationary.values()) > 0
    assert sum(p for (_, j, z, _), p in stationary.items() if j ^ z) == e
    marginals = [distribution((marginal(s, i), p) for s, p in stationary.items()) for i in (0, 1)]
    independent = {left+right: p*q for left, p in marginals[0].items()
                   for right, q in marginals[1].items()}
    assert set(independent) == set(stationary)
    assert sum(p for (_, j, z, _), p in independent.items() if j ^ z) == F(1, 2)
    for i, solo in enumerate(marginals):
        target = {hist: solo[hist[0]]*solo[hist[1]]*solo[hist[2]]
                  for hist in product(solo, repeat=3)}
        for prior in (stationary, independent):
            for clock in ((), (1,), (2,), (1, 2)):
                assert stream(i, clock, rows, prior) == target
    for period in range(1, 97):
        value = -F(period-1, 4*period-2)
        assert period*value == (period-1)*min(0, -(1+2*value)/2)
        assert value+F(1, 6) == F(2-period, 6*(2*period-1))
    print("Both three-stage marginal streams match exactly on four calendars and two priors.")
    print("Checked 96 exact period roots. Values at periods 1, 2, 3 are 0, -1/6, -1/5.")


if __name__ == "__main__":
    main()
