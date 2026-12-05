"""Decide uniform loss of private test prediction on a finite letter graph.

Pass JSON with a positive hidden 'size', a list 'tests' (one list of score
vectors per public state), and 'letters' (triples [source, target, matrix]).
List only feasible letters and tests. Use integers or rational strings.
The algorithm enumerates polytope vertices and words; it targets small arenas.
"""
import argparse
import json
from fractions import Fraction as F
from itertools import combinations, product
from pathlib import Path

from check_critical_private_words import solve


def pull(matrix, vector):
    return tuple(sum(a*b for a, b in zip(row, vector)) for row in matrix)


def independent(vectors):
    pivots, selected = {}, []
    for vector in vectors:
        remainder = list(vector)
        for col, row in sorted(pivots.items()):
            factor = remainder[col]
            remainder = [v-factor*w for v, w in zip(remainder, row)]
        col = next((j for j, v in enumerate(remainder) if v), None)
        if col is not None:
            pivots[col] = [v/remainder[col] for v in remainder]
            selected.append(vector)
    return selected


def cube_vertices(basis):
    # Choose dim(V) independent tight coordinate bounds in V intersect [0,1]^d.
    coefficients = list(zip(*basis))
    dim = len(basis)
    vertices = set()
    for active in combinations(coefficients, dim):
        if len(independent(active)) < dim:
            continue
        for rhs in product((F(0), F(1)), repeat=dim):
            vertex = pull(coefficients, solve(active, rhs))
            if min(vertex) >= 0 and max(vertex) <= 1:
                vertices.add(vertex)
    return vertices


def extremal_pairs(vertices):
    # Positive convex combinations intersect the exact extrema of their vertices.
    pairs = {(frozenset(i for i, x in enumerate(v) if x == 1),
              frozenset(i for i, x in enumerate(v) if x == 0))
             for v in vertices if min(v) == 0 and max(v) == 1}
    pending = list(pairs)
    while pending:
        high, low = pending.pop()
        for h, l in list(pairs):
            pair = (high & h, low & l)
            if all(pair) and pair not in pairs:
                pairs.add(pair)
                pending.append(pair)
    return pairs


def decide(size, tests, letters):
    if size < 1 or not tests:
        raise ValueError("positive hidden dimension and at least one public vertex required")
    tests = [[tuple(map(F, g)) for g in gs] for gs in tests]
    letters = [(i, j, tuple(tuple(map(F, row)) for row in matrix)) for i, j, matrix in letters]
    if any(len(g) != size or min(g) < 0 or max(g) > 1 for gs in tests for g in gs):
        raise ValueError("each test must be a score vector with entries in [0,1]")
    for i, j, mat in letters:
        if not (0 <= i < len(tests) and 0 <= j < len(tests) and len(mat) == size):
            raise ValueError("invalid letter dimension or endpoint")
        if any(len(row) != size or min(row) < 0 or sum(row) != 1 for row in mat):
            raise ValueError("every letter row must be a probability vector")
    bases = [independent([(F(1),)*size, *gs]) for gs in tests]
    while True:
        candidates = [list(basis) for basis in bases]
        for i, j, mat in letters:
            candidates[i].extend(pull(mat, v) for v in bases[j])
        updated = [independent(vs) for vs in candidates]
        if all(len(old) == len(new) for old, new in zip(bases, updated)):
            break
        bases = updated
    vertices = [cube_vertices(basis) for basis in bases]
    pairs = [extremal_pairs(vs) for vs in vertices]
    graph = {(i, high, low): [] for i, ps in enumerate(pairs) for high, low in ps}
    for idx, (i, j, mat) in enumerate(letters):
        support = [frozenset(k for k, x in enumerate(row) if x) for row in mat]
        for high, low in pairs[j]:
            h = frozenset(k for k, row in enumerate(support) if row <= high)
            l = frozenset(k for k, row in enumerate(support) if row <= low)
            if h and l:
                assert (h, l) in pairs[i]
                graph[j, high, low].append((idx, (i, h, l)))

    live = set(graph)
    block = 0
    while live:
        remaining = {node for node in live if any(nxt in live for _, nxt in graph[node])}
        if remaining == live:
            # Follow backward function maps. Reverse labels to give a forward word.
            seen, word = {}, []
            node = next(iter(live))
            while node not in seen:
                seen[node] = len(word)
                label, node = next((k, v) for k, v in graph[node] if v in live)
                word.append(label)
            return {"forgets": False, "cycle_letters": word[seen[node]:][::-1]}
        live = remaining
        block += 1
    block = max(1, block)
    images = vertices
    for _ in range(block):
        new = [set() for _ in bases]
        for i, j, mat in letters:
            new[i].update(pull(mat, v) for v in images[j])
        images = new
    rate = max((max(v)-min(v) for vs in images for v in vs), default=F(0))
    assert rate < 1
    return {"forgets": True, "block": block, "rate": str(rate)}


def examples():
    matrix = [[F(x, 4) for x in row] for row in
              [[3, 0, 0, 1], [0, 3, 1, 0], [0, 1, 3, 0], [1, 0, 0, 3]]]
    score = tuple(F(i, 3) for i in range(4))
    assert pull(matrix, score) == tuple(F(1,4) + g/2 for g in score)
    assert decide(4, [[score]], [(0, 0, matrix)]) == {"forgets": True, "block": 1, "rate": "1/2"}
    assert decide(4, [[[1,0,0,1]]], [(0, 0, matrix)]) == {"forgets": False, "cycle_letters": [0]}
    identity = [[1,0],[0,1]]
    forget = [[1,0],[1,0]]
    # A two-state public cycle allows one full-strength step but no two in a row.
    assert decide(2, [[[0,1]], [[0,1]]], [(0,1,identity),(1,0,forget)]) == {
        "forgets": True, "block": 2, "rate": "0"}
    # A terminal test can witness an infinite past cycle even when that cycle has no test.
    result = decide(2, [[], [[0,1]]], [(0,0,identity),(0,1,identity)])
    assert result == {"forgets": False, "cycle_letters": [0]}
    assert decide(2, [[]], [(0,0,identity)]) == {"forgets": True, "block": 1, "rate": "0"}
    # Exhaust all ordered pairs of two-state half-integral letters. For any
    # nonconstant test the scalar action on the quotient multiplies by a-b.
    rows = (F(0), F(1,2), F(1))
    matrices = [[[a,1-a],[b,1-b]] for a, b in product(rows, repeat=2)]
    for left, right in product(matrices, repeat=2):
        result = decide(2, [[[0,1]]], [(0,0,left),(0,0,right)])
        rates = [abs(m[0][0]-m[1][0]) for m in (left,right)]
        assert result["forgets"] == (max(rates) < 1)
        if result["forgets"]:
            assert F(result["rate"]) == max(rates)**result["block"]
        else:
            assert all(rates[k] == 1 for k in result["cycle_letters"])
    print("Five structural examples and 81 two-letter instances passed exactly.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("arena", nargs="?", type=Path)
    args = parser.parse_args()
    if args.arena:
        print(json.dumps(decide(**json.loads(args.arena.read_text()))))
    else:
        examples()
