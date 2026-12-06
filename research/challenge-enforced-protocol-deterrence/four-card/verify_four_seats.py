"""Enumerate the four-seat, eight-card witness with exact fractions (Python 3)."""
from fractions import Fraction as Q
from itertools import product

SEATS = (1, 2, 3)
DELTA = Q(1141, 27436)
BOUNTY = 3
SIM_RATE = Q(68011193, 148782540)
SEQ_RATE = Q(29154, 63731)


def payoff(empty_slot, challenger, observer):
    if challenger is None:
        return -DELTA / 3
    if empty_slot == 0:
        return Q(1, 12) + (BOUNTY if observer == challenger else -Q(BOUNTY, 2))
    if observer == challenger:
        return -Q(1, 4)
    return Q(1, 12) - DELTA / 2


def check_profile(sequential, beta, rates):
    gains = {(i, marked): Q(0) for i in SEATS for marked in (True, False)}
    reach = dict.fromkeys(gains, Q(0))
    detection = Q(0)
    # The unmarked card occupies one of eight equally likely slots.
    # Dropping 1/8 multiplies all observer inequalities by the same constant.
    for empty in range(8):
        ps = {i: rates[i - 1] if i != empty else Q(0) for i in SEATS}
        for votes in product((False, True), repeat=3):
            mass = Q(1)
            for i, calls in zip(SEATS, votes):
                mass *= ps[i] if calls else 1 - ps[i]
            if empty == 0 and any(votes):
                detection += mass
        for i in SEATS:
            others = [j for j in SEATS if j != i]
            for votes in product((False, True), repeat=2):
                callers = [j for j, calls in zip(others, votes) if calls]
                if sequential and any(j < i for j in callers):
                    continue
                weight = beta if empty == 0 else Q(1)
                for j, calls in zip(others, votes):
                    weight *= ps[j] if calls else 1 - ps[j]

                def value(selected):
                    if not selected:
                        return payoff(empty, None, i)
                    if sequential:
                        return payoff(empty, min(selected), i)
                    return sum(payoff(empty, j, i) for j in selected) / len(selected)

                key = (i, i != empty)
                reach[key] += weight
                gains[key] += weight * (value(callers + [i]) - value(callers))

    assert all(w > 0 for w in reach.values())
    for (i, marked), gain in gains.items():
        p = rates[i - 1] if marked else Q(0)
        assert p == 0 or gain >= 0
        assert p == 1 or gain <= 0
    assert 0 < beta < 1 and (1 - detection) * DELTA - detection / 4 == 0
    return detection


if __name__ == "__main__":
    d = Q(1141, 8000)
    assert check_profile(False, SIM_RATE, [Q(1, 20)] * 3) == d
    assert check_profile(True, SEQ_RATE, [d, Q(0), Q(0)]) == d
    # General sequential-floor lemma in ManySeats.md, specialized at n=4, D=8.
    L = Q(1, 4) - DELTA / 3
    G = Q(1, 12) + DELTA / 3 + BOUNTY
    assert SEQ_RATE == 6 * L / G and SIM_RATE < SEQ_RATE
    print(f"Simultaneous witness {SIM_RATE}; sequential minimum {SEQ_RATE}; detection {d}.")
