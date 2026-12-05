# A rare private tell changes the patient value by a fixed amount

**Theorem.** On fixed finite state, type and action sets, the patient discounted value can be discontinuous at a type kernel with identical rows. For every $0<\delta<1$ and $0<s\le1$ the example below has joint row contraction $\rho=\delta s$. Even the square of the hidden kernel has identical rows. Replacing the kernel by its row average changes the patient value by exactly $s/(1+2s)$. For $s<1$ all entries of the perturbed kernel and its row average are strictly positive. Taking $s=1$ gives a gap of one third. This rules out a vanishing approximation error depending only on the joint Dobrushin coefficient and the finite set sizes under the proposal's general public dynamics.

## Game and information

The public states are live, win and lose. At a live stage the maximizer sees a private fair bit $X$ and chooses a bit $A$. Simultaneously the minimizer chooses continue, guess zero, or guess one. Continuing pays the maximizer zero if $A=X$ and minus one otherwise, and leaves the state live. A guess pays minus one if it equals $A$ and plus one otherwise, and moves to the corresponding absorbing state paying the same amount forever. Thus the public transition depends only on the public state and actions. Use the proposal's normalized discounted rewards with patience $0<\gamma<1$.

The minimizer's type is a key bit $k$ and a message in $\{\perp,0,1\}$. On every transition draw $X'$ and $k'$ independently fair. With probability $1-\delta$ send a blank; otherwise send $X'\mathbin\oplus k\mathbin\oplus N$, with an independent error bit of mean $(1-s)/2$. The new minimizer type contains $k'$ and this message. The minimizer remembers the previous key $k$ and can decipher the tell. The maximizer observes neither the occurrence of a tell nor the noise. Initially take independent fair $X,k$ and a blank. The same hidden transition may be used in the absorbing states.

Rows with the same old key coincide. Rows with opposite keys have total variation $\delta s$ since only the nonblank mass changes and the binary observation biases are opposite. Their equal mixture $q_\delta$ has independent fair $X',k'$ and an independent message of probabilities $(1-\delta,\delta/2,\delta/2)$. Every row is at distance $\delta s/2$ from this mixture. The new key is fair under every row, so $K^2$ has every row equal to $q_\delta$. These statements concern the ordinary hidden transition matrix.

## Exact discounted values

Write $W$ for the continuation value at a live stage following a transition, before drawing its types. The following security bounds apply conditional on any pre-draw private histories with the previous key known to its owner. Define
$$h_*=(1-\gamma)/(2s+1-\gamma),\qquad
W=-\min\left\{\frac{s}{1+2s},\frac{\delta s}{1-\gamma+\gamma\delta}\right\}.$$
The value from the specified initial stage is $\gamma W$.

For the upper guarantee the minimizer stops only on a tell, with conditional probability $h/\delta$, where $h=\min(\delta,h_*)$, and guesses the deciphered bit. Fix both pre-draw histories. Let $m$ be the conditional probability the maximizer follows $X$. The stop flag is independent of its observation and randomization. On a stop the expected terminal payment is $s(1-2m)$. Continuation pays $m-1$ on average this stage. Including live continuation $W$, the resulting expression is
$$ (1-h)\big[(1-\gamma)(m-1)+\gamma W\big]+h s(1-2m). $$
At $h=h_*$ the coefficient of $m$ vanishes. Evaluate at $m_*=(1+s)/(1+2s)$, where $m_*-1=s(1-2m_*)=W$. At $h=\delta<h_*$ the coefficient is positive; evaluating at $m=1$ gives $W$ by the second formula. This bounds every history-dependent response from above.

For the lower guarantee follow $X$ with fresh independent probability $m_*$ when $\delta\ge h_*$, or always when $\delta<h_*$. With the first rule a continuation gives $W$ including the next-stage payment at $W$. Conditional on a tell, the minimizer's best guess pays $W$, and on a blank either guess pays zero. With the second rule a continuation gives $\gamma W$. On a tell the best guess pays $-s\le\gamma W$, and on a blank a guess pays zero. The minimum, averaged over messages, is $(1-\delta)\gamma W-\delta s=W$. The new bit is fair and independent of all pre-draw histories, so the guarantees hold even when the minimizer also uses its current key and the full past. Iteration leaves a remainder bounded by $\gamma^t$ after $t$ live stages. Initially the maximizer can follow its bit and the minimizer can continue, giving matching guarantees at $\gamma W$.

With the fresh kernel $q_\delta$ at every row, the initial and all subsequent bits are independent of the minimizer's observations. Following $X$ guarantees zero, and always continuing caps the value at zero. The same argument applies to the all-blank kernel at $\delta=0$, the entrywise limit of both families. For fixed $s>0$ the two limits consequently differ:
$$\lim_{\delta\downarrow0}\lim_{\gamma\uparrow1}v_{\gamma,\delta}=-\frac{s}{1+2s},
\qquad
\lim_{\gamma\uparrow1}\lim_{\delta\downarrow0}v_{\gamma,\delta}=0.$$

The small-contraction [common-support bound](SmallContractionBound.md) uses relative row error. Here the optimal relative radius is $s$ for $0<s<1$: the two nonblank likelihoods at any given nonblank coordinate have extrema proportional to $1-s,1+s$, and their midpoint reference attains that radius. This explains why the absolute row errors can vanish while that theorem's hypothesis gives no vanishing radius. Each individual game has a discounted limit, so the pointwise convergence question remains open.

[Exact arithmetic check](check_rare_private_tell.py) enumerates the hidden laws and their squares, and maximizes the one-step payoff over the breakpoints of every message-contingent response. It checks the fixed-point identity in 60 rational cases including both sides of the crossover and equality.
