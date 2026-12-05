"""Exact angle-independent hard-report certificate for an irreducible rank-six triple."""
from fractions import Fraction as Q
from itertools import combinations

from check_support_exclusive import determinant


def product(a,b):
    return [[sum(x*y for x,y in zip(row,col)) for col in zip(*b)] for row in a]


def gram_projector(frame):
    gram = product(list(zip(*frame)),frame)
    volume = determinant(gram)
    cofactor = [[(-1)**(i+j)*determinant([[gram[r][c] for c in range(3) if c != i]
                                        for r in range(3) if r != j]) for j in range(3)]
                for i in range(3)]
    inverse = [[Q(x,volume) for x in row] for row in cofactor]
    projection = product(product(frame,inverse),list(zip(*frame)))
    assert product(projection,frame) == frame
    return volume, projection


def verify():
    eye = [[int(i == j) for j in range(3)] for i in range(3)]
    zero = [[0]*3 for _ in range(3)]
    diag = [[(200+i)*eye[i][j] for j in range(3)] for i in range(3)]
    cyclic = [[-200*eye[i][j]+int(j == (i+1)%3) for j in range(3)] for i in range(3)]
    base = [[100*x for x in row] for row in eye]
    frames = [base+zero, base+diag, base+cyclic]
    volumes, projections = zip(*(gram_projector(frame) for frame in frames))
    weights = [Q(6,625), Q(1,125), Q(1,125)]
    assert all(w < Q(1,27) for w in weights)
    total = sum(weights)
    collisions = []
    for i,j in combinations(range(3),2):
        numerator = determinant([a+b for a,b in zip(frames[i],frames[j])])**2
        collisions.append(weights[i]*weights[j]*numerator/(volumes[i]*volumes[j]))
    assert min(collisions) > 0
    g = sum(collisions)
    defect = [[sum(w*m[i][j] for w,m in zip(weights,projections))-total*int(i==j)/2
               for j in range(6)] for i in range(6)]
    eps = max(sum(map(abs,row)) for row in defect)
    lower = total**2/4-g-2*abs(total/2-g)*eps-eps**2
    assert lower > Q(1, 100000)
    assert all(cyclic[(i-1)%3][i] for i in range(3))
    print("Three transverse irreducible spans; uniform normalized wedge margin exceeds 1/100000.")


if __name__ == "__main__":
    verify()
