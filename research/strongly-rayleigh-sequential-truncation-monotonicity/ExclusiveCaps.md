# Stochastic regression with mutually exclusive upper-cap violations

**Theorem.** For a strongly Rayleigh law with at most five marks, conditioning on any number of disjoint upper-cap reports preserves decreasing stochastic regression of the unreported exterior on the count in a separate query block. This holds for arbitrary increasing tests, query sizes and mixed-degree laws.

More generally, suppose the prior has at most $D$ marks. Eliminate caps at zero, one or full block size as in the [signal elimination lemma](SignalElimination.md). Write $t_i$ for each remaining upper threshold. The conclusion holds whenever
$$(t_i+1)+(t_j+1)>D\qquad(i\ne j).$$
For five marks the remaining thresholds are at least two, so this condition is automatic. The proof uses a two-dimensional determinant inequality even when the discarded probability contributes to all four exterior cells. The [earlier top-layer proof](TopTwoLayers.md) treated cases with zero discarded mass in the double-occupancy cell.

## Scalar claim and single-report data

For the scalar claim, only assume the two exterior sites lie outside the reports and no configuration of positive mass violates two reports. The supports of the reported groups can even overlap for this claim. We show that the two exterior indicators have nonpositive covariance under the reports.

Use the homogenization, regularization and local determinant representation of the [two-direction argument](TopTwoLayers.md). Normalize the base mass with both exterior variables zero to one. Any shift needed before normalization only deletes exterior marks, leaving mutually exclusive violations exclusive. For each report separately its count variable $z$ and the two exterior tests have joint polynomial
$$\det(I-M_j+zM_j+xuu^*+yvv^*).$$
Here $u,v$ are common across representations, since the four unrestricted coefficients at $z=1$ determine their Gram matrix up to phases. The matrix satisfies $0\preceq M_j\preceq I$. For the upper bound, the unshifted count pencil $p(tE-A_j)$ has no zero for $t>1$, since $(t-1)E+(E-A_j)$ is a sum of nonnegative directions and $p(E)>0$. Its roots are the eigenvalues of $M_j$. No joint representation of the count matrices is required.

If $u,v$ are dependent the unrestricted $xy$ cell vanishes and so does its surviving mass. Otherwise take their plane $H$ and a fixed orthonormal basis there. For report $j$ define three losses by summing coefficients of powers $z^k$ for $k>t_j$:
* $a_j$ is the loss in $\det(I-M_j+zM_j)$.
* The Hermitian matrix $B_j$ on $H$ is defined by the linear-in-$x$ loss on inserting $xww^*$ for $w\in H$, namely $w^*B_jw$. This exists by the adjugate formula.
* $c_j$ is the loss in the determinant compressed to $H^\perp$. In the original pencil the lost $xy$ mass is $c_j\|u\wedge v\|^2$, by expanding along the two inserted directions.

All three have a direct probability interpretation. For any subspace $L$ the compressed determinant is the generating function of the sum of independent Bernoulli variables whose parameters are the eigenvalues of $M_j$ compressed to $L$, since the constant and count matrices in that compression sum to the identity. For unit $w$, $w^*B_jw$ uses $L=w^\perp$. The tail for $L=H^\perp$ is no larger. Indeed, interlacing pairs each parameter on the smaller space with a weakly larger one on the larger space, which also has one extra parameter. Coupling the Bernoulli draws with shared uniforms proves the tail comparison. In particular
$$P_j=B_j-c_j I_H\succeq0.$$

There is a second, single-report inequality:
$$\det P_j+(1-c_j)e_j\ge0,\qquad e_j=a_j+c_j-\operatorname{tr} B_j.$$
To see it, insert as exterior directions an orthonormal eigenbasis of $B_j$ on $H$. This is a legitimate auxiliary stable determinant pencil for every such choice. Its surviving cells are $1-a_j$, the two eigenvalues of $I_H-B_j$, and $1-c_j$. Apply the [one-cap determinant inequality](DiagonalPencilRectangles.md), diagonalizing $M_j$ and $I-M_j$ together. Expanding $\det(I_H-B_j)-(1-a_j)(1-c_j)$ gives the display.

## Adding the losses

Write $A=1-\sum a_j$, $C=1-\sum c_j$, and $Q=I_H-\sum B_j$. Exclusivity gives the surviving cells exactly as
$$A,\quad u^*Qu,\quad v^*Qv,\quad C\|u\wedge v\|^2.$$
In particular $0\le C\le1-c_j$ since the fourth surviving mass is nonnegative and $u,v$ are independent. In dimension two,
$$\det Q-AC=\det\Big(\sum_j P_j\Big)+C\sum_j e_j.$$
Indeed $Q=CI_H-\sum P_j$ and expansion gives the identity. For two positive semidefinite two-by-two matrices $P,R$, the cross term in $\det(P+R)$ is $\operatorname{tr}(\operatorname{adj}(P)R)\ge0$. Induction gives $\det(\sum P_j)\ge\sum\det P_j$. For $e_j\ge0$ the term $\det P_j+C e_j$ is already nonnegative. For $e_j<0$ it is at least $\det P_j+(1-c_j)e_j\ge0$. Thus $\det Q\ge AC$. The difference of the two cross products of the four surviving masses is
$$|u^*Qv|^2+(\det Q-AC)\|u\wedge v\|^2\ge0,$$
by the two-vector Gram identity. This proves the scalar claim including singular cells, after removing any initial regularization by continuity.

## Increasing tests and the next possible failure

For disjoint reports satisfying the displayed numeric condition, apply the [bounded-rank reduction](BoundedRankReduction.md). Its intermediate conditionings can fix $k$ occupied sites. If $k_i$ are in block $i$, the new rank bound is $D-k$ and $(t_i-k_i+1)+(t_j-k_j+1)>D-k$ because $k_i+k_j\le k$. Thus exclusivity is available even for the degree-preserving full-support approximants in that proof. Vanishing conditioning events need no comparison. Removing some caps temporarily also preserves the condition. This justifies every scalar invocation of the reduction and proves the full theorem.

At rank six any unresolved family has at least two thresholds of two after the low caps are eliminated. A simultaneous violation of two such caps uses exactly six sites and leaves the query and exterior empty. By the query-site conditioning argument in [TopTwoLayers.md](TopTwoLayers.md), any failed comparison at rank six must start at query count zero. The two-cap overlap in the discarded **events** is now important even for disjoint **groups**: inclusion-exclusion adds mass back to the empty exterior cell, which is the direction that makes the odds inequality harder.

More explicitly, at rank six let $L$ be the sum of the normalized, no-exterior cell masses where two cap-two groups each contain exactly three marks. Triple violations are impossible. The other three cells in the plane calculation stay the same, whereas the first becomes $A+L$. The exterior odds difference is therefore exactly
$$|u^*Qv|^2+\big[\det(\textstyle\sum_j P_j)+C\sum_j e_j-CL\big]\|u\wedge v\|^2.$$
A six-mark reversal needs the single correction $CL$ to overwhelm both nonnegative terms supplied by the exclusive calculation. This identity isolates the additional inequality needed at the next rank.

[Lean checks](ExclusiveCaps.lean) prove the plane expansion and the finite aggregation step from the local sign and determinant bounds. [Exact basis enumeration](check_exclusive_caps.py) checks the compressed losses, local inequalities and combined identity for 56 rank-five instances. The determinantal representation, compression and stochastic regression arguments are written proofs.
