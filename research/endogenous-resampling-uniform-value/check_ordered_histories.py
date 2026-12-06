"""Enumerate both players' public choices in the mixed-owner suffix game."""
from fractions import Fraction as F
from itertools import product

from fresh_test_arena import class_value, uniform_values
from check_unilateral_histories import strength


def expected_magnitude(p_bad, p_good, k):
    mass = p_bad/(p_bad+1-p_good)
    weights = [1-mass] + [mass*(1-p_good)*p_good**(j-1) for j in range(1,k)]
    weights.append(mass*p_good**(k-1))
    return -class_value([strength(j) for j in range(k+1)],weights)


def main():
    states = list(product((0,1), repeat=3))
    owners = ["min" if c else "max" for _,_,c in states]
    menus = []
    for _, b, c in states:
        options = [F(1,4), F(1,2) if c else F(3,4)]
        menus.append([[(p if z else 1-p) if (x,y)==(b,c) else F(0)
                       for x,y,z in states] for p in options])
    biases = [strength(a) for a,_,_ in states]
    assert set(uniform_values(biases,owners,menus)) == {-F(1,10)}
    for k in range(1,31):
        base = expected_magnitude(F(1,4),F(1,2),k)
        assert expected_magnitude(F(3,4),F(1,2),k) > base
        assert expected_magnitude(F(1,4),F(1,4),k) < base
        partial = sum(F(1,2**j-1) for j in range(1,k+1))
        tail_bound = F(1,2**k)/(1-F(1,2**(k+1)))
        # The missing Lambert tail and capping J give two independent brackets.
        low = 1/(6+2*(partial+tail_bound))
        high = 1/(6+2*partial)
        capped_error = F(1, 2**k*(2**k-1))
        assert base <= high and low <= base+capped_error
    # Optional waits and repeated stochastic exits in two successive regions.
    h = F(1,2)
    regional = uniform_values([F(2,5),F(1,3),1,0], ["max","min","min","max"],
        [[[1,0,0,0],[h,h,0,0],[h,0,h/2,h/2]],
         [[0,1,0,0],[0,h,h/4,3*h/4],[0,h,3*h/4,h/4]], [[0,0,1,0]], [[0,0,0,1]]])
    assert regional == [-F(1,6),-F(1,4),-F(1,3),0]
    print("Optional-exit regional values:", list(map(str,regional)))
    print("All 256 K=3 policy pairs and 30 rational run-length checks passed.")


if __name__ == "__main__":
    main()
