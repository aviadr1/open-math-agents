# A Lambert series as the uniform value of a rational private game

In the [three-state private automaton](UnilateralHistoryExample.md) let a $G$ letter leave cold unheated with probability $1/q$ instead of $1/2$, for an integer $q\ge2$. Set the public probability of the next $G$ vertex to $p=q^{-m}$, with integer $m\ge1$. The live public labels can be iid with this probability. Alternatively let the owner choose between two such probabilities. The extreme selected by the monotone coupling in the example gives the same formula for the optimizing $p$. All primitive probabilities are rational; the public and private alphabets can be fixed independently of $q,m$.

**Theorem.** From any starting vertex and hidden prior, the game's uniform value is the irrational number
$$ -\frac{p}{2+2(1-p)\left(L_q-\sum_{k=1}^{m-1}\frac1{q^k-1}\right)},\qquad L_q=\sum_{j=1}^\infty\frac1{q^j-1}. $$
For $q=2,m=1$ the value is $-1/(4+2L_2)$, where $L_2$ is the Erdős–Borwein constant. No finite rational fresh-test public arena or finite rational deterministic mean-payoff game can have this same value. Thus exact reduction to either class fails already for one rational input, even though its finite-window answers give certified geometric approximations.

**Proof.** The attainable bias after $j$ uninterrupted $G$ letters is $(1-q^{-j})/2$, and the stationary run length has mass $(1-p)p^j$. The magnitude of the root is at most $p/[2(1+p)]\le1/6$, below every positive strength. All nonzero terms are therefore active and the reciprocal-strength denominator uses the series $\sum_{j\ge1}p^j/(1-q^{-j})$. For $t=q^{-j}$,
$$ \frac{t^m}{1-t}=\frac{t}{1-t}-\sum_{k=1}^{m-1} t^k. $$
Summing over $j$ and evaluating the geometric series gives the displayed formula. Erdős proved $L_q$ irrational for every integer $q\ge2$. The value is an invertible rational fractional-linear function of $L_q$, hence is irrational too. Finite rational fresh-test values are rational by the [recurrent-class calculation](StochasticFreshTestArena.md); finite rational deterministic mean-payoff values are cycle means under positional strategies. [Erdős, *On arithmetical properties of Lambert series*, pp. 63–66](https://combinatorica.hu/~p_erdos/1948-04.pdf)

For a rational approximation replace $J$ by $\min(J,k)$ for $k\ge1$. The value-magnitude error is at most $p^{k+2}/[2(q^k-1)]$ by the reciprocal-strength tail estimate. These special instances have an explicit rate despite the general computational obstruction.

[Exact word and interval checks](check_unilateral_histories.py)

[Memory lower and upper bounds for sender security in the iid case](ExactSenderMemory.md)
