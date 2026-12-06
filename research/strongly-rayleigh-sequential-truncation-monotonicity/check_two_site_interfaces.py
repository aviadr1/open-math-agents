"""Enumerate hidden matchings and verify all one-deletion transport cuts."""
from fractions import Fraction
from itertools import product
from math import comb, prod

from check_independent_blocks import minor, subsets


def vertex_cells(vertex):
    # Three observed sites capped at two. Count two query bits on the left,
    # leaving one test bit at the middle and two at the right.
    edges = 2 if vertex == 1 else 1
    visible = (2, 1, 2)[vertex]
    first_visible = 3 + 2 * edges
    size = first_visible + visible
    matrix = [[12 + size if i == j else (3 * min(i, j) + max(i, j) + vertex) % 5 - 2
               for j in range(size)] for i in range(size)]
    assert all(minor(matrix, range(k)) > 0 for k in range(1, size + 1))
    cells = {}
    for pattern in subsets(range(size)):
        if sum(i < 3 for i in pattern) > 2:
            continue
        masks = tuple(sum(1 << j for j in range(2) if 3 + 2 * g + j in pattern)
                      for g in range(edges))
        seen = sum(1 << j for j in range(visible) if first_visible + j in pattern)
        key = masks, seen.bit_count() if vertex == 0 else seen
        cells[key] = cells.get(key, 0) + minor(matrix, pattern)
    return cells


def average_cells(cells):
    out = {}
    for (masks, seen), mass in cells.items():
        counts = tuple(mask.bit_count() for mask in masks)
        key = counts, seen
        out[key] = out.get(key, 0) + mass / prod(comb(2, k) for k in counts)
    return out


def complement(mask, swap):
    if swap:
        mask = (mask & 1) * 2 + (mask >> 1)
    return 3 ^ mask


def main():
    left, middle, right = map(vertex_cells, range(3))
    al, am, ar = map(average_cells, (left, middle, right))
    rows = []
    for query in range(3):
        row = []
        for b, c in product(range(2), range(4)):
            direct = sum(left[(a,), query] * middle[(complement(a, s), d), b]
                         * right[(complement(d, t),), c]
                         for a, d, s, t in product(range(4), range(4), range(2), range(2))) / 4
            summed = sum(comb(2, i) * comb(2, j) * al[(i,), query]
                         * am[(2-i, j), b] * ar[(2-j,), c]
                         for i, j in product(range(3), repeat=2))
            assert direct == summed > 0
            row.append(direct)
        total = sum(row)
        rows.append([x / total for x in row])

    cuts = 0
    for low, high in zip(rows, rows[1:]):
        assert low != high
        for mask in range(256):
            selected = [s for s in range(8) if mask & (1 << s)]
            neighbors = {t for s in selected for t in range(8)
                         if (s & t) == s and (s ^ t).bit_count() <= 1}
            assert sum(high[s] for s in selected) <= sum(low[t] for t in neighbors)
            cuts += 1

    # Keep both boundary counts and condition from either end of the path.
    joint = []
    for query, i, j, b, c in product(range(3), range(3), range(3), range(2), range(4)):
        mass = (comb(2, i) * comb(2, j) * al[(i,), query]
                * am[(2-i, j), b] * ar[(2-j,), c])
        joint.append(((query, 2-i, 2-j, b, c & 1), mass))

    def conditional(source, level, target, threshold):
        selected = [(r, m) for r, m in joint if r[source] == level]
        return sum(m for r, m in selected if r[target] >= threshold) / sum(m for _, m in selected)

    def transfer(source, target, a, b):
        return conditional(source, a+1, target, b+1) - conditional(source, a, target, b+1)

    for a in range(2):
        change = sum(transfer(0, 1, a, b) * transfer(1, 2, b, c) * -transfer(2, 4, c, 0)
                     for b, c in product(range(2), repeat=2))
        assert change == -transfer(0, 4, a, 0) > 0
    # Root at the middle. Index 1 is its own left-facing count, so complement
    # its two upper tails to describe the incoming count at the left child.
    branches = [-transfer(3, 1, 0, 1-b) for b in range(2)]
    branches.extend(transfer(3, 2, 0, b) for b in range(2))
    assert min(branches) > 0 and sum(branches) <= 1

    # After symmetrizing the leaf ports, average over the internal copy patterns.
    for width in range(1, 7):
        for cap in range(width + 1):
            for root in range(1 << width):
                leaf = ((1 << width) - 1) ^ root
                compatible = sum(mask.bit_count() <= cap and
                                 mask.bit_count() + leaf.bit_count() == width
                                 for mask in range(1 << width))
                mass = Fraction(compatible, (1 << width) * comb(width, leaf.bit_count()))
                assert mass == Fraction(root.bit_count() <= cap, 1 << width)
    print(f"Matched 24 exact masses, {cuts} transport cuts, two path products and a branching bound.")


if __name__ == "__main__":
    main()
