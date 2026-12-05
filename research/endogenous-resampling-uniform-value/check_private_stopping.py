"""Check private stopping error, robust word recursion and row contraction exactly."""
from fractions import Fraction as Q
from itertools import product


WAIT = [[Q(v,4) for v in row] for row in [(2,0,0,2),(0,1,0,3),(0,0,1,3),(1,1,1,1)]]


def ordinary(mask):
    return [[Q(1,8)+Q(y==(((x>>1)|((x&1)<<1))^mask),2) for y in range(4)] for x in range(4)]


def backward(player, word, terminal, rows, choose):
    value = terminal
    for bit in reversed(word):
        value = [choose(sum(row[x][y]*value[y] for y in range(4) if (y>>player)&1==bit)
                        for row in rows) for x in range(4)]
    return value


def run():
    for kernel in [WAIT]+[ordinary(mask) for mask in range(4)]:
        assert all(sum(row)==1 and row[3]>=Q(1,8) for row in kernel)
        assert max(sum(abs(a-b) for a,b in zip(u,v))/2 for u,v in product(kernel,repeat=2))==Q(1,2)
    checks = 0
    for player,k in product(range(2), range(1,15)):
        word = [1]+[0]*k
        delta = Q(1,1+2**(k-1))
        lo = backward(player,word,[1]*4,[WAIT],min)
        hi = backward(player,word,[int(x!=0)-delta for x in range(4)],[WAIT],max)
        for start in range(4):
            path = [Q(x==start) for x in range(4)]
            for bit in word:
                path = [sum(path[x]*WAIT[x][y] for x in range(4)) if (y>>player)&1==bit else 0
                        for y in range(4)]
            assert sum(path) == lo[start] >= Q(1,16*2**(k-1))
            assert sum(path[1:]) == delta*sum(path) and hi[start]==0
            checks += 1
    # A fully informed adversary can select a different row law at each step.
    # Compare the recursion with exhaustive one-step choices on a short word.
    kernels = [WAIT,ordinary(0)]
    word = [1,0]
    terminal = [Q(-1,4)]+[Q(3,4)]*3
    for choose in (min,max):
        vals = backward(0,word,terminal,kernels,choose)
        for x in range(4):
            candidates = [sum(kernels[first][x][y]*kernels[second[y]][y][z]*terminal[z]
                              for y,z in product(range(4),repeat=2) if y&1 and not z&1)
                          for first in range(2) for second in product(range(2),repeat=4)]
            assert vals[x] == choose(candidates)
    print(f"Verified {checks} exact word probabilities and errors, both robust extrema, and all row bounds.")


if __name__ == "__main__":
    run()
