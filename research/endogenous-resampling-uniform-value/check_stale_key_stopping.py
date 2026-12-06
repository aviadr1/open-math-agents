"""Exact checks for the delayed-key stopping game, including intermediate switches."""
from fractions import Fraction as Q
from itertools import product


def check_signals():
    q, r = Q(1,2), Q(1,4)
    rows = []
    for old in (0,1):
        row = {}
        for x,h in product((0,1), repeat=2):
            for mode,msg,p in [('L',old^h,q),('T',old^x,r),('B',0,1-q-r)]:
                row[x,h,mode,msg] = p/4
        rows.append(row)
    keys = rows[0].keys() | rows[1].keys()
    assert sum(abs(rows[0].get(k,0)-rows[1].get(k,0)) for k in keys)/2 == q+r
    twice = [{k:sum(w*rows[h].get(k,0) for (x,h,m,y),w in row.items())
              for k in keys} for row in rows]
    assert twice[0] == twice[1]
    # Given an old fair key and public action X, the fresh key stays fair
    # after each observed (mode,message,X); before the action X was fair.
    for mode in 'LTB':
        for y in range(1 if mode=='B' else 2):
            cells = [[sum(row.get((x,h,mode,y),0)/2 for row in rows)
                      for h in (0,1)] for x in (0,1)]
            assert cells[0][0] == cells[0][1] == cells[1][0] == cells[1][1] > 0
    for d in range(1,8):
        for path in product((0,1), repeat=d+1):
            # The first d coordinates are keys, the last is the current X.
            guessed = path[0]
            for i in range(d):
                guessed ^= path[i]^path[i+1]
            assert guessed == path[-1]


def verify_case(d, q, r, hstar):
    lam = 2*hstar/(1-hstar)
    assert 0<lam<1
    gamma = 1-lam
    delta = q**(d-1)*r
    # Find the predicted switch by the word recursion. If hstar is above
    # the small fixed point, the sender always matches.
    if d == 1:
        switch = 1 if delta>=hstar else None
    elif hstar>=Q(1,d) or delta<=hstar*(1-hstar)**(d-1):
        switch = None
    else:
        hazards = [Q(0)]*d
        while True:
            denom = Q(1)
            for u in hazards[-(d-1):]:
                denom *= 1-u
            u = delta/denom
            if u>=hstar:
                switch = len(hazards)
                break
            hazards.append(u)

    # Independently propagate the probability of each live link streak.
    # Drawing modes starts on transition to stage one.
    live = [Q(1)] + [Q(0)]*(d-1)
    first = d if switch is None else switch
    stopped_discount = Q(0)
    for t in range(1, first+2*d+1):
        mass = sum(live)
        eligible = r*live[-1]
        accept = Q(1) if switch is None or t<switch else hstar*mass/eligible
        assert 0<=accept<=1
        stopped = eligible*accept
        if switch is None or t<switch:
            assert stopped<=hstar*mass
        else:
            assert stopped == hstar*mass
        if switch is not None and t<switch:
            stopped_discount += gamma**t*stopped
        if t==switch:
            predicted = -stopped_discount - gamma**t*mass/3
        new = [Q(0)]*d
        for i,prob in enumerate(live):
            new[min(i+1,d-1)] += q*prob
            new[0] += (1-q)*prob
        new[0] -= stopped
        live = new

    if switch is None:
        predicted = -delta*gamma**d/(lam+delta*gamma**d)
        # Expected discounted payoff before observing the next mode, by
        # streak length, under first eligible stopping and perpetual matching.
        # Solve the recurrence symbolically backwards as a+b*V_0.
        a, b = -r/(1-gamma*q), gamma*(1-q-r)/(1-gamma*q)
        coeffs = [(a,b)]
        for _ in range(d-1):
            a, b = gamma*q*a, gamma*((1-q)+q*b)
            coeffs.append((a,b))
        v0 = a/(1-b)
        values = [a+b*v0 for a,b in reversed(coeffs)]
        assert all(-1<=v<=0 for v in values)
        # Payoff at stage zero is zero before the first mode.
        actual = gamma*v0
    else:
        # Against the proposed sender, compute the receiver's optimum by
        # backward induction with continuation or a best current guess.
        values = [-Q(1,3)]*d
        for t in range(switch-1,0,-1):
            cont = gamma*values[0]
            values = [q*min(0,gamma*values[min(i+1,d-1)]) +
                      r*min(-1 if i==d-1 and t>=d else 0,cont) +
                      (1-q-r)*min(0,cont) for i in range(d)]
        actual = min(0,gamma*values[0])
    assert predicted == actual
    return switch


if __name__ == "__main__":
    check_signals()
    q,r=Q(1,2),Q(1,4)
    cases = []
    for d in range(1,7):
        delta=q**(d-1)*r
        for h in (delta/2, delta, delta*(1+delta/2), Q(1,4)):
            cases.append((d,verify_case(d,q,r,h)))
    assert any(s is not None and s>d for d,s in cases)
    assert any(s is None for d,s in cases)
    print(f"Verified hidden rows, exact decodings and {len(cases)} discounted saddle cases.")
