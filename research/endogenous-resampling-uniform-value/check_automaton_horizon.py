"""Enumerate mode histories, thinning and both contributions to the average reward."""
from collections import defaultdict
from fractions import Fraction as Q
from math import ceil


def check(n, k, e):
    # Relatively frequent signals let short exact horizons exercise the schedule.
    reset, letter, test = Q(1,5),Q(2,5),Q(2,5)
    d = reset*letter**k*test
    D = k+2
    s = 1-(1-e)**k
    M = ceil(1/(2*s*d))
    target = -s/(1+2*s)
    live = {0:Q(1)}
    # State 0 means no matching suffix; 1+j is a reset then j letters.
    survival = [Q(1)]
    excess = Q(0)
    active_steps = 0
    for t in range(n):
        R = n-t
        m = Q((t*3+2)%8,7)
        h = 1/(1+2*s*R) if t>=D and R>=M else 0
        alpha = h*survival[t]/(d*survival[t-D+1]) if h else 0
        assert 0<=alpha<=1
        future = defaultdict(Q)
        stopped = Q(0)
        if t==0:
            future[0] = Q(1)  # initial prior, no candidate mode counted
        else:
            for j,mass in live.items():
                future[1] += mass*reset
                future[j+1 if 1<=j<=k else 0] += mass*letter
                stop = mass*test*alpha if j==k+1 else 0
                future[0] += mass*test-stop
                stopped += stop
        assert stopped==survival[t]*h
        survival.append(survival[t]-stopped)
        assert sum(future.values())==survival[-1]
        stage = survival[-1]*(m-1-target)+R*stopped*(s*(1-2*m)-target)
        if h:
            assert stage==0
            active_steps += 1
        excess += stage
        live = future
    assert excess<=D+M and active_steps>0
    return active_steps


if __name__ == "__main__":
    total = sum(check(230,k,e) for k in (1,2,3) for e in (Q(1,2),Q(3,4)))
    print(f"Checked exact survival and payoff identities on {total} scheduled stages.")
