"""Enumerate a rank-five pair of correlated cuts passing only with the cross term."""
from fractions import Fraction as Q
from itertools import product, combinations

from check_independent_blocks import minor, subsets


def e2(a):
    return sum(a[i][i]*a[j][j]-a[i][j]*a[j][i] for i,j in combinations(range(len(a)),2))


def verify_margins():
    b = Q(1,10)
    r = 5
    for coupling,passes in [(Q(3,5),True),(Q(1,2),False)]:
        m = [[Q(4 if i==j else 0) for j in range(6)] for i in range(6)]
        m[-1][-1] = b
        m[0][-1] = m[-1][0] = coupling
        assert minor(m,range(6))>0
        score = (1+b)**2/(r-1)+b*b+2*coupling**2
        assert (score>1) == passes
        trace = sum(row[i] for i,row in enumerate(m))
        constant = 1+trace+e2(m)
        slopes = [1+trace-m[i][i] for i in range(r)]
        # Evaluate the local matrix polynomial at its square-completing shift.
        shift = [sum(slopes)/(r-1)-s for s in slopes]
        shifted = [row[:] for row in m]
        for i,v in enumerate(shift):
            shifted[i][i] -= v
        center = 1 + sum(row[i] for i,row in enumerate(shifted)) + e2(shifted)
        assert center == constant - sum(shift[i]*shift[j] for i,j in combinations(range(r),2))
        assert 2*center == 1-score


def verify_two_caps():
    n = 15
    a = [[Q(0) for _ in range(n)] for _ in range(n)]
    for start in (0,6):
        for i in range(5):
            a[start+i][start+i] = Q(4)
        a[start+5][start+5] = Q(1,10)
        a[start][start+5] = a[start+5][start] = Q(3,5)
    for i in range(5):
        a[i][i+6] = a[i+6][i] = Q(1,100)
    for j in range(12,15):
        a[j][j] = Q(1)
        for start in (0,6):
            for i in range(5):
                a[start+i][j] = a[j][start+i] = Q((i*j+start+j)%5-2,100)
    # Eliminating the two inactive directions only changes their own first
    # diagonals. The remaining matrix is strictly diagonally dominant.
    free = [i for i in range(n) if i not in (5,11)]
    for i in free:
        diag = a[i][i]-sum(a[i][k]**2/a[k][k] for k in (5,11))
        assert diag>sum(abs(a[i][j]) for j in free if j!=i)
    w = {}
    groups = [[s for s in subsets(range(k,k+6)) if len(s)<=2] for k in (0,6)]
    for s in subsets(range(12,15)):
        w[s] = sum(minor(a,b+c+s) for b,c in product(*groups))
        assert w[s]>0
    def cell(*i):
        return w[tuple(sorted(i))]
    for i,j in combinations(range(12,15),2):
        k, = set(range(12,15))-{i,j}
        qa = cell(i,k)*cell(j,k)-cell(k)*cell(i,j,k)
        qb = cell(i)*cell(j,k)+cell(j)*cell(i,k)-cell()*cell(i,j,k)-cell(k)*cell(i,j)
        qc = cell(i)*cell(j)-cell()*cell(i,j)
        assert qa>=0 and qc>=0 and qb*qb<=4*qa*qc
    return len(w)*len(groups[0])*len(groups[1])


if __name__ == "__main__":
    verify_margins()
    count = verify_two_caps()
    print(f"Verified both spectral margins and three Rayleigh discriminants from {count} retained rank-five-cut patterns.")
