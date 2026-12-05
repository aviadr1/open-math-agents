# The local separation margin is quadratic in distance from rank two

The [curvature theorem](CurvatureAtProductReports.md) measures perturbations about a fixed product. Here the comparison product moves with the pencil. This resolves directions that have zero first-order interaction at the original grid. The result is local around a product with simple finite nodes and strictly positive weights, at capacities $d,h\ge2$.

**Theorem.** For a centered $B$ near such a product $B_0$, take the rank-two section $B_*$ defined below and put $R=B-B_*$. In the normalization of the [curvature theorem](CurvatureAtProductReports.md) at $B_*$, the supporting value is
$$
 \sigma_*(B)=-\frac14\sum_{ij}p_i^*q_j^*
 \left(\frac{R(s_i^*,t_j^*)}{a_*(s_i^*)c_*(t_j^*)}\right)^2
 +O(\|R\|^3).
$$
The positive quadratic form in the residual coefficients is uniformly bounded above and below by positive multiples of $\|R\|^2$. The norm can be any fixed coefficient norm. Hence $-\sigma_*(B)$ is comparable to the squared distance to the centered rank-at-most-two locus locally, including approaches tangent to that locus to higher order. On the locus the value is zero. The separating sections and their gauge, rather than a metric on games, define this margin.

**Center-preserving elimination.** Rescale the two original complex factors by positive constants to arrange $L_z(a)=L_w(c)=1$, so $B_0=bc+ak$ in the rescaled units. Use bases $(a,b,f_1,\ldots,f_{d-1})$ and $(c,k,g_1,\ldots,g_{h-1})$, with every vector except the first in the respective report kernel. Write the coefficient matrix of $B$ in these bases as
$$
 \begin{pmatrix} M & D \\ C & Z\end{pmatrix},\qquad
 M=\begin{pmatrix}0&r\\s&t\end{pmatrix}.
$$
Centering gives the zero entry, and $r,s$ are near one. At the original product $M=M_0=\left(\begin{smallmatrix}0&1\\1&0\end{smallmatrix}\right)$ and the other blocks vanish. Keep the first two rows and columns, and replace $Z$ by $CM^{-1}D$ to obtain $B_*$. This is a rank-two centered section. The residual coefficient block is $S=Z-CM^{-1}D$. Its norm bounds distance to the centered rank-two locus from above by the explicit choice $B_*$. Conversely the map to $S$ is locally Lipschitz and vanishes on that locus, giving the reverse bound (restrict to a smaller neighborhood so more distant parts cannot minimize).

Let $b_*=L_w B_*$ (its first column) and $k_*=L_z B_*$ (its first row). Take $a_*$ equal to its second column divided by $r$. Then $L_z(a_*)=1$. Subtract $a_* k_*$ from $B_*$; the second column vanishes, and every remaining column is proportional to $b_*$, since it is in the two-dimensional column space and has zero $L_z$. Its first column is exactly $b_*$. This gives $B_*=b_*c_*+a_*k_*$ with $L_w(c_*)=1$. All four factors depend smoothly on the blocks near the original ones. In particular $a_*+ib_*,c_*+ik_*$ remain admissible, $A_*=a_*c_*-b_*k_*$ has positive coefficients, and the two univariate rules remain strictly positive at their moving simple nodes. This last assertion also follows by interpolation and continuity from centering of $b_*,k_*$. Thus the construction stays in the scope of the product theorem.

**Uniformity of the expansion.** The residual is a combination of $f_\alpha g_\beta$ and has zero mean separately under each one-count functional. Exact univariate interpolation therefore gives both conditional means zero for its normalized table in the moving grid law. Evaluation of the $f_\alpha/a_*$ on the $d$ moving nodes is injective on their span: at the base the kernel of evaluation on the whole degree space is $\mathbb R b$, and the $f_\alpha$ are complementary to it inside $\ker L_z$. The injectivity persists with a uniform lower singular-value bound nearby. The same holds for the $g_\beta/c_*$. Their tensor product gives the asserted two-sided norm estimate since the positive grid masses also stay bounded away from zero.

Apply the fixed-base proof with parameter $\|R\|$, section $E=R/\|R\|$, and base $B_*$ when $R\ne0$. All constants can be chosen uniformly. The interpolation complements may be transported by the displayed basis changes. The node separations, the magnitudes of $a_*,c_*$ there, the local coordinate derivatives and the grid weights are bounded away from zero after shrinking the neighborhood. On the complement of the node neighborhoods the unperturbed exposing ratio stays strictly negative by compactness. The coefficient compactness argument for near-maximizers works for moving products by passing to a limit product, where the normalized maximizing section is unique. The unit residual directions form a bounded family, so the Taylor remainders in the fixed-base proof are uniform. These observations give the formula with the stated cubic remainder. The sign of a section divided by $A_*$ on $B=0$ agrees with its sign divided by any other admissible real part there, by the real-fiber derivative sign.

## A straight line has only three possible nonzero orders

On $B_\epsilon=B_0+\epsilon E$, write $M=M_0+\epsilon M_1$ and $C=\epsilon C_1,\ D=\epsilon D_1,\ Z=\epsilon Z_1$. Then
$$ S=\epsilon Z_1-\epsilon^2 C_1(M_0+\epsilon M_1)^{-1}D_1. $$
If $Z_1\ne0$, the leading order of $S$ is one. Otherwise its numerator over $\det(M_0+\epsilon M_1)$ is $-\epsilon^2 C_1\operatorname{adj}(M_0+\epsilon M_1)D_1$. The adjugate of a two-by-two matrix is linear. Therefore $S$ first appears at order two or three, or vanishes identically. The supporting margin consequently first appears at order **two, four or six**, or stays zero. All three possibilities occur for the very same cap reports and base factors.

Choose one nonzero complementary $f,g$ on each side. In order, use the three perturbation directions
$$ fg,\qquad fc+bg,\qquad fc+ag+bk. $$
The residual sections are respectively $\epsilon fg,-\epsilon^2 fg,\epsilon^3 fg$. In the last example $M=\left(\begin{smallmatrix}0&1\\1&\epsilon\end{smallmatrix}\right)$, whose inverse has upper-left entry $-\epsilon$. In all three cases the coefficient rank is three whenever $\epsilon\ne0$ sufficiently near zero. Direction $fc$ alone stays at rank two. If the order of the residual is $m$, the limiting coefficient of $-\sigma_*/\epsilon^{2m}$ in the three examples is the same strictly positive number
$$ \tfrac14\left(\sum_i p_i (f(s_i)/a(s_i))^2\right)
                \left(\sum_j q_j (g(t_j)/c(t_j))^2\right). $$
This explains why the rank alone detects interiority in the [complete-fiber theorem](FullFiberInteriority.md), yet gives no measure of how close the corresponding moment is to a supporting hyperplane. [Exact rational example](check_grid_curvature.py)

[Lean checks of product-grid orthogonality, square completion and the three residual orders](GridSeparation.lean)
