# A private signal of a common return with type-dependent hazard

Consider the proposal's finite game. Suppose there is one recognizable event on a transition that renews the game at public state $s_*$ with a fixed **joint** law $q$ of the new private types. More precisely:

- At the transition, each player can decide from its observations whether the event occurred, and their decisions agree almost surely. They can both deduce that they agree from the rules. Start this detection after the first action.
- Conditional on any feasible complete history through the action (including both old private histories), the event has probability at least $p>0$. Conditional on that history and the event, the next state is $s_*$ and the next type pair has law $q$. If the event depends on more public data observed at that transition, these data must also leave this same conditional law. The pre-event public history and action remain available to both players as usual.

The event may be encoded by a common bit of the private type observations. The probability of a return, and every transition on its complement, may depend on **both** old private types. Bounded stage payoffs lie in $[-1,1]$.

**Theorem.** From every initial state and joint prior the game has the same uniform value $c_*$. For each $\varepsilon>0$ each player has a finite-memory strategy securing $c_*$ within $\varepsilon$ for all sufficiently long average-payoff horizons and all sufficiently patient discounts. A scalar stopped-game equation determines $c_*$. Single-stage Dobrushin contraction is optional for this theorem.

## The scalar equation

Start an episode at $s_*,q$, and let $\tau\ge1$ count the stages up to and including the action whose transition is the next return. For every strategy pair, $\Pr(\tau>h)\le(1-p)^h$, even conditionally on pre-episode histories. Let $F(c)$ be the zero-sum value of the expected total $\sum_{t<\tau}(r_t-c)$. For $c\in[-1,1]$, stopping instead at $\min(\tau,H)$ changes the expected total by at most $2(1-p)^H/p$ for every pair of strategies. The truncated game has finitely many pure plans. Consequently its values converge to $F(c)$, the lower and upper values coincide, and finite-memory plans (use a fixed action beyond $H$) give arbitrarily close security for the untruncated expectation.

For $c_2>c_1$ each profile's difference in these totals is $-(c_2-c_1)\mathbb E\tau$, with $1\le\mathbb E\tau\le1/p$. Taking values gives
$$-(c_2-c_1)/p\le F(c_2)-F(c_1)\le -(c_2-c_1).$$
Since $F(-1)\ge0\ge F(1)$ there is a unique zero $c_*$. If $F_H$ is the truncated value, its unique zero on $[-1,1]$ for $H\ge1$ approximates $c_*$ within $2(1-p)^H/p$ by the same slope inequality. The stage at time zero is the first of a fresh episode.

## Guarantee in calendar time

At each fresh return the maximizing player restarts with a finite-memory episode plan guaranteeing expected excess payoff over $c_*$ at least $-\delta$. Conditional on both **past** private histories through the triggering action and the event, the current pair has law $q$. For any fixed such past, the opponent's continuation is an admissible episode strategy with that past as a parameter. Fresh private randomization therefore gives the security inequality even against an opponent retaining all its earlier memory. The minimizing player has the reverse guarantee.

From an arbitrary start play a fixed action until the first return. The expected absolute excess payoff incurred within this initial segment before horizon $n$ is at most $2/p$. For every later episode starting strictly before $n$, charge its *whole* excess payoff, even when it runs beyond $n$. Whether it starts before $n$ is known at its start and there are at most $n$ starts. Summing the conditional guarantees gives a lower bound $-n\delta$ on their total expected excess. If the last episode extends past $n$, the expected excess from stages beyond $n$ has absolute value at most $2/p$ by the same conditional tail estimate at time $n$. Thus the maximizing player guarantees $c_*-\delta-4/(pn)$ for all $n$, and the minimizing player guarantees $c_*+\delta+4/(pn)$. Taking the weighted mean of these average guarantees with weights $(1-\gamma)^2n\gamma^{n-1}$ gives error at most $\delta+4(1-\gamma)/p$ for discounted play. Both strategies use one finite episode plan with a restart bit. They need no observation of the realized payoff.

## A contracting kernel with genuine cross-player dependence

Take a singleton public state, two bit actions, and a type $(f_i,b_i)$ for each player. At a transition let the return probability be $3/4$ if the old private bits agree and $1/2$ otherwise. On return, both flags become one and both bits are fresh independent fair bits. Otherwise both flags become zero and set $b'_1=b_2\mathbin{\oplus}a_1$, $b'_2=b_1\mathbin{\oplus}a_2$. Each player recognizes the return from its own new flag. All rows minorize the same measure $(1/2)q$, giving joint row distance at most $1/2$. Distinct old bit pairs $01$ and $10$ at fixed actions realize $1/2$ because their nonreturn outcomes are disjoint. No action pair has a type-independent row law. Even fixing player one's own old type, its new marginal depends on player two's old hidden bit. This violates the necessary marginal locality of the [earlier coupling criterion](LocalCouplingCriterion.md). All public state/action histories in the one-action-profile experiment can be identical regardless of whether a return occurred; detecting the return uses the observed private flag. This supplies a contracting instance of the proposal with cross-player dependence and a uniform value for every bounded reward table.

The common event is a substantive information hypothesis. A row minorization alone allows the return flag to be hidden from both players, in which case this strategy cannot restart at the indicated times.
