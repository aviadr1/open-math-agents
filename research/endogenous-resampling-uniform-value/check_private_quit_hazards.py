"""Private bias, stopping intensities, noisy-signal rows and finite-evaluation checks."""
from fractions import Fraction as Q
from itertools import product


def verify(p, positive):
    v = 1-2*p
    alpha = (2*p**2/((1-p)*(1-Q(8, 3)*p)) if positive
             else 2*(1-v)**2/((3*v-1)*(1+v)))
    low = alpha/4 if positive else 0
    hot_l = 1-low
    hot_r = [low, 1-alpha+low]
    cold_reward = -Q(1, 3) if positive else 0
    r_r = [cold_reward, 1]
    osc = (1-p)*(1-cold_reward)/(p+alpha*(1-p))
    bias = [-osc, 0]
    def expected(hot):
        return (1-hot)*bias[0]+hot*bias[1]
    def noisy_row(hot):
        return [(hot if flag else 1-hot)*(Q(3, 4) if report == flag else Q(1, 4))
                for flag, report in product(range(2), repeat=2)]
    rows = [noisy_row(t) for t in [hot_l, *hot_r]]
    assert all(min(row) >= 0 and sum(row) == 1 for row in rows)
    if positive:
        assert all(min(row) > 0 for row in rows)
    assert sum(abs(a-b) for a,b in zip(rows[1], rows[2]))/2 == 1-alpha
    assert rows[1][1]+rows[1][3] != rows[2][1]+rows[2][3]
    for flag in range(2):
        adv_l = 1+expected(hot_l)-bias[flag]-v
        adv_r = r_r[flag]+expected(hot_r[flag])-bias[flag]-v
        hazard = (adv_l-adv_r)/2
        assert hazard > 0 and p*adv_l+(1-p)*adv_r == 0
        for reward, hot, terminal in [(1, hot_l, -1), (r_r[flag], hot_r[flag], 1)]:
            assert reward-v+expected(hot)-bias[flag]+hazard*(terminal-v) == 0
            for weight, tail, following in [(Q(1, 5), Q(4, 5), Q(1, 8)), (Q(1, 9), Q(1, 9), Q(0))]:
                prob = weight*hazard/(tail+weight*hazard)
                wait = weight*reward+(tail-weight)*v+following*expected(hot)
                assert prob*tail*terminal+(1-prob)*wait >= tail*v+weight*bias[flag]


if __name__ == "__main__":
    for prob, full in product([Q(1, 14), Q(1, 200)], [False, True]):
        verify(prob, full)
    print("Both private bias identities, stopping probabilities and noisy kernels verified at 6/7 and 99/100, including full support.")
