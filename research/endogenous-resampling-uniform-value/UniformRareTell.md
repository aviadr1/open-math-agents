# How long does a rare tell take to matter?

In the [rare-tell stopping game](RarePrivateTell.md), a previous private key lets the minimizing player decipher a tell of strength $0<s\le1$ with probability $0<\delta<1$ in each live round after the initial blank. Write $v=-s/(1+2s)$ and $m_*=(1+s)/(1+2s)$. The maximizer follows its private bit with probability $m_*$. This secures $v$ for every horizon on both continuation and absorption, by the conditional payoff calculation in the discounted proof. At the initial blank it can follow its bit with certainty.

**Theorem.** The game has uniform value $v$. An explicit minimizing strategy using one real score and the previous key works for every sufficiently long horizon simultaneously. For fixed $s$ and accuracy $0<\varepsilon<|v|$, the horizon required to secure $v+\varepsilon$ has order $1/\delta$ as the tell becomes rare. The known-horizon value also has an exact scalar recursion and an explicit crossover profile.

## Known horizon

Let $W_n$ be the average value with $n$ stages remaining just before a fresh draw, and set $W_0=0$. From the initial blank the value is $(n-1)W_{n-1}/n$. At every reached pre-draw history the fresh bit and deciphered signal have the same joint law. By bit-flip symmetry and concavity the maximizer can use the same matching probability $m$ at either bit. The conditional continuation payment is $c(m)=[m-1+(n-1)W_{n-1}]/n$. On a blank either guess pays zero, and on a tell the better guess pays $-s|2m-1|$. Taking $m\ge1/2$ weakly improves continuation relative to $1-m$ and keeps the best guess payoff fixed. Optimizing the two-piece linear payoff gives
$$
W_n=\begin{cases}
(1-\delta)(n-1)W_{n-1}/n-\delta s, & \delta\le (1+2ns)^{-1},\\
[2s(n-1)W_{n-1}-s]/(1+2ns), & \delta\ge (1+2ns)^{-1}.
\end{cases}
$$
Indeed $v\le W_{n-1}\le0$, using the matching rule and the option always to continue. Hence the intersection of $c(m)$ and $s(1-2m)$ lies in $[1/2,1]$. Below the intersection both messages continue. Above it only a blank continues and the slope is $(1-\delta)/n-2s\delta$. Choose $m=1$ in the first regime and the intersection in the second. For an upper guarantee that works before any private past, stop only on tells with total probability $h=\min(\delta,(1+2ns)^{-1})$ and guess the deciphered bit. Then the one-step expression is $(1-h)c(m)+hs(1-2m)$ for the opponent's unconditional pre-draw matching probability, even for an asymmetric or history-dependent response. The two bounds match. This justifies the same continuation value after every live history.

For $n\le k=\lfloor (1/\delta-1)/(2s)\rfloor$, the first recursion sums to
$$W_n=-s\left[1-\frac{(1-\delta)(1-(1-\delta)^n)}{n\delta}\right].$$
Beyond $k$, each step multiplies the preceding difference $W_{n-1}-v$ by $(n-1)/(n+1/(2s))$. Thus if $\delta\downarrow0$ and $n\delta\to u>0$, set $u_0=1/(2s)$ and $f(u)=-s[1-(1-e^{-u})/u]$. The limiting finite-horizon value equals $f(u)$ for $u\le u_0$ and
$$v+[f(u_0)-v](u_0/u)^{1+1/(2s)}$$
for $u>u_0$. This follows by summing the logarithms of the gap multipliers, each equal to $-(1+1/(2s))/n+O_s(n^{-2})$ after taking logs. The initial blank changes the limit by zero.

## One strategy for all horizons

The minimizer continues at the initial blank. At a later live pre-draw history, let $d=m-m_*$ for the maximizer's conditional matching probability $m$ given both past histories. Continuing has expected current excess over $v$ equal to $d$. Guessing the deciphered bit on a randomly accepted tell has expected absorbing excess $-2s d$. The minimizer needs no access to $m$.

