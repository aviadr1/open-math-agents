"""Exact finite-horizon minimax and signal estimator checks."""
from fractions import Fraction as F
from itertools import product


def minimax(n, previous, delta, s):
    # For each matching rate, explicitly minimize over all blank/tell rules.
    # A tell rule guesses the decoded bit, its complement, or continues.
    cont = (F(1, n), ((n - 1) * previous - 1) / n)
    lines = []
    for (a, b), (c, d) in product([cont, (0, 0)], [cont, (-2*s, s), (2*s, -s)]):
        lines.append(((1-delta)*a + delta*c, (1-delta)*b + delta*d))
    candidates = {F(0), F(1)}
    for a, b in lines:
        for c, d in lines:
            if a != c and 0 <= (x := (d - b) / (a - c)) <= 1:
                candidates.add(x)
    return max(min(a*m+b for a, b in lines) for m in candidates)


def verify_moments(delta, s, h, m):
    target = (1+s)/(1+2*s)
    match = (1-s)/2 + s*m
    tell_given_continue = (delta-h)/(1-h)
    outcomes = [(1-tell_given_continue, 0)]
    for bit, prob in [(1, match), (0, 1-match)]:
        increment = (bit-(1-s)/2-s*target)/(s*tell_given_continue)
        outcomes.append((tell_given_continue*prob, increment))
    assert sum(p*y for p,y in outcomes) == m-target
    assert sum(p*abs(y) for p,y in outcomes) <= 1/s
    assert sum(p*y*y for p,y in outcomes) <= 2/(s*s*delta)


if __name__ == '__main__':
    stages = moments = 0
    for s, delta in product([F(1, 4), F(1, 2), F(1)], [F(1, 41), F(1, 7), F(1, 3), F(9, 10)]):
        value = F(0)
        patient = -s/(1+2*s)
        for n in range(1, 61):
            previous = value
            value = minimax(n, previous, delta, s)
            if delta <= 1/(1+2*n*s):
                assert value == (1-delta)*(n-1)*previous/n - delta*s
                assert value == -s*(1-(1-delta)*(1-(1-delta)**n)/(n*delta))
            else:
                assert value-patient == (n-1)/(n+1/(2*s))*(previous-patient)
            assert patient <= value <= 0
            stages += 1
        for rate, m in product([F(1, 20), F(1, 3), F(1, 2)], [F(0), F(1, 3), F(9, 10), F(1)]):
            verify_moments(delta, s, rate*delta, m)
            moments += 1
    print(f'Checked {stages} minimax recursions and {moments} conditional moment calculations.')
