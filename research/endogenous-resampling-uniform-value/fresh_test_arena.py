"""Exact uniform values of finite stochastic public arenas of fresh private tests.

Run without arguments for the worked five-state example, or pass a JSON file
with three arrays: biases, owners ("max"/"min"), and menus. Each menu lists
probability rows in state order. Use integer entries or rational strings.
"""
import argparse
import json
from fractions import Fraction as F
from itertools import product
from pathlib import Path

from check_critical_private_words import solve


def class_value(biases, weights):
    mass, reciprocal_mass = F(0), F(0)
    for bias, weight in sorted(zip(biases, weights), reverse=True):
        if bias <= mass / (2 + reciprocal_mass):
            break
        mass += weight
        reciprocal_mass += weight / bias
    return -mass / (2 + reciprocal_mass)


def controller_values(biases, transitions):
    n = len(biases)
    reachable = [{j for j, p in enumerate(row) if p} | {i}
                 for i, row in enumerate(transitions)]
    for k in range(n):
        for row in reachable:
            if k in row:
                row.update(reachable[k])
    values = {}
    for i in range(n):
        if i in values:
            continue
        component = sorted(j for j in reachable[i] if i in reachable[j])
        if len(reachable[i]) != len(component):
            continue
        system = [[F(j == k) - transitions[j][k] for j in component] for k in component[:-1]]
        stationary = solve(system + [[F(1)] * len(component)],
                           [F(0)] * (len(component)-1) + [F(1)])
        value = class_value([biases[j] for j in component], stationary)
        values.update(dict.fromkeys(component, value))
    transient = [i for i in range(n) if i not in values]
    system = [[F(i == j) - transitions[i][j] for j in transient] for i in transient]
    target = [sum(transitions[i][j] * v for j, v in values.items()) for i in transient]
    values.update(zip(transient, solve(system, target)))
    return tuple(values[i] for i in range(n))


def uniform_values(biases, owners, menus):
    biases = list(map(F, biases))
    menus = [[tuple(map(F, row)) for row in menu] for menu in menus]
    n = len(biases)
    if not n or len(owners) != n or len(menus) != n or any(not 0 <= s <= 1 for s in biases):
        raise ValueError("one bias in [0,1], owner and nonempty menu are required per state")
    if any(v not in ("min", "max") for v in owners) or any(not m for m in menus):
        raise ValueError("owners must be max/min and each menu must be nonempty")
    if any(len(row) != n or min(row) < 0 or sum(row) != 1 for m in menus for row in m):
        raise ValueError("each transition row must be a probability vector")
    maximizers = [i for i in range(n) if owners[i] == "max"]
    minimizers = [i for i in range(n) if owners[i] == "min"]
    best = [F(-1)] * n
    for max_rows in product(*(menus[i] for i in maximizers)):
        responses = [F(1)] * n
        for min_rows in product(*(menus[i] for i in minimizers)):
            policy = dict(zip(maximizers, max_rows))
            policy.update(zip(minimizers, min_rows))
            values = controller_values(biases, [policy[i] for i in range(n)])
            responses = list(map(min, responses, values))
        best = list(map(max, best, responses))
    return best


def example():
    return dict(biases=[0, 1, 0, 1, "1/4"], owners=["max", "min", "min", "min", "min"],
                menus=[[[0,0,"1/2",0,"1/2"], [0,1,0,0,0]],
                       [[1,0,0,0,0], [0,0,"1/4",0,"3/4"]],
                       [[0,0,"1/2","1/2",0]], [[0,0,"1/4","3/4",0]], [[0,0,0,0,1]]])


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("arena", nargs="?", type=Path)
    args = parser.parse_args()
    data = json.loads(args.arena.read_text()) if args.arena else example()
    result = uniform_values(**data)
    if args.arena is None:
        assert result == [F(-1,5), F(-1,5), F(-1,4), F(-1,4), F(-1,6)]
    print(json.dumps(list(map(str, result))))
