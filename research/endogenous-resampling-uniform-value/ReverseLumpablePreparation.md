# A uniform value when old opponent observations can be simulated from the current one

Use a singleton public state, the finite joint private state space $E$, and the proposal's monitoring of both actions and each player's own coordinate. Assume the physical rows have Dobrushin coefficient at most $\rho<1$ at every action pair. The payoff in $[-1,1]$ is arbitrary. The following finite test permits joint private transitions and different forward signal laws even for states with identical own coordinate.

Fix a full-support reference probability $\pi$ on $E$ (one may restrict throughout to a closed support of allowed starts). Each player has one preparation action. Write $Y=O(X)$ for the **opponent's** coordinate, $\pi_Y$ for its marginal and $\Lambda(y,\cdot)=\pi(\cdot\mid Y=y)$ for its conditional row. For each of the opponent's actions $b$ during this preparation, let $K_b$ be the physical kernel. Require a stochastic matrix $Q$ on the opponent's observation alphabet such that
$$\Lambda K_b=Q\Lambda\quad\text{for all }b,\qquad \pi_Y Q=\pi_Y. \tag{1}$$
Each seat has its own $Q$ and its own preparation action, with the same $\pi$ for both comparisons. Other action profiles may have any admissible hidden kernel. All these conditions on specified tables are finite equalities and inequalities.

**Theorem.** From every initial joint prior the game has the same uniform value $c$. For $H$ active stages write $u_H(\pi)$ for the ordinary finite-game average value with fresh prior $\pi$. For every preparation length $L\ge1$,
$$|u_H(\pi)-c|\le 2d_L+2L/H,$$
where one may take, for $0<\rho<1$,
$$
e_t=\sqrt{\tfrac12\log(1/\min_x\pi(x))}\,\rho^{t/2},\qquad
d_L=\min\left(1,\ e_L+\rho^L+\rho\sum_{t=0}^{L-1}\rho^{L-1-t}e_t\right).
$$
For $\rho=0$ take $d_L=0$. Thus $d_L=O(\rho^{L/2})$ for fixed data, and $|u_H(\pi)-c|=O((1+\log H)/H)$. The value is computable for rational input and a supplied rational certificate (1). For each accuracy a repeating finite-memory strategy works against all deviations at all sufficiently long average horizons and sufficiently patient discounts.

