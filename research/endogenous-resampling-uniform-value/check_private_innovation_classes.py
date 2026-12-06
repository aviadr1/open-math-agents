"""Finite posterior experiment comparison, using exact rational arithmetic."""
from collections import defaultdict
from fractions import Fraction as Q
from itertools import product


def signature(rows):
    masses = [sum(row) for row in rows]
    labels = [tuple(x/m for x in row) for row, m in zip(rows, masses)]
    by_label = defaultdict(Q)
    for label, mass in zip(labels, masses):
        by_label[label] += mass
    return dict(by_label), labels, masses


def local_maps(experiments):
    stats = [signature(e) for e in experiments]
    if any(s[0] != stats[0][0] for s in stats):
        return None
    maps = {}
    for i, (_, labels, _) in enumerate(stats):
        for k, (pooled, targets, weights) in enumerate(stats):
            maps[i, k] = [[Q(a == c) if i == k else
                           (weights[c]/pooled[u] if targets[c] == u else Q(0))
                           for c in range(len(targets))] for a, u in enumerate(labels)]
    return maps


def check(kernel, n):
    sites = range(n)
    pairs = list(product(sites, repeat=2))
    left = local_maps([[[kernel(i,j,a,b)/n for j,b in pairs] for a in sites] for i in sites])
    right = local_maps([[[kernel(i,j,a,b)/n for i,a in pairs] for b in sites] for j in sites])
    if left is None or right is None:
        return False
    for (i,j),(k,l),(c,b) in product(pairs, repeat=3):
        m = sum(left[i,k][a][c]*kernel(i,j,a,b) for a in sites)
        ncell = sum(kernel(k,l,c,d)*right[l,j][d][b] for d in sites)
        assert m == ncell == kernel(k,j,c,b)
    return True


def binary(i,j,a,b):
    return Q(3 if a ^ i == b ^ j else 1, 8)


def varying(i,j,a,b):
    strength = Q(1,2) if i == j == 1 else Q(1,4)
    return (1 + (1 if a == b else -1)*strength)/4


def split_label(i,j,a,b):
    # Label zero has two outputs, with an old-input-dependent relative weight.
    pa, pb = Q(i+1, 5), Q(j+1, 6)
    la, lb = int(a == 2), int(b == 2)
    return (Q(3 if la == lb else 1, 8) *
            (pa, 1-pa, 1)[a] * (pb, 1-pb, 1)[b])


if __name__ == "__main__":
    assert check(binary, 2)
    assert not check(varying, 2)
    assert check(split_label, 3)
    print("Both passing kernels recovered cellwise; varying binary correlation rejected.")
