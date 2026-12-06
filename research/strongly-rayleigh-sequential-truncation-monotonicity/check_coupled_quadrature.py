"""Rational interval proof of a 15-node cubature on a bidegree-(3,3) zero curve."""
from fractions import Fraction as Q
from itertools import product
from math import gcd


def pencil():
    # Real and imaginary parts of the product, scaled to integer factors.
    poly = {(0, 0): (1, 0)}
    for a, b, c, d, k in [(1, 2, 1, 1, 1), (3, 1, 1, 2, 1), (2, 3, 2, 1, 2)]:
        factor = {(0, 0): (64*(a*b-k)-c*d, 8*(a*d+b*c)),
                  (1, 0): (64*b, 8*d), (0, 1): (64*a, 8*c), (1, 1): (64, 0)}
        grown = {}
        for (i, j), (x, y) in poly.items():
            for (p, q), (u, v) in factor.items():
                key = i+p, j+q
                old_re, old_im = grown.get(key, (0, 0))
                grown[key] = old_re+x*u-y*v, old_im+x*v+y*u
        poly = grown
    s, t = (sum(pair[k] for (i, j), pair in poly.items() if i < 3 and j < 3) for k in (0, 1))
    A = {key: s*x+t*y for key, (x, y) in poly.items()}
    B = {key: s*y-t*x for key, (x, y) in poly.items()}
    scale = gcd(*A.values(), *B.values())
    return ({key: value//scale for key, value in A.items()},
            {key: value//scale for key, value in B.items()})


def specialize(poly, z):
    return [sum(poly[i, j]*z**i for i in range(4)) for j in range(4)]


def evaluate(coeffs, x):
    return sum(c*x**j for j, c in enumerate(coeffs))


def bracket(coeffs, start):
    lo, hi = Q(start, 1000), Q(start+1, 1000)
    left_sign = evaluate(coeffs, lo) > 0
    assert evaluate(coeffs, lo)*evaluate(coeffs, hi) < 0
    for _ in range(84):
        mid = (lo+hi)/2
        value = evaluate(coeffs, mid)
        if value == 0:
            return mid, Q(0)
        if (value > 0) == left_sign:
            lo = mid
        else:
            hi = mid
    return (lo+hi)/2, (hi-lo)/2


def inverse(matrix):
    n = len(matrix)
    rows = [list(row) + [Q(i == j) for j in range(n)] for i, row in enumerate(matrix)]
    for k in range(n):
        pivot = next(i for i in range(k, n) if rows[i][k])
        rows[k], rows[pivot] = rows[pivot], rows[k]
        lead = rows[k][k]
        rows[k] = [v/lead for v in rows[k]]
        for i in range(n):
            if i != k:
                factor = rows[i][k]
                rows[i] = [v-factor*u for v, u in zip(rows[i], rows[k])]
    return [row[n:] for row in rows]


def power_error(x, radius, degree):
    if degree == 0:
        return Q(0)
    return degree * (abs(x)+radius)**(degree-1)*radius


def verify_nodes(A, B, locations):
    """Certify a full-rank positive 15-node rule at the indicated real fibers."""
    assert B[2, 2] != 0
    nodes = []
    signs = []
    for z, start in locations:
        w, rad = bracket(specialize(B, z), start)
        coeffs = specialize(A, z)
        av = evaluate(coeffs, w)
        assert abs(av) > sum(abs(c)*power_error(w, rad, j) for j, c in enumerate(coeffs))
        signs.append(1 if av > 0 else -1)
        nodes.append((z, w, rad))

    basis = [(i, j) for i, j in product(range(4), repeat=2) if (i, j) != (2, 2)]
    midpoint = [[z**i*w**j for z, w, _ in nodes] for i, j in basis]
    errors = [sum(abs(z**i)*power_error(w, rad, j) for z, w, rad in nodes) for i, j in basis]
    inv = inverse(midpoint)
    kappa = max(sum(map(abs, row)) for row in inv) * max(errors)
    assert kappa < Q(1, 10**12)
    coeffs = [sum(a for a, (i, j) in zip(row, basis) if i < 3 and j < 3) for row in inv]
    err = max(map(abs, coeffs))*kappa/(1-kappa)
    assert all(w*sign > err for w, sign in zip(coeffs, signs))


def check():
    A, B = pencil()
    assert min(A.values()) > 0 and sum(B[i, j] for i, j in product(range(3), repeat=2)) == 0
    assert B[2, 2] != 0
    # z=n/15, w bracketed in [k/1000,(k+1)/1000].
    locations = [(-47,-3562), (-35,-2462), (-34,948), (-32,603), (-31,-2617),
                 (-19,3223), (-15,-798), (-15,831), (10,-2040), (11,964),
                 (13,-1234), (13,839), (14,-2118), (17,-2168), (19,-1333)]
    verify_nodes(A, B, [(Q(n, 15), start) for n, start in locations])
    print('15 algebraic nodes, all masses strictly positive; inverse perturbation < 10^-12')
    print('15 independent moment equations; the centered zero-curve equation implies the 16th')


if __name__ == '__main__':
    check()
