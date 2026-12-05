# Two full-block violations in a determinantal basis measure

The [arbitrary-rank theorem](DeterminantalRegression.md) now gives the full increasing-test conclusion for both reports.

**Theorem.** In a finite determinantal basis measure with squared absolute determinant weights, take two disjoint groups $G,H$. Report that neither group is fully selected. Any two exterior site indicators have nonpositive conditional covariance, whenever the reports have positive probability. The group sizes, ambient rank, background column weights and principal angles are unrestricted. Marginalizing unused sites is allowed. In particular this settles the two-indicator, two-triple cap-two case for determinantal inputs at rank six, including simultaneous violations. The [rank-six corollary](SixMarkFullReports.md) establishes full increasing-test regression for two such reports. Larger groups with a cap below size minus one impose a different event.

We first take dimension $2m$ and two $m$-column groups whose concatenation is a basis. For a fixed exterior pair let $S$ be the sum of the column outer products excluding the two test sites. Earlier steps below give a direct proof when at most two principal directions interact. The pairwise decomposition then removes that restriction. The final reduction handles general dimensions and group sizes.

## Removing the two full events

Whiten the columns by $S^{-1/2}$ and normalize the baseline empty-exterior weight to one. Write $U,V$ for the resulting reported column matrices and $u,v$ for the exterior directions. Put $p=\det(U^*U)$ and $q=\det(V^*V)$. Write $P,Q$ for the orthogonal projections onto the complements of the two reported spans. Let $c_i$ be the principal cosines of the reported spans, put $d_i=1-c_i^2$, and write $D=\prod_i d_i$. The combined basis assumption gives $c_i<1$.

The unrestricted two-site polynomial is $\det(I+xuu^*+yvv^*)$. The mass with every column of $G$ selected equals $p$ times the same determinant compressed to $\operatorname{ran}P$, with the identity on that space. To verify this, take the coefficient using all $m$ tagged rank-one columns. In a basis adapted to their span, multilinearity of the determinant supplies their squared volume $p$ and the determinant on the orthogonal complement. Including the tagged columns in the baseline identity does not affect that compression. There is an identical formula for $H$. The mass using both groups is the squared volume of their concatenation, $pqD$, by taking the determinant of their normalized block Gram matrix. This event uses all $2m$ marks.

Consequently the surviving cells in order $00,10,01,11$ are
$$a=1-p-q+pqD,\qquad u^*Tu,\qquad v^*Tv,\qquad
\langle w,Bw\rangle,$$
where $w=u\wedge v$, $T=I-pP-qQ$, and $B=I-p\bigwedge^2 P-q\bigwedge^2 Q$. The difference of the two cell cross products is $|u^*Tv|^2+\langle w,Kw\rangle$ for
$$K=\bigwedge^2 T-aB.$$
These identities hold at arbitrary principal angles. When at most one principal cosine is nonzero we prove $K\succeq0$. With two, the required nonnegativity on decomposable wedges follows by an additional reduction below.

## Two-dimensional blocks

Choose principal vector bases in the two reported spaces by singular value decomposition. Each corresponding pair spans a two-dimensional plane orthogonal to the others; in each plane the complementary lines also have principal cosine $c_i$. Thus on plane $i$ the restrictions $P_i,Q_i$ are rank-one projections satisfying $\operatorname{tr}(P_iQ_i)=c_i^2$. The exterior square splits into the within-plane lines and the products of two distinct planes. The three operators in $K$ respect this splitting.

On the within-plane line $i$ the eigenvalue of $K$ is
$$\det(I-pP_i-qQ_i)-a=pq(d_i-D)\ge0.$$
On the product sector $i,j$ the operator is
$$(I-pP_i-qQ_i)\otimes(I-pP_j-qQ_j)
-a(I-pP_i\otimes P_j-qQ_i\otimes Q_j).$$
At least one of $c_i,c_j$ is zero. Call it $c_j$. On plane $j$ the two ranges are orthogonal and span the plane. On its $P_j$ line the displayed operator reduces to
$$q\left[(1-pD)(I-pP_i)-(1-p)Q_i\right].$$
For $p<1$ let $b$ be a unit vector spanning $Q_i$. The rank-one comparison after conjugating by $(I-pP_i)^{-1/2}$ requires only
$$(1-p)\langle b,(I-pP_i)^{-1}b\rangle
=1-p+pc_i^2=1-pd_i\le1-pD.$$
The endpoint $p=1$ follows by continuity of the matrix expression. The $Q_j$ line gives the same inequality with $p,P$ and $q,Q$ exchanged. This proves positivity on every sector and the claimed odds inequality.

## Removing orthogonal directions and the two-direction theorem

