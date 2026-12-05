"""Compare the effective kernel with full DPP pattern masses using integers."""
from fractions import Fraction as Q
from itertools import combinations
from math import lcm

from check_support_exclusive import determinant


def rational_det(a):
    if not a:
        return Q(1)
    scale = lcm(*(x.denominator for row in a for x in row))
    return Q(determinant([[int(scale * x) for x in row] for row in a]), scale**len(a))


def check():
    # The marginal kernel is table/scale. The first four sites are the
    # reported group. Its cross matrix has a rank-two factorization.
    scale = 256
    h = [(1, 0), (0, 1), (2, 1), (1, -2)]
    u = [(1, 0), (0, 1), (1, 1), (2, -1), (-1, 1), (2, 0), (1, 2)]
    v = [[x * a + y * b for a, b in h] for x, y in u]
    m, n = len(h), len(u)
    size = m + n
    table = [[scale // 2 * int(i == j) for j in range(size)] for i in range(size)]
    for i in range(n):
        for j in range(m):
            table[m+i][j] = table[j][m+i] = v[i][j]
        for j in range(i):
            table[m+i][m+j] = table[m+j][m+i] = (2 * i + j) % 5 - 2
    assert all(2 * sum(abs(x) for j, x in enumerate(row) if i != j) < scale
               for i, row in enumerate(table))

    exterior = [0] * (1 << n)
    collision_mass = 0
    for mask in range(1 << size):
        first = (mask & 15).bit_count()
        second = ((mask >> m) & 15).bit_count()
        rows = [row[:] for row in table]
        for i in range(size):
            if not (mask >> i) & 1:
                rows[i][i] -= scale
        mass = (-1)**(size-mask.bit_count()) * determinant(rows)
        assert mass > 0
        if first <= 2:
            exterior[mask >> m] += mass
        elif second > 2:
            collision_mass += mass
    assert collision_mass > 0

    patterns = [b for b in range(1 << m) if b.bit_count() <= 2]
    p = Q(sum(b & 1 for b in patterns), len(patterns))
    pair = Q(sum((b & 3) == 3 for b in patterns), len(patterns))
    wedge_sum = sum((x*b-y*a)**2 for (x,y),(a,b) in combinations(h, 2))
    correction = 16 * (p*p-pair) * wedge_sum / scale**4
    assert correction > 0
    mean = [[Q(table[m+i][m+j], scale) + 2*(1-2*p) *
             Q(sum(x*y for x,y in zip(v[i], v[j])), scale**2)
             for j in range(n)] for i in range(n)]
    total = sum(exterior)
    for mask in range(1 << n):
        chosen = [i for i in range(n) if (mask >> i) & 1]
        a = [[mean[i][j] for j in chosen] for i in chosen]
        shifted = [[mean[i][j] + u[i][0]*u[j][1] - u[i][1]*u[j][0]
                    for j in chosen] for i in chosen]
        # The determinant along a real skew rank-two perturbation is even
        # and quadratic. Evaluate its continuation at i*sqrt(correction).
        base = rational_det(a)
        prediction = base - correction * (rational_det(shifted) - base)
        actual = sum(w for b, w in enumerate(exterior) if (b & mask) == mask)
        assert prediction == Q(actual, total)

    # Cap the next four sites at two, query the next two, test the last.
    cells = [[0, 0] for _ in range(3)]
    for bits, w in enumerate(exterior):
        if (bits & 15).bit_count() <= 2:
            cells[((bits >> 4) & 3).bit_count()][bits >> 6] += w
    for low, high in combinations(cells, 2):
        assert low[1] * sum(high) >= high[1] * sum(low)
    print("Verified 2048 exact pattern weights, 128 effective-kernel minors and 3 two-cap comparisons.")


if __name__ == "__main__":
    check()
