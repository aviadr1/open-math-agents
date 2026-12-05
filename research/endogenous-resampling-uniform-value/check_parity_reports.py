"""Enumerate the controlled bit process and check its public filters exactly."""
from collections import defaultdict
from fractions import Fraction as Q


def enumerate_stage(prior, rho, rounds, report_parity):
    # The receiver changes its guess in response to past messages and guesses.
    law = {(m, m, (), 0): mass for m, mass in [(0,1-prior),(1,prior)]}
    for t in range(rounds):
        before, after = defaultdict(lambda: [0,0]), defaultdict(lambda: [0,0])
        next_law = defaultdict(int)
        for (m, x, history, correction), mass in law.items():
            before[history][x] += mass
            report = (m ^ x ^ correction) if report_parity else 0
            guess = 1 if not history else (history[-1][0] ^ history[-1][1])
            updated = history + ((report, guess),)
            after[updated][x] += mass
            for error, prob in [(0,(1+rho)/2),(1,(1-rho)/2)]:
                state = (m, x ^ report ^ guess ^ error, updated, correction ^ report ^ guess)
                next_law[state] += mass*prob
        yield before, after
        law = next_law


def main():
    p, q, rho = Q(1,5), Q(2,3), Q(3,5)
    rounds, comparisons = 8, 0
    lhs = enumerate_stage(p,rho,rounds,True)
    rhs = enumerate_stage(q,rho,rounds,True)
    for t, (left,right) in enumerate(zip(lhs,rhs)):
        for phase in range(2):
            assert left[phase].keys() == right[phase].keys()
            expected = abs(p-q) * (rho if phase == 0 and t else 1)
            for history, masses in left[phase].items():
                other = right[phase][history]
                assert sum(masses) == sum(other)
                assert abs(masses[1]-other[1])/sum(masses) == expected
                comparisons += 1
    for t, (before,_) in enumerate(enumerate_stage(p,rho,rounds,False)):
        best_success = sum(max(masses) for masses in before.values())
        assert best_success == Q(1,2) + rho**t * abs(p-Q(1,2))
    print(f"{comparisons} exact history/phase comparisons; {rounds} constant-report stage values")


if __name__ == "__main__":
    main()
