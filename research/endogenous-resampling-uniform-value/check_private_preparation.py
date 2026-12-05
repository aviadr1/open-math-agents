"""Check the hidden parity preparation conditional on all local observation histories."""
from collections import defaultdict
from fractions import Fraction
from itertools import product


pairs = tuple(product(range(2), repeat=2))


def row(old, prepare, flips=(0, 0)):
    if prepare:
        return {new: Fraction(3 if new[0] ^ new[1] == old[0] ^ old[1] else 1, 8)
                for new in pairs}
    target = (old[1] ^ flips[0], old[0] ^ flips[1])
    return {new: Fraction(1, 8) + Fraction(new == target, 2) for new in pairs}


def verify(horizon):
    checks = 0
    for old in pairs:
        for observer in range(2):
            # history ends just before the new bit at the tested boundary.
            mass = {((), old): Fraction(1)}
            for step in range(1, horizon + 1):
                cells = defaultdict(Fraction)
                for (hist, current), p in mass.items():
                    for new, transition in row(current, True).items():
                        cells[hist + (current[observer],), new] += p * transition
                totals = defaultdict(Fraction)
                for (hist, _), p in cells.items():
                    totals[hist] += p
                assert sum(totals.values()) == 1
                for (hist, new), p in cells.items():
                    ratio = 4 * p / totals[hist]
                    sign = 1 if new[0] ^ new[1] == old[0] ^ old[1] else -1
                    assert ratio == 1 + sign * Fraction(1, 2**step)
                    checks += 1
                mass = cells
    return checks


if __name__ == "__main__":
    for prepare, flips in [(True, (0, 0))] + [(False, mask) for mask in pairs]:
        maximum = max(sum(abs(row(x, prepare, flips)[t] - row(y, prepare, flips)[t])
                          for t in pairs) / 2 for x, y in product(pairs, repeat=2))
        assert maximum == Fraction(1, 2)
    print(f"{verify(8)} exact conditional density checks through eight preparations; "
          "maximum row distance 1/2 for all five transition tables")
