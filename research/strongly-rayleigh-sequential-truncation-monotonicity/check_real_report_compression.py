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


def verify_sharp_examples():
    # The pattern selecting a single outside column leaves two family sites.
    # A violation uses both sites of exactly one of these two-site groups.
    e = [tuple(int(i == j) for j in range(3)) for i in range(3)]
    def plus(x, y):
        return tuple(a+b for a, b in zip(x, y))
    half = Fraction(1, 2)
    real_groups = [[(e[i], None, half), (e[j], None, half)] for i, j in combinations(range(3), 2)]
    real_probes = [(x, None, 1) for x in e]
    real_probes += [(plus(e[i], e[j]), None, 1) for i, j in combinations(range(3), 2)]
    complex_groups = [[(e[0], None, half), (e[j], None, 1)] for j in (1, 2)]
    complex_probes = [(e[1], None, 1), (e[2], None, 1),
                      (plus(e[1], e[2]), None, 1), (e[1], e[2], 1)]

    def losses(groups, probes):
        return [sum(squared_volume(group+[probe]) for group in groups) for probe in probes]

    assert losses(real_groups, real_probes) == [Fraction(1, 4)]*3 + [half]*3
    assert losses(complex_groups, complex_probes) == [half, half, 1, 1]
    # Measurement maps in diagonal, then off-diagonal coordinates.
    real_measurements = []
    for x, _, _ in real_probes:
        real_measurements.append([a*a for a in x] + [2*x[i]*x[j] for i,j in combinations(range(3), 2)])
    assert abs(determinant(real_measurements)) == 8
    complex_measurements = []
    for x, y, _ in complex_probes:
        y = y or (0, 0, 0)
        complex_measurements.append([x[1]**2+y[1]**2, x[2]**2+y[2]**2,
                                     2*(x[1]*x[2]+y[1]*y[2]), 2*(y[1]*x[2]-x[1]*y[2])])
    assert abs(determinant(complex_measurements)) == 4
    print("Six real and four complex exterior cells determine the stated higher-rank losses.")


if __name__ == "__main__":
    verify()
    verify_sharp_examples()
