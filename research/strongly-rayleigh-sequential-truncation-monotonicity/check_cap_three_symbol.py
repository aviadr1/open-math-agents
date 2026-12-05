"""Check the cap-three polynomial against physical likelihood minors."""
from fractions import Fraction as Q
from itertools import product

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


if __name__ == "__main__":
    check_poles()
    print(f"Matched every exterior cell across {check_patterns()} physical patterns.")
