"""Check the rank-one realization and the obstruction to a full PSD certificate."""
from itertools import combinations
from check_independent_blocks import minor, subsets


def check_table(overlap):
    n = 3 if overlap else 6
    u,v = ([1,0,0],[0,1,0]) if overlap else ([1,-2,1,0,1,1],[0,1,1,-1,2,-1])
    a = [[(6 if i==j else (min(i,j)+max(i,j))%3-1) for j in range(n)] for i in range(n)]
    if overlap:
        a = [[int(i==j) for j in range(n)] for i in range(n)]
    allowed = [s for s in subsets(range(n)) if
               (not ({0,2}<=set(s) or {1,2}<=set(s)) if overlap else
                max(sum(i<3 for i in s),sum(i>=3 for i in s))<=2)]
    def shift(x,y):
        return [[a[i][j]+x*u[i]*u[j]+y*v[i]*v[j] for j in range(n)] for i in range(n)]
    mat = [row+[u[i],v[i]] for i,row in enumerate(shift(1,1))]+[u+[1,0],v+[0,1]]
    assert all(minor(mat,range(k))>0 for k in range(1,n+3))
    cells = []
    for ex in [(),(n,),(n+1,),(n,n+1)]:
        residual = shift(n not in ex,n+1 not in ex)
        cell = sum(minor(mat,s+ex) for s in allowed)
        assert cell == sum(minor(residual,s) for s in allowed)
        cells.append(cell)
    delta = cells[0]*cells[3]-cells[1]*cells[2]
    assert (delta>0) if overlap else (delta<0)
    return cells


def check_wedge():
    pairs = list(combinations(range(4),2))
    grad = [[7,0,-1,0],[0,7,0,-1],[-1,0,7,0],[0,-1,0,7]]
    v = [1,0,4,-4,0,1]
    form = sum(v[m]*v[n]*(grad[i][k]*grad[j][l]-grad[i][l]*grad[j][k])
               for m,(i,j) in enumerate(pairs) for n,(k,l) in enumerate(pairs))
    form -= 47*sum(x*x for x,(i,j) in zip(v,pairs) if i<2<=j)
    assert form<0 and v[0]*v[5]-v[1]*v[4]+v[2]*v[3]!=0
    return form


if __name__ == "__main__":
    print("Disjoint and overlapping report cells:",check_table(False),check_table(True))
    print("Exact negative whole-wedge quadratic form:",check_wedge())
