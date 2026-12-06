# The second-order separation margin at a product of two centered reports

At a separately centered product the [unique positive grid rule](NodeBoundsOnTwoCountCurves.md) lies on the boundary of the moment cone. We compute how its supporting inequality changes when the count pencil changes. The coefficient is one quarter of a weighted two-way interaction variance. It distinguishes a point with an exposed grid from a point in the relative interior of the moment cone. This is a local theorem about the two-probe criterion.

**Setup.** Use two factors $a+ib$ and $c+ik$ for which the preceding grid theorem applies. Assume all imaginary-part roots $s_i,t_j$ are simple and finite and all normalized grid weights $p_i q_j$ are positive. Denote the product's real part by $A=ac-bk$, its imaginary part by $B_0=bc+ak$. Assume $A$ has strictly positive coefficients. Set $L=L_z\otimes L_w$, with $L_z(b)=L_w(k)=0$. Write $\mathbb E$ for the grid law $p\otimes q$. For an arbitrary real perturbation $E$ in the same degree box with $L(E)=0$, put
$$
 B_\epsilon=B_0+\epsilon E,\quad
 e_{ij}=\frac{E(s_i,t_j)}{a(s_i)c(t_j)},\quad
 e^\perp_{ij}=e_{ij}-\sum_l p_l e_{lj}-\sum_l q_l e_{il}.
$$
Here $\mathbb E e=0$ by grid interpolation. For small real $\epsilon$, $A+iB_\epsilon$ is admissible by compactness.

**Conclusion.** If $\mathbb E[(e^\perp)^2]>0$, the normalized report $L/L(A)$ belongs to the **relative interior** of the convex hull of evaluations $D/A$ on $B_\epsilon=0$ for every sufficiently small nonzero $\epsilon$. In particular every stable two-probe completion of this perturbed pencil obeys the reported covariance inequality. More precisely the normalized supporting value $\sigma(\epsilon)$ defined below satisfies
$$
 \sigma(\epsilon)=-\frac{\epsilon^2}{4}\mathbb E[(e^\perp)^2]+O(|\epsilon|^3).
$$
Thus the coefficient measures the loss in the best possible normalized separator. An additive first-order perturbation of the grid has zero quadratic coefficient; its higher-order behavior does not follow from this formula. The nonadditive part has $(d-1)(h-1)$ independent coordinates at capacities $d,h$, since evaluation onto centered grid tables is surjective. Relative interior here also allows small changes of the normalized report within its affine space for the *fixed* perturbed pencil.

## Normalization of the supporting value

Choose any linear complement to $\mathbb R b$ in the first univariate polynomial space containing $a$, and similarly a complement to $\mathbb R k$ containing $c$. Such complements exist because the factors have no common real root within each pair. The normalized values on their respective root sets give interpolation coordinates on the complements. In a neighborhood of each grid point put $x=b/a$ and $y=k/c$. These are regular local coordinates by simplicity. Every section $D$ decomposes uniquely as
$$ D/(ac)=\kappa xy+xU(w)+V(z)y+W(z,w), $$
where $U,V,W$ use the chosen interpolation complements divided by $c,a,ac$ respectively. Write $U_j,V_i,W_{ij}$ for their grid values. Then $L(D)/L(A)=\mathbb E W$ for every $D$ and the constant grid table interpolates to a constant normalized function. Fix the two gauges $\kappa=1$ and $\sum_j q_j U_j=0$. Define $\sigma$ as the supremum of $\mathbb E W$ over these sections satisfying $D/A\le0$ on $B_\epsilon=0$.

At $\epsilon=0$ the grid forces $W_{ij}\le0$. If $\mathbb E W\ge0$, all entries vanish. Since $y=-x$ on the unperturbed curve, the first derivative at each grid point of the resulting nonpositive function vanishes. This gives $U_j=V_i$ for all pairs. The mean-zero gauge gives $U=V=0$. The only remaining sections are $\kappa bk$ with $\kappa\ge0$, since $bk/A=-x^2/(1+x^2)$ on the curve (with the continuous interpretation at poles). Hence the supporting section is unique after normalization and $\sigma(0)=0$.

## Upper estimate

All local estimates below have uniform constants on the finite grid. Near each node $A/(ac)=1-xy>0$. Use $x$ as coordinate on the perturbed curve. Its graph obeys
$$ y=-x-\epsilon e_{ij}+O(|\epsilon|(|x|+|\epsilon|)). $$
This follows from $x+y+\epsilon E/(ac)=0$ and the implicit function theorem. In the fixed interpolation spaces suprema and first derivative norms on these neighborhoods are bounded by constants times the largest grid entry.

