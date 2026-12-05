"""Enumerate the optimal receiver's success from each available history."""
from collections import defaultdict
from fractions import Fraction as Q
from itertools import product


def check_stage(t, delay, rho, parity_report):
    posterior = defaultdict(lambda: [Q(0), Q(0)])
    for path in product((0, 1), repeat=t + 1):
        mass = Q(1, 2)
        for old, new in zip(path, path[1:]):
            mass *= (1 + rho if old == new else 1 - rho) / 2
        # The receiver knows each public correction. Its information for
        # guessing the corrected bit is the reports and delayed corrected bits.
        reports = tuple(x ^ path[0] for x in path[:-1]) if parity_report else (0,) * t
        disclosed = path[:max(0, t - delay + 1)]
        posterior[reports, disclosed][path[-1]] += mass
    expected = Q(1, 2)
    if t >= delay:
        expected += (rho if parity_report else rho**delay) / 2
    assert sum(max(row) for row in posterior.values()) == expected
    return len(posterior)


if __name__ == "__main__":
    histories = sum(
        check_stage(t, delay, rho, parity_report)
        for rho in (Q(1, 4), Q(3, 5))
        for t in range(9)
        for delay in range(1, 7)
        for parity_report in (False, True)
    )
    print(f"Verified optimal success by summing {histories} exact history cells.")
