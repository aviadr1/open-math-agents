# The discount scale at which a periodic redraw changes the value

Use the [periodic private reinitialization game](PeriodicPrivateReinitialization.md), with ordinary acceptance probability $0<e<b<1$, letter probability $q\in(0,1)$, and test probability $d>0$. Let $H$ be the redraw period, $\lambda=1-\gamma$ the current-stage weight, and $V(\lambda,H)$ its discounted value from a live boundary. A rare private test can reveal the higher bias $b$ until the first natural renewal of each block. Which fraction of the block must the sender protect?

**Theorem.** Take any sequence $\lambda\downarrow0$, $H\to\infty$ for which
$$ f=\lim\min\!\left(1,\frac{\log_{1/q}(1/\lambda)}{H}\right) $$
exists. Then $V(\lambda,H)\to L(f)$, where
$$ L(f)=\min\!\left\{-\frac{1}{2+f/b+(1-f)/e},\;-\frac{f}{2+f/b}\right\}. $$
Thus the endpoint values are $v(e)$ and $v(b)$. If $2eb/(b-e)<1$ there is an interior change of strategy at $f=2eb/(b-e)$. Above it the receiver needs to stop only on tests of the higher strength. For $e=1/4,b=3/4$ this change occurs at $f=3/4$. The period grows while the transition tables, priors and rewards are fixed.

## Sender guarantee

For $s\in\{e,b\}$ and candidate $l\le0$, set
$$ m_s(l)=\min(1,(1-l/s)/2),\qquad c_s(l)=m_s(l)-1. $$
Matching the target with fresh probability $m_s(l)$ guarantees at least $l$ on any guess of bias at most $s$. A continuation pays $c_s(l)$ in expectation even conditional on the choice to continue. The equation $l=x c_b(l)+(1-x)c_e(l)$ has a unique root on $[v(b),v(e)]$ for $0\le x\le1$: its right side is continuous and nonincreasing and brackets the diagonal at the endpoints. Solving with $c_e(l)<0$ and $c_e(l)=0$ yields the two branches displayed in the theorem, with the smaller one applying. The high constraint is always active since $-v(b)<b$.

Set $K=\min(H,\lceil\log_{1/q}(1/\lambda)\rceil)$ and $l=L(K/H)$. Use $m_b(l)$ in the first $K$ phases of each block and $m_e(l)$ afterwards. A guess outside the higher-strength interval can violate the guarantee only on a test at $k\ge K$ preceded since the boundary by $k-1$ letters. For $K<H$ the total discounted probability of such a stop is at most
$$ \frac{d q^{K-1}}{(1-q)(1-\gamma^H)}, $$
by summing over the exogenous mode stream; for $K=H$ it is zero. This tends to zero since $q^K\le\lambda$ when $K<H$ and $\lambda/(1-\gamma^H)\le\lambda+1/H$. It covers the whole discounted cost of harmful absorption, not just its instantaneous stage reward.

All realized continuation dates form a prefix. Replacing their rewards in expectation by the prescribed $c_s(l)$ is valid because the fresh matching coin is independent of the receiver's current information and decision. The periodic sequence $c_s(l)-l$ has zero mean, hence all its prefix sums have absolute value at most $2H$. Summation by parts bounds the absolute contribution of *any stopped discounted prefix* by $2\lambda H$. Thus if $f>0$, then $H=O(\log(1/\lambda))$, and the sender secures $L(f)-o(1)$.

For $f=0$, allow $\lambda H$ to be large. Use $m_b(v(e))$ on the first $K$ positions and $m_e(v(e))$ elsewhere. The former continuation dates have total discounted mass at most $\lambda K/(1-\gamma^H)\le \lambda K+K/H\to0$. The same exceptional-test bound applies. This proves the lower limit in this case as well.

## Receiver guarantee

Take as the protected prefix position zero and every successive $k<H$ with $k\ge1$ and $q^{k-1}d\ge h_b=\lambda/(2b+\lambda)$. Its length differs from $K$ by a bounded constant independent of $\lambda,H$. In this prefix schedule the hazard $h_b$ using the initial test and the eligible pre-renewal tests, with the acceptance coins from the [exact periodic saddle calculation](PeriodicPrivateReinitialization.md#the-periodic-game-has-an-exact-discounted-saddle-value). This gives bias $b$ at stops.

In the rest of the block use either no hazard or the constant hazard $h_e=\lambda/(2e+\lambda)$. For the latter, an ordinary test occurs with probability $d$ independently of past survival. Accept it with probability $h_e/d$ (at most one for small $\lambda$). If no natural renewal has yet occurred, multiply the test's parity bias by $e/b$ using an independent sign; otherwise keep the test bit. The guessing bias at a stop is then exactly $e$ conditional on the modes and the perpetual-continuation sender path. Indeed the schedule uses only modes and acceptance coins. The sender's masks and target stream are independent of these modes and of the hidden automaton draws. Once a test has occurred the next automaton draw is fresh. This argument permits an arbitrary sender using its entire private history.

Write $h_k$ for the selected hazard and $W_k=\gamma^k\prod_{j<k}(1-h_j)$. At a position with $h_s>0$, the normalized expected reward numerator, per unit discounted live mass, is exactly $-s h_s$: the coefficient of the sender's matching probability cancels by $\lambda(1-h_s)=2s h_s$. At an inactive position the numerator is at most zero. Summing the cycles gives the upper bound
$$ -\frac{\sum_{k:\,h_k>0} W_k s_k h_k}{\sum_k W_k[\lambda+(1-\lambda)h_k]}. $$
The denominator telescopes to $1-\gamma^H\prod_k(1-h_k)$, including when a sender changes strategy across cycles. For $f>0$, $\lambda H\to0$, so $W_k=1+o(1)$ uniformly, and $h_s/\lambda\to1/(2s)$. Using the late hazard gives the first branch; omitting it gives the second. The receiver can use the better bound.

When $f=0$ the receiver can use strength $e$ everywhere: at a block start degrade the guaranteed boundary test from $b$ to $e$ and accept it with probability $h_e$; at every later position accept ordinary tests as in the late schedule. The constant hazard identity gives $v(e)$ exactly as an upper bound. This completes the joint-limit proof. It describes a family with an existing original uniform value; the full resampling conjecture remains open.

[Linear program and exact plateau boundary at finite discount](ResetPeriodLinearProgram.md)
