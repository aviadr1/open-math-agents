"""Exact iteration of the private chain and the sharp oscillation bound."""
from fractions import Fraction as Q


def oscillation(values):
    return max(values) - min(values)


def verify(kernel, reward, length, sharp):
    rho = max(sum(abs(a - b) for a, b in zip(row, other)) / 2
              for row in kernel for other in kernel)
    assert rho < 1 and all(sum(row) == 1 for row in kernel)
    values = reward
    totals = [Q(0)] * len(reward)
    for h in range(1, length + 1):
        totals = [t + v for t, v in zip(totals, values)]
        width = oscillation(totals) / h
        bound = oscillation(reward) * (1 - rho ** h) / (h * (1 - rho))
        assert width <= bound
        if sharp:
            assert width == bound
        values = [sum(p * v for p, v in zip(row, values)) for row in kernel]


if __name__ == "__main__":
    q = [Q(k, 10) for k in (1, 2, 3, 4)]
    reward = list(map(Q, (-3, -1, 0, 5)))
    for rho in (Q(0), Q(1, 7), Q(2, 3), Q(99, 100)):
        kernel = [[rho * (i == j) + (1 - rho) * v for j, v in enumerate(q)]
                  for i in range(len(q))]
        verify(kernel, reward, 32, sharp=True)
    kernel = [[Q(k, 10) for k in row] for row in
              ((2, 2, 3, 3), (3, 2, 4, 1), (2, 1, 5, 2), (4, 4, 1, 1))]
    verify(kernel, reward, 32, sharp=False)
    print("160 rational block widths checked, including 128 instances attaining the bound.")
