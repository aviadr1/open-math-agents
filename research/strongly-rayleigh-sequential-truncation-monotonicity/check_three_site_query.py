"""Enumerate all increasing Boolean tests on a three-site exterior."""
from itertools import combinations
from check_single_cap import det


def mask(sites):
    return sum(1 << i for i in sites)


def main():
    # The law with weights det(V_S)^2 on three-site sets is the projection
    # DPP of the column space of V. Distinct nodes give nonzero Vandermondes.
    nodes = (1, 7, 3, 10, 4, 9, 2, 8, 5)
    rows = [[x**p for p in range(3)] for x in nodes]
    masses = {mask(s): det([rows[i] for i in s])**2 for s in combinations(range(9),3)}
    tests = [event for event in range(256)
             if all((event >> b) & 1 for a in range(8) if (event >> a) & 1
                    for b in range(8) if (a & b) == a)]
    assert len(tests) == 20
    checks = 0
    for cap in range(4):
        weights = [[0]*8 for _ in range(4)]
        for config, mass in masses.items():
            if (config & 7).bit_count() <= cap:
                query = ((config >> 3) & 7).bit_count()
                weights[query][config >> 6] += mass
        totals = list(map(sum, weights))
        assert all(totals)
        for event in tests:
            hits = [sum(w for b,w in enumerate(row) if (event >> b) & 1) for row in weights]
            for low,high in combinations(range(4),2):
                assert hits[low]*totals[high] >= hits[high]*totals[low]
                checks += 1
    print(f"{checks} exact comparisons on {len(masses)} supported three-site sets")


if __name__ == "__main__":
    main()
