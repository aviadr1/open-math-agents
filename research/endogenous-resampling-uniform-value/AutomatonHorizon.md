# Finite-horizon bounds and an exponential crossover on two automaton states

Use the [automaton game](AutomatonValue.md), from its reset prior. Write $q=\rho/2$ for the probability of some letter, $v(s)=-s/(1+2s)$, and $B_k=\max_{|w|\le k} b(w)$. The following comparisons give a direct finite-horizon route to the patient limit and exhibit a singular perturbation already on two automaton states.

**Lower bounds.** For every $k\ge0$,
$$v_n\ge v(B_k)-2n q^{k+1},\qquad
v_\gamma\ge v(B_k)-2q^{k+1}/(1-\gamma).$$
Use the sender's matching rule for $B_k$. A stop at a test preceded by at most $k$ letters, or at a different mode, gives conditional expected permanent reward at least $v(B_k)$. A continuation always pays $v(B_k)$ in conditional expectation, including when the receiver's choice depends on the message. An exceptional stop requires $k+1$ consecutive letters immediately before the test, with probability at most $q^{k+1}$ at any given stage in the underlying mode stream. Extend that stream beyond absorption. A bad stop loses at most two on the remaining normalized payoff. Sum its probability through time $n-1$, or its $\gamma^t$-weighted probability over all $t$, to obtain the bounds.

**Upper bounds.** For a chosen word $w$ of strength $s=b(w)>0$, let $D=|w|+2$ and let $d=(1-\rho)(q/|\Sigma|)^{|w|}q$ be the probability of reset,$w$,test. Then
$$v_n\le v(s)+\frac{D+\lceil1/(2sd)\rceil}{n}.$$
If $h=(1-\gamma)/(2s+1-\gamma)\le d$, then $v_\gamma\le\gamma^D v(s)$.

Here is the hazard calculation. Before time $D$ keep playing. At subsequent stages choose deterministic total hazards $h_t\le d$. With $S_t=\prod_{j<t}(1-h_j)$, accept a qualifying test with fresh probability $h_t S_t/(dS_{t-D+1})$ and guess its bit. Set hazards zero outside the scheduled times. The chosen pattern has no interior test, so qualification prevents any stop within its first $D-1$ stages. The pattern is independent of survival to its start. Hence the live mass on qualifying trials at $t$ is $dS_{t-D+1}$ and the stopping mass is $h_t S_t$. For the schedule here $S_t>0$. Survival and stopping *times* depend only on modes and receiver coins, independently of the sender's perpetual-continuation path. Conditional on a stop, the expected permanent payoff is $s(1-2m_t)$, where $m_t$ is the sender's matching probability on that path. This follows from the independent decoding error on the chosen word.

For an $n$-stage game take $R=n-t$ and $h_t=1/(1+2s R)$ when $t\ge D$ and $R\ge\lceil1/(2sd)\rceil$, using zero elsewhere. The contribution at each scheduled stage to total excess above $v(s)$, divided by $S_t$, is
$$(1-h_t)(m_t-1-v(s))+R h_t(s(1-2m_t)-v(s))=0.$$
The factor $R$ charges the whole absorbing payoff once. At the unscheduled times there are at most $D+\lceil1/(2sd)\rceil$ live stages in expectation, each with expected excess at most one. For discounts choose the constant $h$ above from $D$ onwards. Before $D$ expected rewards are nonpositive. Thereafter the normalized contribution at $t$ is $\gamma^t S_t[(1-\gamma)(1-h)(m_t-1)+h s(1-2m_t)]=-\gamma^t S_t h s$. The geometric sum gives the claimed discounted bound.

## A crossover at exponentially long horizons

Use just one letter. Start in state zero. On each letter it moves to the accepting state one with probability $e$, and state one stays there until reset or test. For $0<e<1$,
$$b(a^k)=1-(1-e)^k.$$
The patient value is $-1/3$ for every $e>0$ and zero at $e=0$. The private and public alphabets, the public dynamics, the rewards and the common reset component are fixed as $e$ varies. Only a letter-transition probability changes. Thus even continuity at the zero-transition boundary fails in this small family.

More precisely let $e\downarrow0$, and either take $N=n\to\infty$ for the average or $N=1/(1-\gamma)\to\infty$ for the discount. If $e\log_{1/q}N\to t\in[0,\infty]$, the corresponding game values converge to
$$v(1-\exp(-t)),$$
with $\exp(-\infty)=0$. For fixed $0<\varepsilon<1$ use $k=\lceil(1+\varepsilon)\log_{1/q}N\rceil$ in the lower bound. Its error goes to zero and the word strength tends to $1-\exp(-(1+\varepsilon)t)$. For the upper bound use $k=\lfloor(1-\varepsilon)\log_{1/q}N\rfloor$. Then $d N$ tends to infinity and $D/N\to0$. For $t>0$ the strength stays bounded away from zero, so both versions of the upper bound converge to $v(1-\exp(-(1-\varepsilon)t))$. For $t=0$ perpetual continuation supplies the zero upper bound. Let $\varepsilon\downarrow0$ to finish. The order $\exp(\mathrm{const}/e)$ here comes from the probability of sampling a long uninterrupted letter run. This example has an explicit crossover even though the entire fixed-size hard family admits no computable approximation guarantee.

[Exact finite-horizon hazard check](check_automaton_horizon.py)
