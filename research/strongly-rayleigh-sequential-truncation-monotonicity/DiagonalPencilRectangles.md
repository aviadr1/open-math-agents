# Mixed degrees and arbitrarily many caps for a class of determinant polynomials

Let $u,v\in\mathbb C^n$ and $l_i(z)=c_{i0}+\sum_{j=1}^k c_{ij}z_j$ with nonnegative real coefficients. For
$$P(z,x,y)=\det\big(\operatorname{diag}(l_i(z))+x uu^*+y vv^*\big)$$
sum coefficients over any rectangle of exponents of $z_1,\ldots,z_k$ and write $a+bx+cy+dxy$ for the result. Then $bc\ge ad$. This includes mixed total degrees, arbitrarily many caps, and distinct weights at every index. More generally the same holds if the constant and count-variable matrices of a positive semidefinite pencil are simultaneously diagonal by invertible congruence: transform the two exterior vectors by the same congruence and remove the constant determinant factor. The claim is about the four cell masses for the indicated test pair.

**Proof.** Give each active index $i$ one choice among $k+1$ bins with weights $c_{ij}$. Bin zero is unrestricted and contributes the constant monomial. For each subset $J$ of active indices let $f(J)$ sum the weights of assignments obeying the caps. It equals the rectangular coefficient sum of $\prod_{i\in J}l_i(z)$. Equation (39) of Kahn and Neiman gives $f(J\setminus i)f(J\setminus j)\ge f(J)f(J\setminus\{i,j\})$ for distinct $i,j\in J$. The proof there permits interval caps and nonidentical weights. [Kahn and Neiman](https://arxiv.org/pdf/1001.0610)

As in the [homogeneous rectangle proof](HomogeneousRectangle.md), put $F=f([n])$, $F_i=f([n]\setminus i)$ and $F_{ij}=f([n]\setminus\{i,j\})$. Expansion of the two rank-one perturbations gives the exact certificate
$$bc-ad=\left|\sum_iF_i\bar u_i v_i\right|^2+
\sum_{i<j}(F_iF_j-FF_{ij})|u_iv_j-u_jv_i|^2.$$
Each summand is nonnegative. This step uses no restriction on the number of bins.

**A diagnostic for two capped groups.** In a general determinantal example let $C,A,B$ be the constant matrix and the two count matrices after all other coordinates have been specialized. If $S=C+A+B$ is positive definite, simultaneous diagonalization by congruence is equivalent to commutation of $S^{-1/2}AS^{-1/2}$ and $S^{-1/2}BS^{-1/2}$. Indeed their sum with the normalized constant is the identity. Consequently a determinantal counterexample with invertible $S$ must have a nonzero commutator. For a fixed-degree four-variable determinant with $C=0$, the normalized matrices add to the identity and automatically commute. Arbitrary stable mixed-degree polynomials need not come with this diagonal representation.
