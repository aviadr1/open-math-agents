"""Exact kernel and one-stage minimax checks for RarePrivateTell.md."""

from fractions import Fraction as F
from itertools import product


def transition(key, delta, strength):
    row = {}
    for bit, next_key in product(range(2), repeat=2):
        row[bit, next_key, None] = (1 - delta) / 4
        for message in range(2):
            sign = 1 if message == bit ^ key else -1
            row[bit, next_key, message] = delta * (1 + sign * strength) / 8
    return row


def verify_kernel(delta, strength):
    rows = [transition(key, delta, strength) for key in range(2)]
    distance = sum(abs(p - rows[1][x]) for x, p in rows[0].items()) / 2
    assert distance == delta * strength
    for row in rows:
        assert sum(row.values()) == 1
        for y in row:
            after_two = sum(p * rows[x[1]][y] for x, p in row.items())
            assert after_two == (rows[0][y] + rows[1][y]) / 2


def stage_value(delta, strength, gamma, continuation):
    # Bit-flip symmetry and concavity permit symmetrizing the maximizer's
    # prescription. m then gives its probability of matching either bit.
    # Each affine line is (slope, intercept) as a function of m.
    play = (1 - gamma, gamma * continuation - (1 - gamma))
    blank = [play, (0, 0)]
    tell = [play, (-2 * strength, strength), (2 * strength, -strength)]
    candidates = {F(0), F(1)}
    for lines in (blank, tell):
        for a, b in lines:
            for c, d in lines:
                if a != c:
                    cross = F(d - b, a - c)
                    if 0 <= cross <= 1:
                        candidates.add(cross)
    return max(
        (1 - delta) * min(a * m + b for a, b in blank)
        + delta * min(a * m + b for a, b in tell)
        for m in candidates
    )


if __name__ == "__main__":
    count = 0
    for strength in [F(1, 10), F(1, 2), F(1)]:
        for gamma in [F(1, 100), F(1, 2), F(9, 10), F(999, 1000)]:
            crossover = (1 - gamma) / (2 * strength + 1 - gamma)
            for delta in [F(0), crossover / 2, crossover, (1 + crossover) / 2, F(1)]:
                verify_kernel(delta, strength)
                value = -min(strength / (1 + 2 * strength),
                             delta * strength / (1 - gamma + gamma * delta))
                assert stage_value(delta, strength, gamma, value) == value
                count += 1
    print(f"Verified hidden kernels and minimax fixed points for {count} rational cases.")
