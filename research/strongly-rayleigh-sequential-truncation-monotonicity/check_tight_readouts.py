"""Enumerate a rank-eight example, including all surviving patterns and upsets."""
from collections import Counter
from itertools import combinations
from math import comb

from check_support_exclusive import determinant


def vector(*directions):
    return [int(i in directions) for i in range(8)]


def verify():
    query = [vector(i) for i in range(4)]
    groups = [
        [vector(0), vector(1), vector(0,1)],
        [vector(2), vector(3), vector(2,3)],
        [vector(0,4), vector(1,5), vector(2,4,6)],
        [vector(3,5), vector(0,4,5), vector(2,4,7)],
    ]
    exterior = [vector(0,2,4,6), vector(1,3,5,7), vector(0,1,6,7)]
    columns = query + sum(groups, []) + exterior
    maxima = [0]*16
    tables = Counter()
    marginal = Counter()
    differentiated = Counter()
    for basis in combinations(range(len(columns)), 8):
        weight = determinant([columns[i] for i in basis])**2
        if not weight:
            continue
        selected = set(basis)
        q = len(selected.intersection(range(4)))
        counts = [len(selected.intersection(range(4+3*j, 7+3*j))) for j in range(4)]
        for mask in range(16):
            size = q + sum(counts[j] for j in range(4) if mask & (1 << j))
            maxima[mask] = max(maxima[mask], size)
        ext = sum(1 << (i-16) for i in selected if i >= 16)
        if min(counts):
            tables[q,ext] += weight
        if q >= 1:
            # One designated query bit pinned after uniform symmetrization:
            # multiply by q (the common denominator is four).
            remaining = tuple(i for i in basis if i >= 10)
            key = q-1, remaining
            if min(counts[:2]):
                marginal[key] += q*weight
                total = counts[0]+counts[1]
                assert total <= 3
                # Twice the evaluation of both first derivatives at 1/2.
                differentiated[key] += q*weight*counts[0]*counts[1]*(2**(3-total))
    assert differentiated == Counter({k:2*v for k,v in marginal.items()})
    values = [size - mask.bit_count() for mask,size in enumerate(maxima)]
    peak = max(q for q, ext in tables)
    tight = [mask for mask,v in enumerate(values) if v == peak]
    assert maxima[0] == 4 and min(values) == peak == 2 and max(tight) == 3
    assert all(mask & ~3 == 0 for mask in tight)
    assert all(len({ext for q,ext in tables if q == level}) >= 4 for level in [1,2])
    mass = [sum(tables[level,x] for x in range(8)) for level in [1,2]]
    events = 0
    for event in range(256):
        included = {x for x in range(8) if event & (1 << x)}
        if any((x | y) not in included for x in included for y in range(8)):
            continue
        totals = [sum(tables[level,x] for x in included) for level in [1,2]]
        assert totals[0]*mass[1] >= totals[1]*mass[0]
        events += 1
    assert events == 20
    print(f'16 rank tests, {len(marginal)} exact marginal cells and {events} increasing events verified.')


if __name__ == '__main__':
    verify()
