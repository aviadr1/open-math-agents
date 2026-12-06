"""Verify both directions of the signal and reward comparison using rational cells."""
from collections import defaultdict
from fractions import Fraction as F
from itertools import product

states = list(product(range(2), repeat=2))
reference = {u: F(3 if u[0] == u[1] else 1, 8) for u in states}


def extras(old_bit):
    high = F(1 + old_bit, 3)
    return {sign * mag: prob / 2 for mag, prob in [(1, 1-high), (2, high)]
            for sign in (-1, 1)}


def base(u, a):
    return F((u[0] ^ a[0]) - (u[1] ^ a[1]), 2)


def main():
    kernels = []
    cells = 0
    for old in states:
        row = {(u, v, w): q*p1*p2 for u, q in reference.items()
               for v, p1 in extras(old[1]).items() for w, p2 in extras(old[0]).items()}
        kernels.append(row)
        for i in range(2):
            j = 1-i
            for a in states:
                actual, simulated = defaultdict(F), defaultdict(F)
                for (u, v, w), prob in row.items():
                    cell = (u[i], u[j], (v, w)[j])
                    payoff = base(u, a) + F((-1)**sum(a) * v*w, 8)
                    actual[cell, 'mass'] += prob
                    actual[cell, 'reward'] += prob * payoff
                for u, q in reference.items():
                    for extra, p in extras(old[i]).items():
                        cell = (u[i], u[j], extra)
                        simulated[cell, 'mass'] += q*p
                        simulated[cell, 'reward'] += q*p*base(u, a)
                assert actual == simulated
                cells += len(actual)
    assert max(sum(abs(p-b[key]) for key,p in a.items())/2
               for a,b in product(kernels, repeat=2)) == F(1, 3)
    print(f'Checked {cells} cell equalities and exact joint row contraction 1/3.')


if __name__ == '__main__':
    main()
