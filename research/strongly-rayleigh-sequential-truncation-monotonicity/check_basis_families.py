"""Rank-six Plücker and spanning-tree examples with genuine collisions."""
from itertools import combinations, product
from math import prod


def vandermonde():
    for basis in combinations(range(12), 6):
        yield set(basis), prod(j-i for i, j in combinations(basis, 2))


def doubled_cycle():
    for omitted in range(7):
        for choices in product(range(2), repeat=6):
            basis = {2*i+j for i,j in zip((i for i in range(7) if i != omitted), choices)}
            yield basis, prod(i+1 for i in basis)


def check(source, reports, query, test):
    tables = [[[0]*8 for _ in range(3)] for _ in range(3)]
    both = 0
    for basis, mass in source:
        counts = [len(g & basis) for g in reports]
        both += mass if counts == [3, 3] else 0
        q = len(query & basis)
        pattern = sum(1 << i for i,t in enumerate(test) if t in basis)
        for k, ranges in enumerate([((0,2),(0,2)), ((1,2),(0,2)), ((1,3),(1,2))]):
            if all(lo <= n <= hi for n,(lo,hi) in zip(counts, ranges)):
                tables[k][q][pattern] += mass
    assert both > 0
    total = 0
    for mask in range(256):
        event = {x for x in range(8) if mask & (1 << x)}
        if any((x|y) not in event for x in event for y in range(8)):
            continue
        for table in tables:
            mass = [sum(row[x] for x in event) for row in table]
            normalizers = list(map(sum, table))
            assert min(normalizers) > 0
            for i,j in combinations(range(3), 2):
                assert mass[i]*normalizers[j] >= mass[j]*normalizers[i]
                total += 1
    return total


if __name__ == '__main__':
    count = check(vandermonde(), [{0,3,6}, {1,4,7}], {2,5}, [8,9,10])
    count += check(doubled_cycle(), [{0,4,8}, {2,6,10}], {1,5}, [3,7,12])
    print(f"Checked {count} increasing-test comparisons in two rank-six families with collisions.")
