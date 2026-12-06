# Any two-count reversal has a determinantal witness

Fix two disjoint counted groups of sizes $d,h>0$ and any nonzero nonnegative likelihood table $L$ on their count box, interpreted as a coefficient functional. The following universal tests are equivalent:

1. Under every strongly Rayleigh prior, two distinct exterior bits have nonpositive covariance after the report whenever it has positive probability.
2. The same assertion holds for homogeneous Hermitian determinantal basis laws of rank $d+h$, allowing unused sites.

In the second test one may restrict to $d+h$ unused background columns, $d$ and $h$ counted columns, and the two probe columns. Thus $2(d+h)+2$ sites suffice for a strict reversal. The law and the probe directions can depend on the putative counterexample. The reduction preserves the report and the sign of a strict reversal. The original probability table need not itself have a determinantal representation.

**Consequence.** For every strongly Rayleigh prior, two reports that disjoint groups are each *not fully occupied* give decreasing stochastic regression of an arbitrary separate query count against every increasing function of the other unreported sites. Group sizes, unused sites and total degree are unrestricted. In particular every pair of disjoint caps on three-site blocks is covered. Arbitrary additional caps of zero, one or full capacity can be eliminated before these two reports.

## A prescribed cofactor for a plane hyperbolic polynomial

We record the representation input, including its limit step. Let $C$ be a real degree-$n$ ternary form hyperbolic in direction $e$ with $C(e)>0$. Let $N$ be an interlacing form of degree $n-1$, oriented so $N(e)>0$. There is an $n$-by-$n$ Hermitian linear pencil $M$ with $M(e)=I$ and a vector $v$ such that
$$ C=C(e)\det M,\qquad N=C(e)\,v^*\operatorname{adj}(M)v. $$
For a smooth complex plane curve, Proposition 4.3, Construction 4.5 and Theorem 4.6 of Plaumann and Vinzant apply to the **chosen** interlacer. Its real contact divisor can be halved, choosing one of each conjugate pair and half of each real multiplicity. Their construction uses $N$ as the designated adjugate entry up to scaling and gives definiteness at $e$. Congruence and the sign at $e$ give the normalization above. [Plaumann and Vinzant](https://arxiv.org/abs/1207.7047)

For completeness, approximate the pair jointly when the curve is singular. Use coordinates $(t,x,y)$ with $e=(1,0,0)$. For every fixed transverse $(x,y)$, every $C+sN$ is real-rooted in $t$ for real $s$ by interlacing. Apply the same operators $(1+\delta x\partial_t)^n(1+\delta y\partial_t)^n$ to both forms. They preserve degrees and real-rootedness of all those combinations. For any nonzero transverse pair at least one derivative coefficient is nonzero. On a real-rooted polynomial, $1+c\partial_t$, $c\ne0$, lowers each repeated-root multiplicity by one and all new roots are simple, by its logarithmic derivative on the gaps; it preserves simplicity thereafter. The resulting $C_\delta$ thus has simple roots in every such direction and the transformed $N$ still interlaces it with the original leading signs. Add $\delta\partial_t C_\delta$ to the latter. At each simple root its residue divided by $C_\delta'$ is now strictly positive, giving strict interlacing. On the compact unit circle of transverse pairs, simplicity and strict interlacing are open jointly in the coefficients. Approximate $C_\delta$ by a real form defining a smooth complex plane curve, keeping its strict interlacer fixed. This is possible by density of the complement of the discriminant. Taking errors tending to zero supplies smooth pairs converging to $(C,N)$.

In the resulting smooth representations the matrices of the two transverse coordinates have bounded eigenvalues because their characteristic polynomials are given by the corresponding normalized line sections of $C_\delta$ (or their smooth approximants). For Hermitian matrices this bounds their entries, while $\|v\|^2=N_\delta(e)/C_\delta(e)$ stays bounded. A converging subsequence preserves both coefficient identities. This limit need not preserve the bidegrees of intermediate forms; only the limit representation is used for ranks below. Degree one is the scalar identity.

## From a separator to the two probe directions

If the first test fails, the [centered quadrature criterion](QuadratureOnInterlacerZeros.md) gives $F=A+iB$ of bidegree $(d,h)$, nonvanishing on the closed projective upper product, with all coefficients of $A$ positive, $L(B)=0$, and a section $D$ such that $L(D)>0$ and $D/A<0$ on the real projective zeros of $B$. Here the functional in the regularization, centering and separation steps is the same fixed $L$.

The coefficient ratios $B_{ij}/A_{ij}$ strictly decrease at every increasing unit step. Indeed extract the given coefficient in the other variable. The complex univariate polynomial obtained has all roots strictly below the axis, including full degree: coefficient extraction preserves strict nonvanishing by Gauss–Lucas and evaluation of the derivative at zero, even when the remaining argument is a projective endpoint. The ratio of consecutive coefficients has negative imaginary part by the logarithmic derivative at zero. Positivity of the two real coefficients gives the asserted ordering. Unless $L$ is supported only at the top corner, centering therefore gives $B_{dh}<0$. The exceptional report is exact coefficient extraction in both variables and preserves stability.

Write $n=d+h$, $C=-B$ and
$$ N=-D+\frac{D_{dh}}{B_{dh}} B.$$
The top total degree of $N$ cancels. Homogenize $C,N$ to degrees $n,n-1$ using a third coordinate. Take $e=(1,1,0)$. Then $C(e)>0$. Along any affine diagonal $(z+t,w+t)$ the phase of $F$ has strictly negative derivative at real arguments, its complex roots being strictly below the axis. This gives $n$ distinct real zeros of $B$ since $B_{dh}\ne0$. At each zero the residue of $N/C$ is $D/(\partial_z B+\partial_w B)>0$ by the separator sign. The rational function is strictly proper along this line. Partial fractions give interlacing and show $N(e)>0$ by summing the residues. Homogenization and continuity give the same weak interlacing on lines at infinity, including directions with repeated roots. This step uses just the two count variables, hence ternary forms.

Apply the cofactor representation at $e$. In affine coordinates write
$$ C=c\det(J+zU+wV),\qquad N=c\,v^*\operatorname{adj}(J+zU+wV)v,\qquad U+V=I,\quad c>0. $$
The top total-degree part of $C/c$ is $z^d w^h$, by the degree box and the normalization at $e$. Consequently $\det(zU+w(I-U))=z^d w^h$. Diagonalizing the Hermitian matrix $U$ shows that its eigenvalues are only 0 and 1, with multiplicities $h,d$. Thus $U,V$ are **complementary orthogonal projections**. Along $(t,t)$ the roots of $C$ are the negatives of the eigenvalues of $J$. There is at most one nonnegative root: on $t\ge0$, $A(t,t)>0$, and $B(t,t)/A(t,t)$ is strictly decreasing by the phase derivative. All roots on this line are simple. Hence $J$ has at most one nonpositive eigenvalue.

Choose $u$ so $J_+=J+uu^*$ is positive definite, by shifting that one eigenvalue if necessary. Form the nonnegative stable polynomial
$$ G(z,w,x,y)=\det(J_+ + zU+wV+xuu^*+yvv^*)=g_0+xg_1+yg_2+xyg_{12}. $$
It is a determinantal basis generating polynomial with unused columns: take a square root of $J_+$, orthonormal bases for the two projection ranges, and the columns $u,v$. Apply Cauchy–Binet, tag the counted columns, and set all unused site variables to one. In particular every coefficient of $g_0$ in the count box is positive, since any subset of the counted basis can be completed using background columns. Specializing $x=-1$ gives $C/c=g_0-g_1$ and $N/c=g_2-g_{12}$, including the $y$ derivative. Thus
$$
 L(g_0)=L(g_1)>0,\qquad
 L(g_{12})-L(g_2)=L(D)/c>0 .
$$
The reported exterior bits in this basis law have strictly positive covariance. Every such basis law is strongly Rayleigh, which gives the reverse implication. The same argument applies to weak separators with $L(D)=0$ when $D$ is not a multiple of $B$: generically at least one diagonal residue is positive since the fiber is simple and the degree after cancellation is smaller than $n$. Thus the oriented cofactor still exists.

## Returning to full stochastic regression

For two exclusions of full groups the [determinantal pair theorem](TwoFullBlocks.md) rules out the witness just constructed. This proves pairwise negative covariance for every strongly Rayleigh prior, including after any coordinate conditioning before applying the reports. For the increasing-test statement use the [two-indicator reduction](TwoIndicatorReduction.md). Its scalar applications need only this same family: fixing a zero makes a full-group exclusion vacuous, and fixing ones leaves a full-group exclusion on the remaining bits. Temporarily removing a tested group's cap leaves at most the other exclusion. The homogenization, restoration of the tested groups and Feder–Mihail argument therefore give the full stochastic order, including query levels beyond adjacent bits. Cap zero or one and unrestricted groups on triples can first be eliminated by stability preservation. This is an assertion about the posterior under the specified reports.

For two *arbitrary* thresholds, the theorem reduces the open question to the [matrix diminishing-returns inequality](MatrixDiminishingReturns.md) at the same capacities, or to the smaller test when one group disappears after conditioning. The step to three nontrivial counted groups would involve a four-variable homogeneous form; the plane cofactor theorem used here does not provide that representation.

## Rational example testing the signs

Take the joint equality report on two one-bit counts, outside the rectangular conjecture. Set $B=1-zw,\ D=(1-z)(1-w)$. With $a(t)=1+t,\ b(t)=(1-t)/2$, the product $(a(z)+ib(z))(a(w)+ib(w))$ has this imaginary part and $D/A\le0$ on $B=0$. One has $L(D)=2$. The shifted cofactor is $N=z+w-2$. Use $U,V$ the coordinate projections, $J$ with diagonal zero and off-diagonal ones, $u=(1,-1)$, $v=(1,1)$, so $J_+=I$. The four reported determinant cells are $(2,2,2,4)$; the excess diagonal product is exactly four. [Exact check](check_two_count_witness.py)
