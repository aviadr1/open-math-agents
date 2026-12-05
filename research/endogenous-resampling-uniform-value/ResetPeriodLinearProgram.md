# A linear-size exact solver for the private-reset stopping game

Use the [periodic game](PeriodicPrivateReinitialization.md) with $0<e<b\le1$, ordinary test, letter and reset probabilities $d,q,r>0$, period $H$, discount $\gamma$, and current weight $\lambda=1-\gamma$. The sender has a bit and a mask and can depend on their entire history. The receiver has private shares and test messages. The following linear program computes the exact discounted value with at most $4H-3$ receiver states and $H$ matching probabilities.

At phase zero take the sole state with pair $(s,c)=(b,b)$. At later phases use four pairs $(0,b),(0,e),(b,e),(e,e)$. Here $s$ is the current prediction bias and $c$ the acceptance probability carried into the next test. Write $i$ for a phase and pair together, and $k(i)$ for its phase. Given continuation, the next state at a boundary is the unique initial state $i_0$. Otherwise it advances one phase, with pairs $(0,c),(0,e),(c,e)$ of probabilities $q,r,d$. Denote this finite row by $P_i$. Include the states even if some have zero probability at an early phase.

Choose real $u_i$ and $0\le m_k\le1$, maximizing $u_{i_0}$ subject to
$$
 u_i\le s_i(1-2m_k),\qquad u_i\le-s_i(1-2m_k),\qquad
 u_i\le\lambda(m_k-1)+\gamma P_i u,\qquad k=k(i).
$$
The three options are guessing the test bit, guessing its opposite, and continuing. At zero bias use a fair random guess for either guessing option.

**Sender guarantee.** Use $m_k$ as the independent probability of matching the current target. Under this rule the receiver's full information gives precisely the displayed bias: a test bit predicts the target, while the independent uniform masks hide the automaton even after past public actions. The automaton is drawn afresh immediately after a test. Extra information from comparing a past test with the sender's revealed move therefore concerns a previous automaton draw. At any reached history the expected continuing payoff is $m_k-1$, and the next row is $P_i$. Using the three inequalities recursively gives at least $u_{i_0}$ against any receiver. At fixed $m$ the finite discounted stopping recursion attains its value, so bounding the $u$ variables in $[-1,1]$ leaves the optimum unchanged.

**Receiver guarantee.** The discounted occupancy polytope has three nonnegative variables $C_i,G_i^+,G_i^-$ at each state for continuation and the two guesses. Their sum $D_i$ obeys
$$D_i=\mathbf1_{i=i_0}+\gamma\sum_j C_jP_{ji}.$$
It is compact since $\sum D_i\le1/(1-\gamma)$. Every feasible point is implemented by choosing these three actions with probabilities proportional to their flow at each reached state. Conversely any such rule generates its flow by the discounted balance equations. For a fixed $m$, minimizing the bilinear objective
$$\sum_i\big[\lambda C_i(m_{k(i)}-1)+(G_i^+-G_i^-)s_i(1-2m_{k(i)})\big]$$
is the ordinary finite stopping problem dual to the displayed inequalities. Finite-dimensional minimax exchanges this minimum with maximization over the matching cube.

Use an optimal minimizing flow, ignoring the shares and the *value* of the test bit when deciding whether to stop. Use the bit value to orient the guess only after deciding to stop. Its stop schedule, including guess orientation relative to the test, is independent of the sender's hypothetical path under perpetual continuation. Conditional on the modes, the test's parity error at that stage is independent of this sender path, including its masks. At zero bias use a fresh guessing coin. In each block the live-state and decision probabilities at each phase equal their first-block probabilities times the probability of surviving to block entry. This last assertion uses the scheduled independent redraw. Thus for an arbitrary sender, replace $m_k$ in the bilinear objective by the weighted mean of its perpetual-path matching probabilities at all visits to phase $k$, using block-start survival and discount weights. The weights across cycles are the same for every state and decision at that phase. The resulting vector lies in the matching cube, so the minimizing flow bounds every history-dependent sender. This proves equality with the original private game.

## Exactly when does the value reach its most negative limit?

Put $h=\lambda/(2b+\lambda)$. For $H=1$ the value equals $v(b)=-b/(1+2b)$ for every discount. For $H\ge2$ the following condition is **necessary and sufficient** for equality:
$$h\le d,\qquad h(1-h)^{H-2}\le d q^{H-2}.$$
Indeed the sender's interior choice $m_k=m(b)=(1+b)/(1+2b)$ gives continuation payoff $v(b)$. Only a correctly oriented guess on a test of strength $b$ attains this same payoff. Every other guess strictly improves the sender's payoff. If the LP value is $v(b)$, an optimal minimizing flow paired with this sender must therefore put all its stopping mass on correctly oriented $b$-tests. Every phase coordinate of the matching cube is interior here, so its objective coefficient must vanish. Writing $C_k,G_k$ for total discounted continuation and stopping flow at that phase gives $\lambda C_k=2b G_k$. Hence the stop fraction among reached plays at every phase is exactly $h$. The boundary has positive occupancy and these fractions propagate positive survival to every phase. Periodic restart turns each aggregate fraction into that same fraction in the first block.

A positive phase $k$ has a $b$-test only after $k-1$ letters and then a test. On that run the only earlier possible stop was at phase zero. The available live mass per block entry is $(1-h)d q^{k-1}$, and the required stop mass is $h(1-h)^k$. Therefore $h(1-h)^{k-1}\le d q^{k-1}$ for every $1\le k<H$. The first inequality implies $1-h\ge1-d>q$, so the last phase is the tightest. Conversely the [acceptance coins](PeriodicPrivateReinitialization.md#the-periodic-game-has-an-exact-discounted-saddle-value) realize all these fractions whenever feasible. If the condition fails, compactness of the strategy and occupancy polytopes gives a value strictly above $v(b)$.

Thus at fixed discount the largest period giving exact equality is one for $h>d$, and otherwise
$$ H_{\max}=2+\left\lfloor\frac{\log(d/h)}{\log((1-h)/q)}\right\rfloor. $$
The integer inequalities are preferable to floating-point logarithms at endpoints. This proves the sharp onset of the [logarithmic crossover](ResetFrequencyCrossover.md) independently of a search over periods.

## Reproducing exact values

The [LP generator](reset_period_lp.py) emits standard exact rational SMT-LIB constraints plus a maximization command for Z3. For example run `python3 reset_period_lp.py 4 3/4 > reset.smt2` and `z3 reset.smt2`. For $e=1/4,b=3/4,q=d=1/4$ the following values were checked by rational linear arithmetic: feasibility with $u_{i_0}$ at the listed value and infeasibility strictly above it.

| $H$ | $\gamma$ | Exact value |
|---|---|---|
| 1 | $1/2$ | $-3/10$ |
| 2 | $1/2$ | $-3/10$ |
| 4 | $3/4$ | $-46785/173974$ |
| 4 | $63/64$ | $-3/10$ |
| 8 | $63/64$ | $-323953295102132611025602605/1424575095599461791513990106$ |

For the two feasibility checks alone, run `python3 reset_period_lp.py 4 3/4 --verify-value=-46785/173974 | z3 -in`. The expected output is `sat` followed by `unsat`.
