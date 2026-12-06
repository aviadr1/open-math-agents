# Is independent sampling from the exact stationary private marginals valid?

At a periodic public boundary in the masked automaton stopping game, compare drawing the true invariant pair $p$ of private types with drawing $q=p_1\otimes p_2$. Keep the public state, and draw independently of earlier play. Start at a live boundary. The [stationary redraw theorem](StationaryPrivateRedraws.md) validates $p$ under sparse calendars in this family.

**Theorem.** Fix rational $0<\eta,\rho<1$. There is an effective family with fixed state and action counts, rational transition tables, a common row minorant of mass at least $1-\rho$, and $\|p-q\|_{\rm TV}<\eta$. Both stationary priors have full support (here $q$ is the product constructed from $p$). Under any exogenous public action sequence, each player's own private signal stream has the same iid law with either redraw convention or with no artificial redraw from stationarity. Every ordinary game has a uniform value from every initial private prior. For periodic redraws using $q$, both orders of the long-period and patient-discount limits exist. It is undecidable, given the tables and the following promise, to distinguish agreement from a discrepancy of at least $\eta/36$ between those orders. The small stationary correlation and the physical mixing bound can be specified independently.

## Why the product samples a uniform hidden state

Use the [automaton encoding](AutomatonValue.md) with $m$ states labeled modulo $m$. The sender gets a fresh fair target $X$ and a fresh uniform mask $J$. The receiver gets $Z=J+Q$ and a reset, letter or test-bit symbol. In stationarity the sender's marginal is uniform and the receiver's marginal is uniform in $Z$, independently of the symbol. A test bit is fair in this marginal. Under the product, $Q=Z-J$ is therefore uniform independently of the symbol and sender pair (the share is then determined). Boundary tests have zero predictive bias. Giving the receiver a randomly drawn but uninformative boundary symbol makes no difference to the [word-length criterion](ResetPriorWordCriterion.md). Under exogenous actions the whole single-player streams have the asserted iid laws: conditional on the automaton path and modes, uniform fresh masks make the receiver shares independent uniforms, and the fresh targets and independent noise make all receiver test bits independent fair bits. The natural modes and the boundary symbol modes have the same iid distribution. Strategic public actions can reveal information about the opposite private stream; the assertion compares signals under fixed public play.

## Fixed-dimension reduction

Start with the rational 62-state, five-letter probabilistic automaton promise of value one versus value at most one half, initial law $\pi$. [Elkouss and Pérez-García, Lemma 1 at threshold one](https://pmc.ncbi.nlm.nih.gov/articles/PMC5861076/)

Add a rejecting start $o$, a rejecting state $r$ and 64 accepting absorbing states (set $A$), for a total of 128. Keep old letters on old states. On an old letter $L$ the row from $o$ is $\pi P_L$, and the row from $r$ is uniform $U$ on all 128 states. Add an idle letter acting as the identity everywhere. Add a restart letter taking old states and $o$ to $\pi$, and $r$ to $U$. Every letter fixes each state in $A$. Use the stationary hidden process induced by the following ordinary dynamics. Nature redraws at each natural reset and test from
$$\alpha=U+\delta(\delta_o-U_A),\qquad \delta=\eta/2,$$
where $U_A$ is uniform on the 64 absorbing states. This has full support since $\delta<1/2$. Let the total letter probability and the test probability both be $a=\min(\rho,\eta)/4$, and give each of the seven letters positive equal probability within its mode. Natural reset supplies a common row minorant of mass $1-2a\ge1-\rho$.

The stationary marginal $\zeta$ of $Q$ is positive on every state by the natural reset. Conditional on a stationary letter, the next state has full support: for an old letter or restart the row from $r$ is uniform, and the idle preserves $\zeta$. At a test the accepting probability $\zeta g<1$ since $o$ has positive mass. Every private pair with either test-bit value can therefore occur. Reset and letter symbols also allow every pair. Under $q$ all such pairs have positive mass as well. Splitting total variation by the common mode probabilities gives
$$ \|p-q\|_{\rm TV}\le (1-2a)\delta+a+a(\delta+1/2)\le\delta+3a/2<\eta. $$
The reset cost is exactly $\|\alpha-U\|_{\rm TV}=\delta$. A letter costs at most one. At a test one may first replace $Q\sim\alpha$ by $U$ at cost $\delta$, then replace the biased bit by an independent fair bit at cost $\zeta g/2$. All operations are rational on a finite state space; the unique stationary distribution solves a rational linear system.

Write $b=\sup_w\alpha P_wg$ and $u=\sup_w U P_wg$ for the extended automaton. In the value-one case both equal one. To see this, apply $k$ restart letters. Reservoir mass then decays by the factor $1/128$ per restart and cannot be replenished from other states. Except for mass at most the reservoir mass just before the last restart, the resulting law is a mixture of accepting absorbing states and $\pi$. Append an original word of acceptance arbitrarily close to one and let the two errors tend to zero. In the low case every word from $o$ accepts with probability at most one half: ignore idle letters and start from $\pi$ after the last restart, or use the prescribed first old letter from $o$. With neither an old letter nor restart, $o$ rejects. For every word,
$$ UP_wg-\alpha P_wg=\delta(1-\delta_oP_wg)\ge\delta/2. $$
Taking suprema gives $u\ge b+\delta/2$. In either case $u\ge b$.

The idle letter pads any word to all greater lengths, so the exact-length word maxima from $U$ and $\alpha$ tend increasingly to $u$ and $b$. With product initialization the [fixed-period root formula](ResetPriorWordCriterion.md) therefore gives $v(u)$ when taking patience first and then period. Taking period first gives $v(b)$ because the ordinary game from the same boundary law and the periodic game agree for the first $H$ stages, with discounted tail error at most $2\gamma^H$. Consequently the absolute gap is
$$ v(b)-v(u)=\frac{u-b}{(1+2b)(1+2u)}\ge\delta/18=\eta/36 $$
in the low case, and zero in the value-one case. Any decision procedure on this promised family would decide the source automaton problem.

## A two-state example changes sign as the period grows

Use one identity letter, accepting state 1, and natural redraw probability $\Pr(Q=1)=1/4$. Reset, test and letter all have positive probability. The ordinary and true-stationary-redraw patient values equal $v(1/4)=-1/6$ at every fixed period: the boundary has a positive-probability test of ordinary bias $1/4$, and each later phase has a test of the same bias. The fixed-period upper strategy thins that boundary mode just as at any other positive-probability cylinder. Under the product redraw the boundary has bias zero, and each of the other $H-1$ phases admits a test of bias $1/2$ before any natural renewal. The root formula yields
$$ \lim_{\gamma\uparrow1} V_{H,\gamma}(q)=-\frac{H-1}{4H-2}. $$
At $H=1$ the independent simulator overestimates the ordinary value, at $H=2$ it is exact, and at every larger period it underestimates the value. The limiting error is $1/12$. Both players' individual stationary signals have exactly the same distributions throughout this comparison.

[Lean checks of the promise gap and the two-state period formula](StationaryResetArithmetic.lean)

[Finite signal-stream and period checks](check_stationary_redraws.py) enumerate both private streams separately through three stages on four calendars and verify the first 96 roots in the two-state example.
