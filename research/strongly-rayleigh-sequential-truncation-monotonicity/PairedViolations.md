# Many disjoint reports with pairwise feasible failures

Give finitely many sites a Hermitian determinantal point process (DPP). Report upper bounds on the counts in disjoint groups. Draw an edge between two reports if their violations can occur together with positive probability **before** the reports. This graph depends only on support. Call a report a full exclusion if it forbids selecting its entire group.

**Theorem.** Suppose each connected component of the graph is an isolated vertex or a single edge. Allow an arbitrary upper bound at an isolated vertex. On an edge require both reports to be full exclusions. Conditional on acceptance with positive probability, the exterior is negatively associated, including after exterior coordinate conditioning and positive exterior fields. For every disjoint query block, a higher supported count stochastically decreases the whole remaining exterior. Thus all increasing tests are covered simultaneously. A counterexample among determinantal priors and full exclusions requires a report that can fail with at least two different rivals, possibly on different deals.

A full exclusion can also mean a cap one below the maximum attainable count of that group. In a homogeneous column representation, replace its columns by a spectral factorization of their sum of outer products, using exactly its rank many columns. This preserves its count jointly with all other group counts and exterior patterns. The cap then excludes its full reduced group. Apply the replacement to all such groups at once.

**Recognizing the hypothesis.** Write $r(S)$ for the maximum attainable count on $S$, equal to the rank of the marginal DPP kernel on $S$. Two groups with thresholds $k_i-1,k_j-1$ give an edge exactly if
$$
r(G_i)\ge k_i,\qquad r(G_j)\ge k_j,\qquad r(G_i\cup G_j)\ge k_i+k_j .
$$
This follows by basis exchange on their union. In particular a pair of individually feasible full exclusions gives an edge exactly when its combined columns are independent. [Rank test](SupportExclusiveRegression.md)

## Combine the failures of a pair into one event

Pass to a projection DPP by adjoining sites if necessary. Its weights are squared maximal minors of a column matrix. Fix two exterior probe columns. Whiten all the *other* columns into a matrix $V$ satisfying $VV^*=I$ and transform the probes by the same change of basis to $u,v$. A missing background direction is handled by first adding unused columns $\sqrt\epsilon I$ and passing to the limit. Added columns cannot make a dependent collection of reported columns independent, so they create no new edges. Normalize the empty-probe mass before the reports to one. If $u,v$ are dependent the double-occupancy mass vanishes. Otherwise let $H$ be their two-dimensional span.

For each graph component $g$ let $E_g$ mean that at least one of its reports fails. Different $E_g$ cannot occur together, including after replacing probes by arbitrary directions in $H$. Indeed any jointly violating selection would contain an independent collection of reported columns realizing a cross-component edge. Each $E_g$ is an increasing event on background sites. Define its three losses as follows.

* $a_g$ is its probability for the background projection kernel $V^*V$.
* For a unit vector $w\in H$, its probability at kernel $V^*(I-ww^*)V$ is $w^*B_g w$ for a Hermitian matrix $B_g$ on $H$. In fact it is the sum, over failing background subsets of size one below the rank, of their squared maximal minors after inserting the column $w$. Each summand is the squared modulus of a linear form in $w$. Their unrestricted sum is one.
* $c_g$ is its probability at kernel $V^*\Pi_{H^\perp}V$.