Let $r$ be the number of nonzero principal cosines. If $r>0$, set $L$ equal to the sum of their $r$ principal planes. All product sectors involving an inactive plane have the nonnegative operator proved above, and all within-plane lines are nonnegative. It remains to control $K$ on $\bigwedge^2 L$. The projection of a decomposable vector $u\wedge v$ onto this space is $(\Pi_Lu)\wedge(\Pi_L v)$, still decomposable. Inactive angles have $d_j=1$, so $D$ is unchanged by their removal.

There is a **physical determinant model in dimension $2r$** giving exactly the same $p,q,D$ and the same restrictions of $P,Q$. To construct it, compress $UU^*$ and $VV^*$ to $L$. They have ranges equal to the two active reported spans, each of dimension $r$, and their sum is at most the identity by whitening. The product of the positive eigenvalues of the first compression is at least $p$: in an orthonormal basis of the original reported span extending its active subspace, the full determinant is $p$. Hadamard–Fischer bounds it by the product of the principal determinants on active and inactive directions, and the inactive determinant is at most one. Apply the same reasoning to $q$. Scale down each compressed matrix independently until its positive eigenvalue product is exactly $p$ or $q$. Realize each as $r$ rank-one columns. Their sum remains at most the identity, so fill the remainder with unused columns from its spectral decomposition. This yields a whitened $2r$-dimensional model with two complete $r$-column events and the asserted data.

If the smaller model satisfies the odds inequality for arbitrary exterior vectors, its $K$ is nonnegative on every decomposable wedge. Indeed, on any two-plane diagonalize the compression of $T$ in an orthonormal basis. In that basis the extra square $|u^*Tv|^2$ vanishes and the unit wedge spans the plane's exterior square. The asserted sign now follows for every multiple of that wedge. Together with the inactive sector estimates this transfers the smaller-model conclusion back to dimension $2m$.

For $r=2$ the smaller problem has two groups of size two with caps of one. Each cap can be eliminated preserving stability by the [signal elimination lemma](SignalElimination.md). Concretely, on a symmetrized two-site block the specialization of its polarized variables at zero and two keeps the degree-zero and degree-one count coefficients unchanged and kills degree two. Thus the remaining exterior pair has the required odds inequality for every choice of vectors. This proves the two-direction theorem. In particular any strict two-indicator reversal for two complete triples in dimension six requires **all three principal cosines to be positive**. The unrestricted rank-six problem also permits groups larger than three.

## Combining four-dimensional inequalities at arbitrary angles

For a fixed $w=u\wedge v$ write $w_i$ for its component on the within-plane line $i$ and $w_{ij}$ for its component on the product sector $i,j$. Let $K_{ij}(t)$ denote the displayed product-sector operator with $1-p-q+pqt$ in place of $a$. It is affine in $t$. Write $D_{ij}=d_i d_j$ and $\lambda_{ij}=\prod_{k\ne i,j}d_k$. Then
$$K_{ij}(D)=\lambda_{ij}K_{ij}(D_{ij})+(1-\lambda_{ij})K_{ij}(0).$$
The second term is positive semidefinite even on unrestricted vectors. Indeed put $\bar P_i=I-P_i$, $\bar Q_i=I-Q_i$. Expanding gives
$$K_{ij}(0)=p(1-q)\bar P_i\otimes\bar P_j+
q(1-p)\bar Q_i\otimes\bar Q_j+
pq(\bar P_i\otimes\bar Q_j+\bar Q_i\otimes\bar P_j).$$
Both $p,q$ belong to $[0,1]$ as inclusion probabilities.

For each pair $i,j$ apply the compression-and-rescaling construction above with $L$ equal to just those two planes (regardless of the remaining angles). The compressed positive operators have ranks two on their respective reported spans: the original restrictions to the full reported spans are positive definite. The construction realizes exactly $p,q$ and cosines $c_i,c_j$. It gives a physical four-dimensional model with two two-column blocks capped at one. Hence its $K$ form is nonnegative on the decomposable projection of $w$ to these four dimensions. Written out, this is
$$
\langle w_{ij},K_{ij}(D_{ij})w_{ij}\rangle+
pq\,d_i(1-d_j)\|w_i\|^2+
pq\,d_j(1-d_i)\|w_j\|^2\ge0.
$$
This includes zero projections and imposes no positivity requirement on $K_{ij}(D_{ij})$ alone.

Multiply these inequalities by $\lambda_{ij}$ and sum. The within-plane coefficient spent at plane $i$ is at most the available $pq(d_i-D)$, because
$$\sum_{j\ne i}(1-d_j)\prod_{k\ne i,j}d_k\le1-\prod_{k\ne i}d_k.$$
For independent Bernoulli failures of probabilities $1-d_k$ on the indices other than $i$, the left side counts exactly one failure and the right side at least one. The unused within-plane coefficients and all terms $(1-\lambda_{ij})K_{ij}(0)$ are nonnegative. This proves $\langle w,Kw\rangle\ge0$ for every decomposable $w$, as required. For $m=1$ the within-plane computation already proves the assertion.

