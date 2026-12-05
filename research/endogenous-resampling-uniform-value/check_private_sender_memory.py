"""Exact checks for the hidden thinning controller, using a rational calibration."""
from fractions import Fraction as F
from itertools import product


def surviving(weights, steps):
    return [w*F(1,2**(k*steps)) for k,w in enumerate(weights,1)]


def short_match(x,j):
    return F(1) if j==0 else F(1,2)+x/(1-F(1,2**j))


def check_receiver_histories(L, K, steps):
    """Filter hidden heat and sender memory with post-test state disclosure.

    Non-test bits and all masked shares are independent fair/uniform signals
    for this sender. After a continued test the new heat is fresh and the
    controller state is disclosed, even conditional on agreement of the bits.
    """
    x = F(1,8)
    size = L+K+1
    point = [tuple(F(i == j) for j in range(size)) for i in range(size)]
    entry = (F(0),)*L + tuple(F(1,2**(k*L)) for k in range(1,K+1))
    entry += (1-sum(entry),)
    good = []
    matches = []
    for i in range(size):
        if i < L:
            good.append(point[i+1] if i+1 < L else entry)
            matches.append(short_match(x,i))
        else:
            active = i < size-1
            keep = F(1,2**(i-L+1)) if active else F(0)
            good.append(tuple(keep*a+(1-keep)*b for a,b in zip(point[i],point[-1])))
            matches.append(F(1,2)+x*(1+int(active)))
    # On a perpetual path just after the previous announcement: posterior hot
    # probability, posterior sender law, and the source awaiting counter update.
    histories = {(F(0),point[0],0)}
    checks = 0
    for _ in range(steps):
        new = set()
        for hot, law, lag in histories:
            nextlaw = (tuple(sum(w*row[i] for w,row in zip(law,good)) for i in range(size))
                       if lag else point[0])
            m = sum(w*match for w,match in zip(nextlaw,matches))
            for source in (0,1):
                # Incoming test uses old heat. The current report bit is fair.
                assert hot*(2*m-1) <= x
                checks += 1
                new.update((F(0),pt,source) for pt,w in zip(point,nextlaw) if w)
                # Reset and letter modes, with no memory disclosure.
                new.add((F(0),nextlaw,source))
                new.add(((hot+F(1,2))/2 if source else F(0),nextlaw,source))
        histories = new
    return checks


def main():
    x = F(1,8)
    for L,K in product(range(1,7),repeat=2):
        initial = [F(1,2**(k*L)) for k in range(1,K+1)]
        assert sum(initial) <= 1
        for j in range(L,L+11):
            m = F(1,2)+x*(1+sum(surviving(initial,j-L)))
            assert short_match(x,j)-m == x*F(1,2**((K+1)*j))/(1-F(1,2**j))
        for k,d in product(range(1,K+1),range(1,11)):
            # Disclose the exact label at the last completed test.
            m = F(1,2)+x*(1+F(1,2**(k*(d+1))))
            bias = (1-F(1,2**d))/2
            assert bias*(1-2*m) >= -x
        # The total deficit is bounded by the maximum conditional deficit
        # times the probability of entry into the tail.
        assert F(1,2**L)*x*F(1,2**((K+1)*L))/(1-F(1,2**L)) <= 2*x*F(1,2**((K+2)*L))
    checks = sum(check_receiver_histories(L,K,10) for L,K in ((1,1),(2,2),(3,2)))
    print(f"{checks} exact posterior test checks with disclosure.")
    print("36 controllers: exact entry weights, post-disclosure guess bounds and tail loss passed.")


if __name__ == "__main__":
    main()
