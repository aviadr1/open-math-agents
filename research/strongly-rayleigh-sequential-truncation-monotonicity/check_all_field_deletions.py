"""Prove each exterior pair odds polynomial positive on the compactified field cube."""
from itertools import combinations, product

from check_support_exclusive import determinant


# Rows are the real and imaginary parts of the six exterior vectors.
EXTERIOR_REAL = [
    [3,-1,3,-3,-3,1], [-1,0,0,1,-1,-2], [2,-2,-1,0,-3,-2],
    [1,0,-3,-3,-3,2], [0,0,-3,1,2,2], [0,-1,3,-3,-2,3],
]
EXTERIOR_IMAG = [
    [-3,1,-1,2,-2,1], [-2,2,-1,1,3,3], [-1,1,-1,2,-1,1],
    [-3,3,0,-2,2,0], [1,3,0,2,2,-2], [-2,3,-2,1,-1,2],
]


def basis_table():
    e = [[int(i == j) for j in range(3)] for i in range(3)]
    groups = [v + [0,0,0] for v in e]
    groups += [v + [(i+1)*x for x in v] for i,v in enumerate(e)]
    groups += [v + [-v[k]+2*v[(k+1)%3] for k in range(3)] for v in e]
    real = groups + EXTERIOR_REAL
    imag = [[0]*6 for _ in groups] + EXTERIOR_IMAG
    n = len(EXTERIOR_REAL)
    table = [0]*(1 << n)
    collisions = set()
    for basis in combinations(range(len(real)),6):
        fail = [i for i in range(3) if all(3*i+j in basis for j in range(3))]
        if len(fail) == 1:
            continue
        block = [real[k]+[-b for b in imag[k]] for k in basis]
        block += [imag[k]+real[k] for k in basis]
        weight = determinant(block)
        assert weight >= 0
        if fail:
            if weight:
                collisions.add(tuple(fail))
        else:
            table[sum(1 << (i-9) for i in basis if i >= 9)] += weight
    assert len(collisions) == 3
    return table


def coefficients(table, n, i, j):
    others = [k for k in range(n) if k not in (i,j)]
    result = []
    for deg in product(range(3), repeat=len(others)):
        twice = sum(1 << k for k,d in zip(others,deg) if d == 2)
        once = sum(1 << k for k,d in zip(others,deg) if d == 1)
        subset = once
        value = 0
        while True:
            x,y = twice | subset, twice | (once ^ subset)
            value += table[x | (1 << i)]*table[y | (1 << j)] - table[x]*table[y | (1 << i) | (1 << j)]
            if subset == 0:
                break
            subset = (subset-1) & once
        # The compactification t=y/(1-y) gives Bernstein coefficients
        # c_deg / product binom(2,deg_k). Clear the common denominator.
        result.append(value * 2**(len(others)-deg.count(1)))
    return result


def certify(values, dimension, depth=0):
    if min(values) > 0:
        return 1, depth
    if depth >= 24:
        raise ValueError(f"unresolved box at depth {depth}")
    axis = depth % dimension
    stride = 3**(dimension-1-axis)
    left,right = [0]*len(values), [0]*len(values)
    for k in range(len(values)):
        if (k//stride)%3:
            continue
        l,h = k+stride,k+2*stride
        a,b,c = values[k],values[l],values[h]
        left[k],left[l],left[h] = 4*a,2*(a+b),a+2*b+c
        right[k],right[l],right[h] = left[h],2*(b+c),4*c
    count1, level1 = certify(left,dimension,depth+1)
    count2, level2 = certify(right,dimension,depth+1)
    return count1+count2, max(level1,level2)


def verify():
    n = len(EXTERIOR_REAL)
    table = basis_table()
    records = [certify(coefficients(table,n,i,j),n-2) for i,j in combinations(range(n),2)]
    print(f"{len(records)} odds polynomials, {sum(c for c,d in records)} certified boxes, maximum bisection depth {max(d for c,d in records)}.")


if __name__ == "__main__":
    verify()
