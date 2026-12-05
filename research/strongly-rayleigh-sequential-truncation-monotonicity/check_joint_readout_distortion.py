"""Exact checks for the two-readout rank alternatives and interpolation bounds."""
from fractions import Fraction
from itertools import combinations, product
from math import comb


def rank(columns):
    """Binary vector matroid rank (the rank lemma applies to any matroid)."""
    pivots = {}
    for value in columns:
        while value:
            pivot = value.bit_length()
            if pivot not in pivots:
                pivots[pivot] = value
                break
            value ^= pivots[pivot]
    return len(pivots)


def check_matroid(groups, expected_high):
    first, second, red, blue = groups
    # An independent selection can always be completed using hidden
    # identity columns. Enumerate the exact input and readout patterns.
    accepted = []
    columns = first + second + red + blue
    labels = [i for i, group in enumerate(groups) for _ in group]
    for size in range(2, rank(columns) + 1):
        for chosen in combinations(range(len(columns)), size):
            counts = tuple(sum(labels[k] == i for k in chosen) for i in range(4))
            if min(counts[2:]) and rank(columns[k] for k in chosen) == size:
                accepted.append(counts)
    assert {row[:2] for row in accepted} == set(product(range(3), repeat=2))
    high = [rank(hand) == 4 for hand in (first, second)]
    assert high == expected_high
    for i, hand in enumerate((first, second)):
        if high[i]:
            assert rank(hand + red + blue) == rank(hand)
            assert all(row[2:] == (1, 1) for row in accepted if row[i] == 2)
    if all(high):
        assert rank(red + blue) == 2
        assert all(row[2:] == (1, 1) for row in accepted)


def interpolation_power(h, t, m, j):
    """The endpoint-normalized factor at j, raised to the t-th power."""
    return Fraction(comb(m, j), comb(h, j))**t * Fraction(comb(h, t), comb(m, t))**j


def check_bounds():
    for h in range(3, 80):
        q3_squared = Fraction(3*(h-1), 2*h)
        assert max(interpolation_power(h, 2, 3, k) for k in range(3)) == q3_squared
        assert interpolation_power(h, 2, 2, 1) / q3_squared == Fraction(4, 3)
        if h >= 4:
            assert interpolation_power(h, 2, 4, 1) / q3_squared == Fraction(8, 9)
        # Three input/witness slots with equal input field; symmetrization
        # assigns each pattern of count j its share of accepted allocations.
        field_squared = Fraction(comb(h, 2), 3)
        weights_squared = [
            Fraction(comb(3, j), comb(h, j))**2 * field_squared**j for j in range(3)
        ]
        assert weights_squared == [1, q3_squared, 1]
    assert Fraction(8, 9)**2 * Fraction(4, 3) == Fraction(256, 243) > 1
    assert interpolation_power(4, 2, 3, 1) == Fraction(9, 8)


def check_equal_thresholds():
    for t, indices in [(3, [2]), (4, [2, 3])]:
        for h in range(t+1, 100):
            assert max(interpolation_power(h,t,t+1,j) for j in range(t+1)) == max(
                interpolation_power(h,t,t+1,j) for j in indices
            )
        # Eliminate the hand-size factors by taking ratios at a single h.
        h = t+2
        for a,b in product(indices, repeat=2):
            high = interpolation_power(h,t,t+2,a) / interpolation_power(h,t,t+1,a)
            low = interpolation_power(h,t,t,b) / interpolation_power(h,t,t+1,b)
            assert high**t * low**a > 1


if __name__ == '__main__':
    check_matroid([[1,2,4], [8,16,32], [1,2,4], [8,16,32]], [False,False])
    check_matroid([[1,2,4,8], [16,32], [1,3], [4,12]], [True,False])
    check_matroid([[1,2,4,8], [1,2,16,32], [1], [2]], [True,True])
    check_bounds()
    check_equal_thresholds()
    print('All three rank alternatives, equal-field weights and interpolation ratios verified.')
