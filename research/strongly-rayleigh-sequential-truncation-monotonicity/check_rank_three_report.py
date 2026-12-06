"""Exact cubic moments and two-cap cell masses on nondegenerate cuts."""
from fractions import Fraction as Q
from itertools import combinations
from math import prod

from check_independent_blocks import minor, subsets
from check_support_exclusive import determinant


def adj(a):
    rows = []
    for i in range(3):
        row = []
        for j in range(3):
            r,s = [k for k in range(3) if k != j]
            u,v = [k for k in range(3) if k != i]
            row.append((-1)**(i+j)*(a[r][u]*a[s][v]-a[r][v]*a[s][u]))
        rows.append(row)
    return rows


def det3(a):
    b = adj(a)
    return sum(a[0][i]*b[i][0] for i in range(3))


def discriminant(d, cols):
    weights = {s:prod(p if i in s else 1-p for i,p in enumerate(d))
               for s in subsets(range(len(d))) if len(s)<=2}
    mass = sum(weights.values())
    p = [sum(w for s,w in weights.items() if i in s)/mass for i in range(len(d))]
    A = [[0]*3 for _ in range(3)]
    a = 0
    base = [[3,1,-1],[1,-2,2],[-1,2,1]]
    shifted = 0
    for s,w in weights.items():
        C = [[sum((p[i]-int(i in s))*cols[i][j]*cols[i][k]/(d[i]*(1-d[i]))
                 for i in range(len(d))) for k in range(3)] for j in range(3)]
        B = adj(C)
        for j in range(3):
            for k in range(3):
                A[j][k] -= w*B[j][k]/mass
        a += w*det3(C)/mass
        shifted += w*det3([[C[j][k]+base[j][k] for k in range(3)] for j in range(3)])/mass
    assert shifted == det3(base)-sum(A[j][k]*base[k][j] for j in range(3) for k in range(3))+a
    return 4*det3(A)-a*a


if __name__ == "__main__":
    d = [Q(2,5),Q(1,2),Q(3,5),Q(7,10)]
    cols = [(1,0,0),(0,1,0),(0,0,1),(1,1,1)]
    gap = discriminant(d,cols)
    assert gap > 0
    assert discriminant([Q(1,2)]*3,cols[:3]) < 0

    # Distinct internal eigenvalues and no zero cross column in either group.
    u = [(1,0,0),(0,1,0),(0,0,1),(1,-1,0),(1,1,0),(0,1,1)]
    diagonal = d + list(reversed(d)) + [Q(1,2)]*2
    kernel = [[v*int(i==j) for j in range(10)] for i,v in enumerate(diagonal)]
    for i,h in enumerate(cols):
        for j,v in enumerate(u):
            kernel[i][4+j] = kernel[4+j][i] = Q(sum(x*y for x,y in zip(h,v)),128)
    assert all(sum(abs(x) for j,x in enumerate(row) if i!=j) < min(row[i],1-row[i])
               for i,row in enumerate(kernel))
    assert determinant([[int(128*kernel[i][j+4]) for j in range(3)] for i in range(3)]) == 1
    cells = [0]*4
    for bits in range(1<<10):
        if (bits&15).bit_count()>2 or ((bits>>4)&15).bit_count()>2:
            continue
        rows = [r[:] for r in kernel]
        for j in range(10):
            if not bits>>j&1:
                rows[j][j] -= 1
        mass = (-1)**(10-bits.bit_count())*minor(rows,range(10))
        assert mass>0
        cells[bits>>8] += mass
    assert cells[0]*cells[3] < cells[1]*cells[2]
    print("Cubic margins have opposite strict signs as predicted; four enumerated two-cap cells satisfy strict regression.")
