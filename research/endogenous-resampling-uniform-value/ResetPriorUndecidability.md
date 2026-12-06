# Deciding whether a periodic private reset preserves the patient value

Consider the three-public-state [masked automaton stopping game](AutomatonValue.md). Starting from a specified private prior, write $V_\gamma$ for its ordinary discounted value and $V_{H,\gamma}$ for its value when the private pair is redrawn from that prior every $H$ live stages. Both players know the clock. A reset preserves all public states, including absorption. Discounts are normalized, with patience $\gamma\uparrow1$.

**Theorem.** Fix any rational $0<\rho,\delta<1$. There are fixed rational full-support private priors $p,q$ at total variation distance at most $\delta$, and a family of rational games with fixed state and action counts. Every physical kernel has a common row minorant of mass $1-\rho$. Every ordinary game has the same uniform value from every initial private prior in the live state. Periodic initialization from $p$ always recovers that game's ordinary patient value in the limit of long periods. For periodic initialization from $q$, both orders of the patience and period limits exist. It is undecidable, given the tables and the following promise, to distinguish the two cases.

* The two orders give the same number.
* Taking patience first gives a value at least $7\delta/102$ below the reverse order.

Here the common uniform value may vary across input games. Only the ordinary physical kernel is subject to the stated mixing condition; a deterministic redraw from a fixed prior also has identical rows at that clock phase. The difficulty persists with initial observations of full support on the entire product of the two private alphabets.

## Reduction

Use the promise problem of Elkouss and Pérez-García for rational probabilistic finite automata. For an input with initial law $\pi$ and accepting indicator $g$, the supremum of $\pi P_wg$ over finite words is either one or at most one half, and no algorithm distinguishes these cases. There are 62 states and five letters. [Lemma 1, applied at threshold one](https://pmc.ncbi.nlm.nih.gov/articles/PMC5861076/)

Extend each automaton by a nonaccepting start $o$ and an accepting absorbing state $a$. Keep the original letter rows on the old states, and use row $\pi P_L$ from $o$ on an old letter $L$. Add a restart letter taking every nonanchor state to $\pi$, and an idle letter acting as the identity. All letters keep $a$ fixed. With $U$ uniform on the 64 states use
$$\alpha=\tfrac78\delta_o+\tfrac18 U,\qquad
  \xi=(1-\delta)\alpha+\delta\delta_a.$$
Nature uses $\alpha$ at its ordinary reset and after every test. In the value-one case restart followed by an arbitrarily good word yields acceptance arbitrarily near one, also from $\alpha$. In the low case every word starting from $o$ has acceptance at most one half. Delete idle letters and, if there is a restart, start the original computation after the last restart. Without a restart the row from $o$ implements the first old letter, and an empty word at $o$ rejects. Thus the supremum $b$ starting from $\alpha$ satisfies $b=1$ in the first case and $b\le9/16$ in the second.

Encode the extended automaton using the game's uniform mask $J$, fair target $X$, and receiver share $Z=J+Q$ modulo 64. Use the usual positive probability for each letter and for a test, and ordinary reset probability $1-\rho$. To form $p$ or $q$, draw $Q$ from $\alpha$ or $\xi$ respectively, use independent fresh $X,J$, and draw the receiver's initial symbol uniformly on all symbols independently. Both players know this boundary convention. Even an initial test symbol therefore carries zero predictive bias. Every private pair has positive probability. The joint pair determines $Q$ and the conditional emission law given $Q$ is the same in both priors. Thus their total variation distance is exactly $\delta(1-\alpha(a))$. The priors depend only on $\delta$ and the fixed alphabets.

The [word-length theorem](ResetPriorWordCriterion.md) determines the two limits. In its notation the idle letter makes $B_j(\alpha)\uparrow b$, while the absorbing state gives
$$ B_j(\xi)=(1-\delta)B_j(\alpha)+\delta. $$
At late phases the largest available test strengths therefore tend to $u=b+\delta(1-b)$ for $q$ and to $b$ for $p$. In the fixed-period root equation the bounded contribution of any fixed initial segment tends to zero as $H$ grows. The root converges to $v(u)$ or $v(b)$, respectively, where $v(x)=-x/(1+2x)$. In the other order, for each fixed $\gamma$ the ordinary and periodic games from the same prior agree on their first $H$ stages. The normalized tail has mass $\gamma^H$, so their values differ by at most $2\gamma^H$. The [ordinary uniform value](ResetPriorWordCriterion.md) is $v(b)$ from every initial private prior.

The difference in the two orders for $q$ is exactly
$$ v(b)-v(u)=\frac{\delta(1-b)}{(1+2b)(1+2u)}. $$
It vanishes in the value-one case. In the low case $1-b\ge7/16$, $1+2b\le17/8$ and $1+2u\le3$, giving the promised bound. A decision procedure would distinguish the input automata.

**Consequence for two-sided block certificates.** On the same family the limiting upper and lower [adversarial initialization bounds](AutomatonBlockGap.md) coincide in the value-one case and differ by at least $7/102$ in the low case. Indeed a pure start at $a$ accepts at every length, so $M_j=1$ and the limiting width equals $v(b)-v(1)$. This consequence concerns the specific pair of block bounds defined there.

[Lean checks of the payoff identity and gap constants](PeriodicResetValues.lean)
