"""Exact empty-atom corrections and sharp per-prior regression thresholds."""
from collections import Counter
from fractions import Fraction
from itertools import combinations, product
from math import comb, prod

from vamos_two_caps import mask


def threshold(weights, sites):
    """Minimum over all disjoint query and hit sets, with other sites marginalized."""
    smallest = None
    comparisons = 0
    for assignment in product(range(3), repeat=len(sites)):
        query = mask(i for i, group in zip(sites, assignment) if group == 1)
        hit = mask(i for i, group in zip(sites, assignment) if group == 2)
        table = Counter()
        for state, weight in weights.items():
            table[(state & query).bit_count(), (state & hit).bit_count()] += weight
        if not table[1, 1]:
            continue
        limit = (Fraction(table[1, 0] * (table[0, 1] + table[0, 2]), table[1, 1])
                 - table[0, 0])
        comparisons += 1
        smallest = limit if smallest is None else min(smallest, limit)
    return smallest, comparisons


def main():
    pairs = {x: Fraction(1) for x in range(8) if x.bit_count() <= 2}
    pairs[0] = Fraction(3, 4)
    assert threshold(pairs, (0, 1, 2))[0] == Fraction(1, 4)

    nonbases = {mask(int(d) - 1 for d in row)
                for row in ("1234", "1256", "1278", "3456", "5678")}
    bases = [mask(s) for s in combinations(range(8), 4) if mask(s) not in nonbases]
    hands = [mask(s) for s in ((0, 2, 8, 11), (1, 4, 9, 13), (3, 6, 10, 14))]
    visible = (5, 7, 12, 15)
    exterior = mask(visible)
    truth, reference = Counter(), Counter()
    correction = Fraction(0)
    for first, second in product(bases, repeat=2):
        holes = first | (second << 8)
        extra = [(hand & holes).bit_count() - 2 for hand in hands]
        if min(extra) < 0:
            continue
        state = holes & exterior
        weight = prod(i % 3 + 1 for i in range(16) if holes & (1 << i))
        truth[state] += weight
        reference[state] += weight * prod(Fraction(comb(2+k, k), 3**k) for k in extra)
        if 2 in extra:
            correction += Fraction(weight, 3)
    assert correction and truth[0] == reference[0] + correction
    assert all(truth[x] == reference[x] for x in truth if x)
    limit, checks = threshold(reference, visible)
    assert correction <= limit
    print(f"Three hands: empty correction {correction}, threshold {limit}, {checks} finite hit tests.")


if __name__ == "__main__":
    main()
