# A single determinantal block with an arbitrary count cap

**Theorem.** For a finite determinantal law with Hermitian marginal kernel $0\preceq K\preceq I$, condition on any positive-mass event $E=\{|X\cap B|\le t\}$. Distinct indicators outside $B$ have nonpositive conditional covariance. The same holds after fixing any further pattern of exterior indicators of positive conditional probability, for any two remaining sites. Summing the pairwise inequalities gives nonpositive covariance between disjoint exterior block counts. This generalizes the [full-block exclusion identity](README.md#3-excluding-a-full-block-in-a-determinantal-law).

**1. Diagonalize within the block.** The joint generating function of all indicators is $\det(I+K(Z-I))$ for diagonal $Z$ of indeterminates, by principal-minor expansion. Set all variables in $B$ to the same $z$. A unitary change of basis inside $B$ commutes with $Z$ and leaves this generating polynomial invariant. Thus the joint law of the block count and the entire exterior configuration agrees with that for a kernel with $K_B=\operatorname{diag}(\lambda_j)$. In that basis the block indicators $b_j$ are independent Bernoulli variables with means $\lambda_j$. Deterministic coordinates have zero cross-column by positivity of $K$ or $I-K$, and can be removed after adjusting the cap. [Lyons, *Determinantal probability measures*](https://arxiv.org/abs/math/0204325)

**2. Condition on the diagonal-basis bits.** Write $v_j=K_{B^c,j}$. Revealing $b_j=1$ subtracts $v_jv_j^*/\lambda_j$ from the exterior kernel (Schur complement). Revealing zero adds $v_jv_j^*/(1-\lambda_j)$, by subtracting the joint inclusion probability with site $j$ from the exterior inclusion probability, or by conditioning the complementary DPP on inclusion. Since the block submatrix is diagonal, neither step changes any unrevealed block column's exterior entries or diagonal. The conditional exterior kernel is therefore

$$
A(b)=K_{B^c}+\sum_j(\lambda_j-b_j)H_j,\qquad
H_j=\frac{v_jv_j^*}{\lambda_j(1-\lambda_j)}.
$$

**3. The cap makes the latent bits pairwise negatively correlated.** Fix two bits and let $F(s)$ be the chance that the others sum to at most $s$. After removing positive individual odds factors, the four unnormalized cell weights are $F(t),F(t-1),F(t-1),F(t-2)$. The mass sequence of the other bits is log-concave with interval support (Newton's inequalities), and so is its cumulative sequence. For the latter fact, writing $p_s$ for the mass, log-concavity gives $p_{s+1}p_i\le p_sp_{i+1}$ for $i<s$. Summing gives $p_{s+1}F(s-1)\le p_s F(s)$, equivalently $F(s-1)F(s+1)\le F(s)^2$. Thus the conditional two-by-two odds determinant is nonpositive, including boundary zeros. Write $C_{jk}=\operatorname{Cov}(b_j,b_k\mid E)$.

**4. Cancel the diagonal variance terms.** For two exterior sites $u,w$ write $x_j=(H_j)_{uu}$, $y_j=(H_j)_{ww}$, and $d_j=(H_j)_{uw}$. Conditional on $b$ their covariance is $-|A_{uw}(b)|^2$. The law of total covariance, expanding the variance of $A_{uw}(b)$, now gives

$$
\operatorname{Cov}(1_u,1_w\mid E)=-|\mathbb E[A_{uw}(b)\mid E]|^2
 +\sum_{j<k} C_{jk}
 \big(x_j y_k+x_k y_j-2\operatorname{Re}(d_j\overline{d_k})\big).
$$

Indeed each omitted diagonal coefficient is $x_jy_j-|d_j|^2=0$ because $H_j$ has rank at most one. For each cross coefficient, write $H_j=w_jw_j^*$; the coefficient is $|w_j(u)w_k(w)-w_k(u)w_j(w)|^2\ge0$. Step 3 gives the sign of every summand. To fix additional exterior indicators, condition on them first. The same inclusion and exclusion updates used in step 2 preserve a Hermitian DPP on the remaining coordinates at each positive-probability step. The proof applies to the resulting kernel.

This treats every cap for **one** block. In particular a first counterexample with just one cap, a determinantal prior, a binary query, and a linear increasing test of disjoint counts cannot arise when the query consists of a single potentially occupied site. Exact levels of a multi-site query and nonlinear joint tests still require a stronger comparison.

[Exact arithmetic check](check_single_cap.py) compares both sides on a six-site rational kernel, using all 64 configuration masses and all five caps on the four-site block. Run it with Python 3 from this directory.
