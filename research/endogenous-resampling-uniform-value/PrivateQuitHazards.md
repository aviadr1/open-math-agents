# A private quitting rule from a bias inequality

A live state $x$ includes the public state and the current private pair. The maximizer observes its label $z=(s,x_1)$ and the minimizer sees $(s,x_2)$. Primitive actions are public. The maximizer can wait with any of its ordinary actions $a$, or quit using an exit $e$. On wait against $b$ the expected reward is $r(x,a,b)$ and the full next-state kernel is $P_{ab}$. On quit against $b$, the expected absorbing reward $k(s,e,b)$ is known from the **public** row; for now pay that reward from the quit stage onward. Paying it from the next stage instead costs at most $2M/n$ or $2Md$ in the bounds below. Both players can retain all their private information. Neither needs to observe the realized waiting payoff.

Fix a scalar target $v$. At each maximizing label choose a distribution $m_z$ on ordinary moves and finite nonnegative numbers $q_e(z)$ on exits. Write $Q(z)=\sum_e q_e(z)$ and
$$
D(z,b)=\sum_e q_e(z)(k(s,e,b)-v).
$$
Suppose there is a bounded real function $h$ on **full** live states such that, for every $x,b$,
$$
\sum_a m_z(a)[r(x,a,b)-v+P_{ab}h(x)-h(x)]+D(z,b)\ \ge0.\tag{1}
$$
Neither player needs to know $h(x)$ during play. The distinction between $h$ and $D$ matters: the player can compute $D(z,b)$ after an ordinary move from its own label and the publicly observed response.

**Lower theorem.** Condition (1) gives a uniform lower guarantee $v$ for all sufficiently long averages, with one strategy per tolerance, and hence for all sufficiently patient discounts using the same strategy. For each individually specified decreasing evaluation with largest weight $d$ the player also has an explicit strategy securing at least $v-d\operatorname{osc}h$. This finite-evaluation estimate includes all initial private records.

**Upper test.** At each minimizing label choose a distribution $p_{s,x_2}$ on responses. Suppose there is a bounded $H$ such that at every $x$ this distribution gives every exit expected absorbing payoff at most $v$ and every ordinary move satisfies
$$
\sum_b p_{s,x_2}(b)[r(x,a,b)-v+P_{ab}H(x)-H(x)]\le0.\tag{2}
$$
Fresh draws from $p$ give uniform upper security, with error at most $d\operatorname{osc}H$ for all decreasing evaluations. Thus (1) and (2) together prove a two-sided private uniform value and a linear patient-value rate. The tests allow the minimizer's private information to affect both waiting rewards and future transitions. At fixed candidate parameters they require only finite table inequalities. The $m_z$ and $q_e$ depend only on information available to the maximizer, and $p$ only on information available to the minimizer.

## The explicit strategy for a specified evaluation

Shift $h$ so $-\operatorname{osc}h\le h\le0$. Write $w_t$ for the stage weights and $S_t=\sum_{j\ge t}w_j$. At a live stage of positive weight set $u_t=w_t/S_t$. Choose exit $e$ with probability $u_t q_e/(1+u_t Q)$, otherwise draw from $m_z$. Use the unnormalized continuation target $S_t v+w_t h(x)$. Conditional on $x,b$, multiply the expected one-step excess over this target by $1+u_tQ$. The result is the sum of:
* $w_t$ times the left side of (1);
* $(w_{t+1}-w_t)\sum_a m_z(a)P_{ab}h(x)$;
* $-u_t Q w_t h(x)$.

All are nonnegative. At a quit the full remaining expected reward is $S_t k(s,e,b)$. Telescope to the end of the evaluation; boundedness handles an infinite summable tail. This gives the lower estimate. For the upper estimate shift $H$ to $[0,\operatorname{osc}H]$. Against waiting, the one-step excess over $S_t v+w_tH(x)$ is nonpositive by (2) and decreasing weights. Against a quit it is nonpositive by the exit test. A single stationary rule thus gives the upper estimate.

## Removing knowledge of the horizon

