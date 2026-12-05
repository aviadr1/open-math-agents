# Two layers suffice to test a pair of exterior sites in a repeated arrangement of lines

Consider a rank-$2m$ homogeneous determinantal basis law and disjoint reported groups of rank $m\ge2$. Each report excludes saturation of its group (cap $m-1$). Fix two exterior probe columns. Whiten **all columns except the probes** to total covariance $I$, transforming the probes by the same congruence. A singular background gives empty-probe mass zero and already rules out a positive covariance. Suppose there is a unitary identification of the whitened space with $\mathbb C^2\otimes\mathbb C^m$ such that each reported span is $\ell_i\otimes\mathbb C^m$ for some line $\ell_i\subset\mathbb C^2$.

**Theorem.** Under these hypotheses the conditional covariance of the two probes is nonpositive whenever acceptance has positive mass. With the background fixed, this holds for **every** pair of probe vectors. Group covariances need not be multiples of their span projections or diagonal in any common basis. There may be any number of distinct lines. In particular any two different reported triples can simultaneously saturate at rank six, independently of the directions of the two probes. This is a fixed-background pair theorem; changing the other columns by exterior conditioning or weights can change the whitened geometry.

## Compare exactly with a four-dimensional model

Write $P_i$ for the orthogonal projection on $\ell_i$, $R_i=(I_2-P_i)\otimes I_m$, and $p_i$ for the determinant of the group's covariance on its span. Replacing a group by a spectral factor with exactly $m$ columns preserves its count and every exterior pattern. Put $d_{ij}=1-|\langle t_i,t_j\rangle|^2$ for unit generators of the lines and $p=\sum_i p_i$. The mass of violation $i$ with no probes selected is $p_i$. A double violation exhausts the rank, with mass $p_ip_j d_{ij}^m$ by the block Gram determinant. There are no triple violations. Set
$$
A_m=1-p+\sum_{i<j}p_ip_jd_{ij}^m,\qquad T=I-\sum_i p_i R_i .
$$
For probe vectors $u,v$ the four accepted masses in order are
$$
A_m,\quad u^*Tu,\quad v^*Tv,\quad
B(u,v)=\|u\wedge v\|^2-\sum_i p_i\|R_i u\wedge R_i v\|^2 .
$$
Inserting one or two vectors into the complementary space of a saturated group gives its loss in those cells. Only the empty cell has a double-loss correction. Compare the [two-report determinant formulas](TwoFullBlocks.md). Write $D_m(u,v)=(u^*Tu)(v^*Tv)-A_m B(u,v)$.

Let $L$ be **any** two-dimensional layer subspace of $\mathbb C^m$. A physical rank-four model on $\mathbb C^2\otimes L$ can keep the same $p_i$ for all reports. Compress each group's covariance to that four-space. Its restriction to $\ell_i\otimes L$ is positive definite with determinant at least $p_i$: the original covariance on the group span is a positive contraction, and its determinant is at most the product of the two complementary principal determinants, the second at most one. Scale each compressed covariance down until its two-dimensional determinant is $p_i$. Their sum is at most the identity, so fill the remainder by unused columns. Use exactly two columns per reported group. Each report now caps at one. Eliminating a cap-one pair preserves stability: polarize its common count variable and specialize the two variables at zero and two, retaining the degree-zero and degree-one count terms. Repeating leaves a stable exterior polynomial and hence nonpositive pair covariance. [Cap-one elimination](SignalElimination.md)

On vectors from this four-space the four-dimensional model gives the same single- and double-probe cells. Its empty cell is $A_2\ge A_m$, because $0\le d_{ij}\le1$. The physical double-probe mass is nonnegative, so $D_m(u,v)\ge D_2(u,v)\ge0$ for every such pair.

## Probes spread over more than two layers

Write $u=e_1\otimes a+e_2\otimes b$ in a color basis. Choose $L$ containing $a,b$ and of dimension two. Split $v=v_0+v_1$ into its parts on $L$ and $L^\perp$. Both $T$ and every $R_i$ preserve this splitting. In particular $R_i u\wedge R_i v_0$ and $R_i u\wedge R_i v_1$ are orthogonal, and the same holds before projection. Consequently
$$D_m(u,v)=D_m(u,v_0)+D_m(u,v_1).$$
The first term has the four-dimensional certificate. For the second, expand $u=\sum_k x_k\otimes f_k$ and $v_1=\sum_j y_j\otimes g_j$ on orthonormal layer bases for $L$ and $L^\perp$. Their layer supports are disjoint, also after applying any $R_i$. Each wedge norm in $B(u,v_1)$ is therefore the product of squared vector norms, and each norm is the sum of its layer contributions. Since $T$ acts by the same color matrix on every layer, the single-cell product expands in the same manner. This gives
$$
D_m(u,v_1)=\sum_{k,j}D_m(x_k\otimes f_k,y_j\otimes g_j).
$$
Each summand uses just the two layers $f_k,g_j$ and is nonnegative by the preceding comparison. This proves the theorem, including complex probes and coincident lines.

[Exact rank-six basis enumeration](check_repeated_layers.py)
