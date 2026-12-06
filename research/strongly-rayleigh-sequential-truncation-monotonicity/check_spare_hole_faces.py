"""All exterior fields and hand fields in one three-cap, two-spare-hole law."""
from collections import Counter
from itertools import combinations, product
from math import prod

from check_support_exclusive import determinant
from vamos_two_caps import mask


def det(rows):
    return determinant(rows) if rows else 1


def principal(matrix, sites):
    return [[matrix[i][j] for j in sites] for i in sites]


def row_sums(matrix):
    n = len(matrix)
    return [sum((-1)**(i+j)*det([[matrix[a][b] for b in range(n) if b != i]
                                 for a in range(n) if a != j]) for j in range(n))
            for i in range(n)]


def positive_index(matrix):
    """Descartes sign changes are exact for the real-rooted characteristic polynomial."""
    signs = []
    for k in range(len(matrix)+1):
        coefficient = (-1)**k*sum(det(principal(matrix, sub))
                                  for sub in combinations(range(len(matrix)), k))
        if coefficient:
            signs.append(coefficient > 0)
    return sum(a != b for a, b in zip(signs, signs[1:]))


def main():
    nonbases = {mask(int(d)-1 for d in s) for s in ("1234", "1256", "1278", "3456", "5678")}
    bases = [mask(s) for s in combinations(range(8), 4) if mask(s) not in nonbases]
    hands = [mask(s) for s in ((0, 2, 8, 11), (1, 4, 9, 13), (3, 6, 10, 14))]
    visible = (5, 7, 12, 15)
    accepted = []
    for first, second in product(bases, repeat=2):
        holes = first | (second << 8)
        extra = tuple((holes & group).bit_count()-2 for group in hands)
        if min(extra) >= 0:
            weight = prod(i % 3 + 1 for i in range(16) if holes & (1 << i))
            accepted.append((holes, extra, weight))
    assert len(accepted) == 1043
    field_coefficients = 0
    positive_coefficients = 0
    for x, y in combinations(visible, 2):
        cells = [[] for _ in range(4)]
        probes = mask((x, y))
        for holes, _, _ in accepted:
            cells[((holes >> x) & 1) + 2*((holes >> y) & 1)].append(holes & ~probes)
        difference = Counter()
        for sign, first, second in [(1, 1, 2), (-1, 0, 3)]:
            for a, b in product(cells[first], cells[second]):
                difference[a | b, a & b] += sign
        assert min(difference.values()) >= 0
        assert max(difference.values()) > 0
        field_coefficients += len(difference)
        positive_coefficients += sum(v > 0 for v in difference.values())
    print(f"All site fields: {field_coefficients} monomials checked, "
          f"{positive_coefficients} strictly positive coefficients.")
    indices = []
    counts = Counter()
    for x, y in combinations(visible, 2):
        neutral = [i for i in visible if i not in (x,y)]
        cells = [Counter() for _ in range(4)]
        for holes, extra, weight in accepted:
            powers = extra + tuple((holes >> i) & 1 for i in neutral)
            cells[((holes >> x) & 1) + 2*((holes >> y) & 1)][powers] += weight
        a, b, c, d = cells
        unit = [tuple(int(i==j) for j in range(5)) for i in range(5)]
        K = [[b[u]*c[v]+b[v]*c[u]-(1+int(i==j))*d[(0,)*5]*a[tuple(l+r for l,r in zip(u,v))]
              for j,v in enumerate(unit)] for i,u in enumerate(unit)]
        tangent = [[K[i][j]-K[0][j]-K[i][0]+K[0][0] for j in range(1,5)] for i in range(1,5)]
        indices.append(positive_index(tangent))
        for size in range(1,6):
            for sub in combinations(range(5),size):
                face = principal(K,sub)
                sign = det(face)
                assert sign >= 0 or min(row_sums(face)) <= 0, (x,y,sub)
                counts["faces"] += 1
                counts["negative determinants"] += sign < 0
    print(f"Six probe pairs, tangent positive indices {indices}, {dict(counts)}; all fields pass.")


if __name__ == "__main__":
    main()
