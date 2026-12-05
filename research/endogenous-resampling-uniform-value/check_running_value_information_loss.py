"""Exact calibration of two-state discount fixed points and limiting value gaps."""
from fractions import Fraction as Q
from itertools import product


def check_saddle(left, right, value):
    quit_probability = (left-right)/(2+left-right)
    left_probability = (1-right)/(2+left-right)
    assert 0 <= quit_probability <= 1 and 0 <= left_probability <= 1
    assert (1-quit_probability)*left-quit_probability == value
    assert (1-quit_probability)*right+quit_probability == value
    assert left_probability*left + (1-left_probability)*right == value
    assert 1-2*left_probability == value


def check():
    count = 0
    for cold, first in product([Q(3, 5), Q(4, 5), Q(6, 7)], [Q(1, 200), Q(1, 1000)]):
        t = 1-first
        gap = first*(3*cold-1)/(t*(1-cold))
        hot = cold+gap
        alpha = 2*first*(1-hot)/((1+hot)*t*gap)
        assert 0 < alpha <= 1 and cold < hot < 1
        left = first+t*hot
        check_saddle(left, t*cold, cold)
        check_saddle(left, first+t*((1-alpha)*hot+alpha*cold), hot)
        count += 1
    for target, alpha in [(Q(6, 7), Q(2, 143)), (Q(99, 100), Q(2, 39203))]:
        assert alpha*(3*target-1)*(1+target) == 2*(1-target)**2
    for r, i, j, fixed_bit in product([Q(0), Q(1, 3), Q(1)], range(2), range(2), range(2)):
        values = [r+(1-r)*(-1)**(own_bit+fixed_bit+i+j)/2 for own_bit in range(2)]
        assert sum(values)/2 == r and min(values) >= -1 and max(values) <= 1
    print(f"{2*count} exact discount-state saddles; limiting gaps 6/7 and 99/100; private reward equalizers verified.")


if __name__ == "__main__":
    check()
