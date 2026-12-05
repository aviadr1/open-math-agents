# Which bounties reverse the protocol ordering?

With exactly one unmarked card in the deck, the minimum equilibrium bluff rate has a formula under **both** challenge protocols for every permitted bounty. At zero bounty sequential checking always achieves a minimum at least as low as symmetric simultaneous checking. In the four-card counterexample with three marks and claim gain $19/243$, the ordering reverses exactly when $b>24550/19683$ (about 1.247 prize units). At equality the two minima coincide. The unrestricted conjecture allows $b=2$.

## Model and quantities

Use the proposal’s payoff table with $n\ge3$ seats, $m=n-1$ observers, $D\ge n$ cards, $k=D-1$ marks, $0<\delta<1/(nm)$ and $b\ge0$. Every marked claimant claims. The false type gains $\delta$ on acceptance and loses $1/n$ on detection. Its break-even detection rate and the corresponding symmetric marked-observer check rate are

$$
d=\frac{\delta}{\delta+1/n},\qquad q=1-(1-d)^{1/m}.
$$

An unmarked observer sees a truthful claim and strictly prefers passing whenever reached. Relative to letting a claim through, a lone correct check gains $H+b$ and a lone mistaken check costs $L$, where

$$
H=\frac1{nm}+\frac{\delta}{m},\qquad L=\frac1n-\frac{\delta}{m},\qquad W=(D-2)L.
$$

On a truthful claim the selected observer gets $-1/n$, and an unselected observer gets $1/(nm)-\delta/(m-1)$. Their difference in favor of being unselected is $A=1/m-\delta/(m-1)>0$. Let $J_h$ be binomial with parameters $h,q$, and put $t(0)=L$, $t(j)=A/(j+1)$ for $j\ge1$. Define

$$
\begin{aligned}
u&=(1-q)^{m-1},\\
v&=u+\frac{m}{m-1}\sum_{j=1}^{m-1}\frac{\Pr(J_{m-1}=j)}{j+1},\\
c&=\frac{(m-1)\mathbb E[t(J_{m-2})]+(D-n)\mathbb E[t(J_{m-1})]}{W}.
\end{aligned}
$$

These three constants depend on the deck and the claim gain alone. On a bluff, volunteering alone gains $H+b$. Joining $j\ge1$ existing volunteers gains $bm/[(m-1)(j+1)]$, since selection is uniform. Thus $Hu+bv$ is the marked observer's check gain on a bluff. On a true claim, the unique unmarked card can be with any other observer ($m-1$ locations) or in the undealt pile ($D-n$). The summed cost across these deals is $Wc$. In particular $c>u$: a true deal with the card at another observer occurs with positive weight, and its probability of zero rival volunteers is $(1-q)^{m-2}>u$. All other true deals have zero-volunteer probability at least $u$, and their costs with volunteers are nonnegative.

## Both minima, including pooling

The infima in the proposal are attained and satisfy

$$
\beta_{\rm seq}^*=\min\!\left(1,\frac W{H+b}\right),\qquad
\beta_{\rm sym\ sim}^*=\min\!\left(1,\frac{Wc}{Hu+bv}\right).
$$

**Sequential.** For any $\beta<\min(1,W/(H+b))$, the backwards argument in the [table-size proof](ManySeats.md) makes every marked observer pass. Earlier passes have probability $p$ on a false deal and at least $p$ on each of the $D-2$ compatible true deals. If a positive-probability false path is cut off by a sure checker, put the unmarked card at the first such observer. That true history reaches all subsequent marked observers, who know the claim is true and pass. These arguments also apply when $D=n$, because this true history uses a dealt card. The false type now strictly wants to claim, a contradiction. When $W<H+b$, setting $\beta=W/(H+b)$ and having only the first marked observer check with probability $d$ attains the bound. When $W\ge H+b$, all types of claimant claim and all observers pass. At every marked information set checking gains $H+b-W\le0$, and Bayes' rule applies throughout.

**Symmetric simultaneous.** Let $r$ be the common marked check rate. If $\beta=0$, a marked observer knows a claim is true and strictly prefers passing, after which a false claimant could profit. If $0<\beta<1$, claimant indifference forces $r=q$. Since this is an interior check rate, observer indifference forces $\beta=Wc/(Hu+bv)$. Conversely this profile is an equilibrium whenever that ratio is at most one.

If the ratio is at least one, consider $\beta=1$. The marked observer's incentive at $r=q$ is $Hu+bv-Wc\le0$. If its value at $r=0$ is nonpositive, take $r=0$. Otherwise continuity of the finite binomial payoff sums gives a zero on $(0,q]$. Either construction is a best reply for the observers, and detection is at most $d$, so the false claimant weakly prefers claiming. This proves attainment at one and closes the boundary case.

## The exact reversal criterion

A strictly lower **simultaneous** minimum requires its uncapped rate to beat both one and the competing uncapped rate. Clearing positive denominators gives two strict inequalities:

$$
Wc<Hu+bv,\qquad H(c-u)<b(v-c).
$$

If $v\le c$, no allowed bounty reverses the ordering. If $v>c$, reversal holds exactly when

$$
b>\max\!\left\{\frac{Wc-Hu}{v},\frac{H(c-u)}{v-c}\right\}.
$$

The first threshold accounts for pooling. The second compares the observers’ incentives at the claimant's break-even detection rate. Because $c>u$ and $H>0$, zero bounty always gives $\beta_{\rm seq}^*\le\beta_{\rm sym\ sim}^*$ in this deck family.

For $n=3,D=4,\delta=19/243$ the constants are $W=143/243$, $H=50/243$, $u=9/10$, $v=1$, and $c=5639/5720$. The two thresholds are respectively $3839/9720$ and $24550/19683$. [BountyThreshold.lean](exact/BountyThreshold.lean) checks the capped-rate comparison over the reals, its zero-bounty corollary, and this numerical specialization. The derivation from the game to the two rate formulas is the mathematical argument above. [Disproof.lean](exact/Disproof.lean) separately verifies the original proposal’s failure at $b=2$ directly from its definitions.

The [multiple-unmarked-card result](ZeroBountySeveralMarks.md) proves the zero-bounty ordering for three seats when one marked observer can supply the claimant’s break-even detection rate. Low mark prevalence beyond that condition remains open here.
