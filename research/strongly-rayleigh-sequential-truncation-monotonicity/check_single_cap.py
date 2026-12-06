"""Exact check of the spectral covariance identity against principal minors."""
from fractions import Fraction as Q
from itertools import combinations, product
from math import prod


def det(matrix):
    if not matrix:
        return 1
    return sum((-1)**j * x * det([row[:j] + row[j+1:] for row in matrix[1:]])
               for j, x in enumerate(matrix[0]))


def covariance(weights, xs, ys):
    total = sum(weights)
    def mean(values):
        return sum(w*v for w, v in zip(weights, values)) / total
    return mean([x*y for x, y in zip(xs, ys)]) - mean(xs)*mean(ys)


def check():
    # Strict diagonal dominance of both K and I-K proves admissibility.
    integers = [[12,0,0,0,2,-1], [0,14,0,0,-1,3], [0,0,17,0,1,1],
                [0,0,0,19,-2,-2], [2,-1,1,-2,15,2], [-1,3,1,-2,2,16]]
    kernel = [[Q(x,32) for x in row] for row in integers]
    for i, row in enumerate(kernel):
        assert sum(abs(x) for j,x in enumerate(row) if i != j) < min(row[i],1-row[i])
    nodes = set(range(6))
    # Möbius inversion of inclusion probabilities gives exact configuration masses.
    masses = {}
    for size in range(6,-1,-1):
        for sites in combinations(sorted(nodes), size):
            event = frozenset(sites)
            inclusion = det([[kernel[i][j] for j in sites] for i in sites])
            masses[event] = inclusion - sum(v for s,v in masses.items() if event < s)
    assert min(masses.values()) >= 0 and sum(masses.values()) == 1
    block = range(4)
    levels = [kernel[j][j] for j in block]
    hs = [[kernel[4][j]**2 / (p*(1-p)), kernel[5][j]**2 / (p*(1-p)),
           kernel[4][j]*kernel[5][j] / (p*(1-p))] for j,p in enumerate(levels)]
    for cap in range(5):
        configs = [s for s in masses if len(s.intersection(block)) <= cap]
        observed = covariance([masses[s] for s in configs],
                              [4 in s for s in configs], [5 in s for s in configs])
        bits = [b for b in product((0,1), repeat=4) if sum(b) <= cap]
        weights = [prod(p if bit else 1-p for p,bit in zip(levels,b)) for b in bits]
        offdiag = [kernel[4][5] + sum((p-bit)*h[2] for p,bit,h in zip(levels,b,hs))
                   for b in bits]
        predicted = -(sum(w*a for w,a in zip(weights,offdiag))/sum(weights))**2
        for j,k in combinations(block,2):
            c = covariance(weights, [b[j] for b in bits], [b[k] for b in bits])
            x,y,d = hs[j]
            xx,yy,dd = hs[k]
            coefficient = x*yy + xx*y - 2*d*dd
            assert c <= 0 <= coefficient
            predicted += c * coefficient
        assert observed == predicted <= 0
        print(f"cap {cap}: covariance {observed}")


if __name__ == "__main__":
    check()