Build a finite **public** auxiliary stochastic game with live labels $z$. Its row player can wait or, if $Q(z)>0$, stop. Its column player selects a pair $(b,z')$: an opposing move and any next live label. On wait pay $-D(z,b)$ and move to $z'$. On stop pay $D(z,b)/Q(z)$ immediately and forever. When $Q=0$ the waiting reward is zero. All these quantities are bounded; the public column may choose physically impossible transitions. With first-stage discount weight $\lambda$, stopping with probability $\lambda Q/(1+\lambda Q)$ covers the zero continuation target against every column, since the current weighted waiting loss cancels the expected stop payoff. Thus every normalized discounted value of this public game is at least zero, at every label. The finite stochastic game theorem supplies a public strategy uniformly securing at least zero to any tolerance. [Mertens and Neyman, *Stochastic games*](https://doi.org/10.1007/BF01769259)

Use that strategy for the private player's wait/stop decision. It sees every item needed to reconstruct the auxiliary history on survival: its own labels, the opposing moves, and its own wait decisions. On wait use fresh $m_z$ coins. On stop privately select $e$ with probabilities $q_e/Q$. For any actual opponent, the projected auxiliary play has a legal public opponent. Conditional on the auxiliary past, the row stop coin uses fresh randomness independently of the actual opposing response. Draw the response $b$ with its actual conditional law and draw $z'$ with its conditional distribution on a counterfactual wait using $m_z$; the joint pair can be drawn before the stop decision. On a stop the next-label part of the column is immaterial. This reproduces the auxiliary distribution, even when the actual response uses the opponent's entire private history.

Relative to $v$, the actual expected payoff on and after stopping agrees with the auxiliary absorbing payoff when conditioned on the stop history and $b$. On a waiting stage (1) says that actual expected reward minus $v$ covers the auxiliary reward up to the change of $h$. Up to any horizon there is a single uninterrupted waiting prefix. Its potential differences telescope pathwise and cost at most $\operatorname{osc}h$ in total, including when the private player chooses when to stop. Hence the private average lower guarantee is its public auxiliary guarantee plus $v$, to error $\operatorname{osc}h/n$. Abel averaging transfers the same strategies to patient discounts. This step uses no observation of the opponent's private label or the actual waiting payoff.

## An exact price for a hidden running state

Take one publicly live state, exit rewards $\ell<u$, and two minimizing replies $L,R$ paying $\ell,u$ on quit. While waiting let $X$ be a finite running state seen by the maximizer. The minimizer can receive an arbitrary noisy private observation of $X$ at each transition. Suppose the waiting reward and marginal running-state transition conditional on the complete current state are $r_b(X),P_b(X,\cdot)$, independently of any extra private records. Fix $0<p<1$ and write $v=p\ell+(1-p)u$, $P_p=pP_L+(1-p)P_R$, $r_p=pr_L+(1-p)r_R$. The following sufficient condition is a Poisson equation and a sign test:
$$
r_p+P_p h-h=v\mathbf1,\qquad
r_L-r_R+(P_L-P_R)h\ \ge0 \text{ at every running state.}
$$
Indeed use the blind minimizing mix $(p,1-p)$ for (2) with $H=h$. For (1) set $q(X)=[r_L-r_R+(P_L-P_R)h](X)/(u-\ell)$. For each of the two replies the left side of (1) is exactly zero: their difference vanishes and their $p$-weighted mean vanishes. The minimizing strategy uses no signals at all; the maximizing player's horizon-specific stopping probabilities use its private current $X$. Uniform security follows from the auxiliary game proof. The public exit decision still depends on the reply chosen on that very date.

**A whole class with a unique computable price.** On a finite ordered running-state space suppose both rewards take values in $[\ell,u]$, are increasing, and $r_L\ge r_R$. Suppose both transition kernels preserve increasing functions and $P_L f\ge P_R f$ for every increasing $f$. Assume the ordinary row contraction coefficients are bounded by $\rho<1$. Then a unique $p\in[0,1]$ solves
$$
\pi_p r_p=p\ell+(1-p)u,
$$
where $\pi_p$ is the unique invariant law of $P_p$. Its right side is the private uniform value. Every decreasing evaluation satisfies the two-sided error bound $d(u-\ell)/(1-\rho)$, uniformly over private starts. The minimizer can attain its upper side with the same blind coin at every date.

Indeed the left side is continuous, since the iterates of each $P_p$ converge geometrically to stationarity uniformly in $p$. It is nondecreasing: from a common initial law, induction on time using stochastic monotonicity orders the two state laws for $p\le p'$, and $r_p\le r_{p'}$ are increasing. The exit line is strictly decreasing and the endpoint reward bounds bracket it. The Poisson solution $h=\sum_{t\ge0}(P_p^t r_p-\pi_p r_p)$ is increasing with oscillation at most $(u-\ell)/(1-\rho)$ by contraction. Thus the sign condition holds. The preceding equalities also apply at $p=0,1$. For rational data the stationary equations and the crossing give a finite real-algebraic characterization; bisection evaluates the price using one finite Markov chain per trial mix.

For an explicit case put the [cold/hot waiting process](RunningValueInformationLoss.md) in the maximizer's **private coordinate**. The public state is now constant until quitting. Use $\ell=-1,u=1$, waiting rewards $r_L=1,r_R=\mathbf1_{\rm hot}$, and the same transition parameter $\alpha$. Give the minimizer an independently corrupted observation of each new flag, for example correct with probability $3/4$. The joint row first draws the new flag, then its private report to the minimizer. Total variation between two such rows equals that between the flag rows, because the flag itself is retained: the joint Dobrushin coefficient is at most $1-\alpha<1$. The row can depend on the old maximizer type across different old minimizer types.

Under a blind $L$ probability $p$ the invariant hot probability is $p/[p+\alpha(1-p)]$. The stationary waiting mean is $p+(1-p)p/[p+\alpha(1-p)]$. Equating it to $1-2p$ gives exactly $\alpha(3v-1)(1+v)=2(1-v)^2$ from the public example, with $p=(1-v)/2$. The Poisson bias difference is $h(\mathrm{hot})-h(\mathrm{cold})=(1-p)/[p+\alpha(1-p)]>0$. The sign-test entries are $1+h(\mathrm{hot})-h(\mathrm{cold})$ at cold and $\alpha[h(\mathrm{hot})-h(\mathrm{cold})]$ at hot. The two positive private quit intensities generally differ. This game has the claimed **exact private uniform value**, including $99/100$ at $\alpha=2/39203$. Replacing all waiting rewards by zero gives uniform value zero with the same private signals, public transitions and ordinary-game value. The ordinary high game still has value zero: always choosing $R$ bounds the expected total hot time by $1/\alpha$. The low and high examples now have identical public tables for every choice of $\alpha$.

**Strict positivity with signals outside the posterior-signature class.** For a full-support version fix the desired $p$ small and positive, and set
$$
\alpha=\frac{2p^2}{(1-p)(1-8p/3)}\in(0,1).
$$
Under $L$ draw hot with probability $1-\alpha/4$ at either old flag. Under $R$ draw hot with probability $\alpha/4+(1-\alpha)\mathbf1_{\rm hot}$. Keep the $3/4$-accurate opposing signal. All four fresh type pairs have strictly positive probability under every old pair and reply. The marginal of the minimizing player's new signal under $R$ depends on the maximizing player's old flag, so the [posterior-signature test](PrivateInnovationClasses.md) fails: its left stochastic decoder cannot change the opposing marginal. The joint coefficient remains $1-\alpha$. Pay one on $L$, and $(\mathbf1_{\rm hot}-1/4)/(3/4)$ on $R$. These bounded rewards and kernels satisfy the order hypotheses. For any trial $p'$ the stationary waiting reward is
$$
p'+(1-p')\frac{p'(1-\alpha/3)}{p'+\alpha(1-p')}.
$$
Indeed under pure $R$ the invariant hot mass is $1/4$; the mixed chain's excess hot mass is $p'(3/4-\alpha/4)/(p'+\alpha(1-p'))$. The prescribed $\alpha$ gives equality with the exit line $1-2p$ at $p'=p$. In the waiting-only game pure $R$ secures zero in the limit. For the matching lower bound use its increasing Poisson bias: switching to $L$ only increases the waiting reward plus the expected bias, even from a private history. Telescoping costs one bounded bias span. Setting $p=1/200$ again gives full uniform value $99/100$ and ordinary value zero, this time with strictly positive rows.

[Exact checks for both private types, both replies, and the noisy joint transition](check_private_quit_hazards.py)
