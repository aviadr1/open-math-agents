"""Exact checks for endpoint mixtures, high-rank counts and monotone tell strength."""
from fractions import Fraction as Q
from itertools import product
from math import comb

from posterior_reversal import prefix_rows, reversal_witness


def polynomial(factors, delta):
    # Coefficients in z0,z1,x, with a=1.
    table = {(0, 0, 0): 1}
    for group, b in factors:
        terms = [(0, 0, b-delta), (0, 1, 1), (1, 0, b), (1, 1, 1)]
        grown = {}
        for (u, v, k), value in table.items():
            for n, d, c in terms:
                idx = (u+n*(group == 0), v+n*(group == 1), k+d)
                grown[idx] = grown.get(idx, 0) + c*value
        table = grown
    return table


def report(table, likelihood, degree):
    return [sum(c*likelihood(i,j) for (i,j,k), c in table.items() if k == idx)
            for idx in range(degree+1)]


def check_polynomials():
    factors = [(j%2, 3*j+3) for j in range(6)]
    table = polynomial(factors, 1)
    for likelihood in [
        lambda i,j: int(i<=2 and j<=2),
        lambda i,j: int((i+j)%3 == 0),
        lambda i,j: (i+2*j+1) % 4,
        lambda i,j: int((i,j) in [(0,0),(3,3)])]:
        f = report(table, likelihood, 6)
        assert f[-1] > 0
        # Six separate intervals, one around each pair of possible roots.
        for _, b in factors:
            def at(x):
                return sum(c*x**n for n, c in enumerate(f))
            assert at(-b-Q(1,4))*at(-b+Q(5,4)) < 0
    failed = report(polynomial([(0,3),(1,4)], 2), lambda i,j: int(i == j), 2)
    assert failed == [14,10,2] and Q(failed[0]*failed[2], (failed[1]//2)**2) == Q(28,25)
    print("Two three-site reports: four joint likelihoods with six isolated exterior roots")
    print("Two-pattern failure across separate groups: exact odds ratio 28/25")


def difference(h, marks, weights):
    a,b,d = (comb(h, s)*w for s,w in zip([marks,marks-1,marks-2], reversed(weights)))
    return Q(d, b+d) - Q(b, a+b)


def check_tells():
    count = 0
    for h in range(2, 10):
        for marks in range(2, h+1):
            for r in range(1, 10):
                optimum = difference(h, marks, [r,1,1])
                lo, mid, hi = (comb(h, s) for s in [marks-2,marks-1,marks])
                assert optimum == Q(r*lo,r*lo+mid)-Q(mid,hi+mid)
                assert (optimum > 0) == (r*lo*hi > mid*mid)
                for w in product(range(1, r+1), repeat=3):
                    if w[0] >= w[1] >= w[2]:
                        assert difference(h, marks, w) <= optimum
                        count += 1
    assert difference(2, 2, [8,1,1]) == Q(2,15)
    print(f"{count} bounded monotone tell comparisons, exact four-slot value 2/15 at ratio 8")


def check_two_pattern_optimization():
    # Pattern i has (mass, weighted test mass) for each of two query levels.
    # At weights 1,t the benefit is 4t/(1+4t) - t/(1+t), maximized at t=1/2.
    generators = [(1,0,1,0), (1,1,4,4)]
    generators.append(tuple(a+b for a,b in zip(*generators)))
    def diff(w):
        a,b,c,d = [sum(x*row[j] for x,row in zip(w,generators)) for j in range(4)]
        return Q(d,c)-Q(b,a)
    assert diff([2,1,0]) == Q(1,3)
    for w in product(range(7),repeat=3):
        if any(w):
            assert diff(w) <= Q(1,3)
    print("Interior maximum on a pair: exact likelihood ratio 1/2 and posterior gap 1/3")


def check_witnesses():
    # Two role copies, four slots. Rows are in increasing bystander count.
    rows = [(0,0,1,1), (2,2,2,0), (1,0,0,0)]
    for generators, bound in [(rows, Q(1)), (prefix_rows(rows), Q(1,3)),
                              ([(1,0,1,0), (1,1,4,4)], Q(1,3))]:
        assert reversal_witness(generators, bound) is None
        threshold = bound - Q(1,10000)
        i,j,t = reversal_witness(generators, threshold)
        m,v,n,u = [a+t*b for a,b in zip(generators[i],generators[j])]
        assert n > 0 and m > 0 and u/n-v/m > threshold
    assert reversal_witness([(1,0,0,0)], -1) is None
    print("Rational witnesses within 1/10000 of all three suprema; exact bounds certified")


if __name__ == '__main__':
    check_polynomials()
    check_tells()
    check_two_pattern_optimization()
    check_witnesses()