The latter subspace is contained in the one with just $w$ removed. Stochastic domination of projection DPPs gives $w^*B_g w\ge c_g$ for every unit $w$, so $P_g=B_g-c_g I$ is positive semidefinite. This is the step that allows a component to represent a union of violations. [Lyons, determinantal probability measures](https://arxiv.org/abs/math/0204325)

Write $e_g=a_g+c_g-\operatorname{tr} B_g$. With only this component's reports imposed, use an orthonormal eigenbasis of $B_g$ as probe columns. Its four accepted masses are $1-a_g$, the two eigenvalues of $I-B_g$, and $1-c_g$. At a singleton component the single-cap theorem gives the nonpositive covariance sign. At a paired component the two-full-exclusion theorem gives the same sign, allowing both failures on one deal. Expanding yields
$$
\det P_g+(1-c_g)e_g\ge0.
$$
This inequality also holds for zero accepted mass, by the zero table. [One cap](SingleCapStronglyRayleigh.md) · [Two full exclusions](TwoFullBlocks.md)

Set $A=1-\sum a_g$, $C=1-\sum c_g$, $Q=I-\sum B_g$. Mutual exclusivity across components gives exactly the accepted masses $A,u^*Qu,v^*Qv,C\|u\wedge v\|^2$. Thus $0\le C\le1-c_g$. Expanding the determinant in dimension two gives
$$
\det Q-AC=\det\Big(\sum_g P_g\Big)+C\sum_g e_g\ge0.
$$
Indeed the mixed determinant terms are nonnegative for positive semidefinite matrices, and $\det P_g+Ce_g\ge0$ for either sign of $e_g$ by the single-component inequality. The Gram identity now gives the required odds difference as $|u^*Qv|^2+(\det Q-AC)\|u\wedge v\|^2$. This uses the [exclusive-loss identity](ExclusiveCaps.md) with one term per connected component.

## Conditioning and hand counts when the prior has missing patterns

The graph condition survives positive fields, exterior conditioning, and removal of reports. Conditioning can only remove feasible simultaneous violations. Rotations within the query preserve the joint law of its count and the entire outside configuration. Full exclusions on retained groups keep their form. An edge that disappears leaves two allowable singleton reports.

Induct on the number of reports. In a homogeneous lift let $F$ be any increasing exterior test. Omitting report $i$ gives decreasing regression of $F$ on the count in group $i$ by induction. Restoring its cap keeps the conditional means at all surviving levels, so $\operatorname{Cov}(F,N_i)\le0$. Homogeneity then gives $\sum_{j\,\mathrm{exterior}}\operatorname{Cov}(F,X_j)\ge0$, also under pinnings and exterior fields. Together with the binary inequality proved above these are the inputs to the [singleton and negative-association argument](DeterminantalRegression.md#a-singleton-query-against-an-increasing-test). Its constant-fiber step uses interval truncation of the homogeneous count support and applies to any number of disjoint caps. The base case with zero reports follows from strong Rayleigh regression. Marginalizing the lift gives the singleton and negative-association conclusions on physical sites.

For the passage from one bit to a query count, full support on *reported* sites could introduce forbidden graph edges. The following regularization avoids this. First independently thin every site with retention $1-\epsilon$. The marginal kernel becomes $(1-\epsilon)K$, whose eigenvalues are below one. Inclusion probabilities of each fixed set change only by a positive factor. Thus simultaneous upper violations have exactly the original feasibility. Form its positive semidefinite likelihood matrix $L$, and replace it by $L+\delta I_Q$, with $I_Q$ the diagonal projection on the query alone. In a Gram representation this appends private orthogonal directions only to query columns. Reported columns have unchanged Gram matrix, and any independent reported selection has positive inclusion probability for the likelihood ensemble. Hence the graph is unchanged again.

For each supported exact outside configuration $B$, its Gram minor is positive (every supported extension contains an independent $B$). Its query Schur complement now dominates $\delta I$. All query patterns have positive probability conditional on $B$ in every rotated query basis. The [two-level rotation proof](DeterminantalRegression.md#balancing-two-count-levels-by-a-unitary-change-of-query-basis) therefore applies verbatim on these outside configurations: balance the centered test at both levels by a common unit direction, pin that bit while retaining both means, and invoke induction on query size. After the pinning the remaining DPP is still in the graph class; induction is for the entire class, with regularization allowed at each query size. Finally pass $\delta$ and then $\epsilon$ to zero in the cross-multiplied comparisons between any two originally supported levels. This completes the count step of the outer induction. [Simultaneous hollowisation](https://arxiv.org/abs/1910.08813)

## A family with exponentially many active reports

In dimension $2m$ take a separate physical group for each $m$-subset of the coordinate directions. Give it its own copy of the $m$ corresponding basis columns, and cap it at $m-1$. Add arbitrary exterior columns, for example $2m$ independent columns with a mixing change of basis. All groups can fail. Precisely complementary subsets can fail together, since any shared direction gives parallel columns. Hence all $\binom{2m}{m}$ reports are active and every one has exactly one feasible partner. If the exterior spans the space, the all-exterior basis witnesses positive acceptance. For $m=3$ this gives twenty cap-two reports and ten genuine pairs of simultaneous violations. The result applies equally to nondiagonal group configurations having the same rank conditions. The [integer check](check_paired_violations.py) enumerates smaller examples with non-coordinate group spans and tests every increasing event on three outside sites.

This theorem concerns the determinantal subclass. An unrestricted strongly Rayleigh input need not supply a common projection representation for a pair of reports together with all of the other components.

[Initial dependence of the probes](BaselineProbeDependence.md) gives a separate bound for arbitrary strongly Rayleigh priors. On the same graph it proves the binary sign whenever the two probed sites are independent before the reports.

[Equal-span compression](CoincidentReportedSpans.md) extends the graph criterion to its quotient by coincident spans. At exhausted rank a separate [volume comparison](ExhaustedRankCollisions.md) handles complete failure graphs with distinct spans for binary probes.
