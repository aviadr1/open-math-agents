"""Exact coefficient map and certificate checks for the two-count monitoring problem.

Tables B and L are dictionaries keyed by (inner power, outer power).
The dimensions are explicit, so omitted entries denote zeros.
"""
from fractions import Fraction as Q
from itertools import product

from check_quadrature_fibers import symmetric_pencil


def bezout_column(b, exponent):
    """Bezout matrix of b(z) and z^exponent in ascending monomials."""
    d = len(b) - 1
    matrix = [[0 for _ in range(d)] for _ in range(d)]
    for i, coefficient in enumerate(b):
        high, low = max(i, exponent), min(i, exponent)
        sign = 1 if i > exponent else -1
        for offset in range(high - low):
            matrix[high-1-offset][low+offset] += sign * coefficient
    return matrix


def coefficient_map(b, d, h):
    """For each monomial D, return all outer coefficients of Bez_z(B,D)."""
    return {(i, j): {k+j: bezout_column([b.get((u, k), 0) for u in range(d+1)], i)
                      for k in range(h+1)}
            for i, j in product(range(d+1), range(h+1))}


def psd_rank(matrix):
    """Exact Schur complements, including singular matrices. Raise on failure."""
    a = [list(map(Q, row)) for row in matrix]
    n = len(a)
    if any(len(row) != n for row in a) or any(a[i][j] != a[j][i]
                                               for i in range(n) for j in range(i)):
        raise ValueError("matrix must be square and symmetric")
    rank = 0
    for i in range(n):
        pivot = a[i][i]
        if pivot < 0 or (pivot == 0 and any(a[i][i+1:])):
            raise ValueError("matrix is not positive semidefinite")
        if pivot:
            rank += 1
            for j in range(i+1, n):
                for k in range(j, n):
                    a[j][k] -= a[i][j]*a[i][k]/pivot
                    a[k][j] = a[j][k]
    return rank


def check_dual(b, report, d, h, moments):
    """Verify all -L(D) identities and positivity of the block Hankel matrix."""
    if len(moments) != 2*h+1 or any(len(m) != d or any(len(row) != d for row in m)
                                     for m in moments):
        raise ValueError("incorrect block moment dimensions")
    for ij, pieces in coefficient_map(b, d, h).items():
        value = sum(moments[k][u][v]*matrix[u][v] for k, matrix in pieces.items()
                    for u, v in product(range(d), repeat=2))
        if value != -report.get(ij, 0):
            raise ValueError(f"failed coefficient identity for {ij}")
    hankel = [[moments[k+l][u][v] for l in range(h+1) for v in range(d)]
              for k in range(h+1) for u in range(d)]
    return psd_rank(hankel)


def solve_unique(rows, rhs):
    a = [list(map(Q, row))+[Q(b)] for row, b in zip(rows, rhs)]
    n = len(a[0])-1
    for i in range(n):
        pivot = next((j for j in range(i, len(a)) if a[j][i]), None)
        if pivot is None:
            raise ValueError("certificate not determined on these fibers")
        a[i], a[pivot] = a[pivot], a[i]
        a[i] = [v/a[i][i] for v in a[i]]
        for j in range(len(a)):
            if j != i and a[j][i]:
                a[j] = [v-a[j][i]*u for v, u in zip(a[j], a[i])]
    if any(row[-1] for row in a[n:]):
        raise ValueError("inconsistent coefficient equations")
    return [row[-1] for row in a[:n]]


def certificate_on_fibers(b, report, d, h, fibers):
    """Recover a canonical inner Hankel moment block at each given rational fiber."""
    basis = []
    for w in fibers:
        poly = [sum(b.get((u, k), 0)*w**k for k in range(h+1)) for u in range(d+1)]
        if not poly[-1]:
            raise ValueError("this constructor requires finite inner roots")
        for i in range(d):
            seq = [Q(t == i) for t in range(d)]
            for j in range(d-1):
                seq.append(-sum(poly[t]*seq[t+j] for t in range(d))/poly[-1])
            basis.append((w, seq))
    rows, rhs = [], []
    for ij, pieces in coefficient_map(b, d, h).items():
        rows.append([sum(matrix[u][v]*seq[u+v]*w**k for k, matrix in pieces.items()
                         for u, v in product(range(d), repeat=2)) for w, seq in basis])
        rhs.append(-report.get(ij, 0))
    coeffs = solve_unique(rows, rhs)
    return [[[sum(c*w**k*seq[u+v] for c, (w, seq) in zip(coeffs, basis))
              for v in range(d)] for u in range(d)] for k in range(2*h+1)]


def check_examples():
    _, b = symmetric_pencil()
    report = {(u, v): 1 for u, v in product(range(3), repeat=2)}
    fibers = [Q(k, 20) for k in (-30, -17, -13, 21, 13)]
    moments = certificate_on_fibers(b, report, 3, 3, fibers)
    assert check_dual(b, report, 3, 3, moments) == 12
    print("Two cap-two reports: exact 12-by-12 positive definite certificate, 16 identities.")

    # Correlated negative control: report accepts count pairs (0,0) and (1,1).
    b = {(0, 0): 1, (1, 1): -1}
    a = {(i, j): Q(3 if i == j else 5, 4) for i, j in product(range(2), repeat=2)}
    separator = {ij: (-1)**sum(ij) - v/4 for ij, v in a.items()}
    terms = [Q(0)]*3
    for ij, pieces in coefficient_map(b, 1, 1).items():
        for k, mat in pieces.items():
            terms[k] += separator[ij]*mat[0][0]
    gram = [[terms[0], terms[1]/2], [terms[1]/2, terms[2]]]
    assert psd_rank(gram) == 2 and separator[0, 0]+separator[1, 1] == Q(13, 8)
    print("Joint equality report: exact positive definite separator with L(D)=13/8.")


if __name__ == "__main__":
    check_examples()
