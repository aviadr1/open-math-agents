"""Exact finite-word check of alternating window extensions and saddle aggregation."""
from collections import Counter
from fractions import Fraction as Q
from itertools import product
from math import prod

# Doubly stochastic transition numerators at denominator 12; stationary initial law is uniform.
ROWS = [(5, 3, 1, 3), (2, 5, 4, 1), (3, 1, 6, 2), (2, 3, 1, 6)]
G = [
    [(1, -1, 1), (-1, 1, 0)], [(-1, 1, 0), (1, 0, -1)],
    [(0, 1, -1), (1, -1, 1)], [(1, -1, 0), (-1, 1, 1)],
]


def word_table(length):
    table = Counter()
    for path in product(range(4), repeat=length):
        mass = prod(ROWS[x][y] for x, y in zip(path, path[1:]))
        w1 = tuple(x//2 for x in path)
        w2 = tuple(x%2 for x in path)
        table[path[-1], w1, w2] += mass
    assert sum(table.values()) == 4*12**(length-1)
    return table


def vectors(table, seat, policy, other_depth, own_depth):
    count = Counter()
    values = {}
    choices = 2 if seat == 1 else 3
    for (state, w1, w2), mass in table.items():
        own, other = (w1, w2) if seat == 1 else (w2, w1)
        key = own[-own_depth:]
        p = policy[other[-other_depth:]]
        count[key] += mass
        row = values.setdefault(key, [Q(0)]*choices)
        for act in range(choices):
            pay = G[state][act] if seat == 1 else [g[act] for g in G[state]]
            row[act] += mass * sum(a*b for a, b in zip(p, pay))
    return {key: tuple(v/count[key] for v in row) for key, row in values.items()}, count


def expectation(values, mass):
    return sum(v*mass[key] for key, v in values.items()) / sum(mass.values())


def extremum(vectors_and_counts, op):
    vec, masses = vectors_and_counts
    return expectation({k: op(v) for k, v in vec.items()}, masses)


def average_policy(policies, depth, keys):
    result = {}
    for key in {word[-depth:] for word in keys}:
        distributions = [p[key[-d:]] for p, d in policies]
        result[key] = tuple(sum(col)/Q(len(policies)) for col in zip(*distributions))
    return result


def check():
    depth = 6
    table = word_table(depth)
    rho = max(Q(sum(abs(a-b) for a, b in zip(left, right)), 24)
              for left, right in product(ROWS, repeat=2))
    eta = Q(1, 3)
    x = {(0,): (Q(1, 2), Q(1, 2)), (1,): (Q(1, 2), Q(1, 2))}
    x_history, y_history = [], []
    surrogates = []
    actual = reply_cost = vector_cost = 0
    for d in (1, 3):
        vec, _ = vectors(table, 2, x, d, d+1)
        y = {w: tuple(Q(j == row.index(min(row))) for j in range(3)) for w, row in vec.items()}
        h, counts = vectors(table, 1, y, d+1, d+2)
        h_full, full_counts = vectors(table, 1, y, d+1, depth)
        actual += expectation({w: sum(t*u for t, u in zip(x[w[-d:]], row)) for w, row in h.items()}, counts)
        reply_cost += extremum(vectors(table, 2, x, d, d+1), min) - extremum(vectors(table, 2, x, d, depth), min)
        vector_cost += expectation({w: max(abs(t-u) for t, u in zip(row, h[w[-(d+2):]]))
                                    for w, row in h_full.items()}, full_counts)
        x_history.append((x, d))
        y_history.append((y, d+1))
        surrogates.append((h, d+2))
        x = {}
        for w, row in h.items():
            tilted = [a*(1+eta*r) for a, r in zip(x_history[-1][0][w[-d:]], row)]
            x[w] = tuple(v/sum(tilted) for v in tilted)

    xbar = average_policy(x_history, 3, [w1 for _, w1, _ in table])
    ybar = average_policy(y_history, 4, [w2 for _, _, w2 in table])
    lower = extremum(vectors(table, 2, xbar, 3, depth), min)
    upper = extremum(vectors(table, 1, ybar, 4, depth), max)
    comparator = expectation({w: max(sum(h[w[-d:]][a] for h, d in surrogates) for a in range(2))
                              for w in full_counts}, full_counts)
    assert 0 < vector_cost and reply_cost >= 0
    assert lower <= upper
    assert 2*upper <= comparator + vector_cost
    assert 2*lower >= actual - reply_cost
    for window in (4, 5):
        assert extremum(vectors(table, 2, xbar, 3, window), min) >= lower
        assert extremum(vectors(table, 1, ybar, 4, window), max) <= upper
    print(f'{len(table)} exact six-stage paths, row distance {rho}, returned depths 3 and 4')
    print(f'finite six-stage response interval [{float(lower):.6f}, {float(upper):.6f}]')
    print('both one-sided aggregation inequalities and nested-window guarantees verified')


if __name__ == '__main__':
    check()
