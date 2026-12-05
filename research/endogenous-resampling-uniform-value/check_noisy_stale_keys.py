"""Enumerate observed messages and compare Bayesian and path-product biases."""
from fractions import Fraction as Q
from itertools import product


def dot(x, y):
    return (x & y).bit_count() % 2


def swap(key):
    return (key >> 1) | ((key & 1) << 1)


def noise_distribution(biases):
    return [((1+(-1)**dot(1,x)*biases[0])/2)*((1+(-1)**dot(2,x)*biases[1])/2)
            for x in range(4)]


def verify(biases, tell):
    laws = [noise_distribution(pair) for pair in biases]
    edges = [[sum(m*(-1)**dot(u,x) for x,m in enumerate(law)) for law in laws]
             for u in range(4)]
    comparisons = 0
    for length in range(4):
        best = Q(0)
        for word in product(range(2), repeat=length):
            direction = 1
            predicted = tell
            for j in reversed(word):
                predicted *= abs(edges[direction][j])
                direction = swap(direction)
            for messages in product(range(4), repeat=length):
                posterior = [Q(1), Q(0), Q(0), Q(0)]  # old key 00 has been disclosed
                for j,y in zip(word, messages):
                    posterior = [sum(p*laws[j][y^h^swap(old)] for old,p in enumerate(posterior))
                                 for h in range(4)]
                assert sum(posterior) == 1
                for y in (0,1):
                    conditional = [sum(p*(1+(-1)**(x^y^dot(1,h))*tell)/2
                                       for h,p in enumerate(posterior)) for x in (0,1)]
                    observed_bias = abs(conditional[0]-conditional[1])
                    assert observed_bias == predicted
                    best = max(best, observed_bias)
                    comparisons += 1
        assert best == tell * max(biases[0][0],biases[1][0])**((length+1)//2) * max(biases[0][1],biases[1][1])**(length//2)
        m = (1+best)/(1+2*best)
        assert m-1 == best*(1-2*m)
    return comparisons


if __name__ == "__main__":
    n = verify([(Q(1),Q(0)),(Q(0),Q(1))],Q(1))
    n += verify([(Q(9,10),Q(1,4)),(Q(1,2),Q(4,5))],Q(2,3))
    print(f"Verified {n} exact ciphertext posteriors across the lossless and full-support examples.")
