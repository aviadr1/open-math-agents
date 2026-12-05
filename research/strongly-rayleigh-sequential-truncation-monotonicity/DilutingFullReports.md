# A positive interval of safe report strengths at exhausted rank

Fix a rank-$2m$ homogeneous determinantal background with disjoint rank-$m$ saturation reports, $m\ge2$. Work with the whitened background excluding the two probes, as in the [exhausted-rank comparison](ExhaustedRankCollisions.md). Model a report of strength $t\in[0,1]$ by independently detecting each saturated group with probability $t$ and conditioning on **no detection**. At $t=1$ these are the original hard reports. Vacuous groups can be omitted. This operation is physical: scale each reported group's covariance by $t^{1/m}$ and give its lost covariance to unused columns. Its saturation weight is multiplied by $t$, and each double-saturation weight by $t^2$. The total background covariance stays the identity. Inclusion-exclusion for every exterior pattern agrees with independent detection because a double saturation exhausts the rank.

**Theorem.** For every fixed such background there exists $t_*>0$ such that at every $0\le t\le\min(t_*,1)$ the two-probe covariance is nonpositive for **all** choices of the two exterior vectors simultaneously, whenever conditioning has positive mass. The reported spans, their pairwise intersections, and their number are unrestricted. For three pairwise-transverse triples at rank six, the proof always gives a strict small-positive-strength sign on every two-plane. The bound can depend on the background; the hard-report sign in general remains open.

## A scalar polynomial on probe planes

Let $U_i$ be the reported span, $\Pi_i$ its projection, and $p_i$ the determinant of its covariance there. Put $p=\sum p_i$, $S=\sum p_i\Pi_i$, and $G=\sum_{i<j}g_{ij}$ for the sum of the joint basis masses. Here $g_{ij}=p_ip_j$ times the squared volume of concatenated orthonormal bases for $U_i,U_j$. For a probe two-plane $H$ use subscripts $H$ for orthogonal compression and define
$$
d(H)=\sum_i p_i\det(\Pi_{i,H}),\qquad
c(H)=\sum_i p_i\det(I_H-\Pi_{i,H}),\qquad b(H)=\det S_H-G .
$$
For orthonormal probes in $H$, the empty mass is $A_t=1-tp+t^2G$, the matrix of the single-probe masses on $H$ is $Q_t=(1-tp)I_H+tS_H$, and the double mass is $C_t=1-tc(H)$. For general probes the odds difference is
$$
|u^*Q_t v|^2+\|u\wedge v\|^2(\det Q_t-A_t C_t).
$$
Since $c=p-\operatorname{tr}S_H+d$, direct expansion gives
$$
\det Q_t-A_tC_t=t\,[d+t(b-pd)+t^2Gc] . \tag{1}
$$
Therefore (1) being nonnegative on every two-plane is both sufficient and necessary for the all-probe conclusion: on any chosen plane use an orthonormal basis diagonalizing $Q_t$ to remove the extra square. The case of dependent probes is automatic. This is a quadratic test after removing the factor $t$.

## Equality at zero projected area

If $d=0$ then every projection of $U_i$ onto $H$ has rank at most one. For each nonzero projection write $\Pi_{i,H}=s_i h_i h_i^*$ with $h_i$ unit and $s_i>0$, and put $L_i=U_i\cap H^\perp$ of dimension $m-1$. The pair estimate from expansion along the two rows of $H$ gives
$$
g_{ij}\le p_ip_j s_i s_j(1-|h_i^*h_j|^2).
$$
A rank-zero endpoint makes both sides zero. Summing gives $b\ge0$ by the two-dimensional Gram determinant. When the right side is positive, equality holds precisely when $L_i$ and $L_j$ are orthogonal complements in $H^\perp$. Indeed, take orthonormal bases in $U_i,U_j$ with only one vector in each basis projecting onto $H$. The missing factor on the right is the squared determinant of the $2m-2$ unit basis vectors in $L_i,L_j$. It equals one exactly for an orthonormal concatenation.

Suppose $d=b=0$ on some plane and $G>0$. Each pair with two distinct projected lines must attain this positive equality. Three different lines are impossible: their three $(m-1)$-dimensional kernels would be pairwise orthogonal in dimension $2(m-1)$. There are exactly two projected lines. All groups above either line share the same $(m-1)$-plane, since their kernels equal the orthogonal complement of any one kernel from the other line. A group with zero projection has no joint saturation with any group. Hence the failure graph consists of one complete bipartite component plus isolated groups; within each of its two parts all spans meet in codimension at most one. The [matched-family theorem](CompressingAdjacentSpans.md#many-families-and-the-remaining-three-triple-case) gives full hard-report regression in this case. It applies also to the physical diluted model at every positive strength: all group spans and all pairwise feasibility relations are unchanged. If $G=0$, (1) in its equivalent form $t A_t d+t^2\det S_H$ is nonnegative directly.

## Uniformity over all choices of probes

In the remaining case $b>0$ wherever $d=0$. Both are continuous on the compact complex Grassmannian of two-planes. On a neighborhood of the zero set, $b-pd$ is strictly positive, so (1) is positive for every $t>0$. On its compact complement $d$ has a positive minimum and $b-pd$ is bounded below. Thus the bracket stays positive there for all sufficiently small $t>0$. If the zero set is empty only the latter argument is needed. This proves the claimed uniform interval. For three pairwise-transverse triples, $G>0$ and the equality classification would require a bipartite failure graph, whereas the three failures form a triangle.

One explicit certificate is to choose $\eta>0$ such that $b-pd\ge0$ whenever $d\le\eta$. On $d\ge\eta$ use $b-pd\ge-G-p^2$ since $0\le d\le p$. All strengths $t\le\eta/(G+p^2)$ are then safe. With algebraic background data the required minima or sign conditions can be tested by real quantifier elimination on orthonormal pairs (real and imaginary coordinates). This gives a background-specific bound without sampling probe directions.

[Exact checks of the strength polynomial](check_report_strength.py)
