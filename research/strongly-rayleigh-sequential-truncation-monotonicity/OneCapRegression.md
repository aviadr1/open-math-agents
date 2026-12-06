# Stochastic regression after one capped determinantal block

**Theorem.** Let a finite determinantal law with Hermitian marginal kernel be conditioned on a positive-probability event $E=\{|X\cap B|\le t\}$. For any disjoint query block $I$ of at most three sites and any increasing function $f$ of the exterior of $B\cup I$, the map
$$c\longmapsto \mathbb E[f\mid E,\ |X\cap I|=c]$$
is nonincreasing on its positive-mass levels. For arbitrary query sizes the same holds whenever the query marginal given $E$ has stochastically increasing levels, in particular when that marginal is exchangeable. The cap and $|B|$ are arbitrary. All the test functions in the proposal are covered in these cases by composition with block sums. This treats ordinary DPPs, including projection DPPs.

## Conditional negative association after removing the capped block

We first show that the exterior law given $E$ is conditionally negatively associated (CNA): even after fixing any positive-mass exterior pattern, increasing functions of disjoint remaining sites have nonpositive covariance.

Dilate the kernel $K$ to the orthogonal projection with block rows $(K,\sqrt{K(I-K)})$ and $(\sqrt{K(I-K)},I-K)$. Its DPP projects to the original law by equality of principal inclusion minors. The dilated sample has constant size, since the rank pgf of a projection DPP is a monomial. Include all the additional sites in the exterior for now. Under the capped law replace the occupied sites of $B$ by a uniformly chosen subset of $h=|B|$ dummy sites of the same size $s$. Retain the joint law of $s$ and the entire exterior. This produces a homogeneous law whose exterior marginal is the one of interest. [Lyons, determinantal probability measures](https://arxiv.org/abs/math/0204325)

Fix any positive-probability pattern of exterior and dummy bits. Condition on the exterior bits first in the original projection DPP, retaining the unfixed sites. The resulting law is still determinantal by the one-site Schur complement updates. Diagonalizing its block $B$ produces independent Bernoulli bits $b_j$ whose sum is $s$, with exterior conditional kernel $A(b)=A_0-\sum_j b_j H_j$ where the $H_j$ are positive semidefinite of rank at most one. A deterministic bit adds a fixed shift to $s$ and needs no matrix term. All these assertions use only the joint law of the *count* and exterior, which the change of basis preserves. [Derivation of the conditional kernel](OneCappedDeterminantalBlock.md)

Suppose the fixed dummy pattern has $a$ ones and $d$ zeros, with $M=h-a-d$ free dummies. It changes the product Bernoulli probabilities by a weight proportional to
$$w(s)=\mathbf1_{s\le t}(s)_a(h-s)_d,$$
where falling factorials vanish outside the feasible interval. This sequence is log-concave with interval support. Given the bits $b$, the remaining dummies form a uniform subset of size $s-a$, independent of the exterior configuration. We verify pairwise covariance under this entire conditioning pattern.

1. **Two exterior bits.** Under weight $w$, distinct latent bits have nonpositive covariance: after summing out all the others, the four cell masses up to individual odds factors are $F(0),F(1),F(1),F(2)$ where $F(j)=\mathbb E[w(j+S)]$ and $S$ sums the other bits. $F$ is log-concave by convolution of log-concave interval-supported sequences (reflect the mass sequence of $S$). Thus $F(0)F(2)\le F(1)^2$. The exterior covariance expansion from the single-cap proof now applies verbatim: diagonal terms cancel by rank one and each off-diagonal covariance is multiplied by a squared minor. [Covariance identity](OneCappedDeterminantalBlock.md)
2. **One exterior bit and one dummy.** For $M>0$ the conditional dummy mean given $b$ is $(s-a)/M$. For each $j$, $\mathbb E[b_j\mid s]$ is increasing in $s$ by discrete Efron monotonicity for independent Bernoulli variables. Reweighting by $w(s)$ leaves this conditional expectation fixed, hence $\operatorname{Cov}(b_j,s)\ge0$ under the reweighted law. The exterior mean $A(b)_{uu}$ has coefficients $-(H_j)_{uu}\le0$. Taking covariance with $(s-a)/M$ gives the desired sign. [Efron's theorem](https://doi.org/10.1214/aoms/1177700288)
3. **Two dummies.** Before conditioning on dummy bits and the cap let $p_s$ be the mass of the sum of the $h$ Bernoulli bits. Newton's inequalities imply log-concavity with interval support of $p_s/\binom hs$. Each particular completion of the $M$ dummy bits with $j$ ones now has mass proportional to $g(j)=\mathbf1_{a+j\le t}\,p_{a+j}/\binom h{a+j}$. It follows that $g$ is log-concave. The masses for two free dummy bits come from convolving $g$ with the reflected binomial coefficients of the other $M-2$ bits. As in step 1, the determinant of their two-by-two mass table is nonpositive.

The convolution property used twice here follows, for example, by writing a nonnegative log-concave interval sequence as a Toeplitz matrix with all order-two minors nonnegative. Convolution multiplies its Toeplitz matrices, so Cauchy–Binet preserves those minors.

All coordinate conditionings of this homogeneous law remain homogeneous, and we just checked pairwise negative correlation for every such conditioning. The Feder–Mihail theorem in the form of Borcea–Brändén–Liggett, Theorem 4.8, gives CNA. Taking the exterior marginal and discarding the dilation sites preserves CNA. [Theorem 4.8](https://arxiv.org/pdf/0707.2340)

## Coupling query levels

Write $F(U)=\mathbb E[f\mid E,X\cap I=U]$ for a supported query pattern. If $U\subseteq V$ are both supported, fix the query sites on which they agree. Negative association in this conditional law makes the conditional mean of $f$ given that all remaining query bits are one at most its unconditional mean. Given that all are zero, the mean is at least the unconditional mean (use the negative of that decreasing indicator). Thus $F(V)\le F(U)$, even if some intermediate patterns have zero mass. A coupling of the two conditional query levels supported on comparable pairs gives the desired comparison by averaging.

Levels zero and $|I|$ compare automatically with every other level. Exchangeable query levels can be coupled by taking initial segments of one uniform permutation. For a general three-site query the only remaining comparison is from level one to level two. Write $p_U=\Pr(X\cap I=U\mid E)$ and use subscripts for subsets. The neighbors of a singleton are the two doubletons containing it; the neighbors of any two different singletons comprise every doubleton. Thus the finite transportation (weighted Hall) criterion gives an inclusion coupling exactly when for each permutation $(i,j,k)$,
$$p_i p_{jk}\le(p_j+p_k)(p_{ij}+p_{ik}).$$
This criterion also permits zero cell masses, provided the two levels being compared have positive mass.

Tilt the measure by $z^{1_{i\in X}}$ for any $z>0$. This commutes with the cap, and the original tilted law is still determinantal: in the projection dilation, write the projection in an orthonormal column basis $V$. Scale row $i$ by $\sqrt z$ and orthonormalize the columns. Each basis probability, a squared maximal minor, acquires the required weight up to a common normalization. Then project back onto the original sites. The single-cap covariance theorem therefore applies to the indicators $j,k$ after tilting. The nonpositive odds determinant gives
$$z p_i p_{jk}\le(p_\varnothing+z p_i)(p_{jk}+z p_{ijk})
\le(p_j+z p_{ij})(p_k+z p_{ik})
\le \tfrac14(A+zD)^2,$$
where $A=p_j+p_k$ and $D=p_{ij}+p_{ik}$. If $A,D>0$, set $z=A/D$ to get the Hall inequality. For $A=0$ take $z\downarrow0$ after dividing by $z$; for $D=0$ take $z\uparrow\infty$. This completes the proof.

The three-site Hall argument applies to *any* Rayleigh query marginal (pairwise negative correlation under all positive external fields). The CNA argument above uses the determinantal representation of the prior and a single capped block. With several interacting caps the diagonalization inside one block does not in general produce independent bits after conditioning on the others.

[Finite check](check_three_site_query.py) enumerates a nine-site projection DPP, all four caps, all six query-level pairs and all twenty increasing Boolean tests on the three exterior sites. Its 480 comparisons use integer arithmetic.
