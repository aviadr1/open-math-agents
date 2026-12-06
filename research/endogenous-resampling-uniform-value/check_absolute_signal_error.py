"""Finite exact checks for the absolute error and the public dominance argument."""
from fractions import Fraction as F
from itertools import product


def minimax(lines):
    candidates = {F(0), F(1)}
    for a,b in lines:
        for c,d in lines:
            if a != c:
                cross = (d-b)/(a-c)
                if 0 < cross < 1:
                    candidates.add(cross)
    return max(min(a*m+b for a,b in lines) for m in candidates)


def live_step(delta, strength, n, previous, exit_pay):
    # The maximizer sees the bit and chooses a bit, matching with probability m.
    # A live guess pays -(1-match)/2 + (1-2*correct_guess)/2, with
    # continuation previous (unnormalized). Exit pays its public prize forever.
    # The minimizer observes a blank or a deciphered tell. Bit-flip symmetry
    # turns each maximizing prescription into one common matching probability.
    base = (F(1,2), previous-F(1,2))
    stop = [(F(0), n*prize) for prize in (exit_pay, F(1))]
    blank = [base] + stop
    tell = [(base[0]-sign*strength, base[1]+sign*strength/2) for sign in (-1,1)] + stop
    return minimax([((1-delta)*a+delta*c, (1-delta)*b+delta*d)
                    for (a,b),(c,d) in product(blank,tell)])


def check():
    steps = 0
    for delta, strength, prize in product([F(1,37), F(1,5), F(3,4)], [F(1,2), F(1)],
                                          [F(-1,5), F(-1,100), F(1,7)]):
        actual = reference = F(0)
        rho = delta*strength
        for n in range(1, 21):
            actual = live_step(delta,strength,n,actual,prize)
            reference = live_step(delta,F(0),n,reference,prize)
            # d=rho/2 to the averaged kernel; identity reward residual <=rho.
            assert abs(actual-reference)/n <= 4*rho
            steps += 1
    # Exercise row removal directly, including row offsets on the scale of
    # long continuations and perturbations of either sign in the current reward.
    matrices = 0
    for offsets in product((-20,-3,0,9),repeat=3):
        for shifts in product((-1,0,1),repeat=3):
            rows = [(F(b-s),F(b+s)) for b,s in zip(offsets,shifts)]
            best = max(map(max,rows))
            winner = next(row for row in rows if max(row)==best)
            kept = [row for row in rows if max(row)>=best-4]
            assert best-min(map(min,kept)) <= 6
            assert all(min(x-y for x,y in zip(winner,row)) >= 2 for row in rows if row not in kept)
            matrices += 1
    print(f"Checked {steps} finite game comparisons and {matrices} public dominance reductions.")


if __name__ == '__main__':
    check()
