# A local cubic test for arbitrarily many correlated count reports

Consider a finite determinantal law with positive definite likelihood matrix $L$. For a reported group $G$, put $R=\operatorname{ran}L_{G,G^c}$ and $r=\dim R$. In the splitting $R\oplus R^\perp$ write the group block as $\left(\begin{smallmatrix}M&E\\E^*&B\end{smallmatrix}\right)$. Give the report any nonzero weights $w_0,w_1,w_2,w_3\ge0$ at counts zero through three and zero elsewhere. A cap of three has all four weights one. Let $b_j=e_j(B)$ denote the coefficients of $\det(I+sB)$, with $b_0=1$, and put $C=EE^*$, $T=\operatorname{tr} C$, $U=\operatorname{tr}(EBE^*)$. In an orthonormal eigenbasis of $C$ denote its eigenvalues by $c_i$. Define
$$
\begin{aligned}
q(y)&=a_0+\sum_{i=1}^r a_i y_i + (w_2+w_3 b_1)e_2(y)+w_3 e_3(y),\\
a_0&=\sum_{j=0}^3 w_j b_j -(w_2+w_3 b_1)T+w_3 U,\\
a_i&=w_1+w_2 b_1+w_3 b_2-w_3(T-c_i).
\end{aligned}
$$
In this formula $a_0$ is the constant and the $a_i$ start at index one. An elementary symmetric polynomial above the dimension vanishes.

**Theorem.** For any number of disjoint groups, compute this real multiaffine cubic separately at each cut. If all the cubics are real stable, summing over the groups with their count reports gives a strongly Rayleigh exterior, provided the reports have positive joint mass. All the groups can interact, and both the internal matrices and the cut ranks may differ. One additional arbitrary interval report on a disjoint group then gives decreasing conditional means for every increasing exterior test, by the [one-report theorem](SingleCapStronglyRayleigh.md). For one fixed internal block and active subspace the test is sharp as a guarantee over all compatible exterior realizations.

**Proof.** First keep the rest of the matrix as an invertible baseline $D$, including exterior hole variables. Rotations within a reported group preserve its count jointly with every exterior pattern by the determinant identity with common hole variable. Let $V$ be the outside-by-active matrix of cross columns, and write $Y=M-V^*D^{-1}V$. The coefficient of $s^j$ in
$$
\det D\,\det(I+sB)\det(I+sY-s^2 E(I+sB)^{-1}E^*)
$$
sums the corresponding determinants when precisely $j$ group sites are selected. This follows by scaling the full group's rows by $s$ and adding the identity on the group before taking the two Schur complements.

To cubic order, the last determinant equals
$$
1+s\operatorname{tr}Y+s^2(e_2(Y)-T)
+s^3\big(e_3(Y)-T\operatorname{tr}Y+\operatorname{tr}(YC)+U\big).
$$
Use the coefficient expansion of $\det(I+Z)$ with $Z=sY-s^2 C+s^3 EBE^*+O(s^4)$. Only the trace of $EBE^*$ appears. After weighting the coefficients, the result divided by $\det D$ is the polynomial above with each squarefree monomial $y^S$ replaced by the corresponding principal minor $\det Y_S$ (empty minor one). Diagonalizing $C$ is enough for the linear terms. This step holds for non-diagonal $Y$ and imposes no commutation hypothesis on $EBE^*$.

Here is a simultaneous implementation. Retain the active directions of each group and the exterior, taking the principal submatrix of $L$ on those coordinates after the indicated rotations. Add the usual hole variables on the exterior and a separate diagonal variable $z_i$ at each active coordinate. Multiply its determinant by all group polynomials $q_G(z_G)$ and extract the coefficient of the product of **all** active variables, each to power one. For one group the coefficient pairs $[z^S]q$ with $\det D\det Y_S$, by expanding the diagonal variables. For several groups, perform the single-group identity while holding every other group's physical selected pattern fixed. Its sum replaces this group's inner determinants by a linear combination of determinants retaining subsets of its active coordinates, with the fixed coefficients $[z^S]q$. Iterate these identities. Restricting the outside to a subset in this verification can shrink the cross range, but the original active coordinates still contain it, which is all the calculation uses. Inactive coordinates never couple to a different group. This proves the coefficient formula including direct cross terms between active blocks. Singular specializations follow by polynomial continuity.

The determinant in the simultaneous formula is stable because every retained coordinate has a variable with positive imaginary part. Multiply by the stable factors, differentiate once in each active variable and specialize those variables to zero. This preserves stability up to zero. Positive report mass excludes the zero polynomial. The resulting hole polynomial is the reversal of the exterior probability generating polynomial up to normalization, and real stability transfers by conjugation. [Stability operations](https://arxiv.org/abs/0707.2340)

**Sharpness over compatible exteriors.** For $r>0$, if $q(y)=0$ with all $\operatorname{Im} y_i>0$, set $H=M-\operatorname{diag}(y)$. It has strictly negative imaginary part, so $H^{-1}$ has strictly positive imaginary part. Use $r$ exterior coordinates and cross matrix $V=\eta W$ with $W$ a unitary that diagonalizes $\operatorname{Im} H^{-1}$ by conjugation. Choose the exterior likelihood block to be $I+\eta^2 W(\operatorname{Re}H^{-1})W^*$, positive and compatible with the fixed positive group block for all sufficiently small $\eta>0$. Give the exterior hole variables real part $-1$ and imaginary parts equal to the diagonal of $\eta^2 W(\operatorname{Im}H^{-1})W^*$. Then $D=\eta^2 W H^{-1}W^*$ and $Y=\operatorname{diag}(y)$. The reported hole polynomial vanishes at those exterior variables. For positive report mass this disproves exterior stability for that realization. The test addresses stability of the full exterior. A particular increasing-test comparison can hold even when the test fails.

## Two cap-three groups of cut rank four

Use four active directions and four inactive directions in each of two groups. Let $B=\operatorname{diag}(1,2,3,4)$ and take every column of $E$ equal to the first active unit vector. Use $M=5I$ and connect corresponding active directions across groups with weight $1/10$. Each cut has rank four. No eigenvector of the internal block lies wholly in the inactive space since $B$ has simple spectrum and none of its eigenvectors is killed by $E$. Additional sufficiently small exterior connections on the active directions preserve positive definiteness. The local polynomial for either cap is symmetric in its last three variables. Setting these three equal to $z$ and the first to $y$ gives
$$
A(z)+y J(z),\quad
A(z)=62+126z+33z^2+z^3,\qquad J(z)=46+33z+3z^2 .
$$
The two roots of $J$ lie in $(-10,-9)$ and $(-2,-1)$. At these roots the residues of $A/J$ are both negative. Indeed the remainder of $A$ upon division by $J$ is $-826/3-394z/3$ (equivalently, compute the remainder directly in the checker below). Its sign is positive at the first root and negative at the second. The polynomial part of $A/J$ has slope $1/3$. Thus $A/J$ has positive imaginary part in the upper half-plane and $y=-A/J$ cannot be in that half-plane. Polarizing the last three coordinates recovers the stable local polynomial. Consequently the two caps may be imposed together, even with a third unrestricted interval for the regression conclusion.

[Exact local expansion and simultaneous check](check_cap_three_symbol.py)
