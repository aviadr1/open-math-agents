# Which block caps preserve negative regression?

The [full block-cap question](https://github.com/lefttosolve2/open-math-agents/pull/194765) allows a general strongly Rayleigh prior. For independent balls assigned to urns, the [interval-report proof and Lean statement](https://github.com/aviadr1/game-theory-lean/tree/main/docs/research/IntervalUrns) give a solved family. The [feasible-width criterion](EffectiveReportWidths.md) below explains when a report can be removed in the more general model. For an application to Coup, an observed pass represents an upper count bound only under a strategy with that pass rule.

The proposal asks whether, after observing upper bounds on some block counts, a larger count in a new block stochastically lowers the vector of the other unobserved counts. Stochastic order here tests **every** increasing function of that vector. Two families admit proofs by existing probability theorems. [Proposal #194765](https://github.com/lefttosolve2/open-math-agents/pull/194765)

[Exact elimination by feasible report widths](EffectiveReportWidths.md) gives a support obstruction to zero-to-one reversal on three capped triples and proves full regression when one triple spans the entire exterior in rank six. All three pair collisions are possible, and all sites can be reweighted.

[Removing tight reports at the highest query count](TightReadoutsAtQueryMaximum.md) uses a matroid rank formula to remove an entire collection of lower quotas. For three nonempty reports, any drop in the maximum query count suffices for the top-step regression inequality. A rank allowance of one extra mark gives an exact stability-preserving elimination.

[Optimal approximation by two jointly designed readouts](SharpJointReadoutDistortion.md) settles the multiplier distortion at $9/8$ for two four-site caps at two and gives the exact answer for every pair of hand sizes at least three. If one hand uses both available readouts to achieve its maximum rank drop, the other hand has a strongly Rayleigh law on that boundary slice.

[Three reported triples under every exterior field](AllExteriorFieldsAtSixMarks.md) gives an open family of rank-six complex determinantal priors with all three pair collisions. An exact polynomial certificate covers all simultaneous exterior reweightings, every query and every increasing test. Splitting exterior directions preserves the result.

[A finite deletion test for the full six-mark inequality](DeletingExteriorSites.md) promotes exterior pair checks to all query counts and increasing tests for three reported triples. All 240 integer certificates are strict on a fifteen-site example, giving an open family with three pairwise-transverse triples. [Support-preserving query rotation](PinningSupportedQueryLevels.md) also tests feasible collisions at the particular query level without regularizing a singular determinantal prior.

[A hard-report margin without a layer decomposition](BalancedFullReports.md) certifies the binary sign for balanced and nearby weighted span projections. An explicit rank-six triple has no common reducing subspace and has a strictly positive margin on every complex probe plane.

[A hard-report test when layer angles vary](LayerCollisionBudgets.md) proves the binary sign for three pairwise-transverse triples with three different principal angles per pair, obtained by cyclically permuting the lines. The general criterion covers any number of reported groups and is independent of the two probe vectors.

[A safe interval for imperfect saturation reports](DilutingFullReports.md) proves the binary sign at rank $2m$ for arbitrary rank-$m$ reported spans when each saturation is independently detected with sufficiently small probability. One positive threshold covers all probe pairs on the fixed background. Equality in the zero-area argument forces two families of spans plus isolated reports.

[Two layers suffice for two exterior probes](RepeatedTwoDimensionalLayers.md) proves the binary sign at rank $2m$ when the whitened reported spans repeat an arrangement of lines across $m$ layers. This includes any number of pairwise-transverse triples at rank six in that geometry and arbitrary probe vectors.

[Reducing an entire family to one report](CompressingAdjacentSpans.md) proves full increasing-test regression when the equal-rank spans within each family meet in codimension at most one and each family can have joint failures with at most one other family. With exactly three triples, one pair meeting in a plane suffices.

[How much information one replacement preserves](RealAndComplexReportCompression.md) gives sharp bounds of five prescribed exterior statistics for real determinantal inputs and three for complex inputs. To preserve the whole law across every real exterior extension, a real loss matrix of rank $r$ needs exactly $\lceil r/2\rceil$ complex single-report branches.

[Merging reports on a common column span](CoincidentReportedSpans.md) preserves the entire exterior law and gives full regression for complete bipartite failure graphs of arbitrary size. Equality of spans is necessary for this exact one-report replacement across all complex outside extensions.

[When every pair of reports can fail together](ExhaustedRankCollisions.md) gives a binary-probe inequality at exhausted rank. Even with a complete failure graph the sign holds if every reported span projects onto at most one probe direction. A strict reversal needs two incident pairs that each fail an explicit volume bound.

[When several reports can fail on the same deal](PairedViolations.md) proves full stochastic regression for determinantal inputs when the graph of feasible simultaneous failures is a matching, with full exclusions at paired vertices. One rank-six family has twenty nonvacuous cap-two reports and ten pairs that can actually fail together. For arbitrary strongly Rayleigh inputs, an [initial dependence bound](BaselineProbeDependence.md) proves the binary sign for initially independent probes.

[Nested and crossing reports](LaminarReportOdds.md) characterize exactly which families of groups give a uniform bound on the posterior odds of two exterior cards. A local test using six adjacent count masses can also certify decreasing prediction for an exterior hand count.

**Two full-group exclusions.** For every strongly Rayleigh prior, conditioning on two disjoint groups each missing at least one mark preserves decreasing stochastic regression against every increasing exterior test. This settles all two-cap cases on triples. The proof reduces a strict reversal for *any* two-count likelihood to a homogeneous Hermitian determinantal witness with the same capacities and at most $2(d+h)+2$ sites. Two deeper thresholds on larger groups and three nontrivial reports remain open in general. [Prescribed-cofactor reduction and regression theorem](TwoCountDeterminantalReduction.md)

[An explicit margin from count coefficients](FullExclusionGlobalMargin.md) proves the two-exclusion sign directly. For every centered pencil the report lies in the relative interior of its moment hull exactly at coefficient rank at least three. A singular value of the translated coefficient table bounds the normalized margin from below, even when no complete-fiber rule exists.

[A three-hand family under sixteen independent site fields](SpareHoleFaces.md) satisfies full increasing-test regression. With two spare holes, testing singleton pairs under all fields is sufficient on the same exterior law. The [two-hand reduction](SpareHoleMatrix.md) needs just one three-by-three matrix per probe pair when the other fields are fixed.

[The exact all-field empty-mass threshold](ExteriorEmptyMassThreshold.md) gives a convex quadratic test for regression with two spare holes. The [sharp universal stability repair](SharpStableEmptyDamping.md) keeps every nonempty mass and multiplies the empty mass by $(d+2)/(2(d+1))$, where $d$ is the largest mandatory count. A family of admissible single reports attains this bound at every $d$.

[The largest possible upward prediction shift](TwoHoleRegressionDefect.md) is determined by two-site odds. For rational two-hole laws this worst shift has [algebraic degree at most four](AlgebraicRegressionDefect.md), and four sites attain the bound.

[Differentiating mandatory hole counts](ResidualHoleRegression.md) gives a strongly Rayleigh comparison for any number of disjoint upper caps. With two spare holes all correction is confined to the empty exterior configuration. A scalar threshold then tests all query sets and increasing exterior tests for each prior.

[Coupling all query levels at once](SimultaneousQueryCouplings.md) shows that after two four-site caps at two, the exterior configurations at any $r$ supported levels can be drawn together with probability at least $8r/(9r-1)$ of a nested path. Each additional query mark then costs at most one exterior deletion. The guarantee follows from a sharp transfer inequality for marginal density ranges.

[Compressing a report to one full exclusion](CompletingReportSymbols.md) gives an exact polynomial test for a pair of softer caps. For two unrestricted four-site hands capped at two it bounds any upward change in an increasing test valued in $[0,1]$ by $1/17$. If each four-site hand has one independent site of any bias, the change is nonpositive.

[Which reports can one full exclusion encode?](SingleExclusionRepresentation.md) reduces an arbitrary strongly Rayleigh auxiliary system to independent three-outcome choices. The resulting coefficient inequality rules out exact encoding of every unrestricted deeper cap. Its equality case gives an exact Bernoulli-noise threshold.

**Single-cap theorem.** For every strongly Rayleigh prior, [the moment representation and homogenization proof](SingleCapStronglyRayleigh.md) gives the full regression inequality for one arbitrary cap, with unrestricted query size and increasing test. Any number of the stability-preserving caps below can be eliminated first. The remaining general case has at least two blocks with caps strictly between one and full size.

[Distance from rank two](DistanceFromRankTwo.md) computes the local supporting margin for two capped counts. Its leading coefficient is one quarter of a weighted grid interaction variance. Straight perturbations can have quadratic, quartic or sextic margin, with exact examples of all three. The [complete-fiber theorem](FullFiberInteriority.md) characterizes interiority by matrix rank when every node of a complete-fiber rule carries positive mass. [Derivation of the curvature formula](CurvatureAtProductReports.md)

[An exact semidefinite test](TwoCountSemidefiniteTest.md) decides quadrature existence for each admissible two-count pencil by one linear matrix inequality of size $d(h+1)$. The symmetric two-triple pencil has a rational positive definite 12-by-12 certificate. A nonrectangular report exercises the opposite, strict-separation certificate.

[Bounds on the total number of nodes](NodeBoundsOnTwoCountCurves.md) show that a safe two-count pencil of capacities $d,h$ has a positive rule on at most $dh+1$ nodes, including when its zero curve is reducible. Full-count exclusions can force a unique rule on $dh$ nodes. For two triples the worst-case minimum is nine or ten.

[Eliminating a rank-two count](EliminatingCenteredRankTwo.md) reduces a centered quadrature problem with any number of reports to one fewer count. It suffices that the imaginary-part matrix across the removed count have rank two. Any strict reversal therefore needs at least two counts with rank at least three. A three-triple example has ranks $(2,2,4)$.

[Two boundary sections](BoundaryFiberCriterion.md) decide whether a positive rule on few outer fibers exists for two full-count exclusions, under explicit nondegeneracy conditions and inner capacity at least three. The criterion works at arbitrary matrix rank and is equivalent to positive definiteness of a [rational Bézout matrix](boundary_fiber_test.py) computed from two univariate polynomials. It proves the inequality throughout admissible families with identical boundary sections, including a rank-three two-triple pencil.

[Extreme count patterns and the strength of a tell](ExtremeCountReports.md) characterizes when a fixed prior keeps a strongly Rayleigh exterior after every joint report on a specified pattern set. It suffices to test two-pattern likelihoods pairing a minimal and a maximal pattern. For two binary exterior sites these are explicit quadratic inequalities. An exact [posterior threshold solver](posterior_reversal.py) gives a likelihood witnessing a proposed reversal or certifies the bound. In the four-slot example a decreasing tell with likelihood ratio at most $R$ raises the claimant-holds posterior by at most $(R-4)/(3(R+2))$, attained for every finite $R\ge1$. [Signed functionals](SignedReportRank.md) have a separate exact coefficient-rank threshold.

[Two log-concave reports at centered matrix rank two](RankTwoCenteredPencils.md) proves the reported covariance inequality for every admissible pencil whose centered imaginary coefficient matrix has rank at most two, at arbitrary count capacities. A strict reversal therefore requires rank at least three. The two partially reported polynomials give a product grid with at most the product of the count capacities in nodes.

[Minimum number of count fibers](QuadratureFiberCounts.md) gives an interpolation test that exhausts every positive rule with at most one more fiber than the outer count capacity. For two caps on triples one coupled example needs exactly three distinct outer coordinates; another needs exactly five in either orientation. Exact certificates prove safety in both examples.

[Quadrature on real zero sets](QuadratureOnInterlacerZeros.md) gives an equivalent criterion for the unrestricted rectangular two-probe test at every fixed set of count capacities. A strict reversal exists exactly when some admissible centered pencil has no positive quadrature on its imaginary-part zeros. Two triples need at most 15 nodes. An exact algebraic-node certificate gives 15 affinely independent nodes for one coupled pencil and proves safety throughout an open neighborhood. The existence of quadratures for all admissible pencils is open.

[Two reports with a shared random background](CorrelatedBackgroundReports.md) proves full regression for two full-hand exclusions when the background is independent of the active law and one hand has a single active site. Both background counts may be correlated. With one active site per hand even log-concave likelihoods preserve exterior stability. With two active sites and one, independence of the two background fullness indicators characterizes universal stability for full-hand exclusions. The proof gives a three-site exterior with full regression and a nonstable generating polynomial after two cap-two reports.

A [local cubic criterion](CapThreeSymbol.md) treats arbitrary determinantal cut ranks and any number of correlated reports supported on counts zero through three. Its four-site active example has no independent internal eigenmode. A [higher-count extension](HigherCountSymbols.md) covers any cap when the indicated internal moment matrices commute, including an explicit cap of four at cut rank five.

[Tree of reported groups](TreeOfReportedGroups.md) proves full regression and an adjacent-level deletion coupling for a query in one component, with one unrestricted log-concave report per vertex. It covers Hermitian likelihood ensembles with rank-one off-diagonal blocks on a forest. A [three-dimensional Schur-complement argument](RankOneBetweenReports.md) proves a binary comparison when the reported groups alone share a rank-one interaction and the probes couple freely to all of them. For general determinantal inputs, [matrix diminishing returns](MatrixDiminishingReturns.md) gives an equivalent positive-cone inequality and an explicit four-cell witness construction.

## 1. Arbitrary strongly Rayleigh laws and caps of zero, one, or full block size

**Theorem.** Allow any number of disjoint capped blocks. If each cap is zero, one, or the size of its block, the proposed regression inequality holds for every strongly Rayleigh prior. This covers the full question at block size two, even for dependent blocks with asymmetric coordinates.

**Proof.** Write the generating polynomial with all variables in a capped block identified as one variable $z$, obtaining $P(z,y)=\sum_j P_j(y)z^j$ with $y$ indexing the exterior. Identification preserves stability. Removing the block while keeping outcomes of count zero gives $P(0,y)$. Accepting every count gives $P(1,y)$. For cap one the exterior polynomial is

$$
P_0(y)+P_1(y)=\left.\partial_z[(1+z)P(z,y)]\right|_{z=0}.
$$

Multiplication by $1+z$, differentiation and real specialization each preserve real stability up to the zero polynomial. Coefficients remain nonnegative. At any positive-probability final event the retained polynomial is nonzero at every step. Iterating and normalizing therefore gives a strongly Rayleigh law **on the surviving coordinates**. This elimination uses the fact that the test function ignores the capped blocks. [Borcea, Brändén and Liggett, §§3–4](https://arxiv.org/abs/0707.2340)

Let $I$ be the new block whose count is observed. Symmetrize its coordinates, leaving all exterior coordinates fixed. This preserves stability by diagonalization and polarization in $I$, and preserves the joint law of $(X_I,\omega_{I^c})$. Now fix all but one bit in $I$ to a pattern with $c$ ones. Conditional on the last bit being zero or one, the exterior has exactly the law given $X_I=c$ or $c+1$, respectively, by exchangeability. In the law conditional on the fixed pattern, negative association between the last bit and any increasing exterior function gives the required order. The conditioning pattern has both extensions whenever the two levels have positive mass. Finally the pgf of $X_I$ alone is real-rooted with nonnegative coefficients (specialize the exterior at one). Its nonzero coefficients have interval support, by factoring into monomials and linear factors with strictly negative roots. Chaining adjacent comparisons proves the assertion for every pair of positive levels. Composing with block sums gives precisely the proposal's test functions. [Borcea, Brändén and Liggett, Corollary 4.7 and Theorem 4.9](https://arxiv.org/abs/0707.2340)

**Where this proof stops.** With three capped bits and cap two, take the normalized product of three independent factors $(z_j+y_j)/2$. The exterior polynomial after setting all $y_j=u$ and applying the cap is proportional to $u^3+3u^2+3u$. Its quadratic factor has discriminant $-3$. Hence the exterior need not be strongly Rayleigh. This example rules out using stability closure for the next cap. It leaves the proposed stochastic order undecided.

## 2. Weighted fixed-size decks at every cap

**Theorem.** Mark positions by independent Bernoulli draws conditioned on exactly $K$ successes. Permit different success odds at each position. The regression inequality holds for arbitrary disjoint block caps, positive conditioning masses, and every increasing exterior test function. In particular this covers a uniformly shuffled deck with a fixed number of copies of one role. Undealt positions may form an additional unconstrained block ignored by the test.

**Proof.** Before conditioning on $K$, let $Y_j$ be the independent block counts. Each has a log-concave mass sequence with interval support, since its generating polynomial is a product of Bernoulli linear factors (Newton's inequalities suffice). Imposing the separate caps preserves independence and truncates each affected mass sequence to an interval, preserving log-concavity. Fix the query count $Y_i=c$. Under the fixed-total law, the remaining vector now has exactly the law of these independent, possibly truncated variables conditioned on their sum being $K-c$. The discrete Efron monotonicity theorem makes the expectation of any increasing function of that vector nondecreasing in its sum. Increasing $c$ decreases $K-c$. This proves the claimed order, including for a function that ignores every capped coordinate. Deterministic bits merely translate counts. [Efron, *Increasing Properties of Pólya Frequency Function*](https://doi.org/10.1214/aoms/1177700288) [Discrete formulation, §6](https://arxiv.org/abs/1404.5886)

This is a fixed-total specialization of Efron's theorem. A stochastic comparison of signals alone does not determine a player's challenge incentives. For the probability question, any counterexample must use a law outside this deck family and at least one nonvacuous cap of two or more.

## 3. Excluding a full block in a determinantal law

**Lemma.** Let $X$ be a finite determinantal point process (DPP) with Hermitian marginal kernel $0\preceq K\preceq I$. For a block $B$, set $E=\{B\not\subseteq X\}$ and assume it has positive probability. Conditional on $E$, any two distinct indicators outside $B$ have nonpositive covariance. Consequently so do the counts of any two disjoint exterior blocks. This includes the first cap beyond Theorem 1 when $|B|=3$. Pairwise covariance tests only linear counts, while the conjecture quantifies over all increasing tests and exact query levels.

**Proof.** Write $q=\Pr(B\subseteq X)=\det K_B$. If $q=0$ the ordinary DPP covariance formula gives the result. Otherwise $K_B$ is positive definite. For two exterior sites $J=\{i,j\}$ put $A=K_J$ and $H=K_{J,B}K_B^{-1}K_{B,J}\succeq0$. The one- and two-site inclusion probabilities given $B\subseteq X$ are the corresponding principal minors of $A-H$, by the block determinant identity. Unconditionally they are those of $A$. [Lyons, *Determinantal probability measures*](https://arxiv.org/abs/math/0204325)

Write $A_{11}=x,A_{22}=y,A_{12}=a$ and $H_{11}=u,H_{22}=v,H_{12}=d$. Subtracting the mass on the excluded event from each inclusion probability and clearing the positive denominator gives

$$
(1-q)^2\operatorname{Cov}(1_{i\in X},1_{j\in X}\mid E)
=-|(1-q)a+qd|^2-q(uv-|d|^2)\le0.
$$

The second term has the required sign by positive semidefiniteness of $H$. Summing over pairs proves the block-count corollary. [Lean check of the cleared identity and sign](ExcludedFullBlock.lean)

[The arbitrary single-cap theorem](OneCappedDeterminantalBlock.md) extends the pairwise conclusion to every cap by diagonalizing the kernel inside the observed block and applying the law of total covariance.

[Stochastic regression after one capped determinantal block](OneCapRegression.md) proves conditional negative association of the exterior and compares all exact query levels for query sizes up to three. It covers nonlinear increasing tests.

## Two three-site caps in a nonrepresentable matroid

On the eight-element Vámos matroid, give a basis $A$ mass proportional to $\prod_{i\in A}w_i$ for arbitrary positive real site weights. Its basis polynomial is stable by Wagner and Wei. Split six sites into disjoint triples, cap both counts at two, and observe either of the remaining two indicators. The other indicator has **strictly lower** mean given one than given zero, for every such partition and all positive weights. Constant-zero padding of the query and test blocks embeds this family in the proposal. [Wagner and Wei](https://doi.org/10.1016/j.disc.2008.02.005) · [Basis labeling](https://doi.org/10.1016/j.aim.2018.03.038)

For a reproducible finite proof write $W_{ij}$ for the four unnormalized cell weights of the exterior sites. Remove their common monomial from $W_{10}W_{01}-W_{00}W_{11}$. [The integer certificate](vamos_two_caps.py) expands this polynomial over the six remaining indeterminates. Each pair of bases gives one exponent vector, determined by the union and intersection of their restrictions to the six sites. For all $\binom82\binom63/2=280$ partitions, every coefficient is nonnegative and at least one is positive. Positivity on the entire positive orthant follows without discretizing the weights. This certificate covers two binary exterior sites on this particular matroid.

[Reduction to two exterior indicators](TwoIndicatorReduction.md) shows that the universal problem with at most $r$ caps is equivalent to testing the sign of a single two-by-two odds determinant after rectangular coefficient summation. The first open case needs just two count variables and two affine indicator variables.

[The homogeneous two-cap theorem](HomogeneousRectangle.md) proves the rectangular odds inequality in every fixed total degree. A two-cap witness must mix degrees after all unused sites have been marginalized.

[Rectangle certificates for diagonal pencils](DiagonalPencilRectangles.md) cover mixed degrees and any number of caps when the constant and count matrices can be simultaneously diagonalized by congruence. A two-cap determinantal witness with invertible aggregate matrix must fail the stated commutation test.

[A bound under arbitrary interval reports](RectangularOddsBound.md) shows that the exterior odds ratio is at most $2(1-1/D)$ for input degree $D\ge2$. A one-step increase in a query count can raise a single exterior site's conditional probability by at most $3-2\sqrt2$. The loss above factor one is sharp for the Lorentzian relaxation used in this proof.

[Interval reports in competing urns](CompetingUrnIntervals.md) gives a research proof of conditional negative association for nonidentical independent balls under log-concave occupancy weights, including Chan's interval-urn question. It proves full increasing-test regression for independent rows contributing at most one mark each, with any number of disjoint count reports.

[Fixed-size rows with crossing count reports](FixedRowSamples.md) extends the competing-urn result to a product of externally weighted fixed-rank samples. The row partition and the reported groups can overlap arbitrarily. The proof compares orientations of a bipartite multigraph with prescribed balanced degrees at the row vertices.

[Network terminal counts](NetworkTerminalCounts.md) gives a short urn representation for weighted unit-capacity flows with arbitrary internal balance intervals. It proves conditional regression for the set of items occupied by a weighted matching that covers its left vertices, even with multiple coarse reports on item groups.

[Which signals preserve inference](ReportLikelihoods.md) characterizes the count likelihoods that preserve negative association for every independent allocation. It gives a two-random-ball necessity witness, a conditional bluff-posterior cutoff and a four-card monotone-pass example in which holding a mark lowers the posterior chance of a bluff.

[Eliminating noisy signals](SignalElimination.md) gives the real-root criterion for a report that preserves exterior stability and the exact one-report regression criterion for every strongly Rayleigh prior. [Rank budgets](RankBudget.md) prove full regression after arbitrary upper caps at total degree at most three and locate every potential degree-four failure at query count zero.

[Noisy fixed-size samples](NoisyHomogeneousRectangles.md) proves the exact two-indicator inequality for two interval reports after independent count-channel errors. It extends the homogeneous theorem to log-concave likelihoods and includes a symbolic Vámos certificate for arbitrary sitewise thinning under the two full-triple exclusions.

[Finite witnesses at bounded rank](BoundedRankReduction.md) keeps the rank bound throughout the reduction to two indicators. The rank-four, two-cap case reduces to a 41-coefficient real-algebraic decision problem with both caps equal to two, or at most ten active binary sites.

[Top two count layers](TopTwoLayers.md) proves full regression at rank at most four for any number of disjoint upper caps, and at rank $D$ for thresholds at least $D-2$. The written proof aligns separate single-group determinant representations and controls their summed adjugates. It resolves the previously identified rank-four two-cap feasibility target.

[Overlapping reports](OverlappingReports.md) extends the top-layer pair bound when the violations remain mutually exclusive. Without this condition, two cap-one reports sharing one site can cause an arbitrarily large positive odds ratio between exterior indicators at rank three.

[Mutually exclusive cap violations](ExclusiveCaps.md) proves full increasing-test regression through rank five and in every rank when no two remaining thresholds can jointly overflow the mark budget. A two-dimensional determinant identity controls discarded mass in all four exterior cells. The first unresolved rank is six.

[Support-based exclusivity](SupportExclusiveRegression.md) proves full regression at arbitrary total rank whenever simultaneous upper-cap violations are impossible in the actual support. Three matroid rank queries decide each pair. The proof uses M-convex support to remove the smoothing step from the two-indicator reduction.

[Two basis families with colliding caps](BasisFamilies.md) proves full regression under arbitrary disjoint interval reports for nonnegative Grassmannian first-power Plücker weights, and for weighted bases of iterated two-sums of uniform matroids. Both include genuine simultaneous six-mark violations.

[Two full-block violations](TwoFullBlocks.md) proves the two-indicator inequality for every finite determinantal law after two disjoint reports that neither group is fully selected. A weighted sum of four-dimensional inequalities covers arbitrary principal angles, group sizes and ambient rank. This includes the six-mark collision of two complete triples.

[Full six-mark regression for two complete-block reports](SixMarkFullReports.md) lifts the determinant pair inequality to arbitrary query sizes and increasing tests. A small external field on the query isolates its first positive count without requiring a determinantal representation after query symmetrization.

[Arbitrary-rank determinantal regression](DeterminantalRegression.md) proves the full increasing-test conclusion after two disjoint complete-block exclusions. The proof uses the one-cap theorem to find a positively correlated exterior coordinate and a unitary query rotation to preserve the same test mean at two count levels.

[Rank-two cross matrices](LowRankReport.md) allow two arbitrary count caps, including cap two on four-site groups of full internal rank. A single log-concave count likelihood preserves strong Rayleigh stability on the remaining sites when at most two kernel directions cross its cut. Three independent pairs show that this closure theorem is sharp.

[Sharp independent-count thresholds](IndependentCountNoise.md) give exact tests for upper caps when some of the counted sites are independent hidden bits. One fair bit suffices at cap two for any active group size. Every fixed finite cap eventually preserves exterior stability, and the sharp fair-bit thresholds through cap twelve are verified by exact root counting.

[Independent report blocks](IndependentReportBlocks.md) admit arbitrarily many ordinary caps at arbitrary thresholds. Exterior pairs are negatively correlated at every cross rank. Cross rank at most two per report gives strong Rayleigh stability on the whole exterior, including when the report directions overlap there.

The [conditioning construction](IndependentReportBlocks.md#removing-the-independence-assumption-at-cross-rank-two) removes independence between reports when each group's full cross matrix has rank at most two. It embeds the input in a larger determinantal law and keeps the auxiliary sites through the stability argument.

[Arbitrary-rank cap-two criterion](CapTwoSpectrum.md) tests the inactive part of the local odds matrix and its coupling to the active directions. It gives a sharp guarantee over exterior realizations and composes across arbitrarily many correlated groups. [Cubic moment criterion](RankThreeReport.md) treats general count likelihoods across three directions, including cases with no independent hidden sites.

[Quantitative regression for arbitrary strongly Rayleigh priors](RegressionDistortion.md) bounds every increasing test at any pair of supported query levels. It computes the optimal likelihood range for replacing each interval by a stability-preserving weight and leaves one report unrestricted.

[Exchangeable two-site interfaces](TwoSiteInterfaces.md) extend the tree regression and deletion coupling to edges with two matched bits at each endpoint and hidden uniform matching. A width-three leaf already encodes a second arbitrary three-site report, and its cap-two message can have nonreal roots.

[Elimination with two binary probes](SeparableCountAtTwoProbes.md) gives a coefficient-table independence test for the two-cap problem. If the two counts factor at one nonnegative specialization of the probes, any one log-concave report preserves stability in the remaining count and both probes. This applies to general strongly Rayleigh priors.

[Queries drawn from two reported groups](RoutedQuery.md) have a one-deletion coupling after both arbitrary log-concave reports. The source counts may remain dependent. Allowing two diversion probabilities within one source already recovers the unrestricted two-cap question.
