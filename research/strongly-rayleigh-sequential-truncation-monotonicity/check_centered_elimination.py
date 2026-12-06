"""Exact ranks, lifted moments and real boundary crossings for centered count reports."""
from fractions import Fraction as Q
from itertools import product
from math import prod

from boundary_fiber_test import passes_boundary_test
from check_coupled_quadrature import evaluate, pencil
from check_quadrature_fibers import symmetric_pencil
from check_zero_curve_quadrature import polynomial


def matrix_rank(rows):
    a = [list(map(Q, row)) for row in rows]
    rank = 0
    for j in range(len(a[0])):
        pivot = next((i for i in range(rank,len(a)) if a[i][j]), None)
        if pivot is None:
            continue
        a[rank],a[pivot] = a[pivot],a[rank]
        for i in range(rank+1,len(a)):
            ratio = a[i][j]/a[rank][j]
            a[i] = [x-ratio*y for x,y in zip(a[i],a[rank])]
        rank += 1
    return rank


def cubics(soft=False):
    a = polynomial([-5,-3,-1], Q(1))
    root, lead = (Q(3,4),-Q(4,1000)) if soft else (Q(14,15),-Q(15,1000))
    nodes = [-4,-2,root]
    return a, polynomial(nodes,lead), nodes


def three_reports():
    a,b,nodes = cubics()
    table = {}
    eps = Q(1,10**5)
    keys = list(product(range(4),repeat=3))
    for i,j,k in keys:
        ar = a[i]*a[j]*a[k]-a[i]*b[j]*b[k]-b[i]*a[j]*b[k]-b[i]*b[j]*a[k]
        im = a[i]*a[j]*b[k]+a[i]*b[j]*a[k]+b[i]*a[j]*a[k]-b[i]*b[j]*b[k]
        table[i,j,k] = (ar, im+eps*b[i]*(a[j]*(k==0)+b[j]*(k==1)))
    ranks = [matrix_rank([[table[key][1] for key in keys if key[axis]==v] for v in range(4)])
             for axis in range(3)]
    assert ranks == [2,2,4] and min(v[0] for v in table.values()) > 0
    assert sum(table[k][1] for k in keys if max(k)<3) == 0
    raw = [prod(Q(1-t,v-t) for t in nodes if t != v) for v in nodes]
    assert min(raw)<0<max(raw)
    moment = {key:0 for key in keys}
    total = sum(table[k][0] for k in keys if max(k)<3)
    mass = 0
    for i,j,k in product(range(3),repeat=3):
        v = (nodes[i],nodes[j],nodes[k])
        u = raw[i]*raw[j]*raw[k]
        ev = {key:prod(x**degree for x,degree in zip(v,key)) for key in keys}
        A,B = (sum(ev[key]*table[key][s] for key in keys) for s in (0,1))
        assert B==0 and u*A>0
        mass += u*A/total
        for key in keys: moment[key] += u*ev[key]
    assert mass==1 and all(moment[key]==int(max(key)<3) for key in keys)
    print("Three cap-two reports: centered ranks (2,2,4), 27 positive nodes, 64 moments")


def sections(B, right):
    left = [sum(B[i,j] for i in range(4)) for j in range(4)]
    if right is None:
        return left, [B[3,j] for j in range(4)]
    return left, [sum(B[i,j]*right**i for i in range(4)) for j in range(4)]


def crossing_max(B, starts_p, starts_q, *, right=None, multiplier=1):
    p,q = sections(B,right)
    H = [x-multiplier*y for x,y in zip(p,q)]
    assert p[-1]*q[-1]*H[-1] != 0
    assert evaluate(H,1) == multiplier*(H[-1] if right is None else evaluate(H,right)) != 0
    # In these examples 0 is regular and A(z,0)>0 for z>=1.
    assert p[0]*q[0] != 0
    current = int(p[0]*q[0] < 0)
    maximum = current
    events = []
    for f,starts,jump in [(p,starts_p,-1),(q,starts_q,1)]:
        assert len(starts)==3
        for start in starts:
            assert evaluate(f,Q(start,1000))*evaluate(f,Q(start+1,1000)) < 0
            events.append((start,jump))
    assert len({start for start,jump in events}) == 6 and all(start not in [-1,0] for start,jump in events)
    for start,jump in sorted(events,key=lambda e:(e[0]<0,e[0])):
        current += jump
        assert 0<=current<=3
        maximum = max(maximum,current)
    assert current == int(p[0]*q[0]<0)
    assert passes_boundary_test(p,q,multiplier) == (maximum<=1)
    return maximum


def two_reports():
    a,b,_=cubics()
    B={(i,j):a[i]*b[j]+b[i]*a[j] for i,j in product(range(4),repeat=2)}
    prior=sections(B,None)
    B[1,0]+=Q(1,10**7)
    B[0,0]-=Q(1,10**7)
    assert sections(B,None)==prior and matrix_rank([[B[i,j] for j in range(4)] for i in range(4)])==3
    assert crossing_max(B,[-4007,-2011,870],[-4260,-2407,-368])==1
    _,B=pencil()
    assert crossing_max(B,[-2135,-1271,736],[-2867,-1839,-327])==1
    _,B=symmetric_pencil()
    assert crossing_max(B,[-857,-691,421],[-1107,-956,-320])==2
    a,b,_=cubics(soft=True)
    B={(i,j):a[i]*b[j]+b[i]*a[j] for i,j in product(range(4),repeat=2)}
    assert crossing_max(B,[-4025,-2043,544],[-4087,-2149,151],right=2,multiplier=Q(1,8))==1
    print("Boundary-section maxima: rank-three perturbation 1, previous examples 1 and 2, finite endpoints 1")


if __name__ == '__main__':
    three_reports()
    two_reports()
