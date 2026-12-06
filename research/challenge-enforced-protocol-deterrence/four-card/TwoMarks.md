# Exact minimum bluff rates with two marked cards

Use the [four-card model and payoff notation](README.md) with two marked and two unmarked cards. The players’ mark patterns contain either one or two marks. The six possible patterns have equal prior probability. Conditional on the claimant being false, the observers' marks are 01, 10 and 11 with equal probability.

For a **marked** observer, the false deals have other-observer signals 0 and 1; the sole true deal has signal 0. For an **unmarked** observer, the sole false deal has other-observer signal 1; the two true deals have signals 0 and 1. Each false deal receives the extra likelihood factor β when a claim is heard.

## Sequential minimum

Write $B=L/(2G)$. We have $0<B<1$ since $2G-L=2b+3\delta/2>0$. Suppose $\beta<B$. On its sole false deal, the first unmarked observer can gain at most $\max(G,2b)\le2G$ by calling: if the rival would call, taking priority gains the full difference $2b$ between the selected and unselected payoffs. Calling costs at least $L$ on each true deal. Thus the first unmarked observer strictly passes.

If the first marked observer checks with probability $a$, the second marked observer, after a pass, faces false weight $\beta(2-a)$ and true weight 1. The second unmarked observer faces false weight $\beta(1-a)$ and true weight $2-a$. Both information sets have positive reach. Both observers strictly pass at $\beta<B$. The first marked observer's incentive then equals $2\beta G-L<0$. Universal passing contradicts $\beta<1$.

For attainment take $\beta=B$ and let only the first marked observer check with probability $a=3d/2$. This lies in $(0,1)$ because $d<1/3$. The false claimant faces detection $(2/3)a=d$, and the first marked observer is indifferent. The first unmarked observer strictly passes by the preceding bound, valid also at equality because $2\beta G=L<2L$. The second marked observer strictly passes since $\beta(2-a)G<L$. The second unmarked observer strictly passes as well. Hence $\inf_{\rm seq}\beta=B$.

## Symmetric simultaneous minimum

Set $q_*=2-\sqrt{4-3d}$. A policy where only marked observers check with probability $q$ detects a fraction $(4q-q^2)/3$ of bluffs. This is strictly increasing on $[0,1]$, and $q_*$ is its unique root at detection $d$.

For $\beta\le L/G$, an unmarked observer strictly passes regardless of the rival's policy. On its one false deal the advantage is at most $G$, since joining an existing volunteer gains only $b$. On each of its two true deals, the cost is at least $L-1/12$. The total advantage is therefore at most $L-2(L-1/12)<0$.

When unmarked observers pass and marked observers check with probability $q$, a marked observer’s incentive is $\beta(2G-Hq)-L$. Thus $B_s=L/(2G-Hq_*)$ supports the symmetric profile $q=q_*$. We have $B_s\le L/G$ since $Hq_*<G$. Also $q_*\le d$ since $(4q-q^2)/3\ge q$ on $[0,1]$. Consequently $Hq_*\le Hd=\delta/2$, and $2G-Hq_*>L$, giving $B_s<1$.

To exclude every smaller equilibrium rate, suppose $\beta<B_s$. The unmarked type passes by the preceding bound. If $\beta=0$ the marked type strictly passes and a false claimant could profit. If $0<\beta<B_s<1$, claimant indifference forces $q=q_*$. That check probability is interior, while $\beta(2G-Hq_*)-L<0$, a contradiction. This proves $\inf_{\rm sym\ sim}\beta=B_s>B$.

For a rational example take $\delta=19/168$, $b=0$. The sequential minimum is $31/50$ and the symmetric simultaneous minimum is $31/45$. The checking probabilities on a marked card are $19/50$ for the first sequential observer, zero for the second and $1/5$ for each simultaneous observer. Both detect $19/75$ of attempted bluffs. [Lean witness checks](FourCard.lean)
