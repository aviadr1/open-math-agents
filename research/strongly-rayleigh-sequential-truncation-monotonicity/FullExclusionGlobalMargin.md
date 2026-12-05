# A coefficient bound for the separation margin after two full exclusions

Let $A+iB$ be an admissible centered two-count pencil of capacities $d,h>0$. Use $L=L_zL_w$ with $L_z f=f(1)-[z^d]f$, $L_w g=g(1)-[w^h]g$. Write $C=-B$ and expand
$$ T(u,v)=C(1+u,1+v)/C(1,1)=\sum_{ij}t_{ij}u^iv^j. $$
Define
$$ p=t_{d0},\quad q=t_{0h},\qquad K_{ij}=1-\frac{t_{ij}}{t_{i0}t_{0j}}\quad (1\le i\le d,\ 1\le j\le h). $$
All denominators are positive, $0<p,q<1$, and $p+q-1=t_{dh}>0$. If $K$ has fewer than two singular values, put $\sigma_2(K)=0$.

For a section $D$ with $D/A\le0$ on $B=0$ use the normalization
$$ N=-D+(D_{dh}/B_{dh})B,\qquad \nu=N(1,1). $$
Every such $D$ other than a multiple of $B$ has $\nu>0$. Then
$$
 \boxed{\quad\frac{-L(D)}{\nu}\ \ge\
 \frac{(p+q-1)\,\sigma_2(K)^2}
 {4(2-p-q)\displaystyle\sum_{i=1}^d\sum_{j=1}^h\min(i,j)^2}.\quad}
$$
This inequality uses only coefficients of the centered pencil on its right. It proves safety for every admissible pencil. It also shows that the normalized report belongs to the **relative interior** of the moment hull at every coefficient rank of $B$ at least three, with no restriction on the number of fibers in a rule. At rank two the report is on an exposed face. The bound is a lower estimate for the margin in the displayed gauge. It does not assert a sharp constant.

## Corner signs