Fix $0<\varepsilon<1$ and put
$$H=\delta/2,\quad f_{\max}=H/(1-H),\quad \eta=\varepsilon s\delta/16,\quad
f(z)=f_{\max}\exp(\eta\min(z,0)),\quad F(z)=\int_{-\infty}^z f(w)\,dw.$$
Start the score at $z_0=\eta^{-1}\log[\eta\varepsilon/(8s f_{\max})]<0$, so $F(z_0)=\varepsilon/(8s)$. At current score $z$, set $h=f(z)/(1+f(z))\le H$. On a tell, stop with fresh probability $h/\delta$ and guess the deciphered bit $M$. Otherwise continue. After seeing the public action $A$ upon continuation, add to the score
$$Y=\frac{1-h}{s(\delta-h)}\mathbf 1_{\rm tell}
\left(\mathbf 1_{A=M}-(1-s)/2-sm_*\right),$$
interpreted as zero on a blank. Conditional on the past and continuation the tell probability is $(\delta-h)/(1-h)$, and its match probability is $(1-s)/2+sm$. Thus $\mathbb E Y=d$, $|Y|\le B=2/(s\delta)$, $\mathbb E|Y|\le1/s$, and $\mathbb E Y^2\le2/(s^2\delta)$ under that conditioning.

**Expected cost of absorption.** For $|y|\le B$,
$$F(z+y)-F(z)\le f(z)y+\tfrac12\eta e^{\eta B} f(z)y^2,$$
by the Lipschitz bound on $\log f$ and integration. Write $I_t$ for being alive at the start of stage $t$, and use $z_t,h_t,d_t$ just before that draw. The expected increase of $F$ over continued steps in any prefix is at most
$$\sum_t\mathbb E[I_t h_t d_t]+L\sum_t\mathbb E[I_t h_t],\qquad
L=\eta e^{\eta B}/(s^2\delta)\le\varepsilon/(8s).$$
Here $(1-h)f=h$. The same expected increase is at least $-F(z_0)$ by telescoping: at a stop retain the current score and freeze it thereafter, so its final potential is nonnegative. At most one stop occurs, hence $\sum\mathbb E[I_t h_t]\le1$. The sum of expected absorbing excesses at stop times in every prefix is consequently at most $2s(F(z_0)+L)\le\varepsilon/2$. Averaging these prefix bounds accounts exactly for all stages spent at an absorbing payoff, including the stop stage.

**Expected cost of continuing.** The expected sum of current excesses on continued steps is the expected final frozen score minus $z_0$. Its positive part at any time is bounded pathwise by $B$ plus the sum of absolute continued increments taken from nonnegative scores. A crossing from a negative score overshoots by at most $B$. Each pre-draw nonnegative score has stopping hazard $H$, so the sum of its live visit probabilities is at most $1/H$. Conditional expectation bounds the expected positive score by $B+1/(sH)$. Altogether the expected average payoff from the specified initial stage is at most
$$v+\varepsilon/2+\frac{1+|z_0|+4/(s\delta)}n.$$
The initial blank costs at most one unit of excess. Since $|z_0|\le16\log(128/\varepsilon^2)/(\varepsilon s\delta)$, this is a uniform finite-horizon guarantee on the stated scale. Averaging the finite-horizon guarantees with weights $(1-\gamma)^2 n\gamma^{n-1}$ gives the corresponding patient discounted guarantee for the same strategy.

**Necessity of the time scale.** If the maximizer always follows its bit, continuation pays zero, a guess on a blank has conditional expected payoff zero, and a guess on a tell has expected payoff at least $-s$. Couple in fresh tell flags even after stopping. By calendar stage $t$ the chance that any tell has been available is at most $(t-1)\delta$. A guess on a blank contributes zero in expectation over all subsequent absorbing rounds as well. Hence the maximizer guarantees at least $-s\delta(n-1)/2$ on the $n$-stage average. A minimizer securing $v+\varepsilon<0$ therefore needs $n\ge1+2(|v|-\varepsilon)/(s\delta)$. The upper and lower bounds match in their dependence on tell frequency for fixed strength and accuracy.

The score is an unbounded-memory strategy in the mathematical model. Uniformity here concerns this fixed family of games and the horizon, with $s,\delta$ known to the players. The general private-kernel convergence proposal remains open.

[Reproducible check](check_uniform_rare_tell.py). Exact arithmetic independently optimizes the finite stage game in 720 Bellman steps and checks the conditional signal estimator and moment bounds in 144 cases. The horizon-independent guarantee is a written proof.
