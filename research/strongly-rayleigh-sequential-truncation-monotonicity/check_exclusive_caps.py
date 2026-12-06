"""Enumerate rank-five basis weights and check the two-dimensional certificate."""
from fractions import Fraction as F
from itertools import combinations
from random import Random

from check_single_cap import det


def examples(seed):
    rng = Random(seed)
    vectors = []
    # Three scaled orthogonal bases make the unrestricted Gram matrix 75 I.
    for _ in range(3):
        signs = [rng.choice((-1, 1)) for _ in range(5)]
        vectors.extend([[5 * (i == j) - 2 * signs[i] * signs[j] for j in range(5)]
                        for i in range(5)])
    rng.shuffle(vectors)
    groups = [set(range(start, start + 4)) for start in (0, 4, 8)]
    # Cells use no insertion, e1, e2, e1+e2, and the pair (e1,e2).
    masses = [[0] * 5 for _ in range(4)]
    for size in (3, 4, 5):
        for sites in combinations(range(len(vectors)), size):
            rows = [vectors[i] for i in sites]
            if size == 5:
                cells = [det(rows) ** 2, 0, 0, 0, 0]
            elif size == 4:
                left = det([r[1:] for r in rows])
                right = -det([r[:1] + r[2:] for r in rows])
                cells = [0, 75 * left**2, 75 * right**2, 75 * (left + right)**2, 0]
            else:
                cells = [0, 0, 0, 0, 75**2 * det([r[2:] for r in rows])**2]
            failures = [j for j, g in enumerate(groups) if len(g.intersection(sites)) > 2]
            assert len(failures) <= 1
            index = failures[0] if failures else 3
            masses[index] = [a + b for a, b in zip(masses[index], cells)]
    full = [sum(column) for column in zip(*masses)]
    assert full == [75**5 * x for x in (1, 1, 1, 2, 1)]
    losses = [[F(x, full[0]) for x in row] for row in masses[:3]]
    for size in (1, 2, 3):
        for chosen in combinations(losses, size):
            C = 1 - sum(row[4] for row in chosen)
            A = 1 - sum(row[0] for row in chosen)
            left = right = cross = trace_error = local_dets = 0
            for a, b, d, both, c in chosen:
                off = (both - b - d) / 2
                p, q = b - c, d - c
                local_det = p * q - off**2
                err = a + c - b - d
                assert min(p, q, local_det) >= 0
                assert local_det + (1 - c) * err >= 0
                left += p
                right += q
                cross += off
                trace_error += err
                local_dets += local_det
            det_sum = left * right - cross**2
            excess = (C - left) * (C - right) - cross**2 - A * C
            assert excess == det_sum + C * trace_error
            assert det_sum >= local_dets and excess >= 0


if __name__ == "__main__":
    for seed in range(8):
        examples(seed)
    print("Verified 56 rank-five certificate instances by exact basis enumeration.")