## General dimensions, unequal groups and singular backgrounds

If the reported columns are dependent as a combined family, simultaneous violation has zero mass. The [exclusive-violations scalar proof](ExclusiveCaps.md) applies. Otherwise, when the ambient dimension exceeds the combined size, let $F$ be the orthogonal complement of the combined whitened span, $R$ its projection, and $L=F^\perp$. In the inclusion-exclusion formula the joint event now contributes its coefficient $p q D$ times the two-direction determinant compressed to $F$. Thus the linear-cell operator is $T=I-pP-qQ+pqDR$ and the double-cell operator is $B=I-p\bigwedge^2P-q\bigwedge^2Q+pqD\bigwedge^2R$. On $L$ the preceding calculation applies. On $F$, $T=aI$; on $L\otimes F$, $B=T|_L\otimes I$; on $\bigwedge^2 F$, $B=aI$. It follows that $\bigwedge^2 T-aB$ vanishes on the latter two sectors. The projection of $w$ to $\bigwedge^2 L$ is decomposable.

For unequal sizes, first add one new, independent coordinate column in its own new dimension to the smaller group for each missing dimension, extending all other columns by zeros. Every basis must select all these new columns, so the two full events and every exterior cell are unchanged. This equalizes group sizes before whitening. If $S$ is singular, add unused columns with Gram $\epsilon I$, apply the proved inequality, and take $\epsilon\downarrow0$ in the unnormalized polynomial cells. The proof also covers ordinary finite DPPs: an $L$-ensemble has polynomial $\det(I+\sum_i z_i v_iv_i^*)$ up to normalization when $L$ is the Gram matrix of the $v_i$. Realize the identity by unused columns. A Hermitian marginal kernel with eigenvalues equal to one is a limit of kernels with all eigenvalues below one.

**A rank-six example.** Use the six coordinate columns in two triples. Add the unused column $e_1+e_4$ and positive-weight unused coordinate columns. The cross block of $S^{-1}$ has rank one and is nonzero. The six reported columns themselves form a basis and can be jointly selected. The theorem permits arbitrary two additional exterior test vectors. More generally, if in coordinates making the two groups the two coordinate subspaces the background Gram has cross block of rank at most one, the same bound holds for its inverse by the block inverse formula.

## A second case with arbitrarily many nonzero principal cosines

The odds inequality also holds whenever the exterior plane $E=\operatorname{span}(u,v)$ is spanned by a unit vector $e\in\operatorname{ran}P$ and a unit vector $f\in\operatorname{ran}Q$. The two exterior vectors themselves may be arbitrary in this plane. Here the number of nonzero principal cosines is unrestricted.

Use subscript $E$ for two-dimensional compression. Put $C=1-p\det P_E-q\det Q_E\le1$. The fourth cell is $C\|u\wedge v\|^2$. Expanding both two-by-two determinants gives
$$\det T_E-aC=p\det(I-P_E)+q\det(I-Q_E)-pq\det(P_E-Q_E)-pqDC.$$
The first two determinants vanish since $e$ and $f$ are unit eigenvectors of their respective compressed projections at eigenvalue one. In the basis $(e,f)$ the Hermitian form of $P_E-Q_E$ is diagonal, since the two cross inner products agree. Correcting for the determinant of the basis Gram matrix yields
$$-\det(P_E-Q_E)=\frac{(1-\|Qe\|^2)(1-\|Pf\|^2)}{1-|\langle e,f\rangle|^2}\ge D.$$
For the inequality take the joint Gram matrix of orthonormal bases for $\operatorname{ran}P,\operatorname{ran}Q$ beginning with $e,f$. Its determinant is $D$ by the principal cosines. The principal minor on all vectors in $\operatorname{ran}Q$ together with $e$ is $1-\|Qe\|^2$, and the reversed minor is $1-\|Pf\|^2$. The Hadamard–Fischer inequality says their product is at least the determinant on their union times the determinant on their intersection, the two vectors $e,f$. This proves the display. Thus $\det T_E-aC\ge pqD(1-C)\ge0$, and the Gram identity on $E$ completes the proof.

[Exact basis enumeration](check_full_blocks.py) verifies the four evaluations of the inclusion-exclusion determinant on 36 rank-six instances, each with a genuine collision, and checks the odds sign in all 36, including three interacting principal directions with unrestricted exterior vectors.

[Lean verification](FullBlockBudget.lean) checks the finite-product inequality that allocates the within-plane coefficients to the four-dimensional comparisons. The operator identities and determinantal reductions are written proofs.
