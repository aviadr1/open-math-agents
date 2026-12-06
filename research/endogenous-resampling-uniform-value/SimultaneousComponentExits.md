# Certifying private values with simultaneous, action-dependent exits

Partition the finite public states into live regions $C$, optional transient states, and absorbing states with known constant rewards. At each live state $s$ each player has a nonempty ordinary menu $I_s,J_s$ and possibly some exit moves $E_s,D_s$. Two ordinary moves keep the public state in $C$; they may move it anywhere inside $C$. Every other profile is an attempt. Its entire transition row $T_{sab}$ may depend on both actual moves, including which ordinary move the opponent selected. All moves and the public successor are observed. Stage rewards are in $[-M,M]$.

Assume that with both seats restricted to ordinary moves, either seat can secure the constant $g_C$ in a fresh length-$H$ block from every state in $C$, to error $e_H\to0$, uniformly over all fixed initial type pairs and both old private histories. The same own plan works over those pasts at each starting state. This is available, for example, from the [public harmonic-space theorem](PublicHarmonicSpace.md) for positive posterior-signature private kernels when the internal public operator has only constant fixed points. Suppose the expected total number of attempts plus transient stages is at most $B$ under every joint policy. A public potential $b(s)\ge c(s,a,b')+T_{sab'}b$, with $c$ the indicator of a charged stage, certifies $B=\operatorname{osc}b$. When regions are cooperative maximal end components and every attempt has positive chance of leaving its region, this bound is automatic by the [end-component count](SinglePublicController.md).

## Two matrix tests for a lower or upper value

Test a candidate $W$ constant at $w_C$ in each region, with the specified terminal values and $|W|\le M$. At a live state write $Z_{ab}=T_{sab}W-w_C$. The ordinary rectangle has $Z_{ij}=0$. For a lower guarantee require the following at each live state.

1. For **each** planned ordinary move $i\in I_s$, some distribution $p_i$ on $\{i\}\cup E_s$ satisfies $p_i Z_{\cdot b}\ge0$ against **every** opposing move $b$.
2. If $g_C<w_C$, there is a distribution $q$ on $E_s$ with $qZ_{\cdot j}\ge0$ against all ordinary $j\in J_s$.

At a transient state require the public maximizing player to secure $W(s)$ in the one-step matrix $T_{sab}W$. For an upper guarantee transpose the tests, reverse inequalities, and require the second test when $g_C>w_C$. For specified $W,g$ each distribution is checked by linear feasibility. Passing both sets of tests proves **uniform value $W$**, independent of the initial private records. The opposing exit can respond differently to every ordinary move. There is no requirement that the same distribution work for distinct planned moves or distinct public states.

**Strategy and quantitative bound.** For a lower strategy, in a region with $g_C\ge w_C$ first choose the ordinary internal plan's move $i$, then sample from $p_i$. This either retains the planned move or initiates an exit. Where $g_C<w_C$, use $(1-\delta)p_i+\delta q$ for $0<\delta\le1$, with an arbitrary ordinary baseline or that same private plan. Conditional on the histories and planned move, the fresh lottery is independent of the opponent's simultaneous choice. Against an ordinary reply the drift of $W$ is nonnegative. Against an exit reply the drift is at least $-2M\delta$, and that stage is charged. At transient states use the public saddle side. Consequently, at every date $t$,
$$
\mathbb E W(s_t)\ge W(s_0)-2M\delta B.
$$
Moreover the expected number of stages in regions with $g_C<w_C$ is at most $B/\delta$, since on each such stage the conditional probability of an attempt is at least $\delta$. Payoffs there can therefore be arbitrary in the specified range.

