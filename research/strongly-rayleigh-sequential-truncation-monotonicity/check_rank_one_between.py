"""Enumerate the four cells and the centered-moment certificate in a bordered ensemble."""
from fractions import Fraction as Q
from itertools import product
from math import prod

from check_independent_blocks import minor, subsets
from check_rank_three_report import adj, det3


def run(groups):
    # The independent parent has diagonal blocks in each group and the
    # exterior mean is tuned so its xz and yz entries vanish exactly.
    radii = [Q(1),Q(2),Q(3),Q(4)]
    caps = [2,2,2][:groups]
    means = []
    atoms = []
    for g,cap in enumerate(caps):
        cols = [[Q(1+(j+g)%3,4), Q((-1)**j*(j+1),5), Q(j+g+1,8)] for j in range(4)]
        weights = {s:prod(radii[i] for i in s) for s in subsets(range(4)) if len(s)<=cap}
        total = sum(weights.values())
        ds = {s:[[sum(cols[i][a]*cols[i][b]/radii[i] for i in s)
                  for b in range(3)] for a in range(3)] for s in weights}
        mean = [[sum(weights[s]*ds[s][a][b] for s in weights)/total
                 for b in range(3)] for a in range(3)]
        means.append(mean)
        atoms.append((cols,weights,ds,total))
    t = Q(12)
    mu = [[Q(12),Q(1,4),Q(0)],[Q(1,4),Q(12),Q(0)],[Q(0),Q(0),t]]
    oo = [[mu[a][b]+sum(m[a][b] for m in means) for b in range(3)] for a in range(3)]
    full = [[oo[a][b]-sum(sum(col[a]*col[b]/rad for col,rad in zip(cols,radii))
                           for cols,_,_,_ in atoms) for b in range(3)] for a in range(3)]
    assert all(minor(full,range(k))>0 for k in (1,2,3))
    mat = [[Q(0)]*(4*groups+3) for _ in range(4*groups+3)]
    o = 4*groups
    for g,(cols,_,_,_) in enumerate(atoms):
        for i,col in enumerate(cols):
            k = 4*g+i
            mat[k][k] = radii[i]
            for a in range(3):
                mat[o+a][k] = mat[k][o+a] = col[a]
    for a,b in product(range(3),repeat=2):
        mat[o+a][o+b] = oo[a][b]
    # Remove z by an occupied-site Schur complement before enumerating.
    z = o+2
    physical = [[mat[i][j]-mat[i][z]*mat[j][z]/mat[z][z] for j in range(z)] for i in range(z)]
    As, scalars = [], []
    for m,(_,weights,ds,total) in zip(means,atoms):
        A = [[Q(0)]*3 for _ in range(3)]
        alpha = Q(0)
        for s,w in weights.items():
            C = [[m[a][b]-ds[s][a][b] for b in range(3)] for a in range(3)]
            adjC = adj(C)
            for a,b in product(range(3),repeat=2):
                A[a][b] -= w*adjC[a][b]/total
            alpha += w*det3(C)/total
        assert all(minor(A,s)>=0 for s in subsets(range(3)))
        assert t*t*A[2][2]+minor(A,(0,1))-t*alpha >= 0
        As.append(A)
        scalars.append(alpha)
    A = [[sum(m[a][b] for m in As) for b in range(3)] for a in range(3)]
    rhs = (t*mu[0][1]+A[0][1])**2+t*t*A[2][2]+minor(A,(0,1))-t*sum(scalars)
    cells = []
    for ex in [(),(o,),(o+1,),(o,o+1)]:
        mass = sum(minor(physical,tuple(4*g+i for g,s in enumerate(ss) for i in s)+ex)
                   for ss in product(*(a[1] for a in atoms)))
        cells.append(mass*mat[z][z]/prod(a[3] for a in atoms))
    assert cells[1]*cells[2]-cells[0]*cells[3] == rhs > 0
    return 4*prod(len(a[1]) for a in atoms)


if __name__ == "__main__":
    print(f"Checked rank-one cross-block certificates across {run(2)+run(3)} patterns.")
