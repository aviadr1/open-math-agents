# A private stopping rule can require exponentially long preparation

Under the [private stopping theorem](PrivateStopping.md), almost sure access to increasingly accurate stopping times suffices for a uniform value. Here the **optimal** waiting cost for attaining point-target error $\delta$ can have the sharp order $\Theta_\rho(\delta\,\rho^{-2/\delta})$, even at any prescribed joint row contraction $0<\rho\le1/2$. This concerns preparing the target under private observation. The lower bound does not give a lower bound on convergence of the game's optimized payoffs.

## A spectral test for a repeated observation word

Suppose a fixed waiting action enforces the same transition against all opposing actions. For one player, concatenate a prefix and $k$ repetitions of a word. Form their substochastic matrices by multiplying the physical transition matrices restricted to the indicated new observations. On the states reachable at word boundaries let the repeated-word matrix, in good-target then bad-state order, have form
$$M=\begin{pmatrix}a&0\\ c&B\end{pmatrix},\qquad 0<a<1.$$
Suppose the prefix from each start gives an unnormalized row $(g,b)$ with $g>0$ and $b\mathbf1>0$. Assume $B$ is irreducible with spectral radius $\lambda>0$ and every entry of $c$ is strictly positive. Conditional on the concatenated word, the target error has the following orders, uniform over the finitely many starting states:

| Condition | Conditional probability of a bad endpoint |
| --- | --- |
| $\lambda<a$ | $\Theta((\lambda/a)^k)$ |
| $\lambda=a$ | $\Theta(1/k)$ |
| $\lambda>a$ | $\Theta(1)$ |

Indeed the bad mass is $bB^k\mathbf1$. The good mass is $a^k g+\sum_{j=0}^{k-1}a^{k-1-j}bB^j c$. The strictly positive right Perron vector bounds $\mathbf1$ and $c$ above and below by positive multiples of that vector. Consequently both $bB^j\mathbf1$ and $bB^j c$ have order $\lambda^j$, including for periodic $B$. The three rows follow by summing the geometric series. In the critical case the extra factor $k$ counts the possible times to move from bad to good during the word. Repeating disjoint attempts converts either vanishing-error row into private stopping times. The last row rules out vanishing error for this particular word sequence.

## A four-state game and its optimal preparation cost

Take the waiting, actions, observations and payoff convention of the [four-state example](PrivateStopping.md). Write $K$ for the following waiting kernel in state order $00,01,10,11$:
$$K=\begin{pmatrix}
1/2&0&0&1/2\\
1/4&1/2&0&1/4\\
1/4&0&1/2&1/4\\
1/4&1/4&1/4&1/4
\end{pmatrix}.$$
Whenever either player waits, use $(1-\eta)\delta_{11}+\eta K$ on every row, with $\eta=2\rho$. At an ordinary action pair replace $K$ here by the half-uniform, half-swapped kernel with the specified public flip. The public state is constant and each player observes only its own bit and the public actions. The maximum row distance at each action pair is exactly $\eta/2=\rho$. Every row at every action assigns $11$ probability at least $1-7\eta/8$. Thus deterministic-time point preparation fails uniformly at positive times.

Let $K_*(\delta)$ denote the infimum of worst-case expected stopping times of unilateral policies terminating almost surely with $\Pr(X_\tau\ne00)\le\delta$ against every opponent and from every start. Either seating gives the same bounds. For each fixed $\rho$,
$$K_*(\delta)=\Theta_\rho\!\left(\delta\,\rho^{-2/\delta}\right)\qquad(\delta\downarrow0).$$
In particular $\delta\log K_*(\delta)\to2\log(1/\rho)$.

