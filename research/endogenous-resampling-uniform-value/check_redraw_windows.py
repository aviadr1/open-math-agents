"""Finite-window prediction bounds and exact security intervals on small stochastic arenas."""
from fractions import Fraction as F
from itertools import product

from fresh_test_arena import class_value, controller_values, uniform_values


def advance(p, matrix):
    return tuple(sum(q*row[j] for q, row in zip(p, matrix)) for j in range(len(p)))


def bounds(ordinary_edges, boundary=None):
    """Edges are (renewal prior, letter matrices, old-state test score).

    A known preceding boundary supplies its hidden-state prior. With no known
    boundary, inner words must renew and outer words may start at any state.
    The input suffix ends on a test-capable ordinary edge.
    """
    size = len(ordinary_edges[-1][2])
    if boundary is None:
        inner = set()
        outer = {tuple(F(i == j) for j in range(size)) for i in range(size)}
    else:
        inner = outer = {tuple(boundary)}

    def propagate(priors, edge):
        reset, matrices, _ = edge
        return {tuple(reset)} | {advance(p, matrix) for p in priors for matrix in matrices}

    for edge in ordinary_edges[:-1]:
        inner, outer = propagate(inner, edge), propagate(outer, edge)
    g = ordinary_edges[-1][2]

    def best(priors):
        return max((sum(q*w for q, w in zip(p, g)) for p in priors), default=F(0))
    return best(inner), best(outer)


def check_windows():
    # A letter halves TV distance; starting from pure rejection, n letters give 1-2^(-n).
    renew, g = (F(1), F(0)), (F(0), F(1))
    mat = ((F(1,2), F(1,2)), (F(0), F(1)))
    edge = (renew, [mat], g)
    for k in range(2, 13):
        inner, outer = bounds([edge]*k)
        assert (inner, outer) == (1-F(1, 2**(k-2)), F(1))
        assert bounds([edge]*k, renew) == (1-F(1, 2**(k-1)),)*2
        # The unknown suffix has a self-loop; other start phases are transient.
        upper = uniform_values([inner], ["max"], [[[1]]])[0]
        lower = uniform_values([outer], ["max"], [[[1]]])[0]
        assert lower == -F(1,3) <= upper <= lower+F(1,2**(k-2))
    print("K=12 interval:", lower, upper)

    # A public fair coin chooses an identity letter or a complete refresh on each edge.
    # No public edge is marked. Ambiguity requires identity on every edge preceding the test, including the first.
    identity = ((F(1), F(0)), (F(0), F(1)))
    forget = (renew, renew)
    choices = [(renew, [m], g) for m in (identity, forget)]
    for k in range(2, 9):
        gaps = [bounds(word)[1]-bounds(word)[0] for word in product(choices, repeat=k)]
        assert set(gaps) <= {F(0), F(1)}
        assert sum(gaps)/len(gaps) == F(1, 2**(k-1))
    print("Random edge, K=8: worst gap 1, ambiguous occupation 1/128, width bound 1/256.")


def check_cycles():
    # With all edges choosing a fresh bias, the root equation and optimal timing examples
    # do not require solving for hidden-state distributions.
    for mu in (F(1,8), F(1,4), F(1,2)):
        steady = class_value([mu], [F(1)])
        burst = class_value([0,2*mu], [F(1,2)]*2)
        assert burst-steady == mu*(4*mu-1)/((1+8*mu)*(1+2*mu))
        x = mu/3
        p = (mu-x)/(1-x)
        assert class_value([x,1], [1-p,p]) == -x
    # Two distinct recurrent classes vs. a single alternating recurrent class.
    half = F(1,2)
    assert controller_values([0,0,1], [[0,half,half],[0,1,0],[0,0,1]])[0] == -F(1,6)
    assert controller_values([0,1], [[0,1],[1,0]])[0] == -F(1,5)


if __name__ == "__main__":
    check_windows()
    check_cycles()
