"""Rational finite certificates for the sender run-length memory argument."""
from fractions import Fraction as F
from itertools import product

from fresh_test_arena import class_value


def determinant(mat):
    a = [row[:] for row in mat]
    d = F(1)
    for i in range(len(a)):
        # Used only on positive definite Gram matrices.
        pivot = a[i][i]
        assert pivot > 0
        d *= pivot
        for row in a[i+1:]:
            ratio = row[i]/pivot
            for j in range(i+1,len(a)):
                row[j] -= ratio*a[i][j]
    return d


def main():
    for h in range(2,7):
        nodes = [F(1,2**k) for k in range(h)]
        W = [[sum(t**(i+j+1) for t in nodes)/8 for j in range(h)] for i in range(h)]
        det = determinant(W)
        vandermonde = F(1)
        for i,j in product(range(h),repeat=2):
            if i < j:
                vandermonde *= (nodes[i]-nodes[j])**2
        for t in nodes:
            vandermonde *= t/8
        assert det == vandermonde
        delta = det/(2*h*sum(W[i][i] for i in range(h))**(h-1))
        assert delta > 0
    prev = F(1)
    for k in range(1,31):
        strengths = [(1-F(1,2**j))/2 for j in range(k)]
        weights = [F(1,2**(j+1)) for j in range(k)] + [F(1,2**k)]
        upper = -class_value(strengths+[F(1,2)],weights)
        lower = -class_value(strengths+[(1-F(1,2**k))/2],weights)
        assert F(1,8) <= lower <= upper <= prev
        assert upper-lower <= F(1,4**k)
        prev = upper
    print("Five rational Gram determinants and 30 finite-counter security intervals passed.")


if __name__ == "__main__":
    main()
