"""Finite exact checks for memory controllers based on products of heating rates."""
from collections import defaultdict
from fractions import Fraction as F
from itertools import product
from math import comb

from check_sender_memory import determinant


def merged(rates,weights,K):
    power, total = {F(1):F(1)}, defaultdict(F)
    for _ in range(K):
        new = defaultdict(F)
        for t, mass in power.items():
            for q,w in zip(rates,weights):
                new[t*q] += mass*w
        for t,w in new.items():
            total[t] += w
        power = new
    return total


def main():
    for rates,weights,rank in [([F(1,2),F(1,4)],[F(1,3),F(2,3)],1),
                               ([F(1,2),F(1,3)],[F(1,3),F(2,3)],2),
                               ([F(1,2),F(1,3),F(1,5)],[F(1,4),F(1,4),F(1,2)],3)]:
        for K in range(1,8):
            nodes = merged(rates,weights,K)
            count = 2*K if rank==1 else comb(K+rank,rank)-1
            assert len(nodes)==count
            for j in range(1,11):
                r = sum(w*q**j for q,w in zip(rates,weights))
                assert sum(w*t**j for t,w in nodes.items()) == sum(r**k for k in range(1,K+1))
            L = 5
            wmax = sum(w for q,w in zip(rates,weights) if q==max(rates))
            assert sum(w*t**L for t,w in nodes.items()) <= wmax
            for t,u in product(nodes,range(1,5)):
                r = sum(w*q**u for q,w in zip(rates,weights))
                assert wmax*t**u <= r/(1-r)
        # Exact positive-definite certificates for a leading moment section and
        # its remainder after retaining only product nodes up to degree two.
        nodes = merged(rates,weights,2)
        h = 5
        full, residual = [], []
        for i in range(h):
            row, rest = [], []
            for j in range(h):
                n = i+j+1
                r = sum(w*q**n for q,w in zip(rates,weights))
                f = r/(1-r)
                row.append(f)
                rest.append(f-sum(w*t**n for t,w in nodes.items()))
                assert rest[-1] == r**3/(1-r)
            full.append(row)
            residual.append(rest)
        assert determinant(full) > 0 and determinant(residual) > 0
        print(f"Rank {rank}: {count} distinct positive-degree nodes at K=7; moment minors passed.")


def check_rational_exponents():
    # Rational surrogates: count distinct products by their integer exponents.
    for P,Q in ((3,2),(11,7),(199,100)):
        for K in (2,7,20):
            exponents = {i*Q+j*P for i in range(K+1) for j in range(K+1-i)}
            assert len(exponents) <= 2*Q*K+1
        m = Q//2
        numbers = {i*Q+j*P for i in range(m+1) for j in range(m+1)}
        assert len(numbers) == (m+1)**2
    print("Rational-exponent product counts and separated grids passed.")


if __name__ == "__main__":
    main()
    check_rational_exponents()
