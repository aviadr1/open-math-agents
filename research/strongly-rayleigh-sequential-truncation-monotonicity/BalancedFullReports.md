# A hard-report margin without a layer decomposition

Use the rank-$2m$ background and notation of the [strength polynomial](DilutingFullReports.md), with $m\ge2$ and full report strength. The weighted sum of the reported span projections is $S=\sum_i p_i\Pi_i$. Its normalized trace is $p/2$, where $p=\sum_i p_i$. Let
$$
E=S-(p/2)I,\qquad \epsilon=\|E\|_{\rm op},\qquad \gamma=p^2/4-G .
$$
Here $G$ is the total probability mass of double violations in the whitened background. For **every** probe plane $H$, its normalized determinant gap satisfies
$$
\det Q-A C\ \ge\ \gamma-2|p/2-G|\epsilon-\epsilon^2. \tag{1}
$$
Nonnegativity of the right side therefore certifies the hard-report binary sign for arbitrary complex probes. Positive right side gives a strict uniform margin multiplying the squared area of the two probes in the odds comparison. The criterion uses the original hard groups; it imposes no simultaneous decomposition on their projections.

**Proof.** Write $A=1-p+G$ for the accepted empty mass, $d=\sum p_i\det(\Pi_{i,H})$, $Q=(1-p)I_H+S_H$ for the single-cell matrix and $C=1-p+\operatorname{tr}S_H-d$ for the normalized double cell. The identity
$$
\det Q-AC
=\det S_H-G(1-p+\operatorname{tr}S_H)+A d
=\gamma+(p/2-G)\operatorname{tr} E_H+\det E_H+A d
$$
gives (1), since $A,d\ge0$ and both eigenvalues of $E_H$ have absolute value at most $\epsilon$. One can also test the stronger sufficient condition that the operator
$$
\bigwedge^2(S-GI)+A\sum_i p_i\bigwedge^2\Pi_i-A G I
$$
is positive semidefinite. Its evaluation on the unit volume vector of $H$ is exactly the same determinant gap, by the two-dimensional determinant identity. Positivity on decomposable vectors is necessary and sufficient for the fixed-background all-probe comparison.

**Why balance gives a margin.** For a pair of spans let $d_{ij,k}$ be the squared sines of their $m$ principal angles. Their mean is $1-\operatorname{tr}(\Pi_i\Pi_j)/m$ and their product is the normalized joint volume $g_{ij}/(p_ip_j)$, also if some angles vanish. Summation gives the exact identity
$$
\gamma=\frac{\operatorname{tr}E^2}{2m}+
\sum_{i<j}p_ip_j\left(\frac1m\sum_k d_{ij,k}-\prod_k d_{ij,k}\right).
$$
Indeed the weighted sum of the means is $(p^2-\operatorname{tr}S^2/m)/2$. Every parenthesis is nonnegative. For $m\ge2$ equality in one parenthesis requires all its entries to be zero or all to be one: the product is at most the smallest entry, and equality with the mean forces all entries equal and their common value to equal its $m$th power.

It follows that $S=(p/2)I$ suffices for the binary sign at full strength. With positive total weight there is a strictly positive margin unless the family consists of two orthogonal complementary spans, with possible repeats and equal total weight on each. Indeed zero slack would force every two spans to be identical or orthogonal, and the balance equation then forces exactly two complementary lines of projections of equal weight (that is, two distinct rank-$m$ spans). For a balanced family with any other geometry, (1) continues to give strict positivity after sufficiently small changes in the spans and weights, including changes destroying all common reducing subspaces.

**An irreducible rank-six example.** In $\mathbb R^3\oplus\mathbb R^3$ use the graphs of the three matrices
$$
0,\qquad \operatorname{diag}(200,201,202)/100,\qquad -2I+J/100,
$$
where $J$ cyclically permutes the three basis directions. Assign their saturation weights $6/625,1/125,1/125$. They are feasible: put covariance $p_i^{1/3}\Pi_i$ on each span, then fill the remainder of the identity by unused columns. All three cube roots are below $1/3$. Every pair of graphs is transverse. In the exact rational check, using the largest absolute row sum of $E$ as an upper bound on $\epsilon$, the right side of (1) exceeds $1/100000$.

There is no proper common reducing subspace, even over $\mathbb C$. An orthogonal projection commuting with the first span projection is block diagonal, say $X,Y$. Invariance of the second graph gives $YD=DX$ for its diagonal matrix $D$. Taking adjoints implies $X$ commutes with $D^2$, which has distinct eigenvalues, so $X$ is diagonal and $Y=X$. Invariance of the third graph forces $X$ to commute with the three-cycle $J$, making it scalar. Thus this all-probe sign does not require the layer hypotheses. [Exact rational certificate](check_balanced_full_reports.py)
