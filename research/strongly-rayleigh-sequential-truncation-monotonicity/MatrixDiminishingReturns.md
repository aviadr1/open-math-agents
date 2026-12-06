# The determinantal two-indicator problem is a matrix diminishing-returns inequality

Fix the reported sites and any nonnegative, nonzero weight $w(S)$ on their patterns, including the product of interval indicators. On their Hermitian positive definite matrices define
$$ f(A)=\sum_S w(S)\det A[S],\qquad G(A)=\nabla\log f(A) . $$
The gradient uses the trace inner product. The function is strictly positive. For this fixed report, the following statements are equivalent.

1. In every finite Hermitian determinantal prior with this report, two exterior site indicators have nonpositive posterior covariance when the report has positive mass.
2. $G(A)\succeq G(A+P)$ for all $A>0$ and $P\succeq0$.
3. For all $A>0$ and $P,Q\succeq0$,
   $$ f(A+P+Q)f(A)\le f(A+P)f(A+Q). $$
4. The inequality in 3 holds for rank-one $P,Q$.

Thus a single explicit matrix polynomial, in the reported dimensions alone, suffices. For disjoint upper caps, proving 3 for all choices up to a given number of groups proves full determinantal regression through that number by the [binary-pair reduction](DeterminantalRegression.md#larger-groups-of-effective-rank-three). Condition 3 is strong subadditivity of $\log f$ on the positive cone. Principal-minor lifts and strong subadditivity of other matrix functions have an existing literature. The equivalence here concerns internally weighted sums of principal minors and posterior comparisons. [Linear principal minor polynomials](https://academic.oup.com/imrn/article/2023/24/21346/6819958) · [Strong subadditivity](https://doi.org/10.1007/s13324-025-01095-1)

**Proof.** Integrate the mixed Hessian of $\log f$ over the rectangle of increments to get 3 from 2. Condition 4 gives a nonpositive mixed Hessian on rank-one positive directions by scaling both increments down. Decomposing positive matrices into rank-one terms and integrating along a segment gives 2. Condition 3 implies 4 directly.

For $P=uu^*, Q=vv^*$ there is an exact realization of the four-cell table by the positive definite likelihood ensemble
$$ L=\begin{pmatrix}A+P+Q&u&v\\u^*&1&0\\v^*&0&1\end{pmatrix}.$$
Its exterior patterns $00,10,01,11$ have reported masses $f(A+P+Q),f(A+Q),f(A+P),f(A)$ up to a common factor. This proves that 1 implies 4 and turns any strict rank-one violation into an explicit counterexample.

For sufficiency, marginalize all unused sites first, leaving the reported sites and the two probes. Initially take a positive definite likelihood matrix with reported block $A$, cross columns $u,v$ and exterior block $B$. Draw $S$ with mass $w(S)\det A[S]/f(A)$ and embed $A[S]^{-1}$ by zeros as $H_S$ (zero for the empty pattern). Put $H=\mathbb E H_S=G(A)$, $C_S=H_S-H$. Schur complementation gives exterior mass $f(A)\mathbb E\det M_S[T]$ on pattern $T$, where $M_S=B-[u,v]^*H_S[u,v]$. The normalized difference of cross products is
$$ (bc-ad)/f(A)^2= |(\mathbb E M_S)_{12}|^2-\mathbb E\det([u,v]^*C_S[u,v]). $$
Here the cells are the unnormalized likelihood sums. The last expectation depends on the basis of the probe plane only by a nonnegative squared determinant factor. If the columns are dependent it vanishes. Otherwise change basis on their span so that $u^*Hv=0$, possible since the compression of $H$ is Hermitian. In this basis rank-one differentiation of the principal determinants gives exactly
$$ D_{uu^*}D_{vv^*}\log f(A)
=\mathbb E\det([u,v]^* C_S[u,v])-|u^*Hv|^2 .$$
The mixed derivative is nonpositive under 2. Hence the expectation in the cell identity is nonpositive in the original basis also. Continuity from strictly positive contraction kernels covers general determinantal priors. For this step the report has positive mass in the limit. This proves the equivalence.

**Directional test.** At a given $A,u$, diagonalizing $G(A)-G(A+uu^*)$ tests all complex second directions at once. If $v$ gives a negative quadratic form, rank-one affinity of $f$ shows immediately that the matrix table above has $ad>bc$, for any nonzero positive scaling of $vv^*$. Indeed $f(A+vv^*)/f(A)=1+v^*G(A)v$. This test applies with noncommuting internal matrices and requires no search over exterior likelihood blocks.

**Why a stronger tensor condition is excessive.** It would suffice that
$$W=\bigwedge^2 H-\mathbb E\bigwedge^2 H_S$$
be positive semidefinite. The cell identity requires nonnegativity only on vectors $u\wedge v$. The difference already matters with two two-site hands each capped at one. Take $A$ with diagonal blocks $3I_2$ and the identity as its off-diagonal block. Then $f(A)=47$, $\nabla f$ has diagonal blocks $7I_2$ and off-diagonal block $-I_2$, and the second-minor coefficient operator of $f$ is the identity on the four mixed pairs, zero on the two same-hand pairs. Thus $47^2 W=\bigwedge^2(\nabla f)-47\Pi_{\rm mixed}$. In lexicographic pair order its form is strictly negative on $(1,0,4,-4,0,1)$, a nondecomposable vector. Regression for this report follows even for general strongly Rayleigh priors by cap-one elimination. An indefinite eigenvalue on the full wedge space therefore cannot serve as a witness to the open problem.

[Exact matrix and realization checks](check_matrix_diminishing.py)
