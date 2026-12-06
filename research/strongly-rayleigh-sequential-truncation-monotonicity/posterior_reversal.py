"""Find a rational report witnessing a posterior increase above a rational threshold.

Rows are (mass at level 0, test-weighted mass there, mass at level 1,
test-weighted mass there). Inputs and returned likelihoods are unnormalized.
To restrict to monotone likelihoods on one ordered count, use prefix_rows first.
"""

from fractions import Fraction
from itertools import combinations_with_replacement


def prefix_rows(rows):
    """Joint masses for all upper caps, in increasing order of their thresholds."""
    result = []
    total = (0, 0, 0, 0)
    for row in rows:
        total = tuple(a+b for a, b in zip(total, row, strict=True))
        result.append(total)
    return result


def positive_argument(a, b, c):
    """Return a positive rational t with a*t²+b*t+c > 0, if one exists."""
    if c > 0:
        return min(Fraction(1), c/(2*(abs(a)+abs(b)+1)))
    if a > 0:
        return 1+(abs(b)+abs(c)+1)/a
    if b <= 0:
        return None
    if a == 0:
        return (1-c)/b
    t = -b/(2*a)
    return t if (a*t+b)*t+c > 0 else None


def reversal_witness(rows, threshold):
    """Return (i,j,t) giving likelihood 1 on generator i and t on generator j.

    Repeated indices denote one generator. None certifies the upper bound.
    Arbitrary nonnegative mixtures of the supplied generators are allowed.
    """
    threshold = Fraction(threshold)
    rows = [tuple(map(Fraction, row)) for row in rows]
    for m, v, n, u in rows:
        if not (0 <= v <= m and 0 <= u <= n):
            raise ValueError("Each test-weighted mass must lie between zero and its level mass")

    def cross(left, right):
        m, v, _, _ = left
        _, _, n, u = right
        return m*u-v*n-threshold*m*n

    for i, j in combinations_with_replacement(range(len(rows)), 2):
        a = cross(rows[j], rows[j])
        b = cross(rows[i], rows[j])+cross(rows[j], rows[i])
        c = cross(rows[i], rows[i])
        t = positive_argument(a, b, c)
        if t is not None:
            return i, j, t
    return None
