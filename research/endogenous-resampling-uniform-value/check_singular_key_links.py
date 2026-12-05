"""Enumerate target posteriors with and without a disclosed starting key."""
from fractions import Fraction as Q
from itertools import product


def check():
    ell, eta, tell = Q(3,4), Q(1,2), Q(1,2)
    comparisons = 0
    for length in range(5):
        best = [Q(0), Q(0)]
        for word in product((0,1), repeat=length):  # zero is the singular link
            for known in (False,True):
                for messages in product((0,1), repeat=length):
                    posterior = [Q(1), Q(0)] if known else [Q(1,2)]*2
                    for a,y in zip(word, messages):
                        bias = ell if a else eta
                        posterior = [sum(p*(1+(-1)**(h^(a*old)^y)*bias)/2
                                         for old,p in enumerate(posterior)) for h in (0,1)]
                        assert sum(posterior) == 1
                    for y in (0,1):
                        cells = [sum(p*(1+(-1)**(h^x^y)*tell)/2
                                     for h,p in enumerate(posterior)) for x in (0,1)]
                        strength = abs(cells[0]-cells[1])
                        expected = tell * (ell**length if known else 0)
                        if 0 in word:
                            tail = word[::-1].index(0)
                            expected = tell*eta*ell**tail
                        assert strength == expected
                        best[known] = max(best[known],strength)
                        comparisons += 1
        assert best[0] == (tell*eta if length else 0)
        assert best[1] == tell*max(eta,ell**length)
    return comparisons


if __name__ == "__main__":
    print(f"Verified {check()} ordinary and disclosed target posteriors exactly.")
