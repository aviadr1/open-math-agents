# Which common reports retain the most private memory?

During the preparation phase, consider a binary hidden bit with persistence odds $t>1$ and an independent symmetric reporting channel with correctness odds $r\ge t$. Thus the bit stays fixed with probability $t/(1+t)$ and its new report is correct with probability $r/(1+r)$. Fix any common report word $w$ of length $m\ge1$. Let $d(w)$ be the total variation distance between the endpoint bit posteriors starting at initial bit zero and initial bit one, in both cases conditional on $w$. All words have positive probability.

**Theorem.** Among all length-$m$ words, an alternating word maximizes $d(w)$. Set $D=r(t^2-1)$ and $\lambda=(r+1+\sqrt{(r+1)^2+4D})/2$. Then
$$ \lim_{m\to\infty}\left(\max_{|w|=m}d(w)\right)^{1/m}=D/\lambda^2. $$
In the [two-report preparation example](CommonPrivateReports.md), $r=t=3$ and the sharp exponential rate is $(4-\sqrt7)/3$, about $0.4514$, per report. Each endpoint cell has probability at least $1/(1+rt)$. Thus this same exponent controls relative errors between endpoint laws starting under different priors, uniformly over words. It is also attained for total variation when both starts are allowed. The other player's entire residual history is immaterial once the starting pair and common word are fixed, by the factorization in the preparation theorem.

**Proof.** Omit the same scalar denominator $(1+r)(1+t)$ at every step. Write $M_j$ for the bit transition matrix with rows $(t,1),(1,t)$ followed by a diagonal emission matrix with entry $r$ at bit $j$ and one at the other bit. The product $M_w$ has determinant $D^m$. If $s_i(w)$ is the sum of its row $i$, direct subtraction of the normalized rows gives the exact binary identity
$$ d(w)=\frac{D^m}{s_0(w)s_1(w)}. $$
It suffices to minimize both row masses at once after the first symbol is fixed. Complementing every bit exchanges the starts, so either first symbol gives the same maximal distance.

Let $a,b$ be the unnormalized masses at the bit matching the last report and at its opposite. After the first report $a\ge b$ for either initial bit, since $r\ge t$. Prediction gives $p=ta+b$, $q=a+tb$ with $q\le p\le tq$. Repeating the report gives ordered masses $(rp,q)$, while changing it gives ordered masses $(rq,p)$. Both remain ordered because $r\ge t$.

For $n$ remaining reports let $(u_n,v_n)$ be the coefficients of the final mass when every report changes. They start at $(1,1)$ and evolve backwards by
$$ (u_{n+1},v_{n+1})=(ru_n+tv_n,\;rtu_n+v_n). $$
They are nonnegative and $v_n\le tu_n$: at the next step the difference $tu_{n+1}-v_{n+1}$ equals $(t^2-1)v_n$. By induction the all-changing continuation minimizes the mass for every ordered pair. Indeed with an optimal suffix of length $n$, repeating now costs $(p-q)(ru_n-v_n)\ge0$ more than changing now. This applies to both initial rows with the same first report and proves finite-length optimality.

Forward along the minimizing word, each change sends the column $(a,b)$ to $G(a,b)$ with rows $(r,rt)$ and $(t,1)$. The positive matrix $G$ has trace $r+1$, determinant $-D$ and larger eigenvalue $\lambda$. From either strictly positive first-step mass vector the row mass therefore grows as a positive constant times $\lambda^{m-1}$, by the Perron eigenvector decomposition. The determinant identity gives the limit. Finally, one prediction puts the odds between $1/t$ and $t$, and one report multiplies them by either $r$ or $1/r$. This gives the endpoint cell bound. Any posterior from a mixed prior is a mixture of the two fixed-start posteriors with updated weights, so the same diameter applies.

[Lean proof of likelihood minimization for arbitrary length and real odds](AlternatingReports.lean) · [Exact enumeration and determinant checks](check_common_private_reports.py)
