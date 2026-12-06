# Removing the top two count layers: arbitrary upper caps at rank four

**Theorem.** For every strongly Rayleigh prior with at most four marks, after any number of disjoint upper-cap reports the exterior decreases in stochastic order as a query block's count increases through its supported levels. This includes mixed-degree priors, arbitrary query sizes and all increasing exterior tests. More generally, with at most $D\ge3$ marks, the same assertion holds for any number of caps with thresholds at least $D-2$. Additional caps at zero, one or full block size can be eliminated first. The proof is a research argument for review.

## The scalar inequality

Use a nonnegative real stable polynomial of degree at most $D$ in count variables and two affine exterior variables $x,y$. Homogenize to degree $D$ with a slack variable (multiply by an extra slack power if necessary). Denote the resulting homogeneous polynomial by $p$. Use directions $U,V$ for the exterior variables, $A_j$ for count variable $j$, and $E$ for the point evaluating all counts and slack at one and both exterior variables at zero. Diagonal specialization then represents the unrestricted exterior polynomial as $p(E+xU+yV)$. We can assume $p(E)=1$ by scaling. If $p(E)=0$, shift each exterior variable by $\varepsilon$ times the slack variable before normalizing, use the result on the shifted polynomial and pass back to the original unnormalized inequality by continuity. The zero polynomial is immediate.

A threshold of $D-2$ excludes counts $D-1,D$. Since $2(D-1)>D$, no two such failures, or failures at any larger threshold, can coincide. A threshold of $D-1$ removes just the constant cell mass $p(A_j)$ and improves the odds inequality; vacuous thresholds can be ignored. Focus on the set $J$ with threshold $D-2$. For a single $j$ the two excluded coefficients of $p(E-A_j+z A_j+xU+yV)$ sum to
$$D_Ep(A_j)-(D-1)p(A_j)+xD_Up(A_j)+yD_Vp(A_j).$$
Here $D_L$ denotes a directional derivative. This follows by extracting the two highest powers of $z$ and using $D_{A_j}p(A_j)=D p(A_j)$. **The losses for different $j$ add exactly**, and no $xy$ term is lost.

## Align the two exterior directions

For each $j$ separately the homogeneous four-variable polynomial $p(tE+zA_j+xU+yV)$ has a representation
$$\det(t I+z M_j+x u_j u_j^*+y v_j v_j^*),\qquad M_j\succeq0,$$
of size $D$. This is the [two-affine-variable representation](HomogeneousRectangle.md) with $t$ as the leading variable. For precision, the leading coefficient of $p(tE+A_j)$ is one. One can first replace $A_j$ by $A_j+\varepsilon E$ to shift all its real nonpositive roots strictly below zero. The residue proof gives a diagonal pencil with coefficient $I$ at $t$ and a positive semidefinite coefficient at $z$. On passing to the limit the matrices stay bounded: their traces and the squared norms of the exterior columns are coefficients at $t^{D-1}$ of the represented polynomial. The common base $z=0$ has stayed fixed. This yields the stated representation also at singular $M_j$. The substitutions use nonnegative directions and preserve stability (real specializations by limits).

At $z=0$ these polynomials are *identical* for all $j$. Their three exterior coefficients specify $\|u_j\|^2,\|v_j\|^2$ and $|u_j^*v_j|^2$. Adjusting the immaterial phase of a column and applying a unitary change of basis therefore puts every pair of columns at the same $u,v$. Indeed two pairs with equal Gram matrices are related by an isometry of their spans, extendible to a unitary in dimension $D$. Zero or parallel columns cause no difficulty. Conjugate each $M_j$ accordingly. This aligns exactly what the one-group loss uses; no single determinant representation of the multigroup polynomial is assumed.

