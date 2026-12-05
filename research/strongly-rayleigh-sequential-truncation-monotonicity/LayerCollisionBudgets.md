# When the reported lines differ between layers

Fix a whitened rank-$2m$ background as in the [repeated-layer theorem](RepeatedTwoDimensionalLayers.md), $m\ge2$. Suppose the space splits orthogonally into two-dimensional planes $V_r$, and each reported rank-$m$ span is the direct sum of **one line per plane**. Write $P_{ir}$ for the projection on group $i$'s line in plane $r$; the configuration of lines may change with $r$. The covariance inside each group is arbitrary subject to the given span and physical background. Define
$$
d_{ij,r}=1-\operatorname{tr}(P_{ir}P_{jr}),\qquad
g_r=\sum_{i<j}p_ip_j d_{ij,r},\quad
g_{rs}=\sum_{i<j}p_ip_j d_{ij,r}d_{ij,s},\quad
G=\sum_{i<j}p_ip_j\prod_k d_{ij,k}.
$$
Here $p_i$ is the whitened group volume squared. If $G=0$, failures are mutually exclusive. If $G>0$ all the displayed $g$'s are positive. A sufficient condition for every pair of exterior probes to have nonpositive covariance under the **hard reports** is
$$
\sum_{s\ne r}\frac1{g_{rs}}\ \le\ \frac1G+\frac{m-2}{g_r}
\qquad\text{for every layer }r.\tag{1}
$$
This criterion uses only scalar overlaps of reported lines; it makes no reference to the probe vectors. The following proof generalizes the [two-group sector calculation](TwoFullBlocks.md) to an arbitrary number of reports. The previous repeated-layer result imposes no scalar condition when the geometry is the same in every layer.

**Operators.** Put $p=\sum_i p_i$, $S_r=\sum_i p_iP_{ir}$ and $T_r=(1-p)I+S_r$. We have $0\le S_r\le I$: on its span the determinant $p_i$ of a positive contraction is at most its smallest eigenvalue, so $p_i\Pi_i$ is bounded above by the whole group covariance. Sum before compressing to $V_r$. In particular $\operatorname{tr}S_r=p$ and $S_r\ge(p-1)I$. For a probe wedge $w=u\wedge v$ write $w_r$ for its component on $\bigwedge^2V_r$ and $w_{rs}$ on $V_r\otimes V_s$. The accepted empty mass is $A=1-p+G$. The odds difference equals the nonnegative square $|u^*Tv|^2$ plus the quadratic form on $w$ of the exterior-square single-cell operator minus $A$ times the double-cell operator, with $T=\oplus_r T_r$. These operators preserve all the listed sectors by their projection formulas. On the within-layer line the resulting coefficient is $g_r-G$: the double operator is the identity there because each complement projects to a line, and $\det T_r=1-p+\det S_r=1-p+g_r$.

On the sector $r,s$ define
$$
B_{rs}=I-\sum_i p_i(I-P_{ir})\otimes(I-P_{is}),\qquad
K_{rs}(z)=T_r\otimes T_s-(1-p+z)B_{rs}.
$$
The required operator there is $K_{rs}(G)$. In particular
$$
K_{rs}(0)=S_r\otimes S_s+(1-p)\sum_i p_i P_{ir}\otimes P_{is}\succeq0.
$$
For $p\le1$ both terms are positive semidefinite. For $p>1$ use $S_r\ge(p-1)I$ and $\sum_i p_iP_{ir}\otimes P_{is}\preceq I\otimes S_s$. This positivity does not require the hypothetical empty mass $1-p$ to be nonnegative.

**The two-layer certificates.** On $V_r\oplus V_s$ compress, scale, and complete the group covariances as in the repeated-layer proof. This preserves $p_i$ for each group, and all reports become two-column exclusions. Their double violations now have total mass $g_{rs}$. The cap-one stability theorem applied to arbitrary probes on these two layers gives
$$
\langle w_{rs},K_{rs}(g_{rs})w_{rs}\rangle+
(g_r-g_{rs})\|w_r\|^2+(g_s-g_{rs})\|w_s\|^2\ge0 .
$$
Indeed the projection of $w$ to the exterior square of the two layers remains decomposable. Choose an orthonormal basis for its probe plane diagonalizing the compression of the single-cell matrix; this removes the extra square in the odds and retains every multiple of the plane's wedge. The zero projection is harmless.

Multiply this inequality by $G/g_{rs}\le1$. Affinity in $z$ and positivity at zero show that $K_{rs}(G)$ dominates $(G/g_{rs})K_{rs}(g_{rs})$. After summing, the within-layer coefficient required at $r$ is $\sum_{s\ne r}(G/g_{rs})(g_r-g_{rs})$. It is at most $g_r-G$ exactly under (1), proving the claim.

**A rank-six family with three distinct principal angles.** In each of three layers use three fixed color lines, but cyclically permute their assignment to the three reported groups as the layer varies. Give the groups equal volume weights $p_0>0$. Let $a,b,c$ be the three pairwise squared sines for the fixed lines, all positive. Then for all distinct layers
$$
g_r=p_0^2(a+b+c),\qquad
g_{rs}=p_0^2(ab+bc+ca),\qquad G=3p_0^2abc.
$$
In particular $Gg_r\le g_{rs}^2$, by $(ab+bc+ca)^2\ge3abc(a+b+c)$. Consequently $2/g_{rs}\le 1/G+1/g_r$ by the arithmetic-geometric mean inequality. The criterion holds for all probe directions. Real lines of slopes $0,1,3$ give three different angles for **each** pair of triples, so they cannot have the repeated-line tensor form. Each pair can saturate together, and no two spans meet. Small equally scaled unit columns, one per line per group, with unused columns filling the identity, physically realize this family. If the lines give distinct squared sines the inequalities are strict, so small changes in the layer angles and group weights also pass (1).

[Exact rational layer and hard-report calculation](check_layer_collision_budgets.py)
