"""Exact corner, rank and operator checks for three interacting two-dimensional planes."""
from fractions import Fraction as Q
from itertools import combinations
from math import prod


def translated_coefficients(r, s, cosines):
    coeff = {(0, 0): Q(1)}
    for x, y, c in zip(r, s, cosines):
        factor = {(0, 0): Q(1), (1, 0): x, (0, 1): y, (1, 1): x*y*(1-c*c)}
        result = {}
        for (i, j), a in coeff.items():
            for (k, l), b in factor.items():
                slot = i+k, j+l
                result[slot] = result.get(slot, 0)+a*b
        coeff = result
    return coeff


def verify(cosines, sines):
    assert all(c*c+d*d == 1 for c, d in zip(cosines, sines))
    volume = prod(1-c*c for c in cosines)
    q = Q(1, 2)
    p = (1-q)/(1-q*volume)
    table = translated_coefficients((p/6, 2, 3), (q/20, 4, 5), cosines)
    assert (table[0, 0], table[3, 0], table[0, 3], table[3, 3]) == (1, p, q, p+q-1)
    k = [[1-table[i,j]/(table[i,0]*table[0,j]) for j in range(1, 4)] for i in range(1, 4)]
    minors = [k[i][j]*k[l][m]-k[i][m]*k[l][j]
              for i,l in combinations(range(3), 2) for j,m in combinations(range(3), 2)]
    frob_sq = sum(a*a for row in k for a in row)
    # A two-by-two minor has magnitude at most sigma_1 * sigma_2.
    certified_sq = max(abs(v) for v in minors)**2/frob_sq
    bound = (p+q-1)*certified_sq/(4*(2-p-q)*sum(min(i,j)**2
                                                   for i in range(1,4) for j in range(1,4)))
    for c, d in zip(cosines, sines):
        # Kernel of R in this plane is the second coordinate; ker S is (-d,c).
        aa, bb, ab = 1-q*d*d, 1-p-q*c*c, q*c*d
        assert aa >= bound and bb >= bound
        assert (aa-bound)*(bb-bound) >= ab*ab
        assert aa*bb-ab*ab == p*q*(1-c*c-volume)
    multiple = sum(c != 0 for c in cosines) >= 2
    assert (bound > 0) == multiple
    assert (min(p*q*(1-c*c-volume) for c in cosines) > 0) == multiple
    return bound


if __name__ == "__main__":
    choices = [(Q(3,5), Q(4,5)), (Q(5,13), Q(12,13)), (Q(7,25), Q(24,25))]
    for n in (1, 2, 3):
        pairs = choices[:n] + [(Q(0), Q(1))]*(3-n)
        margin = verify(*zip(*pairs))
        print(f"{n} interacting directions: {'strict positive' if margin > 0 else 'zero'} certified margin")
