# A public fixed-point criterion for uniform private values

Let $S$ be the finite public state space and $T_{sab}$ the public transition at the observed action pair. Retain the proposal's transition factorization and private observations. The results here apply to the positive private kernels passing the [posterior-signature test](PrivateInnovationClasses.md), with arbitrary bounded rewards $|r|\le M$ depending on both private types and both actions. Other private models can use the same argument if they supply the two block guarantees specified below.

Form the payment-free public Shapley operator and a linear subspace
$$
(Fx)(s)=\operatorname{val}_{a,b} T_{sab}x,\qquad
U=\{h:T_{sab}h=h(s)\text{ for every }s,a,b\}.
$$
Every $h\in U$ gives a public martingale under every strategy pair, including strategies using both private histories at their respective seats. In particular $U\subseteq\operatorname{Fix}F$. The public fixed-point theory is classical. Our use of it is to transfer private block strategies, with an explicit error and without a public return strategy. [Akian, Gaubert and Hochart, *Ergodicity conditions for zero-sum games*](https://arxiv.org/abs/1405.4658)

**Theorem.** If $\operatorname{Fix}F=U$, the private game has a uniform value vector $g\in U$. Both players can secure their side of $g(s)$ from every initial private record with one strategy per tolerance, simultaneously for all sufficiently long average horizons and sufficiently patient normalized discounts. All deterministic decreasing evaluations converge to $g$ uniformly over initial records as the largest weight $d$ tends to zero. Their value error is $O(d^{1/3})$ for the posterior-signature class. Public transitions may depend on both actions, and $g$ may differ across states.

The condition is sharp for the stated **location of every reward's value**. If $Fh=h$ for some $h\notin U$, a bounded public stage reward already has its value outside $U$ at every evaluation (as a vector). In particular $F$ has only constant fixed points exactly when **every** bounded reward, for this fixed private kernel, admits a common uniform value constant across initial public states. General uniform convergence at nonconstant values can hold outside the criterion.

## The public residual controls distance to a linear space

Use the sup norm and set $D(x)=\operatorname{dist}(x,U)$. If $U\ne\mathbb R^S$, define
$$
\kappa=\min_{D(x)=1}\|x-Fx\|_\infty .
$$
The minimum exists and is positive under the hypothesis. Indeed $F(x+h)=Fx+h$ for $h\in U$. Translate by a best approximant so that $\|x\|_\infty=D(x)=1$. This restricts the minimization to a compact set avoiding all fixed points. Positive homogeneity then gives $D(x)\le\|x-Fx\|_\infty/\kappa$ for every $x$. If $U=\mathbb R^S$, use $D(x)=0$ directly. Both the hypothesis and rational lower bounds on $\kappa$ can be tested using finite real quantifier elimination on rational data: $U$ is linear, sup-norm distance is a linear program, and the graph of $F$ is specified by the statewise matrix saddle inequalities.

Fix a deterministic, commonly known initial type pair for the reference start and write $u_w(s)$ for its value under decreasing weights $w_0=d,w_1,\ldots$ of sum one. Use the private comparison in these two forms:

1. At a given state the value with any initial private records differs from $u_w(s)$ by at most $E(d)$.
2. Either seat has a transferred $w$-strategy securing its side of $u_w(s)$ within $E(d)+\varepsilon$ for **every** fixed initial pair and old private histories, with fresh private randomization. The strategy is the same over these pasts.

The [initial-record theorem](InitialPrivateRecords.md) and its two-path construction give both bounds with $E(d)=O(d^{1/3})$, including infinite summable evaluations. Take $E(d)=6Md/\delta+2M\min(1,\sqrt{3N\delta/\eta})$ with $\delta=\min(d^{2/3},1/2,\eta/(1+\eta))$, for joint alphabet size $N$ and minimum physical cell mass $\eta$.

At the deterministic start the first public actions involve no unknown type. Conditional on $s,a,b,s'$ the next type pair has the specified row $K(s,a,b,x_0)$; old actions and types are common knowledge. Replacing the continuation weights $(w_{t+1})_{t\ge0}$ by $w$ costs at most $Md$, since their $\ell^1$ difference is $d$. Dropping the current payoff costs at most another $Md$. Replacing each resulting continuation value by $u_w(s')$ costs $E(d)$ by 1. Matrix minimax is nonexpansive in the entrywise sup norm, hence
$$
\|u_w-Fu_w\|_\infty\le 2Md+E(d).
$$
Take a best approximation $h_w\in U$, and write $D_w=\|u_w-h_w\|_\infty$. We have $D_w\le(2Md+E(d))/\kappa$ when $U$ is proper.

## Restart at the current state

For any such $w$, let $L$ be a positive random duration independent of play, with $\Pr(L>t)=w_t/d$ for $t\ge0$ and mean $H=1/d$. At **every** episode start the security player uses its transferred $w$-strategy for the current public state. It ends the episode after $L$ stages and restarts immediately. It can draw the end by independent hazards, so active decisions do not use the future duration. No announcement of the clock or public steering is required.

