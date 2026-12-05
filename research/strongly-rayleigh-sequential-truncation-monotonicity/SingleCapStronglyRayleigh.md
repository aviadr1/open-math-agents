# One arbitrary cap for every strongly Rayleigh prior

**Theorem.** Let $X$ have a finite strongly Rayleigh law. Weight its probabilities by $w(|X\cap B|)$ for a nonnegative log-concave sequence $w$ with interval support, and normalize, assuming positive mass. After discarding $B$, the exterior law is conditionally negatively associated. Moreover, for *any* query block $I$ disjoint from $B$ and any increasing function $f$ of the remaining exterior bits,
$$c\longmapsto\mathbb E_w[f\mid |X\cap I|=c]$$
is nonincreasing on its positive-mass levels. An arbitrary upper cap is obtained with $w(s)=\mathbf1_{s\le t}$. Thus the proposal holds for a single capped block for every block size, prior and increasing test. It also holds with any number of additional disjoint caps of zero, one or full size: eliminate those blocks first by the stability-preserving operations in the [initial note](README.md).

The new step from the [determinantal argument](OneCapRegression.md) is a local representation of three moments. Only two exterior sites at a time need to be represented.

## Moment representation with one count variable

Fix two exterior bits $U,V$. Write $S=|X\cap B|$ and $P(z,x,y)=\mathbb E[z^S x^U y^V]$. This polynomial is stable by diagonalization and real specialization. At $(x,y)=(1,1)$ write $p=P$, $p_1=P_x$, $p_2=P_y$, $p_{12}=P_{xy}$. In particular $p(1)=1$.

**Lemma.** There are independent Bernoulli bits $b_j$ (one per site in $B$, allowing constants), $L=\sum b_j$, Hermitian matrices $H_j\succeq0$ of rank at most one, and a constant Hermitian matrix $A_0$, such that $A(b)=A_0-\sum_j b_jH_j$ satisfies the polynomial identities
$$
\mathbb E[z^L]=p,\quad
\mathbb E[z^L A_{11}]=p_1,\quad
\mathbb E[z^L A_{22}]=p_2,\quad
\mathbb E[z^L\det A]=p_{12}.
$$
These are moment identities. Definiteness of $A(b)$ at individual configurations is unnecessary.

**Proof.** The roots of $p$ are real and nonpositive. Each negative root $r$ supplies, per multiplicity, a bit of mean $1/(1-r)$. A zero root supplies a constant one; pad to $|B|$ bits with zeros. Their generating polynomial is $p$ by normalization.

For each of $p_1/p,p_2/p$ the poles are simple with nonnegative residues. Indeed for $\operatorname{Im} z>0$, stability of $p(z)+u p_1(z)$ in $(z,u)$ implies $\operatorname{Im}(p_1/p)\le0$ by looking at the possible root $u=-p/p_1$. The argument for $p_2$ is the same. A real rational function with nonpositive imaginary part throughout the upper half-plane can have only simple real poles with nonnegative residues there on the real boundary: the leading Laurent term at a higher order pole takes imaginary parts of both signs along upper-half-plane rays. The ratios here are bounded at infinity by their degrees. Applying the same argument to the stable derivative $P_x$ gives the same pole and residue conclusions for $p_{12}/p_1$ if $p_1$ is nonzero. An identically zero $p_1$ forces $p_{12}=0$ and all related products below vanish.

Real stability of the bivariate specialization at each real $z$ implies $D(z)=p_1p_2-pp_{12}\ge0$ (the bivariate multiaffine Rayleigh inequality, including zero specializations). Factor this nonnegative univariate real polynomial as $D=s\bar s$ where the bar conjugates coefficients. This follows by halving even real-root multiplicities and splitting conjugate pairs, with $s=0$ allowed. Put $h=s/p$ and define the rational matrix
$$M(z)=\begin{pmatrix}p_1/p & h \\ \bar h & p_2/p\end{pmatrix},\qquad \det M=p_{12}/p.$$

At a negative root $r$ of $p$, the rational function $p_{12}/p=(p_{12}/p_1)(p_1/p)$ has pole order at most two and nonnegative double-pole coefficient (the product of residues, counting an absent pole as zero). For a simple root this coefficient vanishes. It follows from $h\bar h=(p_1/p)(p_2/p)-p_{12}/p$ that $h$ has pole order at most one at $r$. If the diagonal residues are $u,v$ and the upper off-diagonal residue is $d$, then $uv-|d|^2$ is the nonnegative double-pole coefficient just found. Thus the residue matrix $R_r$ is positive semidefinite and has rank at most the multiplicity of $r$: at a simple root its determinant vanishes, and at higher multiplicity it has size two. At zero and at infinity all entries are bounded since $p_1,p_2,p_{12}$ are each coefficientwise bounded by $p$. This also bounds $h$ along the positive real axis at those endpoints.

