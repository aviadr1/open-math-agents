# A flow-balance formula for public switching games with private waiting rewards

Consider a finite set of live public states. Both players choose a bit at each live state $i$. The pair $00$ stays at $i$, either mismatch draws the next live state from the public row $R_i$, and $11$ goes to a public absorbing state with constant subsequent payoff $d_i$. All current rewards at the three moving profiles may depend arbitrarily on the joint private type. The waiting reward at $00$ may also depend on both types. The players keep their full observation histories. The stage in which a transition is chosen pays its live-state reward.

Assume $R$ is irreducible, with invariant probability $\pi$. At $00$ let $g_i$ be the stationary mean reward under the hidden row kernel for that state. The proposal's Dobrushin bound guarantees a unique stationary law and a bounded solution to the waiting Poisson equation. Off the waiting profile no mixing condition is needed for this result.

Partition the live states into nonempty low and high sets. Suppose there is an $L$ strictly above both $g_i,d_i$ at every low state and strictly below both at every high state that solves
$$
\sum_{i\text{ low}}\pi_i\sqrt{(L-g_i)(L-d_i)}
=
\sum_{i\text{ high}}\pi_i\sqrt{(g_i-L)(d_i-L)}.                 \tag{1}
$$
This interior root is unique by strict monotonicity on the specified interval. Existence under this hypothesis can be tested by evaluating the two sides at the endpoints of the interval. We make no assertion about roots at an endpoint.

**Theorem.** From every live state and every initial joint prior the game has uniform value $L$. Its normalized discounted value with patience $\gamma$ lies within $O(\sqrt{1-\gamma})$ of $L$, uniformly in those starting data. This rate is attained in a two-state example. The root depends on the hidden dynamics only through the stationary waiting rewards. Both the actual frequency of switching and the distribution of private types at a switch can depend on the complete private histories.

