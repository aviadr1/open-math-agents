# A patient-value rate from random episode lengths

Use the positive private kernels in the [two-path comparison](ApproximatePrivateCouplings.md). Suppose either seat can force a return from any public state to the same anchor $s_*$ in expected time at most $B$, including against privately informed policies. Let $g$ be the resulting constant uniform value. For any deterministic **nonincreasing** weights $w_0\ge w_1\ge\cdots\ge0$ summing to one, put $d=w_0$ and let $u_w$ be the value at $s_*$ with a fresh independent reference prior. Define
$$
E(d)=6Md/\delta+2M\min(1,\sqrt{3N\delta/\eta}),
\qquad \delta=\min(d^{2/3},1/2,\eta/(1+\eta)).
$$
Then
$$
|u_w-g|\le E(d)+2MBd,\qquad
|v_w(s,\mu)-g|\le 2E(d)+4MBd.
$$
The second bound holds from every public state and any admissible initial private records. Thus average values converge at rate $O(n^{-1/3})$ and normalized discounted values at rate $O((1-\gamma)^{1/3})$. The same constants control every decreasing evaluation with given largest weight. A common component of all public rows suffices for the anchor hypothesis: choose a state of positive common mass and bound its hitting time geometrically.

**Sampling a block.** Take a positive integer-valued random duration $L$ independent of game play with $\Pr(L>t)=w_t/d$, $t\ge0$. This is a survival function, also for finite-support weights, and $H=\mathbb E L=1/d$. At the anchor start a reference $w$-security strategy transferred by the [initial-record comparison](InitialPrivateRecords.md). Privately end the active block with the indicated hazards after each played stage. Use fresh independent coins and let no within-block decision depend on a future ending time. Return to the public anchor using the appropriate seat's steering policy and repeat. Only the security player needs the block clock. An opponent may respond to all public evidence about past blocks.

Conditional on both pasts at a block start, the expected total payoff over its full active duration is at least $H(u_w-E(d)-\varepsilon)$ for the maximizer. Indeed simulate the path with the same initial records and strategy rules if this block continued forever. Up to any active stage the response there defines a legal opponent. The independent survival probabilities weight that path's rewards exactly by $w_t/d$. Apply the transferred guarantee. Reverse signs for the minimizer. An arbitrarily small strategy error $\varepsilon$ allows summable infinite evaluations.

**Counting completed and unfinished play.** Let $N_n$ count active block starts within the first $n$ stages, starting at the anchor. Summing the expected *full* active lengths of all these blocks gives $H\mathbb E N_n$, since starting by $n$ is known before drawing the duration. Their lengths sum to at most $n$ plus the overrun of the last active block. In expectation the overrun is at most
$$
R_n=\sum_{k=1}^n\mathbb E[(L-k)_+]=o(n).
$$
Indeed at most one block can start at any given stage. A start with $k$ stages left contributes expected overrun at most the indicated term. Finite first moment gives $\mathbb E[(L-k)_+]\to0$ and Cesàro averaging proves the estimate without a second moment assumption. Thus $\mathbb E N_n\le(n+R_n)/H$. Every steering period started by $n$ follows one of these active blocks. Their expected total time within the horizon is at most $B\mathbb E N_n$, by conditioning at the start of each steering period.

Compare each stage reward to $u_w\in[-M,M]$. On full active blocks the expected loss is at most $H(E(d)+\varepsilon)\mathbb E N_n$. Removing the overrun and including steering stages costs at most $2M(R_n+B\mathbb E N_n)$. Divide by $n$, take the limit superior and then let $\varepsilon\downarrow0$. This gives both long-average guarantees centered at $u_w$ with error $E(d)+2MB/H$. Comparing with the uniform value $g$ gives the first assertion.

From another initial state, steer first, with duration $\tau$. Use the transferred $w$-strategy afresh at the anchor. Conditional on arrival it guarantees the corresponding side of $u_w$ to error $E(d)+\varepsilon$ using the weights indexed from arrival. Because the weights decrease,
$$
\sum_{t\ge0}|w_{t+\tau}-w_t|=\sum_{t<\tau}w_t\le d\tau.
$$
The steering prefix and the continuation weight change cost at most $2MBd$ altogether. Combining with the first assertion proves the second.

**Exogenous multichain public states.** If the public transition matrix is action-independent, choose one anchor in each closed irreducible class $C$. Hitting that anchor from any state in $C$ has bounded mean $B_{\rm rec}$ uniformly over the finitely many classes. The first entry into the union of closed classes has bounded mean $B_{\rm tr}$. Let $p_s(C)$ be the class-hitting probabilities. Then the value at $s$ for these same weights differs from $\sum_C p_s(C)g_C$ by at most
$$
2E(d)+(4MB_{\rm rec}+2MB_{\rm tr})d .
$$
Use the classwise bound at entry. The entry class and entry time have an exogenous law. The prefix and the reindexing at entry cost at most $2MB_{\rm tr}d$ by the same shift identity. The security constructions work for every fixed pair of old private records at arrival, so correlations with the class do not require a change of prior. Periodic classes are included.
