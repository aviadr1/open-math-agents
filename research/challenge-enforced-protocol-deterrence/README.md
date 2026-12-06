# How turn order changes bluffing in a three-card verification game

The [core Lean proof](https://github.com/aviadr1/game-theory-lean/blob/main/Games/Coup/ProtocolReversal.lean) is the maintained entry point for the four-card reversal. The [four-card derivation](four-card/README.md) records the deal-by-deal calculation. The [bounded-rationality program](https://github.com/aviadr1/game-theory-lean/blob/main/docs/research/CommittedCoup/BoundedRationalityProgram.md) takes up the separate question of how observers interpret passes and tells within a deal.

In the three-seat, three-card case of [the protocol-deterrence proposal](https://github.com/lefttosolve2/open-math-agents/pull/194758), the smallest equilibrium bluff probability has a closed form under each protocol. Clockwise verification sustains strictly less bluffing once the bounty exceeds a threshold. In an interior equilibrium, both protocols still catch the same fraction of attempted bluffs.

## Model and result

Deal two marked cards and one unmarked card uniformly, one card per seat. A marked claimant must claim. An unmarked claimant may claim with probability $\beta$, or pass for zero. An unchallenged claim earns the claimant $\delta$ and costs each observer $\delta/2$, with $0<\delta<1/6$. On a false claim the selected challenger gains $1/6+b$ and the other observer receives $1/6-b$, with $b\ge0$. On a true claim the selected challenger loses $1/3$ and the other observer receives $1/6-\delta$. A caught false claimant loses $1/3$. Simultaneous volunteers share selection uniformly. In the sequential protocol the second observer sees the first pass before deciding. Each player knows only their own card and the public history.

Let $\beta^*_{\rm sim}$ be the infimum over symmetric simultaneous Bayesian Nash equilibria and $\beta^*_{\rm seq}$ the infimum over sequential perfect Bayesian equilibria, as in the proposal. Set

$$
L=1/3-\delta/2,\qquad H=1/6+\delta/2,\qquad G=b+H,\qquad
s=\sqrt{\frac{1/3}{\delta+1/3}},\qquad d=1-s^2 .
$$

Then both infima are attained, and

$$
\beta^*_{\rm seq}=\min\{1,L/G\},\qquad
\beta^*_{\rm sim}=\min\{1,L/(b+Hs)\}.
$$

Since $0<s<1$, the inequality is strict exactly when $b>1/6-\delta$. For $L-H<b\le L-Hs$, only the sequential protocol can sustain a false-claim rate below one. This comparison uses the symmetry restriction in the simultaneous problem. If simultaneous observers may use different policies, their minimum bluff rate equals the sequential minimum.

## Proof

An unmarked observer who sees a claim knows it is true. When that information set is reached, passing is strictly preferable. Being selected gives $-1/3$, whereas passing gives either $-\delta/2$ or $1/6-\delta$. A marked observer, before any earlier response, faces two equally likely deals before the claimant's action. In one the claimant is unmarked and claims with probability $\beta$. In the other the claimant is marked and the other observer is unmarked. Thus false and true claims have unnormalized weights $\beta$ and $1$. All differences below are multiplied by a positive normalization factor.

A false claimant facing detection probability $z$ earns $(1-z)\delta-z/3$. The unique break-even probability is $z=d$.

### Simultaneous volunteers

Write $q$ for the check probability of a marked observer. On a true claim the other observer passes, so checking costs $L$ relative to passing. On a false claim the other observer is marked. If the other passes, the gain from volunteering is $G$. If the other volunteers, joining gives half the difference between the selected and unselected payoffs, namely $b$. The net incentive is

$$
\Delta_{\rm sim}=\beta[b+H(1-q)]-L.
$$

At $\beta=0$ both observers would pass and a false claimant could profit, so $\beta>0$. If $\beta<1$, the claimant must be indifferent. Conditional on a bluff, both observers are marked, hence $1-(1-q)^2=d$ and $q=1-s$. This is interior, so observer indifference forces $\beta=L/(b+Hs)$. Conversely this strategy pair is an equilibrium whenever the ratio lies in $(0,1]$.

It remains to show what happens when the ratio is at least one. Set $\beta=1$. If $L\ge G$, both observers can pass. Otherwise choose $q=(G-L)/H$, which lies in $(0,1-s]$ when $b+Hs\le L<G$. The observers are indifferent and the detection probability is at most $d$, so claiming is optimal. This proves the simultaneous formula, including equality.

### Sequential volunteers

Let $q_1$ be the first marked observer's check probability. The first unmarked observer passes, since a true claim reaches this information set with positive probability. Conditional on a first pass and a marked second observer, the false and true deals have weights $\beta(1-q_1)$ and $1$. Consequently the second marked observer's check incentive has the sign of

$$
\beta(1-q_1)G-L .
$$

Suppose $\beta<\min\{1,L/G\}$. The second marked observer strictly passes. The first marked observer can gain only $G$ on a false claim by checking. On a true claim passing earns at least $-\delta/2$, even if the second unmarked observer would challenge off path. Checking therefore costs at least $L$. The first marked observer strictly passes as well. A bluff is now never detected, contradicting $\beta<1$. This bound covers asymmetric strategies and off-path beliefs.

If $G\le L$, set $\beta=1$ and have both observers pass. Each marked observer weakly prefers passing. If $G>L$, set $\beta=L/G$. Have the first marked observer check with probability $d$ and everyone else pass. The first marked observer is indifferent, the second marked observer strictly prefers passing, and the false claimant is indifferent. Every observer information set has positive reach because $d<1$ and truthful types always claim. Bayes' rule thus supplies all required beliefs. This attains the lower bound.

### What changes when simultaneous observers may specialize by seat?

The infimum over **all** simultaneous Bayesian Nash equilibria is also $\min\{1,L/G\}$. Given the other marked observer’s check rate $q_j$, seat $i$ has incentive $\beta(G-Hq_j)-L$. When $\beta<L/G$ this is strictly negative in both seats, so neither checks and $\beta<1$ is impossible. When $G>L$, take the same seat-specific profile as in the sequential construction. Seat one is indifferent and seat two strictly prefers passing since $H d>0$. When $G\le L$, universal claiming and passing attains the bound. Thus in this deal the entire gap between the two infima in the proposal disappears once simultaneous observers can specialize by seat.

## Exact example and verification

For $\delta=19/243$ and $b=1/6$, the two equilibrium profiles are:

| Protocol | Bluff rate of the unmarked claimant | First marked observer checks | Second marked observer checks if reached | Detection given a bluff |
| --- | ---: | ---: | ---: | ---: |
| Simultaneous, symmetric | 143/171 | 1/10 | 1/10 | 19/100 |
| Sequential or asymmetric simultaneous, minimum bluff rate | 143/181 | 19/100 | 0 | 19/100 |

The [Lean certificate](ThreeSeat.lean) enumerates the three physical deals, computes payoffs from the original transfers, and checks both pure deviations for every observer, signal and protocol, along with the false claimant's indifference. Utility is affine in a player's own mixing probability, so checking the endpoints suffices. Run `lean ThreeSeat.lean` with Lean 4.36.0. The parameterized infimum theorem above is a mathematical proof. The Lean file checks the displayed instance's best replies and detection rates. It is an independent certificate for this subcase, outside the upstream submissions queue.

The [four-card follow-up](four-card/README.md) solves the two-mark comparison and gives a counterexample to the universal ordering with three marks. Its [Lean disproof](four-card/exact/README.md) verifies the counterexample against the full reference declaration.

The original proposal credits Aviad Rozenhek and Gemini 4 Neon. This research note and Lean certificate were prepared with OpenAI Codex. Related work on timing and volunteering and on competitor reports provides context for the comparison. [Original definitions](https://github.com/aviadr1/game-theory-lean/blob/main/docs/lefttosolve/statements/challenge-enforced-protocol-deterrence.lean) · [Weesie, 1994](https://doi.org/10.1177/0022002794038003008) · [Berentsen, Brügger and Loertscher, 2008](https://doi.org/10.1016/j.ejpoleco.2007.12.002)
