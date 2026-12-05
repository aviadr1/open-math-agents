"""Check the critical posterior law and its pathwise lower bound with rational arithmetic."""
from fractions import Fraction as Q
from itertools import product

from check_private_stopping import ordinary

K = [[Q(v,4) for v in row] for row in [(2,0,0,2),(1,2,0,1),(1,0,2,1),(1,1,1,1)]]


def dilute(matrix, eta):
    return [[eta*v+(1-eta)*(i==3) for i,v in enumerate(row)] for row in matrix]


def step(path, matrix, player, bit):
    return [sum(path[x]*matrix[x][y] for x in range(4)) if (y>>player)&1==bit else 0
            for y in range(4)]


def solve(matrix, column):
    rows = [list(row)+[v] for row,v in zip(matrix,column)]
    for j in range(len(rows)):
        pivot = next(i for i in range(j,len(rows)) if rows[i][j])
        rows[j],rows[pivot] = rows[pivot],rows[j]
        rows[j] = [v/rows[j][j] for v in rows[j]]
        for i in range(len(rows)):
            if i != j:
                rows[i] = [v-rows[i][j]*w for v,w in zip(rows[i],rows[j])]
    return [row[-1] for row in rows]


def check_retry(mat, player, k, eta):
    rho = eta/2
    word = [1]+[0]*(k+1)
    system, duration, error = [], [], []
    for x in range(4):
        live = [Q(x==y) for y in range(4)]
        failed = [Q(0)]*4
        cost = Q(0)
        for bit in word:
            cost += sum(live)
            failed = [p+q for p,q in zip(failed,step(live,mat,player,1-bit))]
            live = step(live,mat,player,bit)
        assert sum(live)+sum(failed)==1
        system.append([Q(x==y)-failed[y] for y in range(4)])
        duration.append(cost)
        error.append(sum(live[1:]))
    times = solve(system,duration)
    errors = solve(system,error)
    pmin = eta/16*(1+Q(k,2))*rho**k
    cost_bound = 2+sum((1+Q(j,2))*rho**j for j in range(k))
    assert max(times)<=cost_bound/pmin and min(times)>=k+2
    assert 0<min(errors)<=max(errors)<=1/(1+Q(k,2))
    return len(times)


def run():
    words = prefixes = retries = 0
    for eta in [Q(1),Q(1,2),Q(1,16)]:
        rho = eta/2
        for base in [K]+[ordinary(mask) for mask in range(4)]:
            mat = dilute(base,eta)
            assert all(sum(row)==1 and row[3]>=1-7*eta/8 for row in mat)
            assert max(sum(abs(a-b) for a,b in zip(u,v))/2 for u,v in product(mat,repeat=2))==rho
        mat = dilute(K,eta)
        for player in range(2):
            retries += sum(check_retry(mat,player,k,eta) for k in range(1,9))
            for start in range(4):
                path = [Q(x==start) for x in range(4)]
                path = step(step(path,mat,player,1),mat,player,0)
                g,b = path[0],sum(path[1:])
                assert min(g,b)>=eta/16
                for k in range(12):
                    assert sum(path[1:])==b*rho**k
                    assert sum(path)==(g+b+k*b/2)*rho**k
                    prefixes += 1
                    path = step(path,mat,player,0)
            paths = [([0,0,0,1],0)]
            for _ in range(8):
                out = []
                for path,r in paths:
                    for bit in (0,1):
                        new = step(path,mat,player,bit)
                        run = 0 if bit else r+1
                        if bit:
                            assert new[3]*4>=sum(new) and new[0]==0
                        else:
                            assert sum(new[1:])*(5+Q(run-1,2))>=sum(new)>0
                        out.append((new,run))
                        words += 1
                paths = out
    print(f"Checked {prefixes} exact critical-word mass pairs, {words} private histories, and {retries} exact retry costs and errors.")


if __name__ == "__main__":
    run()
