"""Exact rational transitions and security mixtures in two cyclic public regions."""
from fractions import Fraction as Q


def check():
    a, b, c = Q(1, 8), Q(1, 4), Q(1, 4)
    drift = [[0, 0, a, -a], [0, 0, b, -b],
             [-a, -b, 0, c], [a, b, -c, 0]]
    own_rates = []
    for value in (Q(1, 4), Q(-1, 4)):
        other = -value
        realized = []
        for i in range(4):
            row = []
            for j in range(4):
                if i < 2 and j < 2:
                    expected = value
                else:
                    mean = (value+drift[i][j]-other/4) / Q(3, 4)
                    positive, negative = 3*(1+mean)/8, 3*(1-mean)/8
                    assert min(positive, negative) >= 0 and positive+negative == Q(3, 4)
                    expected = other/4+positive-negative
                row.append(expected-value)
            realized.append(row)
        assert realized == drift
        for i, scale in enumerate((a, b)):
            p = [Q(0)]*4
            p[i], p[2], p[3] = [v/(c+2*scale) for v in (c, scale, scale)]
            assert sum(p) == 1
            assert all(sum(p[k]*realized[k][j] for k in range(4)) == 0 for j in range(4))
            assert all(sum(realized[j][k]*p[k] for k in range(4)) == 0 for j in range(4))
            assert all(realized[2][j]+realized[3][j] == 0 for j in range(2))
            own_rates.append(sum(p[2:]))
    assert set(own_rates) == {Q(1, 2), Q(2, 3)}
    assert 1/(Q(3, 4)*min(own_rates)) == Q(8, 3)
    print("Both rational transition tables verified; exact exit rates 1/2 and 2/3, live-time bound 8/3.")


if __name__ == "__main__":
    check()
