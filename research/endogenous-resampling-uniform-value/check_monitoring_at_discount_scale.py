"""Exact finite checks for the examples in the two monitoring notes."""
from fractions import Fraction as Q
from itertools import product


def check_stopping_game():
    rewards = (Q(1, 4), Q(3, 4))
    value = Q(2, 7)
    high_right = Q(3, 7)
    assert (1 - high_right) / 2 == (rewards[0] + high_right * rewards[1]) / 2 == value
    assert (rewards[1] - rewards[0]) / 2 == Q(1, 4)

    for discount in (Q(1), Q(1, 2), Q(1, 11), Q(1, 1000)):
        stop = 3 * discount / (4 + 3 * discount)
        columns = []
        for right in product((0, 1), repeat=2):
            absorb_win = Q(2 - sum(right), 2)
            waiting = sum(r * choice for r, choice in zip(rewards, right)) / 2
            columns.append(stop * absorb_win + (1 - stop) * (
                discount * waiting + (1 - discount) * value))
        assert min(columns) == value
        assert stop / ((1 - stop) * discount) == rewards[1]

        blind_stop = discount / (1 + discount)
        waiting_continuation = (1 - blind_stop) * (1 - discount) / 2
        assert blind_stop + waiting_continuation == Q(1, 2)
        assert (1 - blind_stop) * discount + waiting_continuation == Q(1, 2)
    print("Both stopping games: exact saddle inequalities at four discounts.")


def check_counterfactuals():
    # Rectangular prescription spaces on correlated types. A common flag may
    # merge distinct policies even when it identifies every transition row.
    law = ((Q(1, 8), Q(1, 8), Q(1, 8)), (Q(1, 4), Q(1, 4), Q(1, 8)))
    for joint in (law, tuple(zip(*law))):
        own = list(product((0, 1), repeat=len(joint)))
        opposing = list(product((0, 1), repeat=len(joint[0])))
        for policy in opposing:
            flag = {(u, b): sum(mass for v, mass in enumerate(row) if policy[v] == b)
                    for u, row in enumerate(joint) for b in (0, 1)}
            for alternative in own:
                # The public label contains both primitive actions; next-state
                # probabilities may depend on both. Check every atomic mass.
                for a, b in product((0, 1), repeat=2):
                    by_flag = sum(flag[u, b] for u in range(len(joint)) if alternative[u] == a)
                    direct = sum(mass for u, row in enumerate(joint)
                                 for v, mass in enumerate(row)
                                 if (alternative[u], policy[v]) == (a, b))
                    assert by_flag == direct
        # The public transition table can be applied linearly to these masses.
    print("Correlated 2-by-3 private draw: every alternative prescription, both seats.")


if __name__ == "__main__":
    check_stopping_game()
    check_counterfactuals()
