"""Compare complete conditional laws on three distant exterior bits."""
from itertools import product

from check_independent_blocks import minor, subsets


def table(vertex):
    # Four report sites, two ports at the middle (one at the leaves),
    # and three query sites on the left or two test sites elsewhere.
    nports = 2 if vertex==1 else 1
    nvisible = (3,1,2)[vertex]
    n = 4+nports+nvisible
    mat = [[(n+5 if i==j else (min(i,j)+2*max(i,j)+vertex)%5-2)
            for i in range(n)] for j in range(n)]
    assert all(minor(mat,range(k))>0 for k in range(1,n+1))
    out = {}
    for s in subsets(range(n)):
        if sum(i<4 for i in s)>2:
            continue
        ports = tuple(int(i in s) for i in range(4,4+nports))
        obs = sum(1<<j for j in range(nvisible) if 4+nports+j in s)
        key = ports, (obs.bit_count() if vertex==0 else obs)
        out[key] = out.get(key,0)+minor(mat,s)
    return out


if __name__ == "__main__":
    left, middle, right = map(table, range(3))
    rows = [[0]*8 for _ in range(4)]
    for j,x,y,a,b in product(range(4),range(2),range(4),range(2),range(2)):
        rows[j][x+2*y] += left[(a,),j]*middle[(1-a,b),x]*right[(1-b,),y]
    totals = list(map(sum,rows))
    assert min(totals)>0
    count = 0
    for family in range(1<<8):
        if any(family>>x&1 and not family>>y&1 for x,y in product(range(8),repeat=2) if x&y==x):
            continue
        masses = [sum(w for x,w in enumerate(row) if family>>x&1) for row in rows]
        for j,k in product(range(4),repeat=2):
            if j<k:
                assert masses[k]*totals[j] <= masses[j]*totals[k]
                count += 1
    print(f"Verified {count} increasing-event comparisons after three coupled cap-two reports.")
