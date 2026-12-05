"""Exact moment certificates for two cap-two reports. Python standard library."""
from fractions import Fraction as Q
from itertools import product
from math import prod


def polynomial(roots, leading):
    coefficients = [leading]
    for root in roots:
        grown = [0] * (len(coefficients) + 1)
        for i, coefficient in enumerate(coefficients):
            grown[i] -= root * coefficient
            grown[i+1] += coefficient
        coefficients = grown
    return coefficients


def evaluate(coefficients, x):
    return sum(value * x**i for i, value in enumerate(coefficients))


def check():
    poles = [-5, -3, -1]
    nodes = [-4, -2, Q(14, 15)]
    a = polynomial(poles, Q(1))
    b = polynomial(nodes, Q(-15, 1000))
    assert sum(b[:3]) == 0
    assert all(evaluate(b, p) / prod(p-t for t in poles if t != p) > 0 for p in poles)
    weights = [prod(Q(1-t, v-t) for t in nodes if t != v) for v in nodes]
    for i in range(4):
        assert sum(w*v**i for w, v in zip(weights, nodes)) == int(i < 3)
    for eps in (Q(0), Q(1, 20000)):
        degrees = list(product(range(4), repeat=2))
        A = {(i, j): a[i]*a[j] - b[i]*b[j] + eps * (i == j == 0) for i, j in degrees}
        B = {(i, j): a[i]*b[j] + b[i]*a[j] for i, j in degrees}
        total = sum(v for (i, j), v in A.items() if i < 3 and j < 3)
        assert all(v > 0 for v in A.values()) and total > 0
        assert A[0, 0]*A[1, 1] != A[0, 1]*A[1, 0]
        if eps:
            # The complex minor in rows and columns 0,1 is eps*(a[1]+i*b[1])^2.
            imag_minor = A[0, 0]*B[1, 1] + B[0, 0]*A[1, 1] - 2*A[0, 1]*B[0, 1]
            assert imag_minor == 2*eps*a[1]*b[1] != 0
        atoms = []
        for (u, wu), (v, wv) in product(zip(nodes, weights), repeat=2):
            av = sum(c*u**i*v**j for (i, j), c in A.items())
            assert sum(c*u**i*v**j for (i, j), c in B.items()) == 0
            mass = av*wu*wv/total
            assert mass > 0
            atoms.append((u, v, av, mass))
        assert sum(mass for _, _, _, mass in atoms) == 1
        for i, j in degrees:
            assert sum(m*u**i*v**j/av for u, v, av, m in atoms) == Q(i < 3 and j < 3)/total
        print(f'perturbation {eps}: {len(atoms)} positive atoms, {len(degrees)} exact moments')


def convolution(left, right):
    result = [Q(0)] * (len(left) + len(right) - 1)
    for i, a in enumerate(left):
        for j, b in enumerate(right):
            result[i+j] += a*b
    return result


def negative_control():
    a, b, d = [3, 4, 1], [2, -3, -2], [Q(1, 4), -1, 0]
    gap = [v-w for v, w in zip(convolution(b, b), convolution(a, d))]
    for chart in (gap, gap[::-1]):
        subdivisions = 1024
        bound = sum(i*abs(c) for i, c in enumerate(chart))
        values = [evaluate(chart, Q(2*j, subdivisions)-1) for j in range(subdivisions+1)]
        assert min(values) > bound/subdivisions
    linear = [v+5*w for v, w in zip(b, a)]
    quadratic = [v+10*w+25*t for v, w, t in zip(d, b, a)]
    assert min(a+linear+quadratic) > 0
    report = lambda f: f[0] + f[2]
    assert report(a)*report(quadratic)-report(linear)**2 == 1
    assert Q(1, 5)*evaluate(a, -2)/report(a) == Q(-1, 20)
    print('noninterval control: both real charts positive, reported reversal gap 1')


if __name__ == '__main__':
    check()
    negative_control()