**Upper bound.** Wait for an own-bit one, then a zero, then $k$ additional zeros, starting a new attempt on the next observation as soon as a symbol mismatches. Every attempt has length at most $k+2$. Use $g,b$ for the prefix masses at $00$ and at the off-diagonal state with an own zero. Both are at least $\eta/16$: the first step reaches $11$ with probability at least $1/4$, and each prefix endpoint then has probability $\eta/4$. The zero transition on the two states has $a=B=\rho$ and $c=\rho/2$. The bad mass is $b\rho^k$ and total mass $(g+b+kb/2)\rho^k$. Thus error upon accepting the first successful attempt is at most $1/(1+k/2)$. Each attempted word has success probability at least $p_k=(\eta/16)(1+k/2)\rho^k$. Its expected cost is at most
$$2+\sum_{j=0}^{k-1}(1+j/2)\rho^j\le C_\rho,$$
since reading the next symbol requires the prefix and all previous zeros to have matched. These are conditional bounds from every attempt's start. Sum the expected costs over attempts, whose start probabilities are at most $(1-p_k)^{j}$ for the $(j+1)$st attempt. The resulting total is at most $C_\rho/p_k$. Taking $k=\lceil2/\delta-2\rceil$ gives the upper bound including the factor $\delta$. The private stopping theorem gives a uniform value for every bounded reward and $|u_H(00)-c|=O_\rho(1/\log H)$ by choosing $k$ near $\log H/(2\log(1/\rho))$.

**Lower bound for all private stopping policies.** Start at $11$ and let the opponent always wait. The physical law is then the waiting chain under every action of the preparing player. Its own random seed and public actions provide no extra information given its own observed bits. At any observed own one the conditional probability of $11$ is at least $1/4$: before that observation every row assigns at least $1/4$ to $11$, and conditioning on an own one only increases its probability. This also holds at the initial known $11$.

At the first zero after such a one the relative unnormalized masses satisfy $g/b\le4$. Indeed the probability of going to $00$ from either own-one state is $\eta/4$, whereas only $11$ can enter the bad own-zero state, with probability $\eta/4$. After $r\ge1$ consecutive zeros, the conditional bad probability is therefore at least
$$\frac{1}{5+(r-1)/2}.$$
At a stop on an own one the error is one. The posterior formula also holds when stopped on a private rule, since its decision is measurable given its observations and its independent random seed. Let $R$ be the length of the current zero run when the player stops, setting it to zero at an own one. For an almost surely finite policy with finite expected cost the posterior error bound, also valid at $R=0$, and Jensen's inequality give
$$\delta\ge \mathbb E\frac{2}{9+R}\ge\frac{2}{9+\mathbb E R}.$$
Thus $\mathbb E R\ge2/\delta-9$. Infinite expected cost already satisfies the lower bound.

From any past, the probability of $l$ zeros in the next $l$ observations is at most $(1+(l-1)/2)\rho^{l-1}$. This follows from the same two-state matrix after the first zero, whose unnormalized masses sum to at most one. For every $t\ge1$, the event $\{\tau\ge t\}$ is known just before observation $t$. If $R\ge l$, such a string has started at some $t\le\tau$. Run the physical waiting chain past any stop for this bound. A union bound over $t$ gives
$$\Pr(R\ge l)\le\mathbb E\tau\,(1+(l-1)/2)\rho^{l-1}.$$
Consequently for any $m\ge1$,
$$\mathbb E R\le m+\mathbb E\tau\sum_{l>m}(1+(l-1)/2)\rho^{l-1}
\le m+C'_\rho\mathbb E\tau\,(m+1)\rho^m.$$
Take $m=\lfloor2/\delta-10\rfloor$ for sufficiently small $\delta$. Then $\mathbb E R-m\ge1$, so $\mathbb E\tau\ge c_\rho\rho^{-m}/(m+1)$. This establishes the matching lower bound for all observation-dependent policies, including randomized ones. The fixed opponent and starting state used in this argument are both allowed in the definition of worst-case cost.

Related synchronization questions treat concentration in a sequence of state distributions or the observer's uncertainty about the state after a given number of outputs. Here the player chooses its own observation-dependent stopping time and pays its expected duration against an adversary. [Doyen, stochastic synchronization objectives](https://arxiv.org/abs/2202.12767) · [Travers and Crutchfield, finite-state source synchronization](https://arxiv.org/abs/1011.1581)

[Exact checks for the critical example](check_critical_private_words.py)
