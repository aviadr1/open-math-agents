"""Exact boundary test for a centered admissible pencil. Coefficients in ascending order."""
from fractions import Fraction


def determinant(matrix):
    a = [list(map(Fraction,row)) for row in matrix]
    n = len(a)
    out = Fraction(1)
    for j in range(n):
        pivot = next((i for i in range(j,n) if a[i][j]), None)
        if pivot is None:
            return Fraction(0)
        if pivot != j:
            a[j],a[pivot] = a[pivot],a[j]
            out = -out
        out *= a[j][j]
        for i in range(j+1,n):
            factor = a[i][j]/a[j][j]
            for k in range(j+1,n):
                a[i][k] -= factor*a[j][k]
    return out


def boundary_minors(p, q):
    """Leading principal minors of the symmetric Bezout matrix of the two sections."""
    h = len(p)-1
    if h < 1 or len(q) != h+1 or not p[-1] or not q[-1]:
        raise ValueError("Both boundary sections must have the stated positive degree")
    matrix = [[0 for _ in range(h)] for _ in range(h)]
    for i in range(1,h+1):
        for j in range(i):
            coefficient = p[i]*q[j]-q[i]*p[j]
            for k in range(i-j):
                matrix[i-1-k][j+k] += coefficient
    return tuple(determinant([row[:j] for row in matrix[:j]]) for j in range(1,h+1))


def passes_boundary_test(p, q, multiplier=1):
    """For admissible input, True certifies a positive rule. At d>=3 False rules
    out all such rules using at most h+1 fibers. Degeneracies raise ValueError.
    The caller supplies the correctly centered pencil and report endpoints.
    """
    minors = boundary_minors(p,q)
    if not minors[-1] or p[-1] == multiplier*q[-1]:
        raise ValueError("Shared boundary root or vanishing outer leading coefficient")
    return all(m > 0 for m in minors)