In favorable regions restart the internal $H$-plan after each attempt (including a return to the same region), each new entry and each complete block. Condition on both pasts at a block start with at least $H$ dates left. In a shadow ordinary game use the original internal plan for all $H$ stages. The opponent follows its actual rule on ordinary histories, substituting an ordinary move at its first proposed exit and playing legally thereafter. Couple the two plays up to their first attempted exit. The shadow plan simply plays its intended ordinary move even if the actual player would have replaced it by an exit. This preserves the unconditional shadow security estimate, including when either player's choice to exit depends on its private observations or the ordinary move it had selected. On an uninterrupted block the two rewards coincide. On interruption the stopped actual difference from $g_C$ and the full shadow difference differ by at most $4MH$. Relative to $W$, ordinary play in these regions needs only the lower comparison since $w_C\le g_C$. The nominal lengths of the attempted full blocks total at most $n+HN_{\rm attempt}$, and the final remainder costs at most $2MH$ (bound the entire remaining suffix once it has fewer than $H$ stages). This gives a lower error at horizon $n$ bounded by
$$
2M\delta B+e_H+
\frac{(4M+e_H)HB+2MH+2MB+2MB/\delta}{n}.
$$
The extra $2MB$ covers transient rewards. Apply the same proof with signs reversed for the upper strategy. First choose $H$ large and $\delta$ small, then take $n$ large, obtaining uniform strategies. For any deterministic decreasing evaluation with largest weight $d$, the mixture-of-averages identity replaces $1/n$ in this bound by $d$. In particular $e_H=O(H^{-1/3})$ yields error $O(d^{1/4})$ with $H=\lceil d^{-3/4}\rceil$, $\delta=\sqrt d$. With exact ordinary security at $H=1$ the bound is $O(\sqrt d)$. The one-state quitting example with mutual waiting payoff one and terminal matrix entries $0,0,1$ has discount value $\sqrt d/(1+\sqrt d)$ and uniform value zero, so the latter order can be attained. [Exact discount computation](QuittingMatrix.md)

**What the second test detects.** In an unfavorable region, seek positive probability of an own exit for every planned $i$ and allow a drift loss $\varepsilon$ times the probability of an attempt, for arbitrarily small $\varepsilon>0$. Against ordinary replies the probability of an attempt is exactly the mass on own exits. Divide the drift inequality by that mass, then take a convergent subsequence of the conditional exit mixes. This gives test 2. Taking limits of the original mixes gives test 1. The perturbation above proves sufficiency as well. This equivalence concerns the stated local strategy requirement. A private game may have a value achievable by other strategies.

## A cyclic example requiring a response to the particular ordinary move

There are two live regions $A,B$ and absorbing rewards $-1,+1$. Set the candidate values $w_A=1/4,w_B=-1/4$. Each seat has ordinary choices $1,2$ and exits $e,f$. For moves in this order use the skew-symmetric drift matrix
$$
Z=\begin{pmatrix}
0&0&a_1&-a_1\\
0&0&a_2&-a_2\\
-a_1&-a_2&0&c\\
a_1&a_2&-c&0
\end{pmatrix},
\qquad a_1=1/8,\quad a_2=c=1/4 .
$$
Each attempted profile goes to the other region with probability $1/4$. With the remaining probability $3/4$ it draws a terminal sign of conditional mean $(w_C+Z_{ab}-w_{\rm other}/4)/(3/4)$. All these means lie in $[-1,1]$. Thus the stated drift is realized by explicit rational transitions. Ordinary pairs stay in the current region. They can also move the internal public state by any two-sided rule there. Use any bounded private rewards throughout.

For a planned $i$, mix on $(i,e,f)$ proportionally to $(c,a_i,a_i)$. This equalizes every opposing column to zero drift, and skew symmetry gives the column rule. The normalized exit-only mix is fair on $e,f$ and equalizes both opposing ordinary moves. In fact the exact equalizer already has own-exit probability at least $1/2$. Against any opponent the expected number of attempts before absorption is at most $4/3$, and the expected number of live stages under either strategy is at most $8/3$. Thus the averaged value in this example is within $16M/(3n)$ of the candidate, even without any hypothesis on the waiting payoff or hidden kernels. The two targets can differ although publicly visible modes communicate in both directions. Equalization against the ordinary columns forces equal weights on $e,f$; equalization against the two exit columns then forces their common weight to be $a_i/c$ times the weight on $i$. One common equalizer on the three labels cannot cover both ordinary moves. [Exact transition and saddle checks](check_simultaneous_component_exits.py)
