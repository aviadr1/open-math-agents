"""Exact finite checks for the correlated-bit private-history comparison."""
from collections import defaultdict
from fractions import Fraction as Q
from itertools import product

BITS = (0, 1)
PAIRS = tuple(product(BITS, repeat=2))
ETA = Q(1, 8)


def physical(old, action):
    return {(a, b): Q(3 if a ^ old[0] ^ action[0] == b ^ old[1] ^ action[1] else 1, 8)
            for a, b in PAIRS}


def decoder(observed, output, old_gap, delta):
    return (1-delta) * (output == observed ^ old_gap) + delta * (output == observed)


def marginal(table, coords):
    out = defaultdict(Q)
    for k, v in table.items():
        out[tuple(k[i] for i in coords)] += v
    return dict(out)


def check(x, y, action, delta):
    kx, ky = physical(x, action), physical(y, action)
    left = {(a, b, c): kx[a, b] * decoder(a, c, x[0]^y[0], delta)
            for a, b, c in product(BITS, repeat=3)}
    right = {(c, d, b): ky[c, d] * decoder(d, b, x[1]^y[1], delta)
             for c, d, b in product(BITS, repeat=3)}
    p, q = marginal(left, (2, 1)), marginal(right, (0, 2))
    if delta == 0:
        assert p == q and min(p.values()) == ETA
    for first, second in [(p, q), (q, p)]:
        assert all(first[k]*2 >= second[k] for k in first)
        chi = sum((first[k]-second[k])**2 / second[k] for k in first)
        assert chi <= (2*len(PAIRS)*delta**2/ETA if x != y else 0)

    full_p, full_q = {}, {}
    for a, b, c, d in product(BITS, repeat=4):
        cond = left[a, b, c]*right[c, d, b] / (p[c, b]*q[c, b])
        full_p[a, b, c, d] = p[c, b]*cond
        full_q[a, b, c, d] = q[c, b]*cond
    assert marginal(full_p, (0, 1, 2)) == left
    assert marginal(full_q, (2, 3, 1)) == right
    for actual_world, law in enumerate([full_p, full_q]):
        for i in BITS:
            unequal = sum(prob for k, prob in law.items() if k[i] != k[2+i])
            rate = delta if actual_world == i else delta/2
            assert unequal <= (x[i] != y[i]) * (1-rate)


if __name__ == "__main__":
    for x, y, action in product(PAIRS, repeat=3):
        for delta in [Q(0), Q(1, 100), Q(1, 10), Q(1, 9)]:
            check(x, y, action, delta)
    print("256 exact full-kernel comparisons passed in both directions.")
