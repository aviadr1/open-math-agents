"""Exact thin-fiber upper and lower certificates for caps of two on triples."""
from fractions import Fraction as Q
from itertools import product
from math import gcd

from check_coupled_quadrature import bracket, evaluate, pencil, verify_nodes


def symmetric_pencil():
    # 64 * ((z+1+i/8)(w+1+i/8)-1/2), cubed and phase-centered.
    factors = {(0, 0): (31, 16), (0, 1): (64, 8), (1, 0): (64, 8), (1, 1): (64, 0)}
    poly = {(0, 0): (1, 0)}
    for _ in range(3):
        grown = {}
        for (i, j), (x, y) in poly.items():
            for (p, q), (u, v) in factors.items():
                a, b = grown.get((i+p, j+q), (0, 0))
                grown[i+p, j+q] = a+x*u-y*v, b+x*v+y*u
        poly = grown
    s, t = (sum(poly[i,j][k] for i,j in product(range(3), repeat=2)) for k in (0, 1))
    A = {key: s*x+t*y for key, (x, y) in poly.items()}
    B = {key: s*y-t*x for key, (x, y) in poly.items()}
    scale = gcd(*A.values(), *B.values())
    A, B = ({key: v//scale for key, v in table.items()} for table in (A, B))
    assert min(A.values()) > 0 and all(B[i,j] == B[j,i] for i,j in B)
    return A, B


def sign_at(coeffs, mid, rad):
    """Sign of a univariate polynomial on the whole indicated interval."""
    value = evaluate(coeffs, mid)
    error = sum(abs(c)*i*(abs(mid)+rad)**(i-1)*rad for i,c in enumerate(coeffs) if i)
    assert abs(value) > error
    return 1 if value > 0 else -1


def fiber_sign(B, z, mid, rad):
    return sign_at([sum(B[i,j]*z**i for i in range(4)) for j in range(4)], mid, rad)


def verify_thin(B, ws, zs):
    H = [sum(B[i,j] for i in range(3)) for j in range(4)]
    assert sum(H[:3]) == 0 and H[3] != 0
    assert len(set(ws)) == 3
    outcomes = []
    for outer, inners in zip(ws, zs):
        mid, rad = bracket(H, outer)
        assert mid+rad < 1 and len(set(inners)) == 3
        # The three disjoint brackets exhaust the cubic fiber.
        for start in inners:
            assert fiber_sign(B,Q(start,1000),mid,rad)*fiber_sign(B,Q(start+1,1000),mid,rad) < 0
        # At a simple real fiber root, A / (partial_z B) < 0.
        derivative_sign = sign_at([i*H[i] for i in range(1,4)], mid, rad)
        outer_weight_sign = (1 if H[3] > 0 else -1) * derivative_sign
        numerator_sign = fiber_sign(B,Q(1),mid,rad)
        for start in inners:
            assert start != 1000 and start+1 != 1000
            denominator_sign = 1 if start < 1000 else -1
            outcomes.append(-outer_weight_sign * numerator_sign * denominator_sign)
    return outcomes


def check():
    _, B = pencil()
    assert verify_thin(B, [-2125,-1238,856], [
        [-5329,-3061,961], [-4201,-628,881], [-2236,-1006,845]]) == [1]*9
    print("Earlier coupled pencil: nine strictly positive nodes on three fibers")

    A, B = symmetric_pencil()
    signs = verify_thin(B, [-866,-653,675], [
        [-2112,1084,4818], [-3262,54,751], [-811,-639,662]])
    assert min(signs) < 0 < max(signs)
    print("Symmetric pencil: unique thin rule has signs", signs)
    # First coordinate k/20, second coordinate in [j,j+1]/1000.
    fibers = [(-30, [-2446,-1907,-1149]), (-17, [-2165,948,3949]),
              (-13, [-3283,48,738]), (21, [-863,-698,394]), (13, [-807,-634,688])]
    verify_nodes(A, B, [(Q(k,20), j) for k, starts in fibers for j in starts])
    print("Positive 15-node rule on five fibers; exact minimum is five in either orientation")


if __name__ == '__main__':
    check()
