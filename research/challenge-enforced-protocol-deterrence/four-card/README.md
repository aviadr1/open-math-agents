# A four-card counterexample to sequential deterrence

Three players receive one card each and the fourth stays hidden. Changing the number of marked cards from two to three can reverse which challenge protocol sustains less bluffing, with the bounty and all payoffs fixed. The proposed universal ordering fails in the three-mark deck.

## Target and result

The [upstream proposal](https://github.com/lefttosolve2/open-math-agents/pull/194758) asks whether the infimum of the false type’s claim rate over sequential perfect Bayesian equilibria is always at most its infimum over symmetric simultaneous Bayesian Nash equilibria. Use its payoff table, including uniform selection when both simultaneous observers volunteer. A genuine claimant must claim. A false claimant earns δ on acceptance, loses 1/3 on detection, and can pass for zero. An unchallenged observer receives −δ/2. When the claim is false the selected and unselected observers receive 1/6+b and 1/6−b respectively. When it is true they receive −1/3 and 1/6−δ. [Original statement and payoff definitions](https://github.com/aviadr1/game-theory-lean/blob/main/docs/lefttosolve/statements/challenge-enforced-protocol-deterrence.lean)

Set $n=3,D=4,k=3,\delta=19/243,b=2$. These parameters satisfy all bounds in the proposal, which allows any nonnegative bounty. Then

$$
\inf_{\rm sym\ sim}\beta\ \le\ \frac{5639}{21240}\ <\
\frac{143}{536}\ =\ \inf_{\rm seq}\beta .
$$

The rational gap displayed here is $463/355770$. The lower bound on sequential bluffing ranges over every equilibrium, including those with different policies by seat. Both witness profiles have positive reach at every observer information set. The high bounty makes the nonselected observer's payoff negative on a caught bluff, as permitted by the stated transfers.

## Proof for three marks

Let $L=1/3-\delta/2$, $H=1/6+\delta/2$, $G=b+H$ and $d=\delta/(1/3+\delta)$. Calling alone on a bluff gains $G$ relative to universal acceptance. Calling alone on a true claim costs $L$. A false claimant is indifferent precisely when detection has probability $d$.

The unique unmarked card is equally likely to be in the hand of the claimant, either observer, or the reserve. An unmarked observer on path knows the claim is true and strictly prefers passing. Given a marked observer and a claim, the four possibilities reduce to three deals with relative weights $\beta,1,1$. In the false deal the other observer is marked. In the two true deals the other observer is respectively unmarked and marked.

**Simultaneous witness.** Let unmarked observers pass and marked observers check independently with probability $q=1-\sqrt{1-d}$. On a bluff the gain from volunteering is $G$ if the rival passes and $b$ if the rival volunteers, since the observer then receives half the difference between the selected and unselected payoffs. On a true claim with a volunteering rival, the cost of volunteering falls from $L$ to $1/4-\delta/2$, a saving of $1/12$. The marked observer's check advantage, up to positive normalization, is therefore

$$
\beta(G-Hq)-2L+q/12.
$$

Here $L=143/486$, $H=50/243$, $G=536/243$, $d=19/100$, and $q=1/10$. The advantage vanishes at $\beta=5639/21240$. Detection is $1-(1-q)^2=d$, so the claimant also optimizes. This symmetric BNE suffices for the upper bound on the simultaneous infimum.

**Sequential lower bound.** Write $a$ for the first marked observer's check rate. The first unmarked observer must pass. If a marked second observer hears a pass, the false deal has weight $\beta(1-a)$ and the two true deals have combined weight $2-a$. This information set has positive reach even if $a=1$. The last observer's incentive has the sign of

$$
\beta(1-a)G-(2-a)L.
$$

Suppose $\beta<2L/G$. For $a<1$, the positive term is strictly less than $2(1-a)L\le(2-a)L$. For $a=1$ the incentive equals $-L$. Thus the second marked observer passes. The first marked observer can gain only $G$ on a false claim by checking, since the second marked observer would pass. On either true deal, passing gives at least $-\delta/2$, even if an off-path unmarked observer would call. Checking costs at least $L$ on each of those two deals. Its advantage is at most $\beta G-2L<0$. The first marked observer therefore passes too. A bluff is never caught, so a false type strictly prefers to claim. That contradicts $\beta<2L/G=143/536<1$.

**Attainment.** Set $\beta=2L/G$. Only the first marked observer calls, with probability $d$. This observer and the false claimant are indifferent. The last marked observer’s incentive is $-dL<0$. Both unmarked types pass, and Bayes' rule applies at all information sets.

**Why the ordering reverses.** In the simultaneous game, the chance of sharing responsibility for a mistaken check changes the marked observer's incentive. With three marks there is a true deal in which both observers are marked. The $q/12$ term records exactly this event. At the sequential floor the simultaneous incentive equals $q(1/12-2LH/G)$, positive when $G>24LH$. The same construction gives a family of counterexamples for every $0<\delta<1/6$ and $G>\max(2L,24LH)$: its simultaneous indifference rate $(2L-q/12)/(G-Hq)$ is positive and strictly below $2L/G<1$.

## Control with two marks

Now keep the same rules but use $k=2$. Neither observer signal certifies truth. The [companion derivation](TwoMarks.md) gives, for every admissible $\delta,b$,

$$
\inf_{\rm seq}\beta=\frac{L}{2G}
\quad<\quad
\frac{L}{2G-H(2-\sqrt{4-3d})}=\inf_{\rm sym\ sim}\beta .
$$

In particular both directions occur at $n=3,D=4,\delta=19/243,b=2$ by changing only $k$. The three-mark reversal refutes the original universal statement. A comparison restricted to smaller bounties, or to alternative funding rules, is a different research question.

## More than three players

The [table-size theorem](ManySeats.md) extends the reversal to every $n\ge3$ for suitable finite parameters and gives an explicit four-player example. Its proof identifies when sharing the risk of a mistaken challenge outweighs competition for the bounty.

## Where the original ordering holds

For decks with exactly one unmarked card, the [bounty boundary](BountyBoundary.md) characterizes the minimum bluff rate under both protocols for all allowed bounties, including pooling. The original ordering holds at zero bounty throughout this family. At three seats, four cards and δ = 19/243 it reverses exactly when b > 24550/19683.

The [three-seat zero-bounty theorem](ZeroBountySeveralMarks.md) extends the comparison to decks with several unmarked cards, gives conditions for strict sequential deterrence, and works out a five-card example.

## Verification and submission status

[FourCard.lean](FourCard.lean) enumerates all four-card deals with the specified number of marks. Its `sequential_floor` theorem proves the three-mark lower bound from the reach-weighted best-reply inequalities over any linearly ordered commutative ring satisfying Lean's ordered-ring interface. This includes real-valued probabilities. Using ex ante weights drops constraints at zero-reach nodes; proving the bound for this larger class covers every PBE. The file also checks both three-mark witnesses and a two-mark numerical example using exact rational arithmetic. Every best reply compares the two pure actions; expected payoff is affine in the actor’s own mixing probability.

Run `lean FourCard.lean` with Lean 4.36.0 and its standard library. The [exact-statement disproof](exact/README.md) compiles against the original reference definitions on the pinned Mathlib toolchain. It verifies both equilibria, the universal sequential lower bound and the strict comparison of real infima. Research and certificates prepared with OpenAI Codex.
