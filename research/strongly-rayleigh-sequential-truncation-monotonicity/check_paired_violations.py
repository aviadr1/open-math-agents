"""Enumerate a rank-six column model with two genuine pairs of failures."""
from itertools import combinations
from random import Random

from check_support_exclusive import determinant


def verify(seed):
    rng = Random(seed)
    basis_vectors = [tuple(int(i == j) for j in range(6)) for i in range(6)]
    u = tuple(x+y for x, y in zip(basis_vectors[1], basis_vectors[4]))
    v = tuple(x-y for x, y in zip(basis_vectors[1], basis_vectors[4]))
    groups = [basis_vectors[:3], basis_vectors[3:],
              [basis_vectors[0], basis_vectors[3], u],
              [basis_vectors[2], basis_vectors[5], v]]
    # Five independent directions and cap three give an isolated, non-full cap.
    groups.append(basis_vectors[:5])
    thresholds = [2, 2, 2, 2, 3]
    vectors = []
    masks = []
    for group in groups:
        masks.append(((1 << len(group)) - 1) << len(vectors))
        vectors.extend(group)
    first_query = len(vectors)
    vectors.extend([rng.randint(-3, 3) for _ in range(6)] for _ in range(5))
    seen = set()
    edges = set()
    masses = [[0]*8 for _ in range(3)]
    for selection in combinations(range(len(vectors)), 6):
        weight = determinant([vectors[i] for i in selection])**2
        if not weight:
            continue
        mask = sum(1 << i for i in selection)
        failed = [i for i, (g, k) in enumerate(zip(masks, thresholds))
                  if (mask & g).bit_count() > k]
        seen.update(failed)
        edges.update(combinations(failed, 2))
        if not failed:
            outside = mask >> first_query
            masses[(outside & 3).bit_count()][outside >> 2] += weight
    assert seen == set(range(5))
    assert edges == {(0, 1), (2, 3)}
    assert all(map(sum, masses))
    checks = 0
    for event in range(256):
        included = {i for i in range(8) if event & (1 << i)}
        if any((i | j) not in included for i in included for j in range(8)):
            continue
        hits = [sum(row[i] for i in included) for row in masses]
        for lo, hi in combinations(range(3), 2):
            assert hits[lo]*sum(masses[hi]) >= hits[hi]*sum(masses[lo])
            checks += 1
    return checks


if __name__ == "__main__":
    total = sum(verify(seed) for seed in range(4))
    assert total == 240
    print(f"Four five-report models, two collision edges each, {total} exact event comparisons.")
