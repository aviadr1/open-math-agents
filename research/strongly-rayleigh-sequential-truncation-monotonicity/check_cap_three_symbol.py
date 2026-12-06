"""Check the cap-three polynomial against physical likelihood minors."""
from fractions import Fraction as Q
from itertools import combinations, product
from math import comb, prod

from check_independent_blocks import minor, subsets


def coefficient(active):
    if not active:
        return 62
    if len(active) == 1:
        return 46 if active == (0,) else 42
    return {2: 11, 3: 1, 4: 0}[len(active)]


def check_poles():
    # The intervals isolate both poles. The exact remainder gives signs
    # throughout the two intervals, and the quotient has positive slope.
    for z in range(-12, 4):
        a = 62 + 126*z + 33*z**2 + z**3
        j = 46 + 33*z + 3*z**2
        assert 3*a == (z+22)*j - 826 - 394*z
    for z, sign_j, sign_remainder in [(-10,1,1),(-9,-1,1),(-2,-1,-1),(-1,1,-1)]:
        assert sign_j*(46+33*z+3*z*z) > 0
        assert sign_remainder*(-826-394*z) > 0


def check_patterns():
    n = 18
    scale = 10
    matrix = [[0]*n for _ in range(n)]
    for base in (0,8):
        for i in range(4):
            matrix[base+i][base+i] = 50
            matrix[base+4+i][base+4+i] = (1+i)*scale
            matrix[base][base+4+i] = matrix[base+4+i][base] = scale
            for j in (16,17):
                matrix[base+i][j] = matrix[j][base+i] = (i+j+base)%3-1
    for i in range(4):
        matrix[i][8+i] = matrix[8+i][i] = 1
    matrix[16][16] = matrix[17][17] = 30
    matrix[16][17] = matrix[17][16] = 1
    # The integer matrix is ten times the likelihood matrix.
    # Sylvester's criterion also checks that the example is an L-ensemble.
    assert all(minor(matrix, range(k)) > 0 for k in range(1,n+1))
    physical = [s for s in subsets(range(8)) if len(s)<=3]
    active = [s for s in subsets(range(4)) if coefficient(s)]
    for exterior in subsets((16,17)):
        def mass(pairs):
            total = Q(0)
            for s,t,weight in pairs:
                sites = s + tuple(8+j for j in t) + exterior
                total += weight*minor(matrix, sites)/scale**len(sites)
            return total
        direct = mass((s,t,1) for s,t in product(physical, repeat=2))
        reduced = mass((s,t,coefficient(s)*coefficient(t)) for s,t in product(active, repeat=2))
        assert direct == reduced and direct > 0
    return 4*len(physical)**2


def check_higher_cap():
    spectrum = tuple(range(1,9))
    def partial(values, k):
        return sum(prod(part) for j in range(k+1) for part in combinations(values,j))
    a, j_poly = [], []
    for j in range(5):
        losses = sum(partial(spectrum[:i]+spectrum[i+1:],2-j) for i in range(8))
        a.append(comb(4,j)*(partial(spectrum,4-j)-losses))
        j_poly.append(comb(4,j)*partial(spectrum,3-j))
    assert a == [24032,19436,3450,148,1] and j_poly == [5119,2332,222,4,0]
    # Endpoints are consecutive quarter-integers in this shared ordering.
    for index,left in enumerate([-483,-170,-79,-41,-24,-13,-7]):
        poly = j_poly if index%2 else a
        def value(n):
            return sum(c*Q(n,4)**j for j,c in enumerate(poly))
        assert value(left)*value(left+1) < 0


if __name__ == "__main__":
    check_poles()
    check_higher_cap()
    print(f"Matched every exterior cell across {check_patterns()} physical patterns.")
