"""Sum port orientations and check every physical pattern of a four-vertex star."""
from itertools import product
from math import prod

from check_independent_blocks import minor, subsets


if __name__ == "__main__":
    edges = [((0,(1,1)),(1,(1,-1))),((0,(2,-1)),(2,(-1,1))),((0,(-1,1)),(3,(1,2)))]
    base = [[6,1],[1,5]]
    physical = [[base[i%2][j%2] if i//2==j//2 else 0 for j in range(8)] for i in range(8)]
    for edge in edges:
        v = [0]*8
        for node,vec in edge:
            v[2*node:2*node+2] = vec
        for i,j in product(range(8),repeat=2):
            physical[i][j] += v[i]*v[j]
    patterns = subsets(range(8))
    sums = dict.fromkeys(patterns,0)
    for choices in product(range(2),repeat=len(edges)):
        locals_ = [[row[:] for row in base] for _ in range(4)]
        for edge,c in zip(edges,choices):
            node,v = edge[c]
            for i,j in product(range(2),repeat=2):
                locals_[node][i][j] += 2*v[i]*v[j]
        for s in patterns:
            sums[s] += prod(minor(m,tuple(i%2 for i in s if i//2==j)) for j,m in enumerate(locals_))
    assert all(v==2**len(edges)*minor(physical,s) for s,v in sums.items())
    print(f"Matched all {len(sums)} physical masses against all eight port orientations.")