**Autonomous private chains.** With no action dependence, (1) holds for a stationary $\pi$ precisely when the stationary reversed kernel is lumpable by the opponent's observation: its probability of each previous observation given the current full state depends only on the current observation. Indeed multiply (1) at $(y,x')$ by $\pi_Y(y)/\pi(x')$ and apply Bayes' formula. Equivalently under stationarity the current observation screens off the full current state from all older own observations. One-step screening implies the all-past assertion by iterating the reversed chain. Requiring this for each player's projection is a sufficient condition for the theorem. Gensbittel and Renault study independent exogenous chains. Here the forward coordinate kernels can depend on the other player's coordinate. [Gensbittel and Renault](https://doi.org/10.1287/moor.2014.0697)

## Filtering while a security player holds a fixed action

Fix the actual initial state and both pre-block histories; the opponent can hard-code these data in the comparison. Fix its private random plan over the preparation or condition on an independent random seed. The security player takes the preparation action for $L$ steps and ignores the moves it observes. The opponent's moves can then be computed from its observations through the current time and its fixed data. Let $\nu_t$ be its posterior on $X_t$ given those observations under this experiment. In particular $\nu_0$ is the fixed initial point. Conditional on the opponent history, before the next observation the actual law is $\nu_t K_b$. The comparison law is $\Lambda(Y_t)K_b$. Under the latter, conditioning on $Y_{t+1}$ gives exactly $\Lambda(Y_{t+1})$ by (1).

The chain rule for relative entropy, separating the next observation and the conditional full state, and strong data processing for the channel $K_b$, give
$$
\mathbb E\left[D(\nu_{t+1}\Vert\Lambda(Y_{t+1}))\mid\text{opponent history}\right]
\le D(\nu_t K_b\Vert\Lambda(Y_t)K_b)
\le\rho D(\nu_t\Vert\Lambda(Y_t)).
$$
The second inequality uses the finite-channel KL contraction coefficient bound by the Dobrushin coefficient. This also handles zero entries in the physical rows. The comparison input dominates the actual law on its observation fiber. Iteration and Pinsker's inequality give $\mathbb E\,\mathrm{TV}(\nu_t,\Lambda(Y_t))\le e_t$. [Polyanskiy and Wu, Sec. 2 and references for the contraction inequality](https://people.lids.mit.edu/yp/homepage/data/simple-IMA.pdf)

Write $p_t$ for the actual law of $Y_t$. Projection and TV contraction give $\mathrm{TV}(p_{t+1},p_t Q)\le\rho e_t$. This works for adaptive $b$ because the projected reference row is the same $Q(Y_t)$ for all $b$. Rows of $Q$ have mutual distance at most $\rho$: take one fixed $b$, apply its physical kernel to two link rows and project. Iteration around the invariant marginal gives $\mathrm{TV}(p_L,\pi_Y)\le \rho^L+\rho\sum_{t<L}\rho^{L-1-t}e_t$.

## Simulating the opponent at the block boundary

Let $W$ be the opponent's whole retained preparation history, including its endpoint observation $Y_L$. In the reference game draw $X\sim\pi$, show the opponent $Y=O(X)$ and let it privately draw $W$ from the **actual** conditional law given $Y_L=Y$. Extend this kernel arbitrarily on absent observations. The resulting joint law of $(W,X)$ is within $d_L$ of the actual boundary law: first replace the actual conditional law $\nu_L$ of $X_L$ given $W$ by $\Lambda(Y_L)$, then replace the marginal of $Y_L$ by $\pi_Y$, retaining the same conditional simulation. This allows substantial dependence of $W$ on the current observation. The simulated opponent can now use its original continuation. The security player discards the entire preparation history and uses a fresh $H$-stage security strategy for $\pi$ on its actual current type. The Markov transition and unchanged observation rules propagate the initial TV bound to the whole finite continuation. Arbitrary past histories and seeds only parameterize the comparison opponent, while the actual security rule is the same for all starts.

Thus every complete $L+H$ block gives the maximizer an expected average at least $u_H(\pi)-2d_L-2L/H$, conditionally on the pre-block history and state. The minimizer obtains the reverse bound. Repeat blocks and bound the unfinished block by $2(L+H)/n$ for $n$ stages, clipping trivial lower or upper bounds to the payoff range as needed. This sandwiches all accumulation values, uniformly over starting priors. First take $L$ large and then $H$ large to force a unique common limit. The same strategies work for discounted rewards by representing normalized discounted payoffs as mixtures of finite averages. Finite blocks permit finite-memory implementation. For the rate take $L$ of order $2\log H/|\log\rho|$. A finite rational extensive game at this $H$ can be solved to prescribed precision.

## A four-state example with zeros and forward cross-dependence

Use two bits and uniform $\pi$. Construct the *reversed* matrix $R_c$ as follows. In row $(x,y)$ let the two predecessor bits independently keep their respective current bits with probabilities $3/4$ and $2/3$. To this product row in column order $00,01,10,11$ add $(v,-v,-v,v)$ with $v=-c$ at $00$, $v=c$ at $11$ and $v=0$ elsewhere. For $c=1/24$ or $1/12$ these are stochastic and doubly stochastic matrices. Their reversed-coordinate marginal transitions do not depend on $c$. Use $K_c=R_c^\mathsf{T}$ as the actual forward kernel. Both observation links satisfy (1) with the corresponding binary persistence matrices. Either parameter may be selected by the joint actions, including as the opponent varies its action during preparation. At $c=1/12$ a physical entry vanishes. At both nonzero choices the forward marginal of each new bit depends on the other old bit, even at a fixed action pair. Nontrivial persistence also means that in stationarity the last own observation before a boundary is correlated with the new own observation at every preparation length. The simulation given that new observation accounts for this correlation.

[Exact matrix, filter and boundary-simulation checks](check_reverse_lumpable_preparation.py)

[Arbitrary autonomous chains](StationaryWindowDefect.md) admit a computable bound using stationary conditional mutual information. The same calculation shows exactly when increasing a raw private buffer leaves a positive dependence on earlier observations.

[Multiple public classes](ReversePreparationPublicStates.md) allow controlled public switching and absorption during active play when the reversed conditional matrices pass a finite product test, including the four-state example with zeros.
