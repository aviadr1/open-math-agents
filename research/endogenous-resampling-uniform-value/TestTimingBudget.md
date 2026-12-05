# Sharp value bounds at fixed average predictive bias

Consider a public periodic schedule of fresh private tests. A test of bias $s\in[0,1]$ reports the sender's current fair target correctly with probability $(1+s)/2$. The receiver can use the current test to guess the sender's action for a permanent payoff; the sender trades predictability for better running payoffs. Let $S$ denote the bias at a uniformly sampled phase and $\mu=\mathbb E S$. Write $-x$ for the uniform value. The [cycle theorem](MeanPayoffRedrawArena.md) gives
$$ x=\mathbb E g_x(S),\qquad g_x(s)=\tfrac12(1-x/s)_+\quad(s>0),\qquad g_x(0)=0. $$
The same root defines the bounds over arbitrary laws of $S$. Extremizing laws with irrational phase proportions describe limits of finite schedules.

**Theorem.** At fixed $0\le\mu\le1$, the sharp range of loss $x$ is
$$ \frac{\mu}{3}\ \le\ x\ \le\
\begin{cases}\sqrt{\mu/8},&0\le\mu\le1/2,\\
\mu/(1+2\mu),&1/2\le\mu\le1.\end{cases} $$
At small mean bias the schedule most favorable to the receiver concentrates all useful tests at strength $\sqrt{\mu/2}$ on a fraction $\sqrt{2\mu}$ of phases. Above $\mu=1/2$ the constant-bias schedule is optimal for the receiver. The best schedule for the sender combines biases $\mu/3$ and one.

**Proof.** When $\mu>0$ the unique root is positive and at most $1/3$. For $s>x$, $g_x(s)=(s-x)/(2s)\ge(s-x)/2$, and the latter bound also holds when $s\le x$. Averaging gives $x\ge(\mu-x)/2$. At $x=\mu/3$ put mass $(\mu-x)/(1-x)$ at one and the remainder at $x$. This gives the prescribed mean and equality in the root equation.

For the other direction the least concave majorant of $g_x$ on $[0,1]$ is the line $s/(8x)$ through $s=2x$, followed by $g_x(s)$ for $s\ge2x$. Indeed $2x\le2/3$, the line is tangent there, and its excess on $x<s\le2x$ is $(s-2x)^2/(8xs)$. The later branch is concave. Any concave majorant must lie above the chord from zero to $2x$ and above $g_x$ thereafter. Thus the largest possible right side at mean $\mu$ is this majorant evaluated at $\mu$. It is attained by mixing zero and $2x$ if $\mu\le2x$, or by using the constant $\mu$ otherwise. To obtain the maximal root evaluate this upper envelope at the claimed bound: its value there equals that bound, by substitution in the corresponding branch. Since each individual right side is nonincreasing in $x$, no individual root can be larger; the indicated law attains equality. At $\mu=0$ the sole law is zero and the value is zero.

Interpolating between the two extremizing laws preserves the mean and gives every intermediate root by continuity at positive $x$. Finite cycles realize rational phase proportions exactly. All endpoints are sharp as limits even if the mean must stay fixed: approximate the nonzero fraction in a zero/high mixture from above and adjust the high bias to $\mu$ divided by that fraction. For the low/one mixture approximate the fraction at one from below and adjust the low bias to keep the mean. At $\mu=0,1$ use the constant schedule.

**A timing reversal.** Compare a constant test of bias $\mu$ with the two-phase schedule $(0,2\mu)$ for $0<\mu\le1/2$. The latter's value minus the former's is $\mu(4\mu-1)/[(1+8\mu)(1+2\mu)]$. Concentrating the tests helps the receiver below $1/4$ and helps the sender above $1/4$. The same mean prediction accuracy therefore allows opposite effects from the same timing change.
