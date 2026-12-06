"""Enumerate the two-mark, five-card example. Run with Python 3."""
from fractions import Fraction as Q
from itertools import combinations

DELTA = Q(29, 363)
DEALS = tuple(map(frozenset, combinations(range(5), 2)))


def check(beta, rates, sequential):
    gains = {(i, t): Q(0) for i in (1, 2) for t in (False, True)}
    reach = dict.fromkeys(gains, Q(0))
    claim_gain = Q(0)
    detected = Q(0)
    for marks in DEALS:
        truth = 0 in marks
        weight = 1 if truth else beta
        checks = {i: rates[i - 1] if i in marks else Q(0) for i in (1, 2)}
        z = 1 - (1 - checks[1]) * (1 - checks[2])
        if not truth:
            detected += z
            claim_gain += (1 - z) * DELTA - z / 3
        selected = -Q(1, 3) if truth else Q(1, 6)
        bystander = Q(1, 6) - DELTA if truth else Q(1, 6)
        quiet = -DELTA / 2
        for i in (1, 2):
            rival = checks[3-i]
            arrival = 1-rival if sequential and i == 2 else Q(1)
            if sequential and i == 2:
                pass_pay = quiet
            else:
                pass_pay = (1-rival)*quiet + rival*bystander
            check_pay = selected
            if not sequential:
                check_pay = (1-rival)*selected + rival*(selected+bystander)/2
            key = i, i in marks
            reach[key] += arrival * weight
            gains[key] += arrival * weight * (check_pay-pass_pay)
    assert 0 < beta < 1 and claim_gain == 0
    assert min(reach.values()) > 0
    for (i, t), gain in gains.items():
        p = rates[i-1] if t else Q(0)
        assert 0 <= p <= 1
        assert p == 0 or gain >= 0
        assert p == 1 or gain <= 0
    return detected / sum(0 not in marks for marks in DEALS)


if __name__ == "__main__":
    d = Q(29, 150)
    assert check(Q(71, 150), (Q(29, 75), 0), sequential=True) == d
    assert check(Q(71, 140), (Q(1, 5), Q(1, 5)), sequential=False) == d
    print(f"Verified both profiles on {len(DEALS)} deals, detection {d} for both.")
