"""Exact coefficients, signed-slice identities and rectangle comparisons."""
from fractions import Fraction as Q
from itertools import combinations, product
from math import prod


def one_group(roots, skip=()):
    coeff = [1]
    for i, a in enumerate(roots):
        if i not in skip:
            coeff = [c*a + b for c, b in zip(coeff + [0], [0] + coeff)]
    return coeff


def dot(x, y):
    return sum(a*b for a, b in zip(x, y))


def reports():
    for lo in range(4):
        for hi in range(lo, 4):
            yield tuple(int(lo <= i <= hi) for i in range(4))
    yield (1, 3, 5, 2)
    yield (0, 2, 3, 4)


def check(offsets):
    # For poles i take diagonal residues u_i^2 and v_i^2. The Rayleigh
    # difference is the squared norm of the sum of vector-valued residues.
    u = (1, 2, 1, 3, 1, 2)
    v = (2, 1, 3, 1, 2, 1)
    directions = ((1,0,0), (0,1,0), (0,0,1), (0,1,0), (-1,0,0), (0,0,-1))
    vec = [tuple(u[i]*v[i]*a for a in n) for i, n in enumerate(directions)]
    pairs = list(combinations(range(6), 2))
    k = {(i,j): (u[i]*v[j])**2 + (u[j]*v[i])**2 - 2*dot(vec[i],vec[j]) for i,j in pairs}
    tables = [[[0]*4 for _ in range(4)] for _ in range(4)]
    terms = [[((), 1)], [((i,), u[i]**2) for i in range(6)],
             [((i,), v[i]**2) for i in range(6)], [(p, k[p]) for p in pairs]]
    for table, terms_for_cell in zip(tables, terms):
        for skipped, multiplier in terms_for_cell:
            left = one_group(offsets[:3], skipped)
            right = one_group(offsets[3:], [i-3 for i in skipped if i >= 3])
            for i, j in product(range(len(left)), range(len(right))):
                table[i][j] += multiplier*left[i]*right[j]
    dims = range(4)
    assert all(tables[0][i][j] == one_group(offsets[:3])[i]*one_group(offsets[3:])[j]
               for i, j in product(dims, repeat=2))
    unconditioned = [[sum(tab[i][j] for tab in tables) for j in dims] for i in dims]
    assert any(unconditioned[i][j]*unconditioned[k1][l] != unconditioned[i][l]*unconditioned[k1][j]
               for (i,k1), (j,l) in product(combinations(dims,2), repeat=2))

    rectangles = slices = 0
    for report in reports():
        rows = [[sum(report[i]*tab[i][j] for i in dims) for j in dims] for tab in tables]
        for other in reports():
            a,b,c,d = [dot(row, other) for row in rows]
            assert b*c >= a*d
            rectangles += 1
        base = dot(report, one_group(offsets[:3]))
        if not base:
            continue
        def deletion(skipped):
            return Q(dot(report, one_group(offsets[:3], skipped)), base)
        # Equality at these arguments checks a polynomial identity of degree <= 6.
        for w in (-17,-13,-11,-7,1,2,3,7):
            f = prod(w+r for r in offsets[3:])
            a,b,c,d = [dot(row, [w**j for j in dims]) for row in rows]
            assert f and a == base*f
            m = [deletion((i,)) for i in range(3)] + [Q(1,w+r) for r in offsets[3:]]
            mean = [sum(m[i]*vec[i][coord] for i in range(6)) for coord in range(3)]
            gaps = {(i,j): m[i]*m[j]-deletion((i,j)) for i,j in combinations(range(3),2)}
            assert min(gaps.values()) >= 0
            assert b*c-a*d == a*a*(dot(mean,mean)+sum(k[p]*gap for p,gap in gaps.items()))
            slices += 1
    return rectangles, slices


if __name__ == "__main__":
    results = [check(r) for r in ((1,2,3,2,3,4), (0,0,2,1,1,3))]
    rectangles, slices = map(sum, zip(*results))
    print(f"Verified {rectangles} two-report odds comparisons and {slices} exact signed-slice identities.")
