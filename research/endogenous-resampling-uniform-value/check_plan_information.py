"""Enumerate the two-sided erasure example with exact rational arithmetic."""
from collections import Counter
from fractions import Fraction as Q
from itertools import product


def transition(beta, old, new):
    return (1 + (beta if old == new else -beta))/2


def next_rows(betas, rates):
    rows = []
    for old in product(range(2), repeat=2):
        law = Counter()
        for bits in product(range(2), repeat=2):
            move = transition(betas[0], old[0], bits[0])*transition(betas[1], old[1], bits[1])
            for reveals in product(range(2), repeat=2):
                reports = tuple(bit if flag else None for bit, flag in zip(bits, reveals))
                prob = move
                for flag, rate in zip(reveals, rates):
                    prob *= rate if flag else 1-rate
                law[reports[0], bits[1], reports[1], bits[0]] += prob
        assert sum(law.values()) == 1
        rows.append(law)
    return rows


def enumerate_scores(beta, rate, depth):
    # Stationary initial state, then grow both latent paths and all report words.
    prior = {((), bit): Q(1, 2) for bit in range(2)}
    for _ in range(depth):
        updated = Counter()
        for (prefix, old), mass in prior.items():
            for new in range(2):
                p = mass*transition(beta, old, new)
                updated[prefix+(None,), new] += p*(1-rate)
                updated[prefix+(new,), new] += p*rate
        prior = updated
    by_word = {}
    for (word, bit), mass in prior.items():
        by_word.setdefault(word, [0, 0])[bit] += mass
    accuracy = Q(0)
    for word, row in by_word.items():
        last = next((value for value in reversed(word) if value is not None), None)
        assert (last is None and row[0] == row[1]) or (last is not None and row[last] == max(row))
        accuracy += max(row)
    return accuracy


def check():
    for betas, rates in [((Q(1, 2), Q(1, 2)), (Q(1, 2), Q(1, 4))),
                         ((Q(3, 5), Q(1, 3)), (Q(3, 8), Q(2, 3)))]:
        rows = next_rows(betas, rates)
        rho = max(sum(abs(p[x]-q[x]) for x in p)/2 for p, q in product(rows, repeat=2))
        assert rho == max(betas)
        limits = []
        for beta, rate in zip(betas, rates):
            r = (1-rate)*beta
            limit = (1 + rate/(1-r))/2
            limits.append(limit)
            for depth in range(1, 7):
                acc = enumerate_scores(beta, rate, depth)
                assert acc == (1 + rate*(1-r**depth)/(1-r))/2 < limit
        print(f'row distance {rho}, exact uniform value {limits[0]-limits[1]}, both seats checked through six reports')


if __name__ == '__main__':
    check()
