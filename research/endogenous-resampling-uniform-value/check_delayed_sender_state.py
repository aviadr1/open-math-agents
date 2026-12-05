"""Enumerate receiver posteriors for a delayed-register thinning sender."""
from collections import defaultdict
from fractions import Fraction as F

from check_private_sender_memory import short_match


def filtered(law):
    mass = sum(law.values())
    return tuple(sorted((queue,w/mass) for queue,w in law.items() if w))


def check(delay, steps, L=2, K=2):
    x = F(1,8)
    inactive = L+K
    weights = {L+k-1:F(1,2**(k*L)) for k in range(1,K+1)}
    weights[inactive] = 1-sum(weights.values())
    good = [{i+1:F(1)} for i in range(L-1)] + [weights]
    for k in range(1,K+1):
        keep = F(1,2**k)
        good.append({L+k-1:keep,inactive:1-keep})
    good.append({inactive:F(1)})
    matches = [short_match(x,i) for i in range(L)] + [F(1,2)+2*x]*K + [F(1,2)+x]
    histories = {(F(0),(((0,),F(1)),),0)}
    checks = 0
    for _ in range(steps):
        new = set()
        for hot, law, lag in histories:
            reports = defaultdict(lambda:defaultdict(F))
            for queue,w in law:
                for now,u in (good[queue[-1]] if lag else {0:F(1)}).items():
                    window = (queue+(now,))[-(delay+1):]
                    report = window[0] if len(window)==delay+1 else None
                    reports[report][window[-max(1,delay):]] += w*u
            for cell in reports.values():
                current = filtered(cell)
                advantage = sum(w*hot*(2*matches[q[-1]]-1) for q,w in current)
                assert 0 <= advantage <= x*(1+F(1,2**delay))
                checks += 1
                for source in (0,1):
                    # Current non-test signal; public bit gives no match information.
                    new.add((F(0),current,source))
                    new.add(((hot+F(1,2))/2 if source else F(0),current,source))
                    # Upon a continued test, public agreement gives one of two
                    # likelihoods and the newly drawn heat is independent.
                    for sign in (-1,1):
                        updated = {q:w*(1+sign*hot*(2*matches[q[-1]]-1)) for q,w in current}
                        new.add((F(0),filtered(updated),source))
        histories = new
    return checks


if __name__ == '__main__':
    for h in (0,1,2,3,4):
        print(f"Delay {h}: {check(h,9)} exact posterior checks.")