Condition on both private pasts at the start. In the hypothetical uninterrupted episode, $h_w(s_t)$ has constant expectation $h_w(s_{\rm start})$ by the definition of $U$. The opponent on this path is obtained by continuing its strategy on the observations it receives; it cannot condition on any unrevealed future end time. Independent survival weighting and guarantee 2 imply that the expected **full episode sum of $r_t-h_w(s_t)$** is at least $-H(D_w+E(d)+\varepsilon)$ for the maximizer. The minimizer obtains the reverse inequality. This centering by a martingale is what permits state-dependent block values.

For completeness, sum over all episode starts before horizon $n$. A start occurs before its duration is drawn, so the sum of their expected full lengths is $H$ times the expected number of starts. It is at most $n+R_n$, where $R_n=\sum_{k=1}^n\mathbb E[(L-k)_+]=o(n)$ bounds the expected overrun. Each possible start with $k$ stages left contributes at most the corresponding summand, and $\mathbb E L<\infty$ gives the little-oh estimate by Cesàro averaging. Removing the overrun costs at most $(M+\|h_w\|_\infty)R_n$. On the actual $n$ stages, the expected mean of $h_w(s_t)$ equals $h_w(s_0)$ exactly. Thus the lower and upper uniform security levels at every start lie within
$$
[h_w(s)-D_w-E(d),\ h_w(s)+D_w+E(d)].
$$
Here a uniform lower level means the supremum of payoffs securable for all sufficiently long averages, allowing arbitrarily small error and one strategy per tolerance; similarly for the upper level. The estimates hold uniformly in the initial records. Taking ordinary length-$H$ evaluations with $H\to\infty$ makes the intervals shrink. Lower security cannot exceed upper security, proving equality; the resulting vector belongs to the closed space $U$ since the $h_w$ converge to it along these evaluations. Abel averaging transfers the same strategies to discounts.

In particular for any decreasing evaluation and any actual record law $\mu$,
$$
|v_w(s,\mu)-g(s)|\le 2D_w+2E(d).
$$
If the public hypothesis fails, scale a non-universally-harmonic fixed point $h$ into the prescribed nontrivial reward range and pay $h(s)$ every stage. Stationary public maximizing saddle moves in $Fh=h$ make $h(s_t)$ a submartingale against any private opponent; minimizing moves make it a supermartingale. Thus the value vector is exactly $h$ for every normalized evaluation. The same proof with any nonconstant fixed point proves the constant-value necessity.

## A public test and an example where every anchor can be vetoed

For the constant-value case there is a direct finite support test. A nonempty set is a player's dominion if at every state in it some own move keeps the next state in the set almost surely against every opposing move. No nonconstant public fixed point exists exactly when every maximizing dominion meets every minimizing dominion. For a nonconstant fixed point the maximum and minimum level sets are disjoint dominions: a saddle move at an extremum is supported on actions that retain that extremum against every opposing action. Conversely, for disjoint dominions $A,B$ of the respective players, iteration of $F$ from $\mathbf1_A$ is increasing, stays one on $A$ and zero on $B$, and converges by continuity to a nonconstant fixed point. This is the finite-action public criterion of Akian, Gaubert and Hochart.

Take three public states. In state $s$ stay put with probability $p_s$; otherwise each seat vetoes one chosen state and the successor is uniform among the unvetoed states. The two vetoes can coincide. Let $(p_1,p_2,p_3)=(0,1/3,1/2)$. Against every opponent the maximizer can veto a lowest coordinate of $x$ and the minimizer can veto a highest coordinate. These moves secure the median from their respective sides in the unvetoed lottery. Therefore
$$
(Fx)(s)=p_s x_s+(1-p_s)\operatorname{med}(x).
$$
Its only fixed points are constants. Neither seat can force a return from elsewhere to any prescribed state, since the opponent can always veto it. There is no common lower component of all public rows, and a stationary joint policy can make each state separately absorbing by vetoing the other two. The positive correlated private bit walk in the [two-path example](ApproximatePrivateCouplings.md), with arbitrary bounded rewards, consequently has a constant uniform value on this public game.

Here $\kappa=4/7$. Distance one to constants means the lowest and highest coordinates are two units apart. For lowest and highest states $i,j$ and median $m$, the two residuals have sizes $(1-p_i)(m-x_i)$ and $(1-p_j)(x_j-m)$. The smallest possible maximum balances them at $2/(1/(1-p_i)+1/(1-p_j))$. The smallest pair value uses the two largest holding probabilities, proving the formula. Nonconstant values covered by the same theorem occur, for instance, on disjoint closed copies of this game, with arbitrary rewards in each and a transient public entrance selecting the copy by a fixed lottery. All fixed points there are constant on each copy and equal to the lottery mean at the entrance, hence belong to $U$.

[Exact checks of saddle inequalities, dominions, and the residual bound](check_public_harmonic_space.py)
