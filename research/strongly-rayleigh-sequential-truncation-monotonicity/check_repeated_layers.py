"""Enumerate a rank-six example and compare all accepted cells with the layer formula."""
from fractions import Fraction as Q
from itertools import combinations
from math import prod
from random import Random

from check_support_exclusive import determinant


def verify(seed):
    colors = [(1, -1), (1, 0), (1, 2)]
    sites, weights, groups = [], [], []
    for k, color in enumerate(colors):
        i, j, h = k, (k+1)%3, (k+2)%3
        plus = [int(a in (i, j)) for a in range(3)]
        minus = [int(a == i)-int(a == j) for a in range(3)]
        other = [int(a == h) for a in range(3)]
        groups.append(set(range(len(sites), len(sites)+3)))
        for layer, weight in zip([plus, minus, other, plus], [1, 2, 4, 1]):
            sites.append([entry*c for entry in layer for c in color])
            weights.append(weight)
    rng = Random(seed)
    probes = [[rng.randrange(-3, 4) for _ in range(6)] for _ in range(2)]
    sites += probes
    weights += [1, 1]
    masses = [0]*4
    collisions = set()
    for cols in combinations(range(len(sites)), 6):
        w = determinant([sites[k] for k in cols])**2 * prod(weights[k] for k in cols)
        failures = tuple(k for k, group in enumerate(groups) if group.issubset(cols))
        if w and len(failures) == 2:
            collisions.add(failures)
        if not failures:
            masses[int(12 in cols) + 2*int(13 in cols)] += w
    assert len(collisions) == 3 and min(masses) > 0

    # Background covariance on each layer is 4 times the sum of color outer products.
    a = 4*sum(x*x for x,y in colors)
    b = 4*sum(x*y for x,y in colors)
    c = 4*sum(y*y for x,y in colors)
    det = a*c-b*b

    def inner(x, y):
        return Q(c*x[0]*y[0]-b*(x[0]*y[1]+x[1]*y[0])+a*x[1]*y[1], det)

    def form(x, y, color=None):
        value = sum(inner(i,j) for i,j in zip(x,y))
        if color is not None:
            value -= sum(inner(i,color)*inner(color,j) for i,j in zip(x,y))/inner(color,color)
        return value

    def three_cells(x,y,color=None):
        ux, vy = form(x,x,color), form(y,y,color)
        return [ux, vy, ux*vy-form(x,y,color)**2]

    volume = [32*inner(t,t)**3 for t in colors]
    collision = sum(volume[i]*volume[j]*(1-inner(x,y)**2/(inner(x,x)*inner(y,y)))**3
                    for (i,x),(j,y) in combinations(enumerate(colors), 2))
    empty = 1-sum(volume)+collision
    x,y = [[v[k:k+2] for k in (0,2,4)] for v in probes]
    cells = three_cells(x,y)
    for t,p in zip(colors,volume):
        cells = [mass-p*loss for mass,loss in zip(cells,three_cells(x,y,t))]
    assert [det**3*v for v in [empty,*cells]] == masses
    assert masses[1]*masses[2] >= masses[0]*masses[3]


if __name__ == "__main__":
    for seed in range(8):
        verify(seed)
    print("Three transverse triples, eight probe pairs: all 32 cell masses and all three collisions verified.")
