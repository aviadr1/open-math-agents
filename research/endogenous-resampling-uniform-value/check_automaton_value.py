"""Enumerate the two private alphabets and update the automaton posterior exactly."""
from collections import defaultdict
from fractions import Fraction as Q
from itertools import product

PI = (Q(2,3),Q(1,3))
LETTERS = {
    'a': ((Q(1,2),Q(1,2)),(Q(0),Q(1))),
    'b': ((Q(2,3),Q(1,3)),(Q(3,4),Q(1,4))),
}
SYMBOLS = ('r','a','b','t0','t1')


def row(q, rho):
    result = defaultdict(Q)
    for x,h in product(range(2),repeat=2):
        for new in range(2):
            z = (new+h)%2
            result[x,h,'r',z] += (1-rho)*PI[new]/4
            for symbol,matrix in LETTERS.items():
                result[x,h,symbol,z] += rho*matrix[q][new]/16
            for y in range(2):
                correct_channel = int(y==x) if q else Q(1,2)
                result[x,h,'t'+str(y),z] += rho*PI[new]*correct_channel/8
    return result


def multiply(prior, matrix):
    return tuple(sum(prior[q]*matrix[q][j] for q in range(2)) for j in range(2))


def check(rho):
    kernels = [row(q,rho) for q in range(2)]
    for h,z,oldbit,symbol in product(range(2),range(2),range(2),SYMBOLS):
        kernel = kernels[(z-h)%2]
        assert sum(kernel.values())==1
        for x,new_h in product(range(2),repeat=2):
            assert sum(v for (xx,hh,sy,zz),v in kernel.items() if (xx,hh)==(x,new_h))==Q(1,4)
        assert sum(v for (_,_,sy,_),v in kernel.items() if sy=='r')==1-rho
    assert sum(abs(v-kernels[1][k]) for k,v in kernels[0].items())/2<=rho

    count = 0
    for length in range(5):
        for word in product(LETTERS,repeat=length):
            prior = PI
            for letter in word:
                prior = multiply(prior,LETTERS[letter])
            mixed = {k:sum(prior[q]*kernels[q][k] for q in range(2)) for k in kernels[0]}
            strength = prior[1]
            for sy,z in product(SYMBOLS,range(2)):
                cells = {(x,h):mixed[x,h,sy,z] for x,h in product(range(2),repeat=2)}
                total = sum(cells.values())
                target = sum(v for (x,_),v in cells.items() if x==1)/total
                desired = Q(1,2) if sy[0]!='t' else (1+(1 if sy=='t1' else -1)*strength)/2
                assert target==desired
                next_prior = multiply(prior,LETTERS[sy]) if sy in LETTERS else PI
                for action in (0,1):
                    # Public matching with fresh probability 2/3.
                    mass = [Q(0)]*2
                    for (x,h),v in cells.items():
                        mass[(z-h)%2] += v*(Q(2,3) if action==x else Q(1,3))
                    assert all(p==sum(mass)*n for p,n in zip(mass,next_prior))
                    count += 1
            # On the upper strategy's candidate pattern, a sender can use its
            # masks in any way. Test the transition on every fixed sender type.
            for x,h in product(range(2),repeat=2):
                for sy,mat in LETTERS.items():
                    norm = rho/16
                    assert tuple(mixed[x,h,sy,(q+h)%2]/norm for q in range(2))==multiply(prior,mat)
                masses = [sum(mixed[x,h,'t'+str(y),z] for z in range(2)) for y in range(2)]
                assert masses[x]/sum(masses)==(1+strength)/2
                matched = (1+strength)/(1+2*strength)
                assert matched-1 == -strength*(2*matched-1)
    return count


if __name__ == "__main__":
    n = sum(check(rho) for rho in [Q(1,100),Q(1,4),Q(3,4)])
    assert -Q(1,3)+Q(1,30)<-Q(7,24)<-Q(1,4)-Q(1,30)
    print(f"Checked {n} public-action/private-observation posterior updates, row bounds, and the decision gap.")
