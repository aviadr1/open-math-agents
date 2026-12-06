"""Exact discounted matrices, waiting biases and residuals for switching networks."""
from fractions import Fraction as Q
from itertools import product


def dot(x, y):
    return sum(a*b for a, b in zip(x, y))


def mixed(entries):
    a, b, c, d = entries
    assert (max(a,d) < min(b,c)) or (max(b,c) < min(a,d))
    return (a*d-b*c)/(a-b-c+d)


def two_state():
    for m in range(2, 102):
        t = Q(1,m)
        discount = 1-t*t
        low, high = (1-t)/(2-t), 1/(2-t)
        assert mixed([discount*low, discount*high, discount*high, 0]) == low
        assert mixed([t*t+discount*high, t*t+discount*low, t*t+discount*low, 1]) == high
        assert abs(low-Q(1,2))/t == 1/(4-2*t)


def network():
    R = [(Q(2,3),Q(1,3),0), (0,Q(1,2),Q(1,2)), (1,0,0)]
    h = (0,2,Q(2,3))
    pi = (Q(1,2),Q(1,3),Q(1,6))
    assert tuple(dot(pi, col) for col in zip(*R)) == pi
    assert tuple(dot(row,h)-h[i] for i,row in enumerate(R)) == (Q(2,3),Q(-2,3),Q(-2,3))
    L = Q(1,3)
    g, d = (0,1,1), (-1,1,1)
    bits = tuple(product(range(2),repeat=2))
    points = tuple(product(range(2),repeat=2))
    rho = Q(2,3)
    # The waiting permutation has order four and has a centered reward on its orbit.
    def perm(x,y): return y,1-x
    H = {}
    for i, state in product(range(3), bits):
        x,y = state
        bias = 0
        for k in range(4):
            bias += rho**k * ((-1)**x if i==0 else 0)
            x,y = perm(x,y)
        H[i,state] = bias/(1-rho**4)
    lower, upper = {}, {}
    for i,(a,b) in product(range(3),points):
        corrected = []
        for x,y in bits:
            win = ((-1)**x if i==0 else 1) if a==b==0 else (-1)**(x+b*y+a+i)
            dest = perm(x^a,y^b)
            expected = 0
            for j in range(3):
                prob = (j==i) if a==b==0 else (R[i][j] if a!=b else 0)
                expected += prob * (rho*H[j,dest]+(1-rho)*sum(H[j,z] for z in bits)/4)
            corrected.append(win+expected-H[i,(x,y)])
        lower[i,a,b], upper[i,a,b] = min(corrected), max(corrected)
    assert all(lower[i,0,0] == upper[i,0,0] == g[i] for i in range(3))
    assert any(lower[k] < upper[k] for k in lower)
    num = 0
    for m in (32,64,100,128,256,512,1024,2048):
        t = Q(1,m)
        u = [L+t*x for x in h]
        for table,i in product((lower,upper),range(3)):
            cont = [u[i],dot(R[i],u),dot(R[i],u),d[i]]
            phi = mixed([t*t*table[i,a,b]+(1-t*t)*v for (a,b),v in zip(points,cont)])
            assert abs(phi-u[i]) <= 16*t**3
            num += 1
    return num


def unequal_rows():
    # A mismatch switches with probabilities 1/4 and 1 at the low state,
    # and surely at the high state. Waiting and absorbing rates are 0 and 1.
    h = (0, Q(2,3))
    L = Q(1,3)
    count = 0
    for i, p, q in [(0,Q(1,4),1), (1,1,1)]:
        a = p*(h[1-i]-h[i])
        b = q*(h[1-i]-h[i])
        assert a*b == (i-L)**2 and (a>0) == (i==0) and (b>0) == (i==0)
        for m in (32,64,128,256,512,1024,2048):
            t = Q(1,m)
            u = L+t*h[i]
            cont = [u, u+t*a, u+t*b, i]
            phi = mixed([t*t*r+(1-t*t)*v for r,v in zip([i,-1,1,0],cont)])
            assert abs(phi-u) <= 16*t**3
            count += 1
    return count


if __name__ == "__main__":
    two_state()
    print(f"Verified 200 exact fixed-point entries and {network()+unequal_rows()} common- and unequal-row Bellman residuals.")
