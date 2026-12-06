# What survives at zero bounty with more than one unmarked card?

Consider the proposal’s three-seat game with $D=k+\ell$ cards, $k\ge2$ marked and $\ell\ge2$ unmarked, and $b=0$. Each seat gets one card. A false claimant can gain $\delta\in(0,1/6)$ if accepted. Passing on a bluff may let the other observer catch it. Because the bounty is zero, both observers receive the same payoff when a bluff is caught. [Original payoff definitions](https://github.com/aviadr1/game-theory-lean/blob/7cc685173fc86103061b3937f1ac6fa5b303a048/docs/lefttosolve/statements/challenge-enforced-protocol-deterrence.lean)

Set $H=1/6+\delta/2$, $L=1/3-\delta/2$, $K=1/12$, $d=\delta/(1/3+\delta)$, and define

$$
B=\frac{(k-1)L}{\ell H},\qquad r=\frac{k}{D-1}.
$$

Here $B$ makes the most informative observer indifferent as a sole checker. The number $r$ is the probability that a given observer holds a mark conditional on a false claimant. The number $d$ is the false claimant’s break-even detection probability.

**Theorem.** Every symmetric simultaneous BNE and every sequential PBE has bluff rate at least $\min(1,B)$. If $B\ge1$, both minima equal one. If $B<1$ and $r\ge d$, the sequential minimum is exactly $B$ and the symmetric simultaneous minimum is **strictly greater** than $B$. In particular the proposed ordering holds for every allowed claim gain when $r\ge1/3$, because $d<1/3$. The theorem also covers sparse marks whenever the claim gain is small enough that $d\le r$. When $B<1$ and $r<d$ the common lower bound still holds, but its attainability and the ordering need further analysis.

## A bound that allows arbitrary signal-dependent checking

Write $t=1$ for a marked observer and $t=0$ for an unmarked one. Before the claimant acts, the odds of a false versus a true claimant, conditional on the observer's own signal, are $O_1=\ell/(k-1)$ and $O_0=(\ell-1)/k$. On observing a claim multiply these odds by $\beta$. Thus $O_0<O_1$ and $B=L/(O_1H)$.

In the simultaneous game let $x_F,x_T$ be the other observer’s probabilities of volunteering conditional on the focal signal and respectively a false or true claim. The check advantage, in units of the truthful deal mass, is

$$
\Delta_t=\beta O_t H(1-x_F)-L+Kx_T.
$$

On a caught bluff, joining an existing volunteer gains zero. On truth, volunteering when someone else volunteers costs $1/4-\delta/2$ compared to $L$ when acting alone. The difference is $K$.

For a marked *rival* the likelihood under truth is at most that under a bluff. For an unmarked rival, the truth-to-bluff likelihood ratio conditional on the focal signal is $\ell/(\ell-1)$ for $t=1$, and $(\ell-1)/(\ell-2)$ for $t=0$ when $\ell>2$. Hence $x_T\le2x_F$ for **any** rival policy except possibly at $(t,\ell)=(0,2)$. This comparison does not assume that observers check more frequently on a marked card.

For $\beta\le B$, we have $\beta O_tH\le L$. Thus $\Delta_t\le -(L-2K)x_F$, with $L>2K$. If $x_F>0$ the incentive is strictly negative. If $x_F=0$ it is also strictly negative whenever $\beta<B$, or $t=0$ and $\beta=B$. In the exceptional case $(t,\ell)=(0,2)$, one instead has $O_0/O_1<1/2$, so $\Delta_0\le L/2-L+K<0$. These bounds cover all types. [ZeroBountySignals.lean](exact/ZeroBountySignals.lean) checks the strict payoff inequalities over the reals, including the exceptional case. The finite-deck likelihood argument and equilibrium theorem are proved here in the text.

If $\beta<\min(1,B)$, both observer types pass and a false claimant strictly prefers to claim. If $\beta=B<1$, unmarked observers still pass. Any positive symmetric marked check rate gives the marked observer $x_F>0$, since the other observer can also hold a mark on a bluff ($k\ge2$). This would make checking strictly unprofitable. Again every observer passes, contradicting $\beta<1$. The symmetric equilibrium set is compact and nonempty, so exclusion of its endpoint gives a strict bound on its minimum. For existence, on the cube of the three behavioral probabilities map each probability $p$ to its projection onto $[0,1]$ after adding its pure-action payoff difference. Use the gain for a single observer deviating against the common policy, evaluated separately at each signal, and the gain from claiming for the false type. The differences are continuous after weighting by true deal mass as above. Brouwer gives a fixed point, and the fixed-point conditions are exactly the three best replies. Their closedness also gives compactness.

## Sequential attainment

At any first-seat signal the gain on a false claim is at most $H$, whatever the second seat would do. On a true claim, calling costs at least $L$ since the bystander payoff exceeds the payoff from universal acceptance. If $\beta<\min(1,B)$ the first observer therefore strictly passes on either signal. This first pass conveys no information. The second observer strictly passes by the same pivotal comparison. The false claimant would strictly prefer to claim. If $B\ge1$ then universal claiming and passing attains one under either protocol.

Now take $B<1$ and $r\ge d$. Set $\beta=B$ and let only the first marked observer volunteer with probability $a=d/r\le1$. The detection rate is $d$, so the claimant is indifferent. The first marked observer is indifferent and the first unmarked observer strictly passes. Fix either second-seat signal. Conditional on it, the chance that the first card is marked is higher by exactly $1/(D-2)$ under a bluff than under truth. A first pass therefore reduces the posterior odds of a bluff, making the last observer strictly prefer passing. The pass is reached with positive probability on a true deal at either signal, including when $a=1$, because $\ell\ge2$. This gives a PBE at $B$.

## An exact five-card example

Take $D=5,k=2,\delta=29/363$. Both observer signals allow a bluff. The sequential minimum is $71/150$ (47.33%); the symmetric simultaneous minimum is $71/140$ (50.71%). Here $H=25/121$, $L=71/242$, $r=1/2$ and $d=29/150$. Only the first marked observer checks sequentially, with probability $29/75$.

For the simultaneous game, at any $\beta\le71/140$ the unmarked observer passes regardless of the rival's policy because $O_0=1$ and $\beta H-L+K<0$. If only marked observers check with probability $q$, detection conditional on a bluff is $q-q^2/6$. For an interior claimant the unique feasible check rate is therefore $q=1/5$. On truth a marked observer faces an unmarked rival; on a bluff its rival is marked with probability $1/3$. The marked observer's indifference gives $3\beta H(1-q/3)=L$, or $\beta=71/140$. The resulting profile is an equilibrium. The calculation excludes every lower positive bluff rate, and the common lower bound excludes zero.

[The companion check](verify_five_cards.py) enumerates all ten positions of the two marks, includes the undealt cards, and verifies all pure deviations at each reached information set with exact fractions. It checks both profiles; the exclusion of better equilibrium rates is the mathematical proof above.
