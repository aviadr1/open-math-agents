"""Exact worst regression odds on a two-hole law; run with --help for input.

Finite values are returned as rationals or a root of a primitive quadratic.
The worst upward probability shift is (sqrt(R)-1)/(sqrt(R)+1), or 1 at infinity.
The algorithm enumerates faces, so it is intended for small rational tables.
"""
import argparse
import json
from fractions import Fraction as F
from itertools import combinations
from math import gcd, isqrt, lcm
from pathlib import Path

from check_spare_hole_faces import det, principal, row_sums


def faces(n):
    for size in range(1, n+1):
        yield from combinations(range(n), size)


def pair_pencils(empty, single, pairs):
    n = len(single)
    if len(pairs) != n or any(len(row) != n for row in pairs):
        raise ValueError("the pair matrix must be square with one row per singleton")
    values = list(map(F, [empty, *single, *(x for row in pairs for x in row)]))
    if min(values) < 0 or not any(values):
        raise ValueError("expected nonnegative masses of positive total mass")
    scale = lcm(*(x.denominator for x in values))
    a, *entries = [int(x*scale) for x in values]
    b = entries[:n]
    d = [entries[n+i*n:n+(i+1)*n] for i in range(n)]
    if any(d[i][i] for i in range(n)) or any(d[i][j] != d[j][i] for i,j in combinations(range(n),2)):
        raise ValueError("pair masses must be symmetric with zero diagonal")
    for i, j in combinations(range(n), 2):
        if not d[i][j]:
            continue
        outside = [k for k in range(n) if k not in (i,j)]
        num = [[2*a, *(b[k] for k in outside)]]
        num.extend([b[k], *(d[k][l] for l in outside)] for k in outside)
        yield ([b[i], *(d[i][k] for k in outside)], [b[j], *(d[j][k] for k in outside)],
               [[d[i][j]*x for x in row] for row in num])


def denominator(left, right, eps):
    return [[(a+eps)*(b+eps)+(c+eps)*(d+eps) for b, d in zip(right,left)]
            for a,c in zip(left,right)]


def difference(den, num, r):
    return [[r.numerator*x-r.denominator*y for x,y in zip(row, ns)] for row,ns in zip(den,num)]


def eps_interpolation():
    # Lagrange basis at 0,...,4. Only two denominator columns can contribute
    # to the determinant and their entries have epsilon degree at most two.
    basis = []
    for i in range(5):
        poly = [F(1)]
        for j in range(5):
            if i != j:
                poly = [(x-j*y)/(i-j) for x,y in zip([0,*poly],[*poly,0])]
        basis.append(poly)
    return basis


def limiting_polynomial(left, right, num, basis):
    values = []
    constant = det([[-x for x in row] for row in num])
    for eps in range(5):
        den = denominator(left, right, eps)
        pos = det(difference(den, num, 1))
        neg = det(difference(den, num, -1))
        values.append([constant, F(pos-neg,2), F(pos+neg,2)-constant])
    for degree in range(5):
        coeff = [sum(b[degree]*row[k] for b,row in zip(basis,values)) for k in range(3)]
        if any(coeff):
            return coeff
    return [0,0,0]


def roots(coeff):
    c,b,a = coeff
    if not a:
        return [F(-c,b)] if b else []
    scale = lcm(*(v.denominator for v in coeff))
    a,b,c = (int(v*scale) for v in (a,b,c))
    factor = gcd(a,b,c) * (1 if a > 0 else -1)
    a,b,c = a//factor,b//factor,c//factor
    disc = b*b-4*a*c
    if disc < 0:
        return []
    s = isqrt(disc)
    if s*s == disc:
        return [F(-b+sign*s,2*a) for sign in (-1,1)]
    return [(a,b,c,sign) for sign in (-1,1)]


def interval(root, scale):
    if isinstance(root, F):
        return root,root
    a,b,c,sign = root
    lo = F(isqrt((b*b-4*a*c)*scale*scale),scale)
    hi = lo + F(1,scale)
    ends = [(-b+sign*q)/(2*a) for q in (lo,hi)]
    return min(ends),max(ends)


def worst_odds(empty, single, pairs):
    pencils = list(pair_pencils(empty,single,pairs))
    candidates = {F(1)}
    forms = []
    basis = eps_interpolation()
    for left,right,num in pencils:
        den = denominator(left,right,0)
        for indices in faces(len(left)):
            sub = principal(num,indices)
            coeff = limiting_polynomial([left[k] for k in indices], [right[k] for k in indices], sub, basis)
            candidates.update(roots(coeff))
            forms.append((principal(den,indices),sub))
    # Distinct irrational roots are canonicalized by their primitive polynomial
    # and sign. Separate every candidate using exact rational dyadic intervals.
    scale = 2
    while True:
        ordered = sorted(((interval(root,scale), root) for root in candidates), key=lambda t:t[0])
        if all(a[0][1] < b[0][0] for a,b in zip(ordered, ordered[1:])):
            break
        scale *= scale
    for idx, ((low,high), root) in enumerate(ordered):
        if high < 1:
            continue
        sample = (high+ordered[idx+1][0][0])/2 if idx+1 < len(ordered) else high+1
        # The true finite answer is on the candidate list. A rational sample
        # immediately above each root avoids arithmetic in quadratic fields.
        for den,num in forms:
            matrix = difference(den,num,sample)
            if det(matrix) < 0 and min(row_sums(matrix)) > 0:
                break
        else:
            return root
    return None


def examples():
    complete = [[int(i!=j) for j in range(4)] for i in range(4)]
    assert worst_odds(1,[1,1,1,3],complete) == F(9,8)
    assert worst_odds(2,[1,2,2,4],complete) == (1,-16,16,-1)
    assert worst_odds("3/4",[1,1,1,3],complete) == 1
    assert worst_odds(1,[0,0],[[0,1],[1,0]]) is None
    assert worst_odds(1,[0,0],[[0,0],[0,0]]) == 1
    # Duplicating the last site splits its field without changing the supremum.
    ids = [0,1,2,3,3]
    assert worst_odds(2,[1,2,2,4,4],[[complete[i][j] for j in ids] for i in ids]) == (1,-16,16,-1)
    print("Verified R = 1, 9/8, 8-4 sqrt(3), and infinity; verified a singular duplicate-site table.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("table", nargs="?", type=Path,
                        help="JSON with empty, single (list), pairs (symmetric matrix); use rational strings or integers")
    args = parser.parse_args()
    if args.table:
        root = worst_odds(**json.loads(args.table.read_text()))
        if root is None:
            print("infinity")
        elif isinstance(root,F):
            print(root)
        else:
            a,b,c,sign = root
            print(f"{'smaller' if sign < 0 else 'larger'} root of {a} R^2 + ({b}) R + ({c})")
    else:
        examples()
