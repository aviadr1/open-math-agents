# An arbitrarily stale disclosure changes the patient minimax value by one third

For every $q,r>0$ with $q+r<1$ there is a single finite game of the proposal with joint row Dobrushin coefficient $q+r$ and identical two-step hidden rows. Its value from the specified prior is zero at **every** discount and horizon, secured uniformly. Give the minimizing player the maximizing player's physical type from exactly $d\ge1$ stages ago at every stage $t\ge d$. Denote the resulting normalized discounted minimax value by $v_{\gamma,d}$. For every fixed $d$ and all discounts sufficiently near one,
$$v_{\gamma,d}=-\gamma^d/3.$$
Consequently $\lim_{d\to\infty}\lim_{\gamma\uparrow1}v_{\gamma,d}=-1/3$, whereas $\lim_{\gamma\uparrow1}\lim_{d\to\infty}v_{\gamma,d}=0$. Both players may optimize their strategies separately at every discount and delay. In particular the [discount-dependent finite-controller sandwich](DiscountDependentControllers.md) can retain a gap of $1/3$ after optimizing over **all** fixed finite budgets and delays.

An [exact saddle for every discount and delay](#exact-saddle-for-every-discount-and-delay) gives the finite values as well. It identifies the round at which the sender switches from always matching its private bit to matching it with probability two thirds.

## Game and ordinary value

The public states and actions are those of the [private-tell stopping game](RarePrivateTell.md). At each live stage the maximizer sees two bits $(X_t,H_t)$ and plays a bit $A_t$. The minimizer simultaneously chooses continue or a guess of $A_t$. Continuing keeps the game live and pays $0$ for $A_t=X_t$, $-1$ otherwise. A guess yields a permanent public payoff of $-1$ for a correct guess and $+1$ for an incorrect one, including the stopping stage. The minimizer sees no extra payoff signal. At $t=0$ both maximizer bits are independently fair and the minimizer sees a blank.

On transition to each stage $t\ge1$, draw $(X_t,H_t)$ independently fair and draw an independent mode. The minimizer observes the mode and the indicated message:

| Mode | Probability | Message |
| --- | --- | --- |
| Link | $q$ | $H_{t-1}\oplus H_t$ |
| Tell | $r$ | $H_{t-1}\oplus X_t$ |
| Blank | $1-q-r$ | A fixed blank |

Use this same hidden transition at every public state and action. The public transitions depend only on public state and actions. Two rows with different old keys are disjoint on each of the two nonblank modes and identical on blanks, so their total variation is $q+r$. Since each new key is fair and the next row uses only that key, every two-step hidden row is identical.

In the ordinary game always play $A_t=X_t$. Just before a tell the absolute value of the previous key remains fair conditional on the minimizer's past, including survival. To see this, start at the last tell or blank (or stage zero). The new key there is fresh and independent of all observations through that stage, including the public action. Until the next tell or blank, link messages specify only successive key differences. Simultaneously flipping all the keys in this segment preserves those messages, the past public actions $X_j$, and every past decision of the minimizer given its random seed. At a tell its ciphertext therefore leaves the new independent $X_t$ fair. On a link or blank the current $X_t$ does not enter the message at all. Guessing thus has conditional expected permanent payoff zero, and continuation pays zero. Conversely a minimizer who always continues bounds the payoff above by zero against every strategy. These two rules give the claimed ordinary value.

## Turning rare histories into a controlled stopping probability

Put $\lambda=1-\gamma$, $h=\lambda/(2+\lambda)$ and $\delta_d=q^{d-1}r$. The following strategy works whenever $h\le\delta_d$. For $t\ge d$, let $E_t$ be the event of links at stages $t-d+1,\ldots,t-1$ and a tell at $t$ (zero links for $d=1$). The disclosed $H_{t-d}$, the link messages and the last ciphertext determine $X_t$ exactly on $E_t$. All the modes are independent of the maximizer's entire stream of private bits and independent random coins.

Do not stop before $d$. Write $S_t=(1-h)^{\max(t-d,0)}$ for the desired probability of being live at the start of stage $t$. Accept an eligible tell at stage $t$ with fresh probability
$$\alpha_t=\frac{h S_t}{\delta_d S_{t-d+1}}\le1,$$
and then guess the deciphered $X_t$. To verify the schedule, $E_t$ itself prevents any stop during the preceding $d-1$ stages, as they must all be links. Its flags are independent of survival to the beginning of that window. Consequently $\Pr(E_t,\text{ live at }t)=\delta_d S_{t-d+1}$ by induction, giving exactly $h S_t$ stopping mass and $S_{t+1}$ survival. In particular the stopping hazard is $h$ at each eligible **time** $t\ge d$, after averaging over flags. It need not be $h$ on individual observed histories.

For any maximizing strategy generate its actions against perpetual continuation from its independent sequence of private bits and random coins. Up to the actual stop these are exactly its actual actions. The stop time depends only on modes and acceptance coins; it is independent of this entire generated action and bit process. This independence is essential because a maximizer could otherwise choose to sacrifice accuracy only when a tell is likely. Put $m_t=\Pr(A_t=X_t)$ along the perpetual-continuation path. Before $d$ the payoff contribution is nonpositive. From $d$ onward the expected discounted payoff is the sum of
$$\gamma^t S_t\big[\lambda(1-h)(m_t-1)+h(1-2m_t)\big]$$
over $t\ge d$. A stop pays its sign forever, accounting for the lack of a factor $\lambda$ in that term. Since $\lambda(1-h)=2h$, the bracket is $-h$. The sum equals $-\gamma^d h/(1-\gamma(1-h))=-\gamma^d/3$.

For a matching lower guarantee, play $A_t=X_t$ before $d$ and afterwards match it with fresh independent probability $2/3$. Before disclosure any early guess has zero expected absorbing payoff by the ordinary-game argument. After $d$ even a guesser who knows the current $X_t$ cannot predict the fresh matching coin; its best guess gives expected payoff $-1/3$ and continuing also gives mean $-1/3$. This yields at least $-\gamma^d/3$ against every response, even with additional disclosure of past controller memory. At fixed $\gamma$, as $d$ increases any disclosure affects only a tail of normalized mass $\gamma^d$, so the augmented values converge to zero; alternatively the pre-$d$ matching rule just proved gives a lower bound tending to zero and perpetual continuation gives the upper bound zero.

## Consequence for finite-controller certificates

For every $N\ge1$ and fixed $d\ge1$, the patient limit of $L_{N,d}$ is $-1/3$. The stopping strategy above applies against every maximizing controller even without using any disclosed controller memory. Always matching with probability $2/3$ gives a one-memory-state controller guaranteeing at least $-1/3$. On the upper side $U_{N,d}=0$ at every discount: perpetual continuation is a one-memory-state minimizing controller and the ordinary value is zero. Thus both orders of controller optimization considered in the earlier notes can fail. The obstruction here survives even when both players in the game with delayed physical disclosure have unlimited memory.

This example resolves a question about an approximation method. The ordinary game has a uniform value. It leaves open pointwise discounted convergence for general contracting two-sided private kernels. The example uses zero probabilities for inconsistent link messages. In particular its argument does not establish a nonvanishing disclosure gap under a uniform positive lower bound on every joint signal atom.

## Sharp joint scale for patience and disclosure delay

In the same game the crossover is at a delay of order $\log(1/\lambda)/|\log q|$. More precisely, along $d\to\infty$ with $\lambda/\delta_d\to a\in[0,\infty]$,
$$v_{1-\lambda,d}\ \longrightarrow\ -\min\{1/3,1/(1+a)\},$$
with $1/(1+\infty)=0$. Thus every point of $[-1/3,0]$ occurs as a joint limit. Recovering the undisclosed value with vanishing error along $d\to\infty$ requires and suffices that $q^{d-1}r/(1-\gamma)\to0$.

For the upper bound run the same calibrated stopping rule with $h=\min\{\delta_d,\lambda/(2+\lambda)\}$. The coefficient of $m_t$ in the payoff bracket is now nonnegative; its maximum at $m_t=1$ is $-h$. For a lower bound always match $X_t$. Under this strategy, apart from eligible times, $X_t$ is still fair given the guesser's information. At a tell preceded by fewer than $d-1$ consecutive links, the key chain since the last blank or tell begins strictly after the most recent disclosed key. The flip symmetry above still applies. Before the first disclosure it applies to the initial fair key as well. At a link or blank the current bit is independent. A guess at any ineligible time therefore has mean zero, while a guess on an eligible tell pays $-1$. Continuing costs zero. It follows that stopping at the first eligible tell is a best response against this sender. Call its time $\tau$. The expected discounted number of eligible tells is $\delta_d\gamma^d/(1-\gamma)$. After the first eligible tell no other can overlap its defining word, since that word ends in a tell and begins with $d-1$ links; all eligible words starting later use fresh modes. Decomposition at $\tau$ gives
$$\frac{\delta_d\gamma^d}{1-\gamma}=\mathbb E[\gamma^\tau]\left(1+\frac{\delta_d\gamma^d}{1-\gamma}\right).$$
This includes $d=1$. The always-matching lower bound is $-\mathbb E[\gamma^\tau]$. Combining it with the post-disclosure $2/3$-matching lower bound proves the finite sandwich
$$-\gamma^d\min\left\{\tfrac13,\frac{\delta_d}{\lambda+\delta_d\gamma^d}\right\}
\ \le v_{\gamma,d}\le\
-\gamma^d\min\left\{\tfrac13,\frac{\delta_d}{\lambda+\gamma\delta_d}\right\}.$$
If $a<\infty$ then $d\lambda\to0$, hence $\gamma^d\to1$; if $a=\infty$ the absolute value tends to zero directly. The criterion for vanishing error follows by passing to subsequences in the compact extended interval.

There is also a second regime of exact finite values. If $\delta_d\le h_*(1-h_*)^{d-1}$ with $h_*=\lambda/(2+\lambda)$, stopping at the first eligible tell has hazard at most $h_*$ at every stage: use the same word identity with acceptance probability one and induct from the zero pre-disclosure hazards. The maximizer then does best against that rule by taking $m_t=1$ in each bracket. Always matching and stopping at the first eligible tell are a saddle, with value $-\delta_d\gamma^d/(\lambda+\delta_d\gamma^d)$.

## Exact saddle for every discount and delay

The intermediate discounts also have an exact solution. Let $u_t$ be the hazard of the **first** eligible tell given that none occurred before $t$. Start with $u_t=0$ for $0\le t<d$ and for $t\ge d$ set
$$u_t=\frac{\delta_d}{\prod_{j=t-d+1}^{t-1}(1-u_j)}.$$
This is the word and survival identity above, with an empty product for $d=1$. The hazards are nondecreasing: the first is $\delta_d$, and shifting the product window drops its oldest hazard and adds a weakly larger one, by induction. Put
$$T=\inf\{t\ge d:u_t\ge h_*\},\qquad h_*=\lambda/(2+\lambda),$$
allowing $T=\infty$. Let $B_t=\Pr(\tau\ge t)=\prod_{j<t}(1-u_j)$. The exact value is
$$v_{\gamma,d}=-\sum_{d\le t<T}\gamma^t B_t u_t-\gamma^T B_T/3,$$
where the last term is zero at infinity. A saddle uses the following rules.

* The sender always matches $X_t$ before $T$ and matches it with fresh probability $2/3$ thereafter.
* The receiver stops at the first eligible tell before $T$. From $T$ on, it thins eligible tells to give constant hazard $h_*$. Whenever it stops, it guesses the deciphered $X_t$.

To check feasibility prescribe the hazard $k_t=\min(u_t,h_*)$ and let $S_t$ be survival under these prescribed hazards. The required probability of accepting an eligible tell at $t\ge d$ is $k_t S_t/(\delta_d S_{t-d+1})$. Before $T$ this is one. At $T$ the available conditional probability is $u_T\ge h_*$. Afterwards the available probability is $\delta_d/\prod_{j=t-d+1}^{t-1}(1-k_j)$, nondecreasing since $k_j$ is nondecreasing, so the acceptance probability remains at most one. Once the last $d-1$ hazards are all $h_*$ it is constant.

Against this receiver the payoff bracket with hazard $k_t$ has nonnegative slope in the sender's matching probability before $T$ and zero slope thereafter. The sender's indicated rule attains the upper guarantee. Against that sender, even with arbitrary history-dependent guesses the payoff from $T$ on is at least $-1/3$ conditional on reaching $T$; always continuing attains it. Before $T$ the sender always matches, and the previous key remains fair at ineligible tells conditional on every reached receiver history by the same last-reset symmetry. An ineligible guess gives mean zero while continuation can secure a nonpositive payoff for the minimizer. An eligible guess gives the smallest possible payoff $-1$. Thus stopping on the first eligible tell before $T$ and obtaining $-1/3$ thereafter attains the lower bound. This proves the saddle also for $T=\infty$.

The scalar switch can be decided without waiting for an infinite recursion. For $d=1$ the hazard is always $r$. For $d>1$ let $b$ be the smaller root in $(0,1/d]$ of $b(1-b)^{d-1}=\delta_d$. This root exists since $r<1-q$ and $q^{d-1}(1-q)\le (1-1/d)^{d-1}/d$. Each finite $u_t$ is strictly less than $b$ by induction from the initialized window. Its limit is a root of the same equation, hence must be $b$. Thus $T$ is finite exactly when $h_*<b$. For $T=\infty$ the exact first-occurrence transform above avoids an infinite sum.

[Exact arithmetic check](check_stale_key_stopping.py) verifies the hidden row distances, the two-step row identity, the ordinary fair-key invariant, decoding on link paths and 24 discounted saddle cases. It propagates live mass by link streak and checks the value against a receiver best response, including switches strictly after the first disclosure and cases in which the sender never switches.

## The disclosed game also has a uniform value

For each fixed $d$ the two values $0$ (ordinary) and $-1/3$ (with disclosure) are uniform values from the specified prior. For the disclosed lower bound, matching with fresh probability $2/3$ secures $-1/3$ even against current-bit disclosure. The following blocking argument gives one minimizing strategy per accuracy simultaneously for all sufficiently large finite-average horizons and all sufficiently patient discounts.

Choose a block length $L>d$. In each live block the receiver privately samples a fresh uniform index $J$ from $d,\ldots,L-1$, with index zero at the block start. It considers stopping only at that index, and only on an eligible tell. Disclosures and all the modes needed to decode the candidate are available by then. Conditional on the entire past at the start of the block, generate the maximizer's private stream and actions against perpetual continuation through that block. This path is independent of the block's fresh modes and $J$. Let $m$ be its mean matching probability over the candidate indices. At any such index the eligibility probability is $\delta_d$, regardless of the starting histories. Thus on a randomly accepted eligible trial, matching has conditional probability $m$, and the permanent payoff has conditional mean $1-2m$. On a continued block the mean block payoff differs from $m-1$ by at most $d/L$: conditional on the simulated sender path the continuation probability is constant, and only the excluded first $d$ stages can change the all-stage average.

Use the [uniform rare-tell score construction](UniformRareTell.md#one-strategy-for-all-horizons) on the block clock, with perfect tell strength $s=1$, tell frequency $\delta=\delta_d$ and target $m_*=2/3$. For clarity, at score $z$ that construction prescribes total hazard $h(z)\le\delta/2$, implemented by accepting the candidate if eligible with probability $h(z)/\delta$. On a continued block update by
$$Y=\frac{1-h(z)}{\delta-h(z)}\mathbf1_{E_J}\big(\mathbf1_{A_J=X_J}-2/3\big),$$
using the decoded bit only on $E_J$. Since the test time is uniform and each candidate has identical eligibility and acceptance probabilities, conditional on the past and continuation $\mathbb E Y=m-2/3$, $\lvert Y\rvert\le2/\delta$, $\mathbb E|Y|\le1$ and $\mathbb E Y^2\le2/\delta$. A stop gives expected excess $-2(m-2/3)$ above the target payoff. These are exactly the conditional inequalities used by the cited score-potential proof. Its continuation payoff identity has additive error at most $d/L$ here. The proof sums conditional expectations and permits $m$ to vary with both past histories. It yields an upper bound $-1/3+\varepsilon/2+d/L+C(\varepsilon,\delta)/k$ over $k$ whole blocks when the absorbing payoff is counted from the beginning of the stopping block.

At most one block is revalued this way, costing at most $2L/n$ for $n$ actual stages; an incomplete last block adds at most another $2L/n$. First choose $L$ with $d/L<\varepsilon/4$, then take $n$ sufficiently large. This is a strategy independent of $n$. The Abel averaging identity for expected finite-horizon averages gives the discounted guarantee for the same strategy. Dependence on $d$ is allowed in both its construction and the horizon threshold.
