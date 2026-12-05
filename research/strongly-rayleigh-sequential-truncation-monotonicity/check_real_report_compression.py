"""Enumerate every exterior cell before and after a complex single-report replacement."""
from fractions import Fraction
from itertools import combinations, product
from math import prod
from random import Random

from check_support_exclusive import determinant


def squared_volume(columns):
    # A column is (real vector, optional imaginary vector, squared scale).
    choices = [[(0, real)] if imaginary is None else [(0, real), (1, imaginary)]
               for real, imaginary, _ in columns]
    components = [0, 0]
    for expansion in product(*choices):
        power = sum(i for i, _ in expansion)
        components[power % 2] += (-1)**(power // 2) * determinant([v for _, v in expansion])
    return sum(value**2 for value in components) * prod(weight for _, _, weight in columns)


def exterior_cells(internal, forbidden_groups, exterior):
    columns = internal + exterior
    total, accepted = [Fraction(0)]*64, [Fraction(0)]*64
    for basis in combinations(range(len(columns)), 6):
        mass = squared_volume([columns[i] for i in basis])
        cell = sum(1 << (i-len(internal)) for i in basis if i >= len(internal))
        total[cell] += mass
        if not any(group.issubset(basis) for group in forbidden_groups):
            accepted[cell] += mass
    return total, accepted


def verify():
    e = [tuple(int(i == j) for j in range(6)) for i in range(6)]
    original = [(e[i], None, 1) for i in (0, 1, 2, 0, 1, 3)]
    replacement = [(e[0], None, 2), (e[1], None, 1), (e[2], e[3], Fraction(1, 2)),
                   (e[1], None, 1), (e[2], tuple(-x for x in e[3]), Fraction(1, 2))]
    rng = Random(31)
    outside = [(tuple(rng.randint(-4, 4) for _ in range(6)), None, 1) for _ in range(6)]
    first = frozenset(range(3))
    total, accepted = exterior_cells(original, [first, frozenset(range(3, 6))], outside)
    assert (total, accepted) == exterior_cells(replacement, [first], outside)
    assert 0 < sum(accepted) < sum(total)
    print("All 64 unrestricted and all 64 accepted exterior cell masses agree exactly.")


if __name__ == "__main__":
    verify()
