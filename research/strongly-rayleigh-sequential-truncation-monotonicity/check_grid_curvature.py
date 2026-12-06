"""Exact interaction energy and matrix rank for a full-rank two-triple perturbation."""
from fractions import Fraction as Q
from itertools import product
from math import prod

from boundary_fiber_test import determinant
from check_zero_curve_quadrature import evaluate, polynomial


def check():
    nodes = [-4, -2, Q(14, 15)]
    a = polynomial([-5, -3, -1], Q(1))
    b = polynomial(nodes, Q(-15, 1000))
    la = sum(a[:3])
    raw = [prod(Q(1-t, s-t) for t in nodes if t != s) for s in nodes]
    prob = [weight*evaluate(a, s)/la for weight, s in zip(raw, nodes)]
    assert sum(prob) == 1 and min(prob) > 0 and sum(b[:3]) == 0
    u = [[Q(k == order)-ak/la for k, ak in enumerate(a)] for order in (0, 1)]
    assert all(sum(row[:3]) == 0 for row in u)
    change = [[sum(row[i]*row[j] for row in u) for j in range(4)] for i in range(4)]
    e = [[sum(evaluate(row, s)*evaluate(row, t) for row in u) /
          (evaluate(a, s)*evaluate(a, t)) for t in nodes] for s in nodes]
    assert all(sum(w*x for w, x in zip(prob, row)) == 0 for row in e)
    assert e == list(map(list, zip(*e)))
    energy = sum(prob[i]*prob[j]*e[i][j]**2 for i, j in product(range(3), repeat=2))
    basis_det = determinant([a, b, *u])
    assert basis_det != 0 and energy > 0
    for eps in (Q(1, 1000), Q(-1, 400), Q(2, 9)):
        matrix = [[b[i]*a[j]+a[i]*b[j]+eps*change[i][j] for j in range(4)] for i in range(4)]
        assert determinant(matrix) == -eps**2 * basis_det**2
    print("Centered perturbation of full coefficient rank four for every nonzero parameter.")
    print("Exact curvature coefficient (energy/4):", energy/4)


def check_contact_orders():
    # Coordinates in the likelihood-adapted bases (a,b,f) and (c,k,g).
    # Read the Schur residual directly as det(full matrix) / det(pivot).
    for eps in (Q(1, 1000), Q(-1, 400), Q(2, 9)):
        matrices = [
            [[0, 1, 0], [1, 0, 0], [0, 0, eps]],
            [[0, 1, 0], [1, 0, eps], [eps, 0, 0]],
            [[0, 1, eps], [1, eps, 0], [eps, 0, 0]],
            [[0, 1, 0], [1, 0, 0], [eps, 0, 0]],
        ]
        for mat, target in zip(matrices, (eps, -eps**2, eps**3, 0)):
            pivot = [row[:2] for row in mat[:2]]
            assert determinant(mat)/determinant(pivot) == target
    print("Straight perturbations: first-, second-, third-order and zero Schur residuals.")


if __name__ == "__main__":
    check()
    check_contact_orders()
