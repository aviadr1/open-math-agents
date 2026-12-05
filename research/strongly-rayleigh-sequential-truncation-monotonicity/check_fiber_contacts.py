"""Dimension of the complete-fiber tangent section space, using rational polynomial remainders."""
from fractions import Fraction as Q
from itertools import combinations, product

from check_coupled_quadrature import pencil
from check_zero_curve_quadrature import convolution, polynomial
from check_quadrature_fibers import symmetric_pencil


def rank(rows):
    a = [list(map(Q, row)) for row in rows]
    n = 0
    for j in range(len(a[0])):
        k = next((k for k in range(n, len(a)) if a[k][j]), None)
        if k is None:
            continue
        a[k], a[n] = a[n], a[k]
        for k in range(n+1, len(a)):
            if a[k][j]:
                ratio = a[k][j]/a[n][j]
                a[k] = [v-ratio*u for v, u in zip(a[k], a[n])]
        n += 1
    return n


def contact_dimension(b, d, h):
    # For these full-count exclusions, the unnormalized outer root polynomial is L_z B.
    jpoly = [sum(b[i,k] for i in range(d)) for k in range(h+1)]
    divisor = convolution(jpoly, jpoly)
    assert divisor[-1] and sum(jpoly[:h]) == 0
    columns = []
    for alpha, beta in product(range(d+1), range(h+1)):
        col = []
        for i, j in combinations(range(d+1), 2):
            coeff = [Q(0)]*(2*h+1)
            for k in range(h+1):
                coeff[k+beta] = int(alpha == j)*b[i,k] - int(alpha == i)*b[j,k]
            col.extend(v-coeff[-1]*t/divisor[-1] for v, t in zip(coeff[:-1], divisor[:-1]))
        columns.append(col)
    return len(columns)-rank(zip(*columns))


if __name__ == "__main__":
    a = polynomial([-5,-3,-1], Q(1))
    b = polynomial([-4,-2,Q(14,15)], Q(-15,1000))
    base = {(i,j): a[i]*b[j]+b[i]*a[j] for i,j in product(range(4), repeat=2)}
    assert contact_dimension(base, 3, 3) == 2
    for _, higher in (pencil(), symmetric_pencil()):
        assert rank([[higher[i,j] for j in range(4)] for i in range(4)]) >= 3
        assert contact_dimension(higher, 3, 3) == 1
    print("Complete-fiber contact equations: nullity two at the product and one at both higher-rank pencils.")
