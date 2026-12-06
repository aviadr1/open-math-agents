"""Exact thresholds for fair independent bits added to a capped count."""
from fractions import Fraction
from math import comb, factorial


def trim(p):
    while p and not p[-1]:
        p.pop()
    return p


def remainder(a, b):
    a = a[:]
    while len(a) >= len(b):
        shift = len(a) - len(b)
        coefficient = Fraction(a[-1], b[-1])
        for i, value in enumerate(b):
            a[i + shift] -= coefficient * value
        trim(a)
    return a


def distinct_real_count(p):
    chain = [p, [j * p[j] for j in range(1, len(p))]]
    while True:
        r = remainder(chain[-2], chain[-1])
        if not r:
            break
        chain.append([-v for v in r])
    def changes(at_minus):
        signs = [(q[-1] * (-1 if at_minus and len(q) % 2 == 0 else 1)) > 0 for q in chain]
        return sum(a != b for a, b in zip(signs, signs[1:]))
    return changes(True) - changes(False)


def all_real(p):
    # At a multiple root Sturm counts distinct roots. Check its
    # multiplicities by iterating on gcd(p,p') as well.
    while len(p) > 1:
        a, b = p, [j * p[j] for j in range(1, len(p))]
        while b:
            a, b = b, remainder(a, b)
        if distinct_real_count(p) != len(p) - len(a):
            return False
        p = a
    return True


def cap_polynomial(t, m):
    return [factorial(t) // factorial(j) * sum(comb(m, i) for i in range(min(m,t-j)+1))
            for j in range(t+1)]


def threshold(t):
    if all_real(cap_polynomial(t, 0)):
        return 0
    low, high = 0, 1
    while not all_real(cap_polynomial(t, high)):
        low, high = high, 2 * high
    while high - low > 1:
        mid = (low + high) // 2
        if all_real(cap_polynomial(t, mid)):
            high = mid
        else:
            low = mid
    assert not all_real(cap_polynomial(t, high-1))
    assert all_real(cap_polynomial(t, high))
    return high


if __name__ == "__main__":
    assert all_real([1, 2, 1]) and not all_real([1, 0, 1])
    print([(t, threshold(t)) for t in range(1, 13)])
