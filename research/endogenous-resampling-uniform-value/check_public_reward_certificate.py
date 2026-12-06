"""Exact checks for the transient and invariant-occupation examples."""

from fractions import Fraction as Q
from itertools import product


def transient_examples():
    for persistence in (Q(0), Q(1, 3), Q(4, 5)):
        totals = {1: Q(0), -1: Q(0)}
        for horizon in range(1, 31):
            for reward, previous in totals.copy().items():
                # Matching or missing selects an absorbing class; the two
                # diagonal entries agree and so do the two off-diagonals.
                common = reward + persistence * previous
                departure = (1 - persistence) * (horizon - 1)
                diagonal = common + departure
                off_diagonal = common - departure
                totals[reward] = (diagonal + off_diagonal) / 2
            assert (totals[1] - totals[-1]) / horizon == (
                2 * (1 - persistence**horizon) / (horizon * (1 - persistence))
            )
        for discount in (Q(1, 4), Q(3, 5), Q(99, 100)):
            for reward in (-1, 1):
                value = reward * (1 - discount) / (1 - persistence * discount)
                common = (1 - discount) * reward + discount * persistence * value
                departure = discount * (1 - persistence)
                assert ((common + departure) + (common - departure)) / 2 == value


def private_reward_example():
    pairs = list(product(range(2), repeat=2))
    for rho in (Q(1, 8), Q(1, 2), Q(4, 5)):
        for (x1, x2), (a1, a2) in product(pairs, repeat=2):
            copied = (x2 ^ a2, x1 ^ a1)
            row = [(1 - rho) / 4 + rho * (bits == copied) for bits in pairs]
            expected_potential = sum(p * Q(bits[0], 2) for p, bits in zip(row, pairs))
            residual = (x1 - (1 - rho) / 2 - rho * (x2 ^ a2)) / 2
            assert sum(row) == 1
            assert residual == Q(x1, 2) - expected_potential


def invariant_obstruction():
    action_marginals = []
    means = []
    for flip in (0, 1):
        occupation = {(x, x ^ flip): Q(1, 2) for x in range(2)}
        # The next hidden bit is always a fresh fair bit.
        for bit in range(2):
            assert sum(p for (x, a), p in occupation.items() if x == bit) == Q(1, 2)
        action_marginals.append(tuple(
            sum(p for (x, a), p in occupation.items() if a == bit) for bit in range(2)
        ))
        means.append(sum(p * (1 if x == a else -1) for (x, a), p in occupation.items()))
    assert action_marginals[0] == action_marginals[1]
    assert (means[0] - means[1]) / 2 == 1


if __name__ == "__main__":
    transient_examples()
    private_reward_example()
    invariant_obstruction()
    print("Verified transient values, private reward potentials and invariant occupation witnesses.")
