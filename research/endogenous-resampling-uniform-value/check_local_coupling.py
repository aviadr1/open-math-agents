"""Check the joint kernel, two local projections, and drift in the correlated example."""
from collections import Counter
from fractions import Fraction
from itertools import product


bits = tuple(product(range(2), repeat=2))
types = tuple(product(bits, repeat=2))
innovations = [(flags, fresh, Fraction(weight,32))
               for flags,weight in zip(bits, (3,1,1,3)) for fresh in bits]


def step(old, flags, fresh, flip):
    return tuple((r, b if r else t[1] ^ flip) for t,r,b in zip(old,flags,fresh))


def local(simulated, observed_next, flip):
    flag, bit = observed_next
    return (flag, bit if flag else simulated[1] ^ flip)


def budget(x, y):
    return 2 * sum(a != b for a,b in zip(x,y))


def main():
    maximum_tv = 0
    cases = 0
    for a1,a2 in bits:
        flip = a1 ^ a2
        rows = {}
        for x in types:
            row = Counter()
            for flags,fresh,weight in innovations:
                row[step(x,flags,fresh,flip)] += weight
            assert sum(row.values()) == 1
            rows[x] = row
        for x,y in product(types, repeat=2):
            left, right = Counter(), Counter()
            drift = 0
            for flags,fresh,weight in innovations:
                xp = step(x,flags,fresh,flip)
                yp = step(y,flags,fresh,flip)
                left[xp,yp[0]] += weight
                right[yp,xp[1]] += weight
                drift += weight * budget(xp,yp)
            assert left == {(xp,local(y[0],xp[0],flip)): p for xp,p in rows[x].items()}
            assert right == {(yp,local(x[1],yp[1],flip)): p for yp,p in rows[y].items()}
            assert int(x != y) + drift <= budget(x,y)
            tv = sum(abs(rows[x][t]-rows[y][t]) for t in types)/2
            maximum_tv = max(maximum_tv, tv)
            cases += 1
    assert maximum_tv == Fraction(5,8)
    print(f"{cases} exact joint-input/action comparisons; maximum row distance {maximum_tv}")


if __name__ == "__main__":
    main()
