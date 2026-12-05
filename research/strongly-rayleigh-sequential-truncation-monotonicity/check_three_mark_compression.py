"""Exact degree-four completion from the extrema of three power sums."""
from fractions import Fraction as Q
from math import comb, factorial


def sign(x):
    return int(x > 0) - int(x < 0)


def surd_sign(a, b, d):
    """Sign of a + b sqrt(d) for rational inputs and d >= 0."""
    assert d >= 0
    if not b or not d:
        return sign(a)
    if not a or sign(a) == sign(b):
        return sign(b)
    return sign(a) * sign(a*a - b*b*d)


def can_complete(first, second, third):
    """Can four nonnegative fields have these elementary symmetric sums?"""
    s, e, f = map(Q, (first, second, third))
    if min(s, e, f) < 0:
        return False
    u = s*s - 2*e
    v = (6*f - s**3 + 3*s*u)/2
    signs = []
    if u == s*s:
        signs.append(sign(s**3-v))
    for r in range(2, 5):
        delta = r*u - s*s
        if delta < 0:
            continue
        for k in range(1, r):
            if k*delta > (r-k)*s*s:
                continue
            constant = s**3 + 3*s*delta - r*r*v
            radical = (r-2*k)*delta
            signs.append(surd_sign(constant, radical, delta/(k*(r-k))))
    return bool(signs) and min(signs) <= 0 <= max(signs)


def fair_bits(active, noise):
    weights = [sum(comb(noise, i) for i in range(min(noise, 3-j)+1))
               for j in range(4)]
    def coefficient(j):
        if active is None:
            return Q(weights[j], factorial(j)*weights[0])
        return Q(comb(active, j)*weights[j], weights[0])
    return can_complete(*(coefficient(j) for j in (1, 2, 3)))


if __name__ == '__main__':
    from itertools import combinations, product
    from math import prod
    for fields in product(range(5), repeat=4):
        assert can_complete(*(sum(prod(group) for group in combinations(fields, j))
                              for j in (1, 2, 3)))
    for noise, largest in enumerate([4, 3, 4, 13]):
        if largest >= 4:
            assert fair_bits(largest, noise)
        assert not fair_bits(largest+1, noise)
        assert not fair_bits(None, noise)
    assert fair_bits(None, 4)
    print("625 field quadruples and all four finite boundaries passed; "
          "four fair bits also pass the all-sizes test.")