Consider feasible normalized sections with $\mathbb E W\ge-C\epsilon^2$ for some fixed $C$. They exist for suitable $C$, by the lower construction below. Their coefficients are bounded as $\epsilon\to0$: otherwise divide by a diverging norm and take a unit-norm subsequential limit. It would have $\kappa=0$, mean-zero $U$, $\mathbb E W\ge0$ and be nonpositive on the unperturbed curve, contradicting the preceding uniqueness argument. Every real point of that curve is approximated by perturbed points by simplicity. Without dividing, the same uniqueness gives $U,V,W\to0$.

Set $t=|\epsilon|+\|U\|_\infty+\|V\|_\infty$ in grid coordinates. Evaluate at $x=0$ on each perturbed branch. This gives $W_{ij}\le C_1|\epsilon|(\|V\|_\infty+\|W\|_\infty)$. Since the mean of $W$ is bounded below and every grid mass is positive, it follows by absorption that $\|W\|_\infty=O(t^2)$. Next evaluate at $x=(U_j-V_i-\epsilon e_{ij})/2$. This maximizes the local quadratic term. Taylor expansion gives
$$
 W_{ij}\le \epsilon V_i e_{ij}-(U_j-V_i-\epsilon e_{ij})^2/4+O(t^3).
$$
For example $W$ varies only by $O(t\|W\|_\infty)$ over this displacement; the errors in $xU$ and $Vy$ are also $O(t^3)$. Since $\mathbb E(U_j V_i)=0$ by product weights and the gauge, averaging the displayed bound gives
$$
 \mathbb E W\le-\tfrac14\mathbb E[(U_j+V_i-\epsilon e_{ij})^2]+O(t^3).
$$
On the gauge subspace the map $(U,V)\mapsto U_j+V_i$ is injective, so by norm equivalence the lower bound on $\mathbb E W$ yields $t^2\le C_2(\epsilon^2+t^3)$, hence $t=O(|\epsilon|)$. Orthogonal projection onto additive tables now gives the claimed upper coefficient. The estimates are uniform for all these near-optimal sections by the same subsequence compactness argument.

## Attainment through second order

Take $U_j=\epsilon\sum_i p_i e_{ij}$, $V_i=\epsilon\sum_j q_j e_{ij}$. These give the orthogonal projection above. Choose the grid table
$$
 W_{ij}=\epsilon V_i e_{ij}-(U_j-V_i-\epsilon e_{ij})^2/4-C_3|\epsilon|^3
$$
and interpolate in the chosen complement. We verify feasibility for all small $|\epsilon|$ and one fixed large constant $C_3$. Away from grid neighborhoods, $bk/A$ on the original real curve is strictly negative. Compactness makes negativity persist on the perturbed curve. Inside each neighborhood, first use the table with $C_3=0$. On $|x|\ge M|\epsilon|$ the leading term $-x^2$ dominates the other terms, bounded by $C_4(|\epsilon x|+\epsilon^2)$, for large fixed $M$. For $|x|\le M|\epsilon|$, the curve expansion makes the expression a nonpositive completed negative square plus an error bounded by $C_5|\epsilon|^3$. Subtracting the constant table $C_3|\epsilon|^3$ shifts $D/(ac)$ by exactly this amount everywhere in the neighborhoods. Choose $C_3>C_5$; the argument away from the nodes still holds by continuity. Averaging this feasible table yields the matching lower estimate.

Finally suppose a sequence of nonzero $\epsilon\to0$ had a separating or nonconstant supporting section with $L(D)\ge0$. Subtract a multiple of $B_\epsilon$ to impose mean-zero $U$ (the corresponding mean for $B_\epsilon$ tends to one). This preserves the report and the restrictions on the curve. Normalize the resulting nonzero coefficient vector to unit norm and take a subsequence. By the unperturbed uniqueness its limit has $\kappa>0$. Rescaling to $\kappa=1$ would give feasible sections with $\mathbb E W\ge0$, which the strictly negative quadratic coefficient precludes. This proves relative interior, including against arbitrary normalized separating sections.

**Full-rank example.** For the [rational cubic factors](QuadratureOnInterlacerZeros.md#a-class-admitting-a-product-quadrature), use the same factor on both counts with $a=(z+1)(z+3)(z+5)$, $b=-(z+4)(z+2)(15z-14)/1000$. Write $u_0=1-a/L_z(a)$, $u_1=z-a/L_z(a)$ for caps of two. Take $E=u_0(z)u_0(w)+u_1(z)u_1(w)$. Its normalized grid table has both conditional means zero. The four coefficient vectors $a,b,u_0,u_1$ are independent, and in this basis the determinant of $B_\epsilon$ is $-\epsilon^2$. Thus the perturbation has full matrix rank four at every nonzero $\epsilon$. The coefficient $\mathbb E[e^2]/4$ is exactly $19582374135859/4073558568730009956$. This number concerns distance to separation in the stated gauge. The proposal's original question still requires controlling all admissible centered pencils. [Exact rational calculation](check_grid_curvature.py)
