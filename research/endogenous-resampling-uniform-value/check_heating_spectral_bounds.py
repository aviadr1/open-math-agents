"""Check the interpolation and zero-subspace bounds with rational arithmetic."""
from fractions import Fraction as Q
from heapq import heappop, heappush
from math import factorial, prod


def first_atoms(rates, weights, count):
    """Enumerate positive-degree nodes in descending order for independent rates."""
    zero = (0,) * len(rates)
    queue = [(-Q(1), zero)]
    seen = {zero}
    atoms = []
    while len(atoms) < count:
        negative_node, degrees = heappop(queue)
        node = -negative_node
        if degrees != zero:
            multiplicity = factorial(sum(degrees)) // prod(map(factorial, degrees))
            weight = multiplicity * prod(w**a for w, a in zip(weights, degrees))
            atoms.append((node, node * weight))
        for i, rate in enumerate(rates):
            child = list(degrees)
            child[i] += 1
            key = tuple(child)
            if key not in seen:
                seen.add(key)
                heappush(queue, (-node * rate, key))
    assert all(a[0] > b[0] for a, b in zip(atoms, atoms[1:]))
    return atoms


def cardinal_norm_squared(nodes, i):
    coeffs = [Q(1)]
    for j, t in enumerate(nodes):
        if j != i:
            left = [-t * c for c in coeffs] + [Q(0)]
            right = [Q(0)] + coeffs
            coeffs = [(u + v) / (nodes[i] - t) for u, v in zip(left, right)]
    return sum(c*c for c in coeffs)


def positive_definite(matrix):
    while matrix:
        pivot = matrix[0][0]
        if pivot <= 0:
            return False
        matrix = [[v - row[0]*b/pivot for v, b in zip(row[1:], matrix[0][1:])]
                  for row in matrix[1:]]
    return True


def check(rates, weights, h):
    def moment(j):
        r = sum(w*q**j for q, w in zip(rates, weights))
        return r / (1-r)

    atoms = first_atoms(rates, weights, h)
    nodes = [t for t, _ in atoms]
    lower = 1 / sum(cardinal_norm_squared(nodes, i)/v for i, (_, v) in enumerate(atoms))
    tail = moment(1) - sum(v for _, v in atoms[:-1])
    upper = tail * prod(nodes[:-1])**2 / (1-nodes[0]**2)
    if len(rates) == 1:
        q, = rates
        assert upper == q**(h*h) / ((1-q)*(1-q*q))

    def shifted(bound):
        return [[moment(i+j+1) - (bound if i == j else 0)
                 for j in range(h)] for i in range(h)]

    assert lower < upper
    assert positive_definite(shifted(lower))
    assert not positive_definite(shifted(upper))


if __name__ == "__main__":
    cases = [([q], [Q(1)]) for q in (Q(1, 3), Q(1, 2), Q(2, 3))]
    cases.append(([Q(1, 2), Q(1, 3)], [Q(1, 5), Q(4, 5)]))
    for rates, weights in cases:
        for h in range(1, 9):
            check(rates, weights, h)
    print("32 rational finite-section enclosures passed (orders 1 through 8)")
