# Two full-block violations in a determinantal basis measure

**Theorem.** In dimension $2m$ let two disjoint reported groups $G,H$ each consist of $m$ columns of a complex determinant basis measure (basis weights are squared absolute determinants). Condition on at most $m-1$ selected sites in each group. Take any two exterior test sites. Form $S$ from the outer products of all columns except the two test sites, including unused columns. If the combined reported columns form a basis and
$$\operatorname{rank}(G^*S^{-1}H)\le2,$$
then the two test indicators have nonpositive conditional covariance. Here $G,H$ also denote the matrices of their columns and any external site weights are absorbed into the columns. If the reported columns together are dependent, the same covariance conclusion follows from [exclusive violations](ExclusiveCaps.md). At $m=3$ this gives a case of the six-mark question with a positive collision probability and up to two independent interactions between the reported spaces. The result is a two-indicator theorem at the specified pair and background.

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

**A rank-six example.** Use the six coordinate columns in two triples. Add the unused column $e_1+e_4$ and positive-weight unused coordinate columns. The cross block of $S^{-1}$ has rank one and is nonzero. The six reported columns themselves form a basis and can be jointly selected. The theorem permits arbitrary two additional exterior test vectors. More generally, if in coordinates making the two groups the two coordinate subspaces the background Gram has cross block of rank at most one, the same bound holds for its inverse by the block inverse formula.

## A second case with arbitrarily many nonzero principal cosines

The odds inequality also holds whenever the exterior plane $E=\operatorname{span}(u,v)$ is spanned by a unit vector $e\in\operatorname{ran}P$ and a unit vector $f\in\operatorname{ran}Q$. The two exterior vectors themselves may be arbitrary in this plane. Here the number of nonzero principal cosines is unrestricted.

Use subscript $E$ for two-dimensional compression. Put $C=1-p\det P_E-q\det Q_E\le1$. The fourth cell is $C\|u\wedge v\|^2$. Expanding both two-by-two determinants gives
$$\det T_E-aC=p\det(I-P_E)+q\det(I-Q_E)-pq\det(P_E-Q_E)-pqDC.$$
The first two determinants vanish since $e$ and $f$ are unit eigenvectors of their respective compressed projections at eigenvalue one. In the basis $(e,f)$ the Hermitian form of $P_E-Q_E$ is diagonal, since the two cross inner products agree. Correcting for the determinant of the basis Gram matrix yields
$$-\det(P_E-Q_E)=\frac{(1-\|Qe\|^2)(1-\|Pf\|^2)}{1-|\langle e,f\rangle|^2}\ge D.$$
For the inequality take the joint Gram matrix of orthonormal bases for $\operatorname{ran}P,\operatorname{ran}Q$ beginning with $e,f$. Its determinant is $D$ by the principal cosines. The principal minor on all vectors in $\operatorname{ran}Q$ together with $e$ is $1-\|Qe\|^2$, and the reversed minor is $1-\|Pf\|^2$. The Hadamard–Fischer inequality says their product is at least the determinant on their union times the determinant on their intersection, the two vectors $e,f$. This proves the display. Thus $\det T_E-aC\ge pqD(1-C)\ge0$, and the Gram identity on $E$ completes the proof.

[Exact basis enumeration](check_full_blocks.py) verifies the four evaluations of the inclusion-exclusion determinant on 36 rank-six instances, each with a genuine collision, and checks the odds sign in 30 instances covered by the two sufficient conditions.
