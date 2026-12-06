"""Exact count slices, deletion transport cuts and odds bounds after two reports."""
from collections import Counter, deque
from itertools import combinations, product
from math import comb, prod

from vamos_two_caps import mask


def source_law():
    forbidden = {mask(int(d)-1 for d in row) for row in ("1234","1256","1278","3456","5678")}
    bases = [mask(s) for s in combinations(range(8),4) if mask(s) not in forbidden]
    sources, visible = (0,1,8,2,9,10), (3,11,12)
    cells = Counter()
    for a,b in product(bases, repeat=2):
        config = a | (b << 8)
        used = sum(1 << i for i,v in enumerate(sources) if config & (1 << v))
        obs = sum(1 << i for i,v in enumerate(visible) if config & (1 << v))
        cells[used,obs] += 1
    assert len(bases)==65 and sum(cells.values())==65**2
    assert sum(m for (used,_),m in cells.items() if used==63)>0
    count_table = Counter()
    for (used,obs),m in cells.items():
        if obs==0:
            count_table[(used&7).bit_count(),(used>>3).bit_count()] += m
    assert any(count_table[i,j]*count_table[k,l] != count_table[i,l]*count_table[k,j]
               for (i,k),(j,l) in product(combinations(range(4),2), repeat=2))
    return cells


def submasks(available):
    subset = available
    while True:
        yield subset
        if not subset:
            return
        subset = (subset-1) & available


def evaluate(cells, odds, reports):
    # The per-site retention factors have been absorbed into positive site fields.
    base = [min(odds[:3])]*3 + [min(odds[3:])]*3
    field = [prod(odds[i] for i in range(6) if s>>i&1) for s in range(64)]
    lower_field = [prod(base[i] for i in range(6) if s>>i&1) for s in range(64)]
    true = [Counter() for _ in range(7)]
    comparison = {(j,d):Counter() for j in range(7) for d in range(1,7-j)}
    for (used,obs),mass in cells.items():
        for removed in submasks(used):
            left = used ^ removed
            weight = mass * reports[0][(left&7).bit_count()] * reports[1][(left>>3).bit_count()]
            k = removed.bit_count()
            if not weight:
                continue
            key = ((left&7).bit_count(), (left>>3).bit_count(), obs)
            true[k][key] += weight*field[removed]
            for first in submasks(removed):
                j = first.bit_count()
                if j<k:
                    comparison[j,k-j][key] += weight*field[first]*lower_field[first^removed]
    return true, comparison


def transported(low, high, distance):
    """Integer max flow after putting both distributions on a common scale."""
    rows, cols = list(high), list(low)
    a, b = sum(low.values()), sum(high.values())
    start, end = len(rows)+len(cols), len(rows)+len(cols)+1
    graph = [dict() for _ in range(end+1)]
    def edge(u,v,n):
        graph[u][v] = n
        graph[v][u] = 0
    for i,(x,y,s) in enumerate(rows):
        edge(start,i,high[x,y,s]*a)
        for j,(xx,yy,t) in enumerate(cols, len(rows)):
            if (x<=xx and y<=yy and (s&t)==s
                    and xx-x+yy-y+(t^s).bit_count()<=distance):
                edge(i,j,a*b)
    for j,key in enumerate(cols,len(rows)):
        edge(j,end,low[key]*b)
    flow = 0
    while True:
        prev = {start:start}
        queue = deque([start])
        while queue and end not in prev:
            u = queue.popleft()
            for v,cap in graph[u].items():
                if cap and v not in prev:
                    prev[v] = u
                    queue.append(v)
        if end not in prev:
            return flow
        cap = a*b
        v = end
        while v!=start:
            u = prev[v]
            cap = min(cap,graph[u][v])
            v = u
        v = end
        while v!=start:
            u = prev[v]
            graph[u][v] -= cap
            graph[v][u] += cap
            v = u
        flow += cap


def exterior(table):
    return [sum(n for (_,_,obs),n in table.items() if obs==s) for s in range(8)]


def check():
    cells = source_law()
    assert all(len(set(submasks(s))) == 2**s.bit_count() for s in range(64))
    subsets = [[s for s in range(8) if mask_id>>s&1] for mask_id in range(256)]
    cuts = tables = 0
    for odds, (num,den) in [((2,2,2,3,3,3),(1,1)), ((2,3,2,4,3,3),(3,2))]:
        for reports in [((1,1,1,0),(1,1,1,0)), ((0,2,3,0),(1,3,4,0))]:
            true, comparisons = evaluate(cells,odds,reports)
            for (j,d),syn in comparisons.items():
                lo, hi = true[j],true[j+d]
                a,b,c = sum(lo.values()),sum(hi.values()),sum(syn.values())
                if not a*b:
                    continue
                assert c and all(syn[s] <= comb(j+d,j)*hi[s] and
                                 comb(j+d,j)*hi[s]*den**d <= num**d*syn[s] for s in hi.keys()|syn.keys())
                assert transported(lo,syn,d) == a*c
                deficit = a*b-transported(lo,hi,d)
                assert (a*b+deficit)**2*den**d <= (a*b-deficit)**2*num**d
                lo,hi,syn = map(exterior,(lo,hi,syn))
                tables += 1
                for selected in subsets:
                    neighbors = {t for s in selected for t in range(8)
                                 if (s&t)==s and (t^s).bit_count()<=d}
                    l = sum(lo[t] for t in neighbors)
                    h = sum(hi[s] for s in selected)
                    ref = sum(syn[s] for s in selected)
                    assert ref*a <= l*c
                    assert h*(a-l)*den**d <= (b-h)*l*num**d
                    cuts += 1
    print(f"Verified {tables} two-level coefficient comparisons, {2*tables} full count-and-site flows and {cuts} exterior transport cuts.")


if __name__ == "__main__":
    check()
