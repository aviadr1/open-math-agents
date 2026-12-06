# The two-cap rectangle inequality in fixed total degree

**Theorem.** Let $P(z,w,x,y)$ be a homogeneous real stable polynomial of degree $n$ with nonnegative coefficients, of degree at most one in each of $x,y$. Sum coefficients over any rectangle of allowed powers of $z,w$ (lower as well as upper bounds are permitted). Write the result as $a+bx+cy+dxy$. Then $bc\ge ad$.

Thus a counterexample to the [two-indicator reduction](TwoIndicatorReduction.md) with two caps must have at least two total degrees **in the four-variable marginal polynomial**. Marginalizing extra unobserved sites at one can produce several degrees even if the original prior has fixed sample size. The theorem covers, for example, any fixed-size strongly Rayleigh sample partitioned entirely into two capped groups and two individual tests. It permits arbitrary block sizes and site weights.

## Two affine variables give a determinant representation

The result is immediate for degree zero or one. Otherwise, by continuity, first replace $(z,w)$ by $(z+\epsilon w,w+\epsilon z)$ and $(x,y)$ by $(x+\epsilon(z+w),y+\epsilon(z+w))$ for $0<\epsilon<1$. These substitutions preserve all upper half-planes, homogeneity, nonnegative coefficients and the degree bounds on $x,y$. For a nonzero $P$, after these substitutions $p(z)=P(z,1,0,0)$ has degree $n$, positive constant coefficient and leading coefficient $c_0>0$. It is real-rooted by stability, with all roots negative. Put $p_1=P_x(z,1,0,0)$, $p_2=P_y(z,1,0,0)$ and $p_{12}=P_{xy}(z,1,0,0)$.

Apply the residue argument from the [single-cap moment lemma](SingleCapStronglyRayleigh.md) at the real specialization $x=y=0$. Explicitly factor the nonnegative polynomial $p_1p_2-pp_{12}=s\bar s$. The Hermitian rational matrix with diagonal $p_1/p,p_2/p$ and upper entry $s/p$ has determinant $p_{12}/p$. Its residue $R_r$ at each pole $r$ is positive semidefinite with rank at most the root multiplicity: the diagonal residues are nonnegative by stability, and the double-pole coefficient in $p_{12}/p=(p_{12}/p_1)(p_1/p)$ is nonnegative, vanishing at a simple root. If $p_1=0$ identically, stability forces $p_{12}=0$ here: otherwise the nonnegative Rayleigh difference at positive $z$ is impossible. The other zero cases follow by symmetry. The bounds $\deg p_i\le n-1$, $\deg p_{12}\le n-2$ give $\deg s\le n-1$, so there is no polynomial part in any entry.

List the roots as $r_1,\ldots,r_n$ including repetitions. Split each residue into rank-one outer products and pad with zero rows to its multiplicity. This gives an $n\times2$ matrix with columns $u,v$ and the rational matrix above equals $[u,v]^*\operatorname{diag}((z-r_j)^{-1})[u,v]$. The two-column determinant lemma, or expansion of the four coefficients in $x,y$, now gives
$$
P(z,w,x,y)=c_0\det\big(\operatorname{diag}(z-r_j w)+x uu^*+y vv^*\big).
$$
Indeed the identity at $w=1$ matches the four coefficients by construction, and homogeneity restores $w$. Only this four-variable polynomial is represented.

## Applying the cap to diagonal factors

Write $L$ for the rectangular summation operator and $f(J)=L\prod_{j\in J}(z-r_j w)$ for subsets of $[n]$. Put $F=f([n])$, $F_i=f([n]\setminus\{i\})$ and $F_{ij}=f([n]\setminus\{i,j\})$. These are positive-weight assignment sums: each factor chooses one of two bins and the bin occupancies must lie in the two allowed intervals. The negative lattice inequality for weighted assignments gives $F_iF_j\ge FF_{ij}$ for $i\ne j$. Apply it to the two sets missing $i$ and $j$, respectively. It works for nonidentical factor weights and zero feasible masses. [Kahn and Neiman, equation (39)](https://arxiv.org/pdf/1001.0610)

Expansion of the determinant gives
$$
a/c_0=F,\quad b/c_0=\sum_i F_i|u_i|^2,\quad
c/c_0=\sum_i F_i|v_i|^2,\quad
d/c_0=\sum_{i<j}F_{ij}|u_iv_j-u_jv_i|^2 .
$$
By the two-vector Gram determinant identity the difference $(bc-ad)/c_0^2$ is
$$
\left|\sum_i F_i\bar u_i v_i\right|^2+
\sum_{i<j}(F_iF_j-FF_{ij})|u_iv_j-u_jv_i|^2\ge0 .
$$
Taking $\epsilon\downarrow0$ proves the assertion even for vanishing extreme coefficients of the original polynomial.
