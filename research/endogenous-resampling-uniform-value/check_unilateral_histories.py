"""Independent word and public-policy checks for the unilateral history example."""
from fractions import Fraction as F
from itertools import product

from check_redraw_windows import bounds
from fresh_test_arena import class_value, uniform_values


def strength(j):
    return (1-F(1,2**j))/2


def root(p, m, outer=False):
    if outer:
        strengths = [2*strength(j) for j in range(m+1)] + [F(1)]
        last = m+1
    else:
        strengths = [strength(j) for j in range(m+1)]
        last = m
    weights = [(1-p)*p**j for j in range(last)] + [p**last]
    return -class_value(strengths,weights)


def check_words():
    prior, score = (F(1,2),F(1,2),F(0)), (F(0),F(0),F(1))
    good = ((1,0,0),(0,F(1,2),F(1,2)),(0,0,1))
    bad = ((1,0,0),(0,1,0),(0,1,0))
    edges = [(prior,[letter],score) for letter in (bad,good)]
    for k in range(2,9):
        for word in product((0,1), repeat=k):
            prefix = word[:-1]
            j = next((i for i,b in enumerate(reversed(prefix)) if not b), len(prefix))
            inner,outer = bounds([edges[b] for b in word])
            assert inner == strength(min(j,k-2))
            assert outer == (F(1) if j==k-1 else 2*strength(j))


def check_controllers():
    # Keep the trailing run preceding the most recent source, capped at one.
    # The current source and the last edge source must be retained for timing.
    states = list(product((0,1),repeat=3))
    # For each of 256 deterministic policies per owner, uniform_values solves
    # the rational recurrent-class and hitting equations in the actual lagged chain.
    menus = []
    for _,last,current in states:
        menu = []
        for p in (F(1,3),F(2,3)):
            menu.append([((p if future else 1-p) if (a,b)==(last,current) else F(0))
                         for a,b,future in states])
        menus.append(menu)
    biases = [strength(run) for run,_,_ in states]
    for owner,p in [('max',F(1,3)),('min',F(2,3))]:
        assert set(uniform_values(biases,[owner]*8,menus)) == {-root(p,1)}
        inner,outer = root(p,20),root(p,20,True)
        error = p**22/(2*(2**20-1))
        assert outer-inner-error > F(1,50)
        # Exact adjacent bounds on the convergent infinite sums.
        assert inner <= root(p,40) <= inner+error
        print(owner, 'approximate value', -float(inner), 'exact error bound', error,
              '; outer magnitude at K=22',float(outer))


def check_lambert():
    for q,m,k in product((2,3,5),(1,2,4),(1,3,8)):
        p = F(1,q**m)
        strengths = [(1-F(1,q**j))/2 for j in range(k+1)]
        weights = [(1-p)*p**j for j in range(k)] + [p**k]
        x = -class_value(strengths,weights)
        # Bound the infinite Lambert sum after 3k terms by a geometric tail.
        n = 3*k
        partial = sum(F(1,q**j-1) for j in range(1,n+1))
        tail = F(1,q**n*(q-1))/(1-F(1,q**(n+1)))
        shift = sum(F(1,q**j-1) for j in range(1,m))
        low = p/(2+2*(1-p)*(partial+tail-shift))
        high = p/(2+2*(1-p)*(partial-shift))
        assert low <= high and x <= high and low <= x+p**(k+2)/(2*(q**k-1))
        # Verify the finite Laurent-series identity separately at each j.
        for j in range(1,k+1):
            t = F(1,q**j)
            assert t**m/(1-t) == t/(1-t)-sum(t**a for a in range(1,m))
    print("Checked 27 rational Lambert-window comparisons.")


if __name__ == '__main__':
    check_words()
    check_controllers()
    check_lambert()
