"""Enumerate every slot conditioning up to within-urn permutations in two four-urn games."""
from collections import Counter
from itertools import combinations, product
from math import perm, prod


def count_masses(rows, tilts):
    urns = len(tilts)
    masses = Counter()
    for assignment in product(range(urns), repeat=len(rows)):
        counts = tuple(assignment.count(j) for j in range(urns))
        weight = prod(row[j] for row, j in zip(rows, assignment))
        weight *= prod(w[s] for w, s in zip(tilts, counts))
        if weight:
            masses[counts] += weight
    return masses


def verify(rows, tilts):
    m = len(rows)
    n = len(tilts)
    masses = count_masses(rows, tilts)
    patterns = [(a, d) for a in range(m + 1) for d in range(m - a + 1)]
    # For a specified pattern the discarded denominator is constant across count vectors.
    likelihoods = {(a, d): [perm(s, a) * perm(m - s, d) for s in range(m + 1)]
                   for a, d in patterns}
    feasible = same_urn = distinct_urns = 0
    for pattern in product(patterns, repeat=n):
        free = [m - a - d for a, d in pattern]
        weighted = []
        for counts, mass in masses.items():
            w = mass * prod(likelihoods[pat][s] for pat, s in zip(pattern, counts))
            if w:
                remaining = tuple(s - a for s, (a, _) in zip(counts, pattern))
                weighted.append((remaining, w))
        if not weighted:
            continue
        feasible += 1
        z = sum(w for _, w in weighted)
        first = [sum(w * r[j] for r, w in weighted) for j in range(n)]
        for j, slots in enumerate(free):
            if slots >= 2:
                second = sum(w * r[j] * (r[j] - 1) for r, w in weighted)
                assert first[j] ** 2 * (slots - 1) >= z * second * slots
                same_urn += 1
        for i, j in combinations(range(n), 2):
            if free[i] and free[j]:
                mixed = sum(w * r[i] * r[j] for r, w in weighted)
                assert first[i] * first[j] >= z * mixed
                distinct_urns += 1
    return feasible, same_urn, distinct_urns


if __name__ == "__main__":
    examples = [
        ([[3, 1, 2, 1], [1, 4, 1, 2], [2, 1, 3, 4]],
         [[1, 2, 3, 0], [1, 3, 3, 1], [0, 3, 2, 1], [1, 1, 1, 1]]),
        ([[2, 0, 3, 1], [0, 1, 3, 0], [2, 3, 0, 2], [0, 2, 1, 4]],
         [[1, 2, 3, 4, 0], [1, 1, 1, 0, 0], [0, 2, 3, 2, 1], [1, 3, 4, 3, 1]]),
    ]
    for rows, tilts in examples:
        results = verify(rows, tilts)
        print(f"{len(rows)} balls: {results[0]} feasible pattern classes; "
              f"{results[1]} same-urn and {results[2]} distinct-urn pair checks")