Ziliotto's oscillating hidden game in Section 3 sends the same quit action from a low phase to the opposite live phase or to absorption according to the unobserved state. This violates the proposal's restriction on the public transition if those destinations have their stated public labels. Section 4.2 also contains a public two-by-two switching matrix at one phase. The theorem here allows such matrices on a finite network with private, cross-dependent waiting payoffs. It addresses this particular attempt to transfer the counterexample. [Ziliotto, Sections 3 and 4](https://arxiv.org/abs/1305.4778) · [Research proposal](https://github.com/lefttosolve2/open-math-agents/pull/194760)

## Two public games bound arbitrary private strategies

Write $P$ for the physical transition on the public state and joint private type $x$. At each live state choose a bounded $H_i$ such that
$$ r(i,x,00)+(P H)(i,x,00)-H_i(x)=g_i.$$
Indeed with waiting kernel $K_i$ and reward vector $r_i$, use $H_i=\sum_{k\ge0}(K_i^k r_i-g_i)$. Dobrushin contraction bounds the oscillation of $K_i^k r_i$ by $\rho^k\operatorname{osc}r_i$ and its stationary mean equals $g_i$. Set $H=0$ at absorbing states. Only existence of these bounded biases is used.

Correct the running reward by $PH-H$. Its expected contribution telescopes for every pair of strategies, even when actions depend on both players' private histories through their interaction. The absolute normalized difference is at most $\operatorname{osc}(H)/n$ for $n$ stages and $(1-\gamma)\operatorname{osc}(H)$ for discounts. Monitoring throughout uses the original observations.

Make two finite public stochastic games with exactly the original public transitions. At each $(i,a)$ take the minimum or maximum over $x$ of the corrected reward. The two tables coincide at $00$, where they equal $g_i$, and coincide at absorption. Each public security strategy for the lower game's maximizer transfers to the private game up to the telescoping error. Conditional on the public history the opponent's action distribution is an admissible public response, independent of the security player's fresh behavioral coin. The public transition then has precisely the prescribed law. The upper game's minimizer has the reverse guarantee. Thus it suffices to establish the same limit for both public games. Their moving rewards can be any bounded constants.

## A public approximate value vector

Put $\lambda=1-\gamma$. At a low state set $k_i=\sqrt{(L-g_i)(L-d_i)}$ and at a high state set $k_i=-\sqrt{(g_i-L)(d_i-L)}$. Equation (1) says $\pi k=0$. Finite irreducibility implies that $(R-I)h=k$ has a real solution. Indeed the kernel of $I-R$ consists of constants by the maximum principle, so its range has codimension one and is the subspace orthogonal to $\pi$. At live states take the trial value $u_i=L+\sqrt\lambda\,h_i$ and at absorption use the specified absorbing payoff.

In the one-stage discounted matrix, write $A,B,C,D$ for the entries $00,01,10,11$. For either public reward table,
$$ A=u_i+\lambda(g_i-u_i),\quad
 B-A=\sqrt\lambda\,k_i+O(\lambda),\quad
 C-A=\sqrt\lambda\,k_i+O(\lambda),\quad
 A-B-C+D=d_i-L+O(\sqrt\lambda).$$
For small $\lambda$ at a low state both off-diagonals exceed both diagonals, and at a high state both are below both diagonals. The strict interior assumptions ensure these comparisons and a mixed saddle. Its value is
$$A-\frac{(B-A)(C-A)}{A-B-C+D}
=u_i+\lambda\left(g_i-L-\frac{k_i^2}{d_i-L}\right)+O(\lambda^{3/2})
=u_i+O(\lambda^{3/2}).$$
There are finitely many states and two fixed reward tables, so the error holds in sup norm. Their discounted Shapley operators have contraction factor $1-\lambda$, giving distance $O(\sqrt\lambda)$ from $u$ to their respective fixed points. Both public values therefore converge to $L$ at this rate. Finite public zero-sum stochastic games have uniform values. Their uniform security strategies in the two indicated directions, together with the vanishing potential error, give uniform security in the original game for all sufficiently long averages and all sufficiently patient discounts. [Mertens and Neyman, *Stochastic games*](https://doi.org/10.1007/BF01769259)

**Different public rows for the two mismatches.** More generally use $P_i^+$ at $01$ and $P_i^-$ at $10$. The same proof applies whenever a scalar $L$ and a vector $h$ satisfy
$$ ((P^+h)_i-h_i)((P^-h)_i-h_i)=(g_i-L)(d_i-L) $$
at every live state, with both differences positive at low states and both negative at high states under the same strict interior assumptions. The two factors replace the two occurrences of $k_i$ in the matrix expansion. This is a sufficient certificate even if the rows differ. The invariant-weight equation (1) establishes such a certificate in the common-row case.

## Unequal mismatch rows on a communicating network

There is a scalar test even with two different rows per state. Assume **every** stochastic matrix formed by picking either $P_i^+$ or $P_i^-$ at each state is irreducible. Allow the closed interval of candidate values between the largest low endpoint and the smallest high endpoint, assuming it has positive length. For any candidate $l$ in it put $c_i(l)=\sqrt{(l-g_i)(l-d_i)}\ge0$. For a vector $h$ let $a=(P^+h)_i$, $b=(P^-h)_i$, and define
$$
F_l(h)_i=\tfrac12(a+b)+s_i\sqrt{(a-b)^2/4+c_i(l)^2},
\qquad s_i=-1\ \text{at low states},\quad s_i=1\ \text{at high states}.
$$
There exists a unique scalar $e(l)$ such that $F_l(h)=h+e(l)\mathbf1$ for some $h$. The function $e$ is continuous and strictly decreasing in the interior. An interior zero gives the uniform value and the square-root discounted bound above. In particular there is exactly one interior zero when every low state has $g_i=d_i=0$ and every high state has $g_i=d_i=1$. For rational data the equations and sign tests for a zero are semialgebraic.

**Proof.** $F_l$ is coordinatewise nondecreasing (also when $c_i=0$, where it uses a minimum or maximum) and commutes with addition of constants. Hence it is nonexpansive in sup norm. For $0<q<1$ solve $h_q=F_l(qh_q)$ by contraction. Write $C=\max_i c_i(l)$. Comparing to zero gives $\|h_q\|_\infty\le C/(1-q)$. At each low state pick the row attaining the smaller of the two successor means and at each high state the larger. This makes $h_q=r+qMh_q$ for one of the finite row selections, with $|r_i|\le C$ since $0\le \sqrt{x^2+c^2}-|x|\le c$. Under $M$ let $\tau_j$ be the first hitting time of $j$. Expanding to that time and using $1-q^k\le k(1-q)$ gives
$$|h_q(i)-h_q(j)|\le 2C\mathbb E_i^M\tau_j.$$
These expectations are bounded over the finite set of irreducible selections. Subtract the value at a fixed state, take a converging subsequence as $q\uparrow1$, and use additive homogeneity. The limit solves the additive equation with $e$ a subsequential limit of $(1-q)h_q(j)$.

Iteration shows that if $F_l(h)\le h+t\mathbf1$ then $e(l)\le t$, with the reverse comparison for a lower inequality: after $n$ iterations the error from starting at a different eigenvector is bounded by the initial sup-norm difference. This proves uniqueness of the scalar. Changing $l$ to $l'$ changes $F$ uniformly by at most $\max_i|c_i(l')-c_i(l)|$, giving continuity. As $l$ strictly increases inside the interval, $F_l$ strictly decreases at every coordinate on each fixed vector. Compare at the earlier eigenvector and use the minimum strict decrease over the finite states. At an interior zero, the equation makes both successor differences have the required signs and gives their required product by squaring. This proves the certificate.

In the stated zero/one case, $F_0(0)\ge0$, so $e(0)\ge0$. If it were zero, the minimum set of an eigenvector would contain only low states: at a high state the positive square-root term gives strictly more than the smaller possible coordinate minimum (in fact more than both successor means). At each minimum state the rule is a minimum of the two rows, so one row stays entirely within that set. These choices would make a nonempty proper closed set, contradicting irreducibility. At $l=1$ the maximum-set argument gives $e(1)<0$. Continuity gives the claimed root.

**Common rows with matching waiting and absorbing rewards.** If $P^+=P^-=R$ is irreducible and $g_i=d_i=b_i$ at every state, the uniform value is always $\sum_i\pi_i b_i$, even if some $b_i$ equals this mean. For at least two states perturb the $b_i$ arbitrarily slightly to avoid these finitely many proper equality hyperplanes; add the same local perturbation to the waiting payoff and to the absorbing rate for that state (use separate identical absorbing copies if needed). Equation (1) for the perturbed game is exactly the invariant-mean equation. The change in every normalized expected payoff is at most the maximum absolute perturbation and monitoring can be kept identical. Uniform security passes back by choosing the perturbation before the horizon. For one live state, mark two copies alternating at every mismatch, initialized in a known copy; the copy is determined by the public action history and changes no security guarantee. Apply the result for at least two states. This continuity argument establishes convergence at ties, without a rate there.

## Exact examples

For two live states, let either mismatch switch to the other, and let every current reward and the absorbing payoff equal zero at the low state and one at the high state. Then (1) gives $L=1/2$. Symmetry gives $v_1=1-v_0$. At the low state the diagonal entries are $(1-\lambda)v_0,0$ and both off-diagonals are $(1-\lambda)v_1$. The mixed-saddle equation gives $(1-\lambda)v_1-v_0=\sqrt\lambda\,v_0$, hence
$$v_0=\frac{1-\sqrt\lambda}{2-\sqrt\lambda},\qquad v_1=\frac1{2-\sqrt\lambda}.$$
The entries satisfy the mixed inequalities for $0<\lambda<1$. The absolute deviations from $1/2$ are asymptotic to $\sqrt\lambda/4$.

For a three-state example let $R$ have rows $(2/3,1/3,0),(0,1/2,1/2),(1,0,0)$ and let $(g_i,d_i)$ be $(0,-1),(1,1),(1,1)$. Now $\pi=(1/2,1/3,1/6)$, (1) gives $L=1/3$, and $h=(0,2,2/3)$ satisfies $(R-I)h=(2/3,-2/3,-2/3)$. For a concrete joint private experiment use bits $(x,y)$, a uniform reset of probability $1-\rho$, and otherwise the permutation $(y,1-x)$ at $00$. The first waiting reward is $(-1)^x$ and the other waiting rewards are one. The stationary private law is uniform. Both players can see different private histories and the first player's marginal transition depends on the second player's bit. The other actions may each use a different permutation with the same reset, and may pay any function bounded by one. All these games have the displayed uniform value.

With two different mismatch rows, take two live states with waiting and absorbing rates zero at the low state and one at the high state. At the low state the two mismatch switch probabilities are $1/4$ and one. At the high state either mismatch switches surely. The product certificate holds with $L=1/3$ and $h=(0,2/3)$. This illustrates why replacing the two rows by their arithmetic average need not give the right answer.

The condition ensuring that moving rewards disappear from the formula matters. In a single live state set $g=0$, $d=1$, and pay zero at every live profile. The minimizer can choose column zero forever, so the value is zero. Keep the same waiting and absorbing rates but pay one at both profiles in row one. That row now secures one forever, including after absorption. This comparison can have an identically fresh private kernel in both games.

[Exact Bellman and hidden-reward checks](check_public_switching_network.py)
