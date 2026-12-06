"""Enumerate six-mark bases and compare all query levels and increasing events."""
from collections import Counter
from itertools import combinations, product
from math import prod

from check_support_exclusive import determinant


def increasing_events(bits):
    events = [0, 1]
    for k in range(bits):
        events = [a | (b << (1 << k)) for a in events for b in events if a & ~b == 0]
    return events


def verify():
    e = [[int(i == j) for j in range(3)] for i in range(3)]
    groups = [v+[0,0,0] for v in e] + [[0,0,0]+v for v in e] + [v+v for v in e]
    exterior = [[1,2,3], [2,0,1], [1,1,-1], [0,3,-2], [1,-1,0]]
    columns = groups + [v+[0,0,0] for v in exterior]
    mass, derivative, support, collisions = Counter(), Counter(), set(), set()
    for basis in combinations(range(len(columns)), 6):
        weight = determinant([columns[i] for i in basis])**2
        if not weight:
            continue
        counts = tuple(sum(3*j <= i < 3*j+3 for i in basis) for j in range(3))
        failures = tuple(j for j,k in enumerate(counts) if k == 3)
        if len(failures) == 2:
            collisions.add(failures)
        ext = sum(1 << (i-9) for i in basis if i >= 9)
        if not failures:
            mass[ext] += weight
            support.add(counts)
        if counts[0] <= 2:
            # Four times the differentiated and evaluated multiplier per
            # group: 4*h*(1/2)**(h-1), with h the number of holes.
            derivative[ext] += weight * prod([0,4,4,3][3-n] for n in counts[1:])
    assert len(collisions) == 3
    assert [set(row[i] for row in support) for i in range(3)] == [{0,1,2},{1,2},{1,2}]
    assert derivative == Counter({k:16*v for k,v in mass.items()})

    # Two equal-sum count pairs with unequal products of differentiated
    # multiplicities cannot be made equal by any choice of fields.
    triples = [tuple(3-x for x in row) for row in support]
    values = {}
    witness = False
    for a,b in product(triples, repeat=2):
        key = tuple(x+y for x,y in zip(a,b))
        amplitude = prod(a)*prod(b)
        if key in values and values[key] != amplitude:
            witness = True
        values[key] = amplitude
    assert witness

    checks = 0
    n = len(exterior)
    for query in range(1,1 << n):
        outside = [i for i in range(n) if not query & (1 << i)]
        levels = {}
        for ext,weight in mass.items():
            k = (ext & query).bit_count()
            pattern = sum(1 << j for j,i in enumerate(outside) if ext & (1 << i))
            levels.setdefault(k,Counter())[pattern] += weight
        for event in increasing_events(len(outside)):
            previous = None
            for _,table in sorted(levels.items()):
                hits = sum(v for x,v in table.items() if event & (1 << x))
                total = sum(table.values())
                if previous is not None:
                    assert hits*previous[1] <= previous[0]*total
                    checks += 1
                previous = hits,total
    print(f'Three collision pairs, two exact report eliminations and {checks} increasing-event comparisons verified.')


if __name__ == '__main__':
    verify()
