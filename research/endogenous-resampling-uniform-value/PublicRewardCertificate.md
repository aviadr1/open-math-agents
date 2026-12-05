# The best public reward approximation from invariant occupations

There is a second way to eliminate private information from patient play. It can succeed with recurrent private errors at every stage, action-controlled hidden rows and arbitrary public transitions. It compares rewards accumulated over time under a *single* physical game and its prescribed observation structure.

Let $w=(s,x)$ be the finite full physical state, $a$ the joint action and $P(w'\mid w,a)=T(s'\mid s,a)K(x'\mid s,a,x)$. Allow a fully informed controller to choose joint actions for the purpose of computing a certificate. An invariant occupation $m(w,a)$ is nonnegative, sums to one and satisfies
$$\sum_a m(w',a)=\sum_{w,a}m(w,a)P(w'\mid w,a).$$
Write $Dm(s,a)=\sum_x m(s,x,a)$ for its public state-action frequencies and let $\mathcal M$ denote the polytope of all such occupations. Use all starting states, or restrict throughout to a reachable state set closed under all actions.

**Theorem.** The smallest uniform error in fitting invariant mean rewards by a public table $g(s,a)$ equals half the largest mean-reward separation of two invariant occupations with identical public frequencies:
$$
\min_g\max_{m\in\mathcal M}|\langle m,r\rangle-\langle Dm,g\rangle|
=\tfrac12\max_{m,n\in\mathcal M:\ Dm=Dn}\langle m-n,r\rangle=:\varepsilon_* .
$$
An optimal $g$ and two potentials $H_+,H_-$ can be found by a finite linear program. For any actual strategy pair, including strategies with arbitrarily long private histories, replacing $r$ by $g$ with the observations held fixed changes its expected $n$-stage average by at most $\varepsilon_*+C/n$ and its normalized discounted payoff by at most $\varepsilon_*+(1-\gamma)C$, where $C=\max(\operatorname{osc}H_+,\operatorname{osc}H_-)$. Hence a **zero** gap gives the uniform value of the ordinary public stochastic game $(S,T,g)$, from every initial hidden prior. For a positive gap all patient accumulation values lie within $\varepsilon_*$ of that public game's value. The optimization is exact for the fully informed occupation comparison; a positive gap does not decide convergence of a private game.

**Proof of the formula.** The left-hand side is a finite linear program using the vertices of $\mathcal M$ for the two sets of signed inequalities. Its dual takes nonnegative weights on positive and negative inequalities, of total weight one, such that their weighted public projections balance. Every public projection has mass one, so each sign receives weight one half. Barycenters within each sign belong to $\mathcal M$, giving precisely $m,n$ on the right. Conversely each such pair gives feasible dual weights by convex decomposition. Finite linear programming duality applies since the primal is feasible (take $g=0$ and a large error) and bounded below.

For an optimal $g$ put $d=r-g$. The linear programs maximizing $\langle m,\pm d\rangle$ over $\mathcal M$ are both bounded by $\varepsilon_*$. Their dual potentials obey, for every state and action,
$$\pm d(w,a)\le\varepsilon_*+H_\pm(w)-\sum_{w'}P(w'\mid w,a)H_\pm(w').$$
Equivalently minimize $\varepsilon$ over $g, H_+,H_-$ subject to these inequalities. Conditional expectation and telescoping give the finite-horizon bound. For discounted weights the potential difference telescopes to $(1-\gamma)$ times the difference between the initial potential and a convex combination of subsequent potentials. This proves the claimed finite errors under every policy. Each invariant occupation is itself realized from its stationary initial distribution by a fully informed randomized policy using the row conditionals of $m$, so the invariant error cannot be reduced in that relaxation.

With public rewards and public transitions either player may ignore private signals and use an ordinary public security strategy. Against it the opponent's public actions can be simulated by conditioning on the public history: the security player's behavioral randomization is fresh and independent, and the next public state uses exactly $T(s,a)$. This establishes both sides even with two-sided private memory. A finite public stochastic game has uniform security strategies for every desired accuracy. Use the same strategies and the vanishing potential error when $\varepsilon_*=0$. [Mertens and Neyman, Stochastic Games](https://doi.org/10.1007/BF01769259)

**A contracting game with action-dependent hidden payoffs.** Let $x_1,x_2$ and both actions be bits. With probability $0<\rho<1$ the new pair is $(x_2\mathbin\oplus a_2,x_1\mathbin\oplus a_1)$, otherwise draw two independent fair bits. Rows at fixed actions have maximum total variation $\rho$. Choose any public game with $|g(s,a)|\le1/2$ and the reward
$$r(s,x,a)=g(s,a)+\tfrac12[x_1-(1-\rho)/2-\rho(x_2\mathbin\oplus a_2)].$$
The extra term is $H-PH$ for $H=x_1/2$. Every invariant occupation integrates it to zero. The actual and public finite values therefore differ by at most $1/(2n)$ and their discounted values by at most $(1-\gamma)/2$. The public game may contain several closed classes and simultaneous moves that choose between them.

**An obstruction detected by the dual.** With a single public state and a fresh fair hidden bit each stage, pay $+1$ for guessing that bit correctly and $-1$ otherwise. Fully informed policies always matching and always missing have the same fair public action frequencies and invariant mean rewards $+1$ and $-1$. Thus $\varepsilon_*=1$, attained with $g=0$. This detects the limits of policy-by-policy public reward fitting even though the game itself can have a value.

Run `python3 check_public_reward_certificate.py` from this directory to reproduce the reward and invariant-occupation examples with exact rational arithmetic. The same script checks the finite and discounted recursions in the [transient comparison](TransientSignalErrors.md).
