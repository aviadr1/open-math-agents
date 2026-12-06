"""Check nested-report bounds and exact adjacent deletion flows on a two-matroid example."""
from collections import Counter
from fractions import Fraction
from itertools import combinations, product

from check_routed_query import transported
from vamos_two_caps import mask


def subset_totals(masses):
    sums = [0] * (1 << len(masses))
    for subset in range(1, len(sums)):
        bit = subset & -subset
        sums[subset] = sums[subset ^ bit] + masses[bit.bit_length() - 1]
    return sums


def check_boundary(low, high):
    configs = sorted({x for _, x in low} | {x for _, x in high})
    a, b = sum(low.values()), sum(high.values())
    low_pass = [sum(low[k, x] for k in range(3)) for x in configs]
    high_pass = [sum(high[k, x] for k in range(3)) for x in configs]
    left, right = sum(low_pass), sum(high_pass)
    entering = a * right - b * left
    budget = [min(b * low[3, x], a * high[2, x]) for x in configs]
    assert 0 <= entering <= sum(budget)

    lo, hi, cap = map(subset_totals, (low_pass, high_pass, budget))
    neighbors = [sum(1 << i for i, t in enumerate(configs)
                     if (x & t) == x and (x ^ t).bit_count() <= 1) for x in configs]
    neighborhoods = [0] * len(hi)
    worst = 0
    for event in range(len(hi)):
        if event:
            bit = event & -event
            neighborhoods[event] = neighborhoods[event ^ bit] | neighbors[bit.bit_length() - 1]
        lower = lo[neighborhoods[event]]
        extra = min(entering, cap[event])
        assert a * hi[event] - b * lower <= extra
        worst = max(worst, extra * left - entering * lower)
    return Fraction(worst, a * right * left), len(hi)


def main():
    nonbases = {mask(int(d) - 1 for d in row)
                for row in ("1234", "1256", "1278", "3456", "5678")}
    bases = [mask(s) for s in combinations(range(8), 4) if mask(s) not in nonbases]
    left = mask((0, 2, 8, 11))
    right = mask((1, 4, 9, 13))
    query = mask((3, 5))
    exterior = mask((6, 10, 12, 14))
    ordinary = ((1 << 16) - 1) ^ (left | right)
    assert (left | right | query | exterior).bit_count() == 14

    totals = [Counter() for _ in range(3)]
    passed = [Counter() for _ in range(3)]
    reference_cells = [Counter() for _ in range(3)]
    for first, second in product(bases, repeat=2):
        sample = first | (second << 8)
        level = (sample & query).bit_count()
        weight = 40 ** ((sample & ordinary).bit_count())
        pass_left = (sample & left).bit_count() <= 2
        pass_right = (sample & right).bit_count() <= 2
        totals[level]["all"] += weight
        if pass_left:
            totals[level]["left"] += weight
            reference_cells[level][(sample & right).bit_count(), sample & exterior] += weight
        if pass_right:
            totals[level]["right"] += weight
        if pass_left and pass_right:
            totals[level]["both"] += weight
            passed[level][0, 0, sample & exterior] += weight
    for reference in ("all", "left", "right"):
        success = [Fraction(t["both"], t[reference]) for t in totals]
        assert all(a <= b for a, b in zip(success, success[1:]))
        print(reference, "endpoint ratio", success[0] / success[-1])
    for low, high in zip(reference_cells, reference_cells[1:]):
        bound, cuts = check_boundary(low, high)
        print(f"Checked {cuts} boundary cuts, deficiency at most {bound}.")
    for low, high in zip(passed, passed[1:]):
        assert transported(low, high, 1) == sum(low.values()) * sum(high.values())
    print("Both exact adjacent deletion flows saturate, so all three levels couple.")


if __name__ == "__main__":
    main()
