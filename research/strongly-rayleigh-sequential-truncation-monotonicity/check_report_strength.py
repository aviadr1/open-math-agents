"""Soft reports on three transverse triples with different angles across layers."""
from fractions import Fraction as Q
from itertools import combinations
from math import prod

from check_support_exclusive import determinant


def verify():
    slopes = [[0, 1, -2], [1, -2, 0], [3, 0, 1]]
    cols = [[entry if layer == j else 0 for layer in range(3) for entry in (1, slope)]
            for group in slopes for j,slope in enumerate(group)]
    probes = [[1, -2, 3, 0, 1, 1], [1, 3, 2, -1, 0, 2]]
    cols += probes
    totals = [[0]*3 for _ in range(4)]
    for basis in combinations(range(len(cols)), 6):
        w = determinant([cols[i] for i in basis])**2
        n = sum(all(3*i+j in basis for j in range(3)) for i in range(3))
        totals[int(9 in basis)+2*int(10 in basis)][n] += w
    matrices = []
    baseline = 1
    for j in range(3):
        b = sum(group[j] for group in slopes)
        c = sum(group[j]**2 for group in slopes)
        det = 3*c-b*b
        baseline *= det
        matrices.append([[Q(c,det), Q(-b,det)], [Q(-b,det), Q(3,det)]])

    def dot(j, x, y):
        return sum(x[k]*matrices[j][k][l]*y[l] for k in range(2) for l in range(2))

    p = []
    for group in slopes:
        p.append(prod(dot(j,(1,t),(1,t)) for j,t in enumerate(group)))
    collision = Q(totals[0][2], baseline)
    assert collision > 0 and sum(totals[0]) == baseline
    u,v = [[w[2*j:2*j+2] for j in range(3)] for w in probes]
    def bilinear(x,y,group=None):
        if group is None:
            return sum(dot(j,x[j],y[j]) for j in range(3))
        return sum(dot(j,x[j],(1,t))*dot(j,(1,t),y[j])/dot(j,(1,t),(1,t))
                   for j,t in enumerate(group))
    def entries(group):
        return [bilinear(u,u,group), bilinear(u,v,group), bilinear(v,v,group)]
    def det2(m):
        return m[0]*m[2]-m[1]**2
    gram = entries(None)
    area = det2(gram)
    projected = [entries(group) for group in slopes]
    s = [sum(weight*m[j] for weight,m in zip(p,projected)) for j in range(3)]
    d = sum(weight*det2(m) for weight,m in zip(p,projected))/area
    c = sum(weight*det2([a-b for a,b in zip(gram,m)]) for weight,m in zip(p,projected))/area
    b = det2(s)/area-collision
    for t in (Q(0), Q(1,11), Q(1,2), Q(4,5), Q(1)):
        accepted = [sum(w*(1-t)**n for n,w in enumerate(row))/baseline for row in totals]
        # All entries stay rational even at zero strength.
        empty, left, right, both = accepted
        off = (1-t*sum(p))*gram[1]+t*s[1]
        polynomial = t*(d+t*(b-sum(p)*d)+t*t*collision*c)
        assert left*right-empty*both == off*off+area*polynomial
        assert left*right >= empty*both
    print("Five exact strengths on a nonrepeated triple arrangement: enumerated odds equal the area polynomial.")


if __name__ == "__main__":
    verify()
