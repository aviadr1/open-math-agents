# Conditional negative association for interval reports in competing urns

**Theorem (research proof for review).** Throw $m$ independent labeled balls into $n$ urns. The distribution of each ball on the urns is arbitrary and can have zeros. Write $B_j$ for the occupancies. Tilt the assignment law by a factor $\prod_j w_j(B_j)$, where each $w_j$ is a nonnegative log-concave sequence on $0,\ldots,m$ with interval support. Assume positive total mass. Under this law:

1. Increasing functions of disjoint sets of occupancy coordinates have nonpositive covariance, also after further interval restrictions on any coordinates.
2. Given any such restrictions, the conditional expectation of an increasing function of the other urns decreases as the exact count in a query urn increases through supported levels.

In particular, independently bin each urn's count into consecutive intervals (the cutpoints may differ by urn). The resulting vector of bin indices is conditionally negatively associated: fixing any subset of the indices leaves increasing functions of disjoint remaining sets negatively correlated. This gives an affirmative argument for Kahn–Neiman's interval-urn question as stated by Chan, Question 7.1. It also covers threshold reports. [Kahn and Neiman, §5](https://arxiv.org/abs/1001.0610) · [Chan, §7.1](https://arxiv.org/abs/2509.06273)

## Comparing two distinct urns

For the tilted law let $p_{ij}$ be the unnormalized mass with counts $i,j$ in two chosen urns. We first prove
$$p_{ij}p_{i'j'}\le p_{ij'}p_{i'j}\qquad(i<i',\ j<j').$$
The tilt factors at these two urns give the same multiplier on both sides, so omit them. Expand each product over pairs of assignments. Group the pairs by the unordered pair of destination urns for **each labeled ball**. Within such a group the product of the original ball weights is constant. A ball with distinct destinations gives a labeled edge joining them. Orient its edge away from the destination in the first assignment and toward that in the second. Balls with the same destination in both assignments are fixed and can be removed, contributing $h_v$ fixed balls to each copy at urn $v$. If $d_v$ is the remaining edge degree and $k$ is the outdegree at $v$, the pair of counts there is $(h_v+k,h_v+d_v-k)$.

At any other urn $v$, the two tilt factors multiply to
$$g_v(k)=w_v(h_v+k)w_v(h_v+d_v-k).$$
This sequence is symmetric, log-concave, and nondecreasing up to the middle. Hence it is a nonnegative combination of indicators $\mathbf1_{\ell\le k\le d_v-\ell}$: the coefficients are its successive increments from the endpoint up to the middle. Expand the product of these combinations. Each term requires both in- and outdegree at $v$ to be at least $\ell_v$.

It remains to compare two orientation counts. Write $N(a,b)$ for the number of orientations with outdegree at least $a$ and indegree at least $b$ coordinatewise. Kahn and Neiman's Lemma 8 states that $N(a,b)\le N(r,s)$ if $a\ge r,s$ and $a+b\ge r+s$. On the left place the two larger counts $i',j'$ in the first assignment, subtracting the fixed $h_v$ from the required counts. Use these as outdegree lower bounds and the two smaller counts as indegree lower bounds. Their sums exhaust the degrees, so these bounds enforce equality. On the right swap the bounds at just the second tested urn. At either tested vertex the old outdegree bound is the larger bound, and the total is unchanged. At every other vertex the bounds on both sides are $(\ell_v,\ell_v)$. Thus Lemma 8 gives the comparison graph by graph. Groups whose pooled counts fail the required totals or whose smaller tested count is below $h_v$ contribute zero on both sides. Summing proves the displayed inequality, including boundary zeros. [Orientation lemma](https://arxiv.org/pdf/1001.0610)

By taking two independent copies and grouping by the unordered pair of counts at each of these urns, the count covariance is a sum of the above signed two-by-two determinants, multiplied by $(i'-i)(j'-j)$ and divided by the squared total mass. In particular it is nonpositive.

## Ultra-log-concavity at one urn

The ordinary count polynomial before tilting is the product of the balls' nonnegative linear forms, hence homogeneous stable of degree $m$ and Lorentzian. Multiplying its coefficient of each monomial by $w_j(\alpha_j)$ at one coordinate preserves the Lorentzian property. Here is the verification.

First take $w>0$. The support is unchanged. In a quadratic derivative $\partial^\beta$ of order $m-2$, set $t=\beta_j$. Relative to the Hessian before tilting, entries with neither index $j$, exactly one index $j$, and both indices $j$ are multiplied by $w(t),w(t+1),w(t+2)$ respectively. Multiply the old Hessian by $w(t)$ and apply diagonal congruence with factor $w(t+1)/w(t)$ at $j$ and one elsewhere. The new Hessian differs from this matrix only by **subtracting** a nonnegative diagonal entry, since $w(t+2)w(t)\le w(t+1)^2$ and the old diagonal is nonnegative. It still has at most one positive eigenvalue. The support and quadratic-derivative criterion for Lorentzian polynomials now applies. For interval support, extend the positive sequence at its two ends by geometric tails with adjacent ratios $M$ on the left and $1/M$ on the right, and send $M$ to infinity. For all sufficiently large $M$ this is positive log-concave, including singleton supports. Use closure. Degrees zero and one are immediate. [Brändén and Huh, Lorentzian characterization and closure](https://annals.math.princeton.edu/2020/192-3/p04)

Apply this operation for every tilt. Identifying all variables except one with a single variable is a nonnegative linear substitution. The resulting homogeneous bivariate polynomial is Lorentzian, so its coefficients $p_s$ for the distinguished count satisfy that $q_s=p_s/\binom ms$ is log-concave with interval support (the bivariate characterization). This part uses the fixed total number of balls.

## An exchangeable binary representation

In each urn introduce $m$ slots. Conditional on the counts choose uniformly a $B_j$-element subset of its slots, independently over urns. A filled slot has indicator one. The total number of filled slots is always $m$. We check pairwise negative correlation after **every feasible conditioning on individual slots**.

Suppose a pattern fixes $a_j$ ones and $d_j$ zeros in urn $j$. For an urn of size $s$ the likelihood of this pattern is
$$\frac{(s)_{a_j}(m-s)_{d_j}}{(m)_{a_j+d_j}},$$
with falling factorials. It is log-concave with interval support, being a product of nonnegative falling-factorial sequences on their feasible intervals. Thus the conditional occupancy law has another tilt of the allowed form. Given the counts, the remaining subsets are still uniform independently across urns.

*For slots in distinct urns*, the conditional means given the counts are $(B_j-a_j)/(m-a_j-d_j)$ in their respective urns. Their covariance is the count covariance times positive constants, by conditional independence. The orientation argument applied with all pattern likelihoods included gives the sign.

*For two free slots in the same urn*, first condition only on the patterns in **other** urns. The one-urn argument gives a log-concave $q_s$ with interval support, including the original tilt on the distinguished urn. Each complete pattern of $s$ ones in that urn has mass $q_s$ up to a common factor. Now fix its own prescribed $a$ ones and $d$ zeros, leaving $M=m-a-d$ free slots. Given a chosen free slot is $b\in\{0,1\}$, the remaining number $k$ of ones has masses proportional to $\binom{M-1}{k}q_{a+b+k}$. Log-concavity gives $q_{a+k}q_{a+1+l}\le q_{a+1+k}q_{a+l}$ for $k<l$, including endpoints. Multiplying by the two binomial factors and summing against $l-k$ shows the mean of $k$ given one is at most that given zero. By symmetry this compares the inclusion probability of any second free slot. Deterministic first slots have covariance zero.

The family of all feasible slot conditionings is homogeneous on its remaining bits, closed under conditioning, and pairwise negatively correlated. The homogeneous Feder–Mihail theorem now yields conditional negative association of the slot law. Occupancies are increasing sums on disjoint slot blocks, giving assertion 1. Further interval reports just multiply the original weights by interval indicators. Increasing functions of bin indices lift to increasing functions of counts, and fixing a bin index restricts its count to its interval. [Borcea, Brändén and Liggett, Theorem 4.8](https://arxiv.org/pdf/0707.2340)

For assertion 2, exchangeability within the query urn identifies the exterior law given a supported count with the exterior law given any specified slot pattern of that size. Choose nested patterns at the two counts and condition on their common slots. The larger pattern additionally fixes all differing slots to one, an increasing event disjoint from the exterior test. Negative association bounds the conditional test mean from above by its mean before that event. Fixing those slots all zero is decreasing and gives the reverse bound. Both nested patterns have positive probability. This proves the claimed regression.

## Relation to the strongly Rayleigh proposal

If each independent row contributes at most one marked site, give each row a ball. Its possible marked sites are destinations; its unmarked outcome goes into a slack urn. For any partition into reported blocks, one query, and exterior singleton sites, coalesce destinations in each reported block or query. The resulting urn choice can have a different distribution for each ball. Each exterior singleton occupancy is its original indicator. Assertion 2 proves the proposal for this class with arbitrarily many disjoint reports, arbitrary query sizes and all increasing exterior tests. This argument uses a product of ball assignment weights in the orientation comparison. An arbitrary strongly Rayleigh polynomial need not have that representation.
