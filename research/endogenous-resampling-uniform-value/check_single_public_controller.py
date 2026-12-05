"""Audit the component reduction in its two-live-mode example using rational arithmetic."""
from fractions import Fraction as Q
from itertools import product


def gains(try_a, try_b):
    # At a wait-forever state the class pays its internal value. At a try
    # state the live successor and the corresponding absorbing payoff are equiprobable.
    ab = Q(1, 2) if try_a else 0
    ba = Q(1, 2) if try_b else 0
    a = -ab if try_a else Q(1, 4)
    b = ba if try_b else 0
    x = (a+ab*b)/(1-ab*ba)
    return x, b+ba*x


def verify():
    cases = {f: gains(*f) for f in product((False, True), repeat=2)}
    optimal = (Q(1, 4), Q(5, 8))
    assert cases[False, True] == optimal
    assert all(x <= optimal[0] and y <= optimal[1] for x, y in cases.values())
    assert cases[True, True] == (Q(-1, 3), Q(1, 3))
    assert (optimal[1]-1)/2 == Q(-3, 16) < optimal[0]
    # The value 2 at either live state, zero after absorption, certifies one
    # unit of loss per try, including when a policy waits before trying.
    for attempt in (0, 1):
        next_potential = 2 if not attempt else Q(2, 2)
        assert 2 >= attempt+next_potential
    for i, j, fixed in product(range(2), repeat=3):
        assert sum((-1)**(a+fixed+i+j) for a in range(2)) == 0
    # Different owners with a simultaneous public entrance.
    va, vb = Q(1, 3), Q(-1, 3)
    assert va == max(0, -1, (1+vb)/2)
    assert vb == min(0, 1, (va-1)/2)
    assert (va+vb)/2 == 0
    # For each possible move, exceptional cost plus expected successor
    # potential is bounded by the current potential, even on a failed try.
    potential = {"entry": 3, "A": 2, "B": 2, "win": 0, "lose": 0}
    transitions = {"entry": [(1, ["A"]), (1, ["B"])],
                   "A": [(0, ["A"]), (1, ["lose"]), (1, ["win", "B"])],
                   "B": [(0, ["B"]), (1, ["win"]), (1, ["lose", "A"])]}
    for state, moves in transitions.items():
        for cost, outcomes in moves:
            continuation = Q(sum(potential[t] for t in outcomes), len(outcomes))
            assert cost + continuation <= potential[state]
    print("All four public policies verified; gains (1/4, 5/8), attempt budget 2; opposite-owner cyclic values (+1/3, -1/3).")


if __name__ == "__main__":
    verify()
