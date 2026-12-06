"""Enumerate adaptive preparation histories with rational four-state kernels."""
from fractions import Fraction as Q
from itertools import product

states = tuple(product(range(2),repeat=2))
uniform = (Q(1,4),)*4


def kernel(c):
    reverse = []
    for x,y in states:
        v = (x+y-1)*c
        row = tuple((Q(3,4) if x==a else Q(1,4))*(Q(2,3) if y==b else Q(1,3))
                    + (v if a==b else -v) for a,b in states)
        assert min(row)>=0 and sum(row)==1
        reverse.append(row)
    result = tuple(zip(*reverse))
    assert all(sum(row)==1 for row in result)
    return result


def distance(p,q):
    return sum(abs(x-y) for x,y in zip(p,q))/2


def step(p,K):
    return tuple(sum(a*b for a,b in zip(p,col)) for col in zip(*K))


def link(seat,y):
    return tuple(Q(int(s[seat]==y),2) for s in states)


def check():
    kernels = kernel(Q(1,24)), kernel(Q(1,12))
    rho = max(distance(p,q) for K in kernels for p,q in product(K,repeat=2))
    assert rho<1 and min(min(row) for row in kernels[1])==0
    histories = 0
    for seat in range(2):
        stay = (Q(3,4),Q(2,3))[seat]
        for K in kernels:
            assert step(uniform,K)==uniform
            for y in range(2):
                predicted = step(link(seat,y),K)
                assert predicted == tuple((stay if s[seat]==y else 1-stay)/2 for s in states)
            assert any(a[seat]==b[seat] and
                       sum(K[i][j]-K[k][j] for j,s in enumerate(states) if s[seat])!=0
                       for (i,a),(k,b) in product(enumerate(states),repeat=2))
        for index,initial in enumerate(states):
            law = {(initial[seat],): tuple(Q(j==index) for j in range(4))}
            for length in range(1,9):
                nxt = {}
                for word,p in law.items():
                    K = kernels[(sum(word)+len(word)+word[0])%2]
                    post = step(p,K)
                    for y in range(2):
                        weighted = tuple(v if s[seat]==y else Q(0) for v,s in zip(post,states))
                        if sum(weighted):
                            nxt[word+(y,)] = weighted
                law = nxt
                assert sum(sum(p) for p in law.values())==1
                marg = tuple(sum(sum(p) for w,p in law.items() if w[-1]==y) for y in range(2))
                # Simulate the old opponent word given only its endpoint symbol.
                actual, simulated = [], []
                conditional_error = Q(0)
                for w,p in law.items():
                    y,m = w[-1],sum(p)
                    baseline = tuple(m*x for x in link(seat,y))
                    conditional_error += distance(p,baseline)
                    actual.extend(p)
                    simulated.extend(x/(2*marg[y]) for x in baseline)
                assert sum(simulated)==1
                joint_error = distance(actual,simulated)
                assert joint_error <= conditional_error+distance(marg,(Q(1,2),)*2)
                # Pinsker after contraction with initial divergence log(2)<1.
                assert conditional_error**2 <= rho**length/2
                histories += len(law)
    return rho,histories


def check_obstruction():
    reverse = kernel(Q(1,12))
    actual = tuple(zip(*reverse))
    rho = max(distance(p,q) for p,q in product(actual,repeat=2))
    assert rho==Q(7,12)
    cases = 0
    for seat in range(2):
        prob = tuple(sum(p for s,p in zip(states,row) if s[seat]) for row in reverse)
        fibers = [[j for j,s in enumerate(states) if s[seat]==y] for y in range(2)]
        assert all(abs(prob[i]-prob[j])==Q(1,6) for i,j in fibers)
        success = sum(max(prob[i],prob[j])+max(1-prob[i],1-prob[j]) for i,j in fibers)/4
        assert success == Q(7,12)
        # Distributions of both buffers reduce to current hidden state plus
        # future own observations here: the previous bit depends only on X_0.
        distributions = [{(s[seat],): tuple(Q(k==j,4) for k in range(4))}
                         for j,s in enumerate(states)]
        for d in range(1,9):
            optimal = Q(0)
            for i,j in fibers:
                for word in distributions[i].keys()|distributions[j].keys():
                    left = sum(distributions[i].get(word,()))
                    right = sum(distributions[j].get(word,()))
                    optimal += min(left,right)*abs(prob[i]-prob[j])
            assert optimal >= Q(5,144)
            cases += 1
            for j,dist in enumerate(distributions):
                nxt = {}
                for word,row in dist.items():
                    pred = step(row,actual)
                    for y in range(2):
                        nxt[word+(y,)] = tuple(p if s[seat]==y else Q(0) for s,p in zip(states,pred))
                distributions[j] = nxt
    return cases


def minorization():
    kernels = kernel(Q(1,24)), kernel(Q(1,12))
    ratios = []
    for seat in range(2):
        stay = (Q(3,4), Q(2,3))[seat]
        for K,J in product(kernels,repeat=2):
            for i,j in product(range(4),repeat=2):
                start, end = states[i][seat], states[j][seat]
                for middle in range(2):
                    q1 = stay if start==middle else 1-stay
                    q2 = stay if middle==end else 1-stay
                    mass = sum(K[i][h]*J[h][j] for h,x in enumerate(states) if x[seat]==middle)
                    # Uniform conditional rows put 1/2 on the starting state.
                    ratios.append(2*mass/(q1*q2))
    assert min(ratios)>0 and min(ratios)<=1
    return min(ratios),len(ratios)


if __name__ == "__main__":
    rho,histories=check()
    alpha,entries=minorization()
    print(f"Two-step minorization {alpha} over {entries} conditional entries.")
    print(f"Maximum row distance {rho}. Checked {histories} adaptive observation histories and {check_obstruction()} optimal buffer errors.")
