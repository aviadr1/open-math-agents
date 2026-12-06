# The reversal occurs at every table size

**Theorem.** For every $n\ge3$ there is a deck, an admissible claim gain and a finite nonnegative bounty for which a symmetric simultaneous equilibrium has a strictly lower false-claim rate than **every** clockwise sequential PBE. It suffices to take one unmarked card in a deck of size $D\ge n+1$ with $D-2>(n-2)^2$. This is an existence result over bounties and deck sizes in the [original model](https://github.com/lefttosolve2/open-math-agents/pull/194758).

Write $m=n-1$ for the number of observers. Conditional on a bluff all observers are marked. Use the original payoff table and set

$$
H=\frac1{nm}+\frac\delta m,\quad G=H+b,\quad
L=\frac1n-\frac\delta m,\quad
A=\frac1m-\frac\delta{m-1},\quad B=\frac{mb}{m-1}.
$$

Calling alone gains $G$ on a false claim and costs $L$ on a true one. When someone else also volunteers, being selected instead of remaining a bystander costs $A$ on truth and gains $B$ on a bluff. On a true claim, receiving the bystander payoff is strictly preferable to quiet acceptance throughout the allowed range $0<\delta<1/(nm)$. Hence a reached unmarked observer, who knows the claim is true, always passes.

## The sequential minimum

If $\beta_0=(D-2)L/G<1$, the sequential infimum equals $\beta_0$. To see the lower bound, fix an arbitrary PBE. Write $a_j$ for observer $j$'s probability of challenging on a marked card after the earlier passes. Write $p_i=\prod_{j<i}(1-a_j)$ for the probability of reaching observer $i$ on a false claim.

If $p_i>0$, a marked observer at $i$ assigns unnormalized weight $\beta p_i$ to the false deal. There are $D-2$ true deals compatible with the observer’s mark, indexed by the location of the single unmarked card other than the observer or the claimant. Each has reach probability at least $p_i$. If an earlier seat is unmarked in such a deal, it reaches its decision with positive probability and passes for sure. This replaces one factor $1-a_j$ by one. All other earlier factors stay the same.

If $p_i=0$, let $j<i$ be the first marked seat that calls with certainty upon being reached, meaning $a_j=1$. Consider the true deal with the unmarked card at seat $j$. Earlier passes have positive probability, and $j$ passes on its unmarked card. After that pass no false deal has positive reach. At the next seat the on-path marked observer knows the claim is true and strictly passes, whatever later observers would do. Induction carries this true history to every later seat. In particular every marked decision with $p_i=0$ is reached on a true claim and strictly passes.

Now suppose $\beta<\beta_0$. Work backwards over marked observers. Once every later marked observer passes, passing on a false deal leads to acceptance. Calling gains $G$ in that deal. On each true deal calling costs at least $L$ relative to passing, whether or not a later observer calls. Whenever $p_i>0$ the incentive is at most $p_i[\beta G-(D-2)L]<0$. The zero-reach-on-a-bluff case was covered above. Thus all marked seats pass. The false type then strictly prefers claiming, contradicting $\beta<\beta_0<1$.

For attainment let $d=\delta/(1/n+\delta)$ and set $\beta=\beta_0$. Only the first marked observer calls, with probability $d$. This observer and the false claimant are indifferent. At any later marked seat the false weight is $\beta(1-d)$, while the true weight is $(D-2)(1-d)+d$ because the first observer may hold the unmarked card. With later observers passing the check advantage is $-dL<0$. Every information set has positive reach, so Bayes' rule supplies the beliefs.

## The simultaneous witness

Let all marked observers volunteer with probability $q\in(0,1)$, independently, and let unmarked observers pass. Choose

$$
d=1-(1-q)^m,\qquad \delta=\frac{d}{n(1-d)}.
$$

Small positive $q$ yields an admissible $\delta$. A false claimant then faces the break-even detection rate. Write $E_h$ for expectation over $J\sim\mathrm{Binomial}(h,q)$, the number of rival volunteers. Define

$$
f(0)=G,\quad f(j)=B/(j+1)\ (j\ge1),\qquad
t(0)=L,\quad t(j)=A/(j+1)\ (j\ge1).
$$

On a bluff the marked observer's check gain is $F=E_{m-1}f$. The sum of check costs over compatible true deals is

$$
T=(m-1)E_{m-2}t+(D-n)E_{m-1}t .
$$

In $m-1$ such deals the unmarked card is with another observer, whereas in $D-n$ it is undealt. Thus $\beta=T/F$ makes each marked observer indifferent. When $0<T/F<1$ the profile is a symmetric BNE.

It remains to show that $T/F<\beta_0$ is achievable. Define
$P(q)=F/G-T/[(D-2)L]$, with $\delta$ as above. At $q=0$, both ratios equal one. To differentiate at zero, only zero or one rival volunteer matters. The derivative of $E_h g$ from changing the binomial probabilities is $h[g(1)-g(0)]$ at zero. The change in $\delta$ produces no additional first-order term in the normalized expressions because both normalized zero-volunteer payoffs are identically one. Hence, with all constants below evaluated at $\delta=0$,

$$
P'(0)=(m-1)\left(\frac B{2G}-1\right)
      +(m-1)\frac{D-3}{D-2}\left(1-\frac A{2L}\right).
$$

As $b\to\infty$, this converges to

$$
\frac{1}{2m}\left(1-\frac{(m-1)^2}{D-2}\right)>0.
$$

Choose a finite $b$ large enough that $P'(0)>0$ and $\beta_0<1$ at $q=0$. All denominators are positive near zero, so for sufficiently small positive $q$ we have $P(q)>0$, $0<T/F<\beta_0<1$ and $0<\delta<1/(nm)$. The simultaneous profile then witnesses the claimed strict reversal.

## Four players, exact numbers

Take $n=4,D=8,k=7$, $b=3$ and $\delta=1141/27436$. A symmetric check probability of $1/20$ on a marked card gives

| Quantity | Simultaneous witness | Sequential minimum |
| --- | ---: | ---: |
| False claimant's bluff rate | $68011193/148782540$ | $29154/63731$ |
| Probability a bluff is caught | $1141/8000$ | $1141/8000$ |

[The exact enumerator](verify_four_seats.py) reconstructs all eight locations of the unmarked card, enumerates the other observers’ choices for each deviation, checks positive reach, and verifies all best replies under both protocols. Run `python3 verify_four_seats.py`. The table-size theorem is proved above in ordinary mathematics. The [Lean certificate](FourCard.lean) covers the earlier three-seat instance, including its strategic lower bound.