Put $H=L_z B$ and $H_A=L_z A$. The ratios $[w^j]H/[w^j]H_A$ are nonincreasing by the [one-report regression argument](RankTwoCenteredPencils.md#what-one-report-tells-us-about-the-other-count): use the stable binary probe $A+x(B+kA)$ with a constant $k$ making all coefficients nonnegative, and then the $z$ report. The denominator coefficients are positive. Since the weighted average of the ratios over $j<h$ is zero, $[w^h]H\le0$. In fact it is strictly negative. At fixed $A$, admissibility is open in the entire hyperplane $L(B)=0$. An equality would allow an arbitrarily small perturbation in that hyperplane increasing the top coefficient of $H$, contrary to the same inequality. For example $w^h$ lies in the centering hyperplane and raises it. Thus $H(1)=[w^h]H<0$. The corresponding $w$-report value at $z=1$ is also negative.

On the slice $w=1$ the ratio $B/A$ is strictly decreasing for positive $z$ by the negative phase derivative and $A>0$. Therefore its leading-coefficient ratio is smaller than its value at $1$. Removing the top coefficient from that positive-weight average raises it. Since the resulting ratio $H(1)/H_A(1)$ is negative, $B(1,1)<0$. Both single leading sections and the double leading section also have negative $B$ values by taking one or both variables to positive infinity (the coefficient of $A$ at every such corner is positive). This establishes $p,q>0$. The inequalities $p,q<1$ are exactly $H(1)<0$ and its counterpart. Finally $L(C)=0$ gives the corner identity.

## Two projections

Use the [prescribed-cofactor representation](TwoCountDeterminantalReduction.md) for $C,N$, including for weak interlacers. The positive definite pencil at large diagonal coordinates stays positive definite down to $(1,1)$, since $C(t,t)>0$ for $t\ge1$ by the same ratio monotonicity. Congruence by its inverse square root gives
$$ T(u,v)=\det(I+uR+vS),\quad
 N(1+u,1+v)=b^*\operatorname{adj}(I+uR+vS)b,$$
where constants have been absorbed into $b$, and $\nu=\|b\|^2$. The positive matrices $R,S$ have ranks $d,h$ and independent complementary ranges; their adjugate representation gives $b\ne0$ whenever $N$ is nonzero. Let $P,Q$ project orthogonally onto their respective kernels. The top $u$ coefficient of the adjugate at $v=0$ is $pP$ by diagonalizing $R$, and likewise the top $v$ coefficient is $qQ$. There is no top joint coefficient of $N$. Therefore
$$ -L(D)=L(N)=b^*(I-pP-qQ)b. $$

Write $E,F$ for orthonormal eigenframes of the nonzero parts of $R,S$, and let $s_1\ge s_2\ge\cdots\ge0$ be the singular values of $E^*F$, padded by zeros if needed. Since the joint ranges span the space in full dimension $d+h$, $s_1<1$. The determinant of the concatenated eigenframe Gram matrix gives
$$ D_*=\prod_\ell(1-s_\ell^2)=t_{dh}/(pq)=(p+q-1)/(pq). $$
The largest singular value between the **kernel** frames also equals $s_1$. To check this, complete $E$ and $F$ to unitary bases. In the corresponding change of basis the opposite diagonal blocks $E^*F$ and $E_\perp^*F_\perp$ have the same singular values: the remaining top-right block is square of size $d$ and the two products are complements of its two Gram matrices (using the nonzero singular values, padding by zeros for rectangular blocks). Equivalently this is the cosine-sine decomposition for two subspaces of complementary dimensions. The norm of $pP+qQ$ is $\big(p+q+\sqrt{(p-q)^2+4pqs_1^2}\big)/2$: take the Gram matrix of the two kernel frames scaled by $\sqrt p,\sqrt q$ and use a singular value decomposition in its off-diagonal block.

Now $(1-p)(1-q)=pq(1-D_*)\ge pq s_1^2$. Hence $\|pP+qQ\|\le1$, already proving nonpositive covariance by ruling out a separator. Rationalizing the norm gap yields
$$
 1-\|pP+qQ\|\ge\frac{pq(1-s_1^2-D_*)}{2-p-q}
 \ \ge\ \frac{p+q-1}{2-p-q}\,s_2^2 .
$$
For the last inequality, $1-\prod_{\ell\ge2}(1-s_\ell^2)\ge s_2^2$ and $1-s_1^2\ge D_*$. This gives a second proof of the exclusion theorem independent of the earlier determinantal pair inequality.

**Sharp variational formula.** Fix the orthogonal coordinate projections $U_0,V_0$ of ranks $d,h$ in dimension $d+h$. Range over all Hermitian $J$ satisfying
$$ \det(J+zU_0+wV_0)=C(z,w)/C_{dh}. $$
This set is nonempty by applying the cofactor lemma to $D=-A$. It is compact: the eigenvalues of $J$ are fixed by the diagonal specialization, and the coefficient identities are closed. For each such $J$, whiten by $(J+I)^{-1/2}$ as above and let $s_1(J)$ be the largest principal cosine of the two whitened ranges. The maximum $s_{\max}$ exists since $J+I$ is positive definite with fixed spectrum throughout. The *infimum* of $-L(D)/\nu$ over the stated sections is attained and equals
$$ 1-\frac{p+q+\sqrt{(p-q)^2+4pq s_{\max}^2}}2. $$
Indeed all cofactor representations above can be unitarily rotated to have the fixed two coordinate projections. Conversely for each such representation every vector $b$ gives an admissible weak supporting inequality: take $D=-N$ from its adjugate quadratic form, so the top joint coefficient vanishes. Along every real affine diagonal the residues of $N/C$ are nonnegative by spectral decomposition of the monic Hermitian pencil. At its roots $(\partial_z C+\partial_w C)/A>0$, hence $D/A\le0$ there and at all projective zeros by continuity. Every nonzero vector is allowed after whitening. Choosing a top eigenvector of $pP+qQ$ gives the extremal margin for this $J$, and maximizing its cosine gives the formula.

## Recovering a lower bound from the count coefficients

In the two eigenframes let $r_I,s_J$ denote products of the selected positive eigenvalues (here $s_J$ refers to eigenvalues of $S$, not the principal cosines). With $W=E^*F$, Cauchy–Binet gives
$$
 t_{ij}=\sum_{|I|=i,\ |J|=j}r_I s_J\det(I-W_{IJ}^*W_{IJ}).
$$
Thus the ratio in $K_{ij}$ is an average over independent subsets of the indicated sizes under weights proportional to $r_I$ and $s_J$. In particular $t_{i0},t_{0j}$ are strictly positive. Replace $W$ by its best rank-one singular term $W_1$. For that replacement $1-\det(I-W_{1,IJ}^*W_{1,IJ})$ is the product of $s_1^2$ with the two singular vectors' squared masses on $I$ and $J$. The averaged replacement table $K^{(1)}$ therefore has rank at most one.

Both compressed maps are contractions and their difference has norm at most $s_2$. Their Gram matrices accordingly differ by at most $2s_2$ in operator norm. Compute the two determinants on the smaller side of the rectangular block. Each of the $\min(i,j)$ eigenvalues of the two resulting positive contractions differs by at most $2s_2$, by the min-max principle. Telescoping the product on $[0,1]$ bounds $|K_{ij}-K^{(1)}_{ij}|\le2\min(i,j)s_2$. The squared Frobenius bound dominates $\sigma_2(K)^2$, giving the boxed inequality.

Translating the count variables and scaling rows and columns to form the table $t_{ij}/(t_{i0}t_{0j})$ preserve coefficient rank. Its first row and column consist of ones. Subtract the first row from the others to obtain $\operatorname{rank} B=1+\operatorname{rank} K$. At rank at least three the bound is strictly positive, excluding every nonconstant supporting section or strict separator. At rank two the [Wronskian identity](FullFiberInteriority.md) supplies a nonzero fixed-sign section $b(z)H(w)$ with zero mean: $H=L_z B$ is nonzero by the corner argument, and the rank-two real-fiber pencil has nowhere zero Wronskian. Thus its grid is an exposed face even without assuming a complete-fiber rule beforehand. Rank one is impossible for a strict pencil of positive capacities.

[Exact three-plane checks](check_full_exclusion_margin.py) · [Lean checks of the scalar margin inequalities](FullExclusionMargin.lean)