Put $B_j=\operatorname{adj}(M_j)\succeq0$, $B=\sum_{j\in J} B_j$ and $s=\sum_{j\in J}\det M_j$. The determinant derivative gives $D_Ep(A_j)=\operatorname{tr}B_j$, $D_Up(A_j)=u^*B_j u$ and likewise for $v$. Subtracting the losses from the base determinant, the four surviving cell masses are
$$a=1-\operatorname{tr}B+(D-1)s,\quad b=u^*(I-B)u,\quad c=v^*(I-B)v,\quad d=\sum_{i<j}|u_iv_j-u_jv_i|^2.$$
Choose the coordinates here to diagonalize $B$, with eigenvalues $t_i\ge0$. There is no need to assume the matrices $M_j$ commute.

## The sign

Expand the weighted two-vector Gram identity. It is an algebraic identity also for signed diagonal weights:
$$bc-ad=\left|\sum_i(1-t_i)\bar u_i v_i\right|^2+
\sum_{i<j}\left[\sum_{k\ne i,j}t_k+t_it_j-(D-1)s\right]|u_iv_j-u_jv_i|^2.$$
In each bracket the $D-2$ remaining eigenvalues and the one number $t_it_j$ have product $\det B$. Their sum is at least $(D-1)(\det B)^{1/(D-1)}$. Finally
$$(\det B)^{1/(D-1)}\ge
\left(\sum_{j\in J}(\det B_j)^{1/D}\right)^{D/(D-1)}
\ge\sum_{j\in J}(\det B_j)^{1/(D-1)}=s.$$
For the first inequality when $B$ is invertible, apply arithmetic-geometric mean to the eigenvalues of $B^{-1/2}B_jB^{-1/2}$ and sum their normalized traces, which sum to one. If $B$ is singular all summands have a common kernel vector and all these determinants vanish. The last equality uses $\det\operatorname{adj}(M)=(\det M)^{D-1}$. This proves $bc\ge ad$ even when cells vanish. The extra thresholds $D-1$ only reduce $a$ and $d\ge0$.

## From the scalar inequality to full regression

Use the [bounded-rank two-indicator reduction](BoundedRankReduction.md). One detail matters: fixing occupied sites *inside* a capped block lowers its remaining threshold. If a preliminary conditioning fixes $k$ occupied sites in total, the residual rank bound is $D'=D-k$ and any decreased threshold is at least $(D-2)-k=D'-2$. Symmetrizing or thinning inside the reduction does not increase this residual degree. Removing tested groups' caps temporarily is harmless. Thus the scalar proof just given is available at every call made in that reduction, using the residual bound (a bound of two or less is already covered by the [small-rank result](RankBudget.md)). The reconstruction of cross-group and within-group odds, homogeneous conditional negative association and nested query patterns then gives the asserted stochastic regression. For $D=4$ every upper cap below two is stability-preserving; eliminating those first leaves only thresholds in the proved range. In particular the [41-coefficient feasibility problem](BoundedRankReduction.md) has no strict witness.

The next possible obstruction has at least five marks. At rank five, after low caps are eliminated, a potentially unresolved family must include a cap at two. Its excluded mass can contain an $xy$ term, beyond the affine loss used here.

[Lean arithmetic check](TopTwoLayers.lean) proves the rank-four Gram coefficient is nonnegative from the determinant bound, including zero eigenvalues. [Exact integer check](check_top_layers.py) verifies the four surviving cell formulas, the summed-adjugate determinant bound and the odds sign in 84 capped instances on 12 rank-four matrix pencils with unused sites. The representation, alignment and full regression reduction above are written proofs.

**Localizing higher-rank failures.** At rank bound $D$, arbitrary disjoint upper caps preserve every comparison from a query count $c$ to a higher count if $D-c\le4$. First symmetrize the query block, which preserves its count and the joint law of all other observables. Fix any specified $c$ query sites to one before applying the caps. Conditional on either original count under comparison, exchangeability makes this fixing leave the exterior law unchanged: for an original count $b\ge c$ its likelihood is $\binom bc/\binom{|I|}c$, constant over the exterior. The conditioned prior is strongly Rayleigh with at most $D-c$ remaining marks. Apply the rank-four theorem to its residual query levels. At rank five in particular, every possible violation among multi-site tests must begin at query count zero.
