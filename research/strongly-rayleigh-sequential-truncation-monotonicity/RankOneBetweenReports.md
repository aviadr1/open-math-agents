# Two reported hands joined by a rank-one block

**Theorem.** Take a positive definite likelihood ensemble on two disjoint reported groups and two exterior test sites. Suppose the off-diagonal likelihood block between the two reported groups has rank at most one. After any separate nonnegative log-concave count likelihoods with interval supports and positive joint mass, the two test indicators have nonpositive covariance. Each hand can couple in two more directions to the test sites. The sizes, cap widths, internal matrices and coupling strengths are unrestricted. When other sites go unobserved, apply the test to the four-part likelihood matrix *after* marginalizing them.

More generally the proof works for any number of reported groups if their inter-group blocks have the form $-p_i p_j^*$ for $i\ne j$, for one vector $p_i$ per group. Zero couplings are included. For two groups every off-diagonal block of rank one admits this factorization. The assertion tests a pair of exterior indicators. Conditioning on more exterior sites can change the rank of the inter-group block.

## Reducing to independent groups with one occupied auxiliary site

Let $p$ concatenate the $p_i$, extended by zero on the exterior. Introduce a site $z$ and the positive definite parent likelihood matrix
$$\widetilde L=\begin{pmatrix}L+pp^*&p\\p^*&1\end{pmatrix}.$$
Conditioning $z$ occupied recovers $L$ by Schur complementation. All reported-to-reported off-diagonals of the parent vanish. Write $O=(x,y,z)$ and let $B_i$ be the internal block of group $i$. For a selected pattern $S_i$ give it probability proportional to $w_i(|S_i|)\det B_i[S_i]$, independently between groups. Define
$$D_i(S_i)=\widetilde L_{O,S_i} B_i[S_i]^{-1}\widetilde L_{S_i,O},\qquad
M=\widetilde L_{OO}-\sum_i D_i(S_i).$$
An empty pattern gives a zero correction. For every $T\subseteq O$, the reported joint **cell mass** for exactly $T$ on $O$ is a common factor times $\mathbb E\det M[T]$. This follows by fixing all the group patterns and taking their Schur complements. In particular $M$ is positive definite at every pattern and the four cells retaining $z$ give the desired comparison.

Set $\mu=\mathbb E M$ and $t=\mu_{zz}>0$. In the three-dimensional exterior space add multiples of the $z$ vector to the $x,y$ vectors so that $\mu_{xz}=\mu_{yz}=0$. This congruence leaves each of the four minors containing $z$ unchanged, for every realization. Use the resulting coordinates throughout. Write $C_i=\mathbb E D_i-D_i$, $A_i=-\mathbb E\operatorname{adj} C_i$ and $a_i=\mathbb E\det C_i$.

**One-group facts.** First $A_i\succeq0$. For any orthonormal pair of directions in the three-space, compress $C_i$ to their plane. Use the corresponding two cross columns and the same $B_i$ in a single-group ensemble with mean exterior Schur complement a large scalar identity. This is feasible by increasing the two exterior diagonals. The four cell masses then give $bc-ad=-\mathbb E\det(C_i|_{\rm plane})\ge0$, up to a common squared normalization, by the [one-report regression theorem](SingleCapStronglyRayleigh.md). Each such determinant is the quadratic form of $\operatorname{adj} C_i$ on a unit normal. This proves positivity on every vector.

Second, put $I=\{x,y\}$. Then
$$t^2(A_i)_{zz}+\det A_i[I]-t a_i\ge0.\tag{1}$$
To see this, keep just group $i$ and use the same three cross columns as above. Prescribe the mean exterior Schur complement $\nu$ to have $\nu_{zz}=t$, $\nu_{xz}=\nu_{yz}=0$ and $\nu_{xy}=-(A_i)_{xy}/t$. This preserves the distribution of $C_i$. The physical exterior block is $\nu+\mathbb E D_i$. The $zz$ entry of its Schur complement over the whole group is strictly positive: $D_j(S)\preceq D_j(G_j)$ for every subset by the Schur complement formula for nested subsets. Thus subtracting $D_i(G_i)-\mathbb E D_i$ from $t$ leaves at least the strictly positive $zz$ entry of the full parent's Schur complement over all groups. Choose the two remaining diagonals of $\nu$ sufficiently large. This yields a positive definite single-group likelihood matrix. Condition $z$ occupied first and use the one-report theorem. The following four-cell identity, applied to this single group with the specified $\nu_{xy}$, is exactly (1).

## Combining the inequalities

Let $A=\sum A_i$ and $a=\sum a_i$. Independence and zero means give
$$\mathbb E\det(H+\sum C_i)=\det H-\operatorname{tr}(AH)+a$$
for every three-by-three $H$. Indeed in the determinant expansion every term mixing centered groups contains at least one group to degree one and averages to zero. The same calculation gives $\mathbb E\det M[x,z]=t\mu_{xx}-A_{yy}$ and its $y,z$ counterpart. Substituting these identities into the unnormalized cross-product difference of the four occupied-$z$ cells gives
$$
\mathbb E\det M[x,z]\ \mathbb E\det M[y,z]
-t\,\mathbb E\det M
=|t\mu_{xy}+A_{xy}|^2+t^2 A_{zz}+\det A[I]-ta .
$$
For positive semidefinite two-by-two matrices $P,Q$, the mixed determinant term $\det(P+Q)-\det P-\det Q=\operatorname{tr}((\operatorname{adj}P)Q)$ is nonnegative. Hence $\det A[I]\ge\sum_i\det A_i[I]$. Summing (1) proves the four-cell inequality and therefore the theorem. The proof uses the earlier one-group theorem only on physical positive definite ensembles.

[Exact check with two and three interacting reports](check_rank_one_between.py)
