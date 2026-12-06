# When the limiting payoff can be secured without knowing the horizon

Assume the [local coupling criterion](LocalCouplingCriterion.md), with mismatch budget bounded by $C$. This includes the [factorized private chains](PrivateTypeCoupling.md). Let $L(s)$ be the common discounted and finite-average limit, independent of the initial type prior. The following condition on the **public** transition suffices for the uniform value:
$$
\sum_{s'}T(s,a)(s')L(s')=L(s)\qquad\text{for every }s,a.
$$
For each $\varepsilon>0$ each player then has one finite-memory strategy securing $L(s)$ to within $\varepsilon$ for all sufficiently long average-payoff horizons and all sufficiently patient discounts, from every initial joint type prior. The players observe the public state and actions and their own private types, as in the proposal.

**Two applicable cases.** The condition holds when the public transition is independent of actions, even with multiple recurrent classes. It also holds if every stationary mixed action profile on the public states induces a Markov chain with a single recurrent class, allowing transient states and periodicity. The second case includes controlled public transitions. A singleton public state satisfies both cases.

**Why these cases qualify.** Choose any deterministic, commonly known pair of starting types $x$ and denote its discounted value by $v_\gamma(s,\delta_x)$. At the first stage actions give an ordinary matrix game. Conditional on their public realization $a$ and the new state $s'$, the new type prior is $K(s,a,x)$ because the public and private transitions are conditionally independent. The fixed old types and first actions are common knowledge. Thus the entry for $a$ in the first-stage matrix is
$$ (1-\gamma)r(s,x,a)+\gamma\sum_{s'}T(s,a)(s')v_\gamma(s',K(s,a,x)). $$
Take the limit using the finite matrix value's Lipschitz bound in the largest entrywise distance. Then
$$ L(s)=\operatorname{val}_{a_1,a_2}\sum_{s'}T(s,a_1,a_2)(s')L(s'). $$
For action-independent transitions this gives precisely the condition. Otherwise choose a stationary pair of matrix saddle strategies, one pair at each state. For the resulting finite transition matrix $P$ we have $PL=L$. If $P$ has a single recurrent class, $L$ is constant on that class by the maximum principle and has the same value at all transient states by hitting the class. A constant $L$ satisfies the condition for every action. In particular it suffices that one such saddle selection induces a single recurrent class.

**One strategy for all long horizons.** Fix an independent reference prior $q$ and an integer $H$. Let $u_H(s,q)$ be the value of the ordinary $H$-stage average from $s,q$ with zero terminal reward. Use an optimal reference strategy anew in each block, via the local simulation in the coupling proof. Conditional on all histories before any block, the maximizing player guarantees that the expected average in that block is at least $L(s)-e_H$, where
$$e_H=\max_s|u_H(s,q)-L(s)|+2C/H.$$
The minimizing player has the reverse guarantee. We have $e_H\to0$ by finite-average convergence and finiteness of $S$. The public condition makes $L(s_t)$ a martingale for every strategy pair, including pairs with private memory. In particular the expected $L$ at *each* block start equals the initial $L(s_0)$. Adding block guarantees and bounding the unfinished block by its length gives error at most $e_H+2H/n$ for every $n$-stage average.

For discounted play, the normalized discounted expected payoff is the weighted mean of expected $n$-stage averages with weights $(1-\gamma)^2 n\gamma^{n-1}$, $n\ge1$. The same strategy therefore guarantees error at most $e_H+2H(1-\gamma)$. First choose $H$ large, then the lower bound on $n$ and on $\gamma$. The strategy stores only its position and private simulation within a fixed finite block and can discard that memory at the boundary. The argument does not require either player to observe realized rewards. When the displayed public condition fails, convergence from the coupling theorem still applies and this block strategy has no uniform guarantee from the present proof.
