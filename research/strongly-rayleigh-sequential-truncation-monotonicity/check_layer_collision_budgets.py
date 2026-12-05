"""Gram and layer budgets for cyclically permuted rank-six triples."""
from fractions import Fraction as Q
from itertools import combinations
from math import prod


def verify(lines, weights):
    def projector(v):
        norm = sum(x*x for x in v)
        return [[Q(x*y,norm) for y in v] for x in v]
    def distance(u,v):
        pu,pv = projector(u),projector(v)
        return 1-sum(pu[i][j]*pv[j][i] for i in range(2) for j in range(2))
    distances = {pair: [distance(lines[(pair[0]+k)%3], lines[(pair[1]+k)%3]) for k in range(3)]
                 for pair in combinations(range(3),2)}
    assert all(len(set(ds)) == 3 and min(ds) > 0 for ds in distances.values())
    def joint(layers):
        return sum(weights[i]*weights[j]*prod(ds[r] for r in layers)
                   for (i,j),ds in distances.items())
    g = joint(range(3))
    for r in range(3):
        others = [s for s in range(3) if s != r]
        assert sum(1/joint((r,s)) for s in others) < 1/g+1/joint((r,))
        spent = sum((g/joint((r,s)))*(joint((r,))-joint((r,s))) for s in others)
        assert spent < joint((r,))-g


if __name__ == "__main__":
    for weights in [(Q(1,64),)*3, (Q(1,63), Q(1,64), Q(1,65))]:
        verify([(1,0),(1,1),(1,3)], weights)
    print("All three hard-report layer budgets strictly satisfied at equal and unequal weights.")
