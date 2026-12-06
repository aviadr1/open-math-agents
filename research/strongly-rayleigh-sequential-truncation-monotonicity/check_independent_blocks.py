"""Cross-check simultaneous two-direction elimination and conditioning with exact minors."""
from fractions import Fraction as Q
from itertools import combinations, product
from math import lcm, prod

from check_support_exclusive import determinant


def subsets(indices):
    return [s for k in range(len(indices)+1) for s in combinations(indices, k)]


def minor(matrix, indices):
    if not indices:
        return Q(1)
    rows = [[matrix[i][j] for j in indices] for i in indices]
    scale = lcm(*(x.denominator for row in rows for x in row))
    return Q(determinant([[int(x*scale) for x in row] for row in rows]), scale**len(rows))


def capped_mass(matrix, ext):
    # For a four-site count S, 1[S<=2] = 1 - binom(S,3) + 3 binom(S,4).
    options = [
        [((), 1)] + [(s, -1) for s in combinations(range(g,g+4), 3)]
        + [(tuple(range(g,g+4)), 3)] for g in (0,4,8)
    ]
    return sum(a*b*c*minor(matrix, i+j+k+ext)
               for (i,a),(j,b),(k,c) in product(*options))


def check():
    groups = range(3)
    h = [(1,0),(0,1),(1,1),(1,-1)]
    dirs = [
        [(1,0),(0,1),(1,1),(1,0),(0,1)],
        [(0,1),(1,1),(1,0),(1,1),(0,1)],
        [(1,1),(1,0),(0,1),(1,0),(1,1)],
    ]
    d = [Q(7,16),Q(1,2),Q(9,16),Q(5,8)]
    parent = [[Q(0) for _ in range(17)] for _ in range(17)]
    for i in range(17):
        parent[i][i] = d[i%4] if i<12 else Q(1,2)
    for g in groups:
        for i,(x,y) in enumerate(dirs[g]):
            for j,(a,b) in enumerate(h):
                parent[12+i][4*g+j] = parent[4*g+j][12+i] = Q(x*a+y*b,128)
    assert all(sum(abs(x) for j,x in enumerate(row) if i!=j) < min(row[i],1-row[i])
               for i,row in enumerate(parent))
    aux = (15,16)
    child = [[parent[i][j]-2*sum(parent[i][k]*parent[k][j] for k in aux)
              for j in range(15)] for i in range(15)]
    for g,k in combinations(groups,2):
        assert any(child[i][j] for i in range(4*g,4*g+4) for j in range(4*k,4*k+4))
    weights = {s: prod(d[j] if j in s else 1-d[j] for j in range(4))
               for s in subsets(range(4)) if len(s)<=2}
    mass = sum(weights.values())
    p = [sum(w for s,w in weights.items() if j in s)/mass for j in range(4)]
    c = Q(0)
    for i,j in combinations(range(4),2):
        both = sum(w for s,w in weights.items() if i in s and j in s)/mass
        area = h[i][0]*h[j][1]-h[j][0]*h[i][1]
        c += (p[i]*p[j]-both)*area**2/(128**4*d[i]*(1-d[i])*d[j]*(1-d[j]))
    assert c>0
    mean = [[parent[12+i][12+j] + sum(parent[12+i][4*g+k]*parent[12+j][4*g+k] *
             ((1-p[k])/(1-d[k])-p[k]/d[k]) for g in groups for k in range(4))
             for j in range(5)] for i in range(5)]
    # For each group apply I-c*d_x*d_y by finite differences at 0 and 1.
    terms = [(0,0,1-c),(1,0,c),(0,1,c),(1,1,-c)]
    matrices = []
    for setting in product(terms, repeat=3):
        data = [[mean[i][j] + sum(setting[g][k]*dirs[g][i][k]*dirs[g][j][k]
                 for g in groups for k in (0,1)) for j in range(5)] for i in range(5)]
        matrices.append((prod(w for _,_,w in setting), data))
    inclusion = {}
    for s in subsets(range(5)):
        direct = capped_mass(parent,tuple(12+i for i in s))
        assert direct == mass**3 * sum(w*minor(b,s) for w,b in matrices)
        if 3 in s and 4 in s:
            j = tuple(i for i in s if i<3)
            inclusion[j] = capped_mass(child,tuple(12+i for i in j))
            assert direct == inclusion[j]/4
    def cell(*i):
        return inclusion[tuple(sorted(i))]/inclusion[()]
    for i,j in combinations(range(3),2):
        k, = set(range(3))-{i,j}
        a = cell(i,k)*cell(j,k)-cell(k)*cell(i,j,k)
        b = cell(i)*cell(j,k)+cell(j)*cell(i,k)-cell(i,j,k)-cell(k)*cell(i,j)
        c0 = cell(i)*cell(j)-cell(i,j)
        assert a>=0 and c0>=0 and b*b<=4*a*c0
    print("Verified 32 auxiliary polynomial coefficients, 8 conditioned minors and 3 Rayleigh discriminants.")


if __name__ == "__main__":
    check()