Split $R_r/(-r)$ as a sum of rank-at-most-one positive semidefinite matrices $H_j$ over the copies of $r$, using its spectral decomposition and zero padding. Give deterministic bits zero matrices. Under the tilt proportional to $z^L$ for $z>0$, the nonconstant bits stay independent with means $z/(z-r)$. The residues of $-\sum_j\mathbb E_z[b_j]H_j$ now coincide with those of $M(z)$. Both rational matrices are bounded at infinity and have no other poles, so a constant Hermitian $A_0$ makes $\mathbb E_z[A]=M(z)$. For a two-by-two matrix the determinant of $A_0-\sum b_jH_j$ is affine in each $b_j$ since $\det H_j=0$. Independence therefore gives $\mathbb E_z[\det A]=\det M(z)$. Multiplying by $p(z)$ proves all four identities on $z>0$, hence coefficientwise. [Stability operations and the Rayleigh inequality, Borcea–Brändén–Liggett](https://arxiv.org/abs/0707.2340)

## From two moments to stochastic regression

First consider any nonnegative log-concave weight $W(S)$ with interval support and positive mass. Coefficient matching in the lemma identifies the reweighted covariance of $U,V$ with
$$\mathbb E_W[\det A]-\mathbb E_W[A_{11}]\,\mathbb E_W[A_{22}].$$
Under weight $W(L)$ the latent Bernoulli bits are pairwise negatively correlated by the log-concave convolution argument in the [single-cap proof](OneCapRegression.md). Expanding the last display gives $-|\mathbb E_W A_{12}|^2$ plus the sum of those off-diagonal bit covariances multiplied by squared minors of the rank-one factors of $H_j,H_k$. The diagonal terms cancel. Thus the exterior covariance is nonpositive.

For the full association step, use the symmetric homogenization of the original strongly Rayleigh law. It is homogeneous, remains strongly Rayleigh, and projects back to the original law (BBL, Theorem 4.2). Treat the added variables as exterior. Replace the $h$ block bits by exchangeable dummies chosen uniformly at their original count. Condition on any feasible exterior pattern first: coordinate conditioning preserves strong Rayleigh, so the moment lemma applies anew. Conditioning additionally on $a$ occupied and $d$ vacant dummies gives the block count weight
$$W(S)=w(S)(S)_a(h-S)_d,$$
up to normalization, again log-concave with interval support. Two remaining exterior bits have nonpositive covariance by the preceding calculation.

For one exterior bit $U$ and one free dummy the covariance is $\operatorname{Cov}_W(U,S)/(h-a-d)$. By the one-site moment identity this numerator is $-\sum_j(H_j)_{11}\operatorname{Cov}_W(b_j,L)$. Each summand before the minus sign is nonnegative: discrete Efron monotonicity makes $\mathbb E[b_j\mid L]$ increasing in $L$, and weighting by $W(L)$ does not change it. One may add a deterministic zero exterior bit when the moment lemma needs a second site. Finally let $p_k=[z^k]p$. For two remaining dummies, each completion with $k$ new ones has mass proportional to $w(a+k)p_{a+k}/\binom h{a+k}$. This is a log-concave interval sequence by Newton's inequalities. Convolving with the reflected binomial mass for the other free dummies proves the two-site odds determinant is nonpositive. These computations use the count-only dummy sampling, so require no coupling of the moment representations for different exterior pairs. [Dummy-pair and mixed-pair calculations](OneCapRegression.md)

We have verified pairwise negative correlation under every positive-mass pattern of the homogeneous augmented law. Every such conditioning remains homogeneous. The Feder–Mihail theorem (BBL, Theorem 4.8) gives CNA, which descends to the exterior marginal. [Borcea–Brändén–Liggett](https://arxiv.org/abs/0707.2340)

Finally symmetrize the query block $I$ **before** applying the count weight in $B$. This preserves strong Rayleigh by diagonalization and polarization (or partial symmetrization and a limit), and preserves the joint law of the query count, $S$, and all the unqueried exterior bits. The weighted exterior is therefore CNA and exchangeable within $I$. Given any two supported counts, choose nested query patterns of these sizes; their conditional exterior means depend only on the sizes. Fix the bits on which the patterns agree. In the conditional law negative association places the mean given that the differing bits are all one below the unconditional mean, and the mean given all zero above it. This proves the claimed order, including for nonadjacent supported levels.

With two disjoint caps of intermediate widths the first elimination can leave a law whose generating polynomial is no longer stable. The real-root and residue argument for the second elimination would require an additional theorem. This proof gives no such iteration.
