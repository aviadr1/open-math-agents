# Which configurations can cause a reversal after further upper-cap reports?

Let a reference law have one coupled path through supported query counts on which the configurations outside the query are nested and the number of deletions between levels never exceeds the query increment. Keep the **remaining report coordinates** as well as the physical exterior $X$ on this path. One can always start from a strongly Rayleigh prior: symmetrize the query, homogenize and couple by negative association and fixed total size. One can also start after a known safe report. For example, after one arbitrary upper cap, the [one-cap proof](SingleCapStronglyRayleigh.md) gives conditional negative association on its homogeneous augmentation. Keeping the further report sites and projecting away the auxiliary sites gives the required reference path. Two prior full exclusions work by the [same argument](SimultaneousQueryCouplings.md#constructing-the-reference-path).

Now impose **any number** of additional disjoint upper caps, disjoint from $X$ and the query. Write $E_i$ for their joint success at the $i$th chosen level and $s_i$ for its marginal reference probability. On every reference path $E_1\subseteq\cdots\subseteq E_r$ because a deletion can only decrease each reported count. Assume $s_1>0$. The sublaw $P(\cdot\cap E_1)/s_r$ has mass $s_1/s_r$ and is dominated at each coordinate by the target law conditioned on $E_i$. Fill the residual marginals arbitrarily. This proves a simultaneous bounded-deletion success probability of at least $s_1/s_r$. The ratio uses only query-conditioned report probabilities at the two endpoints. It can be combined by taking a maximum with the [density-range bound](SimultaneousQueryCouplings.md). In particular equal endpoint probabilities imply an exact coupling for every intermediate supported level.

## An adjacent-level certificate from the boundary of the report

At two successive *integer* query levels write $a,b$ for their success probabilities. Let $\mu_0,\mu_1$ be the laws of the physical exterior after all reports. For a set $A$ of upper-level physical configurations, let $N(A)$ contain the lower configurations obtainable by adding at most one mark to an element of $A$, including no change. Compute from the two individual **reference** marginals the following unnormalized masses for each exterior configuration $x$:

* $L(x)$ is the lower-level probability of $X=x$ with exactly one additional cap exceeded by exactly one and all the other additional caps satisfied.
* $U(x)$ is the upper-level probability of $X=x$ with all the additional caps satisfied and at least one of them attained at equality.

Put $M(x)=\min(L(x),U(x))$. Then
$$0\le b-a\le\sum_x M(x),\qquad
 b\mu_1(A)-a\mu_0(N(A))\le\min\!\left(b-a,\sum_{x\in A}M(x)\right).$$
Indeed, a path entering the report between the two levels must use its single available deletion in the uniquely failing group. Its physical configuration is identical at both endpoints. Its upper exterior submass $h(x)$ thus has total $b-a$ and is bounded pointwise by $M(x)$. Paths already passing at the lower level finish in $A$ only if they started in $N(A)$. Summing these two sources proves the inequalities.

The minimum failure probability over all couplings of the two target marginals is the maximum Hall deficiency $\max_A[\mu_1(A)-\mu_0(N(A))]$, by finite max-flow/min-cut. Consequently it is at most
$$ \frac1b\max_A\left[\min\!\left(b-a,\sum_{x\in A}M(x)\right)-(b-a)\mu_0(N(A))\right]. $$
The empty set ensures a nonnegative maximum. This gives a sufficient test for exact coupling using only boundary masses and the lower accepted exterior law. A strict reversal for an increasing event requires some upper configurations with entry mass above the lower neighborhood's share of the total entries. Bounding the entry mass alone does not generally imply its correct allocation across configurations.

There is also a simultaneous guarantee using these local bounds. Give adjacent pairs any couplings attaining their individual maximum success probabilities and concatenate their transition kernels, which agree on the shared marginal at each level. The probability of any failed edge is at most the sum of the individual upper bounds. Neither independence of the errors nor a single reference flow shared by the edge estimates is required.

## Exact example

Take the direct sum of two uniform Vámos basis laws on sites $0,\ldots,7$ and $8,\ldots,15$, with the second copy ordered like the first. Report caps at two on $\{0,2,8,11\}$ and $\{1,4,9,13\}$. Query $\{3,5\}$ and observe the four unreported sites $\{6,10,12,14\}$. Give sites outside the two reported hands external field 40 and all others field one. Positive fields and independent products preserve the strongly Rayleigh property. [Wagner and Wei](https://doi.org/10.1016/j.disc.2008.02.005)

The endpoint ratio across the three query levels is $955592000/1021926973$ before either cap, and $74705923464499/77148476909525$ if the first cap is incorporated into the reference. The latter is above $0.968$. With this same reference, summing the boundary estimates improves the guaranteed probability of a simultaneous chain to above $0.9987$. The exact adjacent transportation problems in fact both saturate, giving probability one on this instance. The [integer checker](check_query_level_paths.py) enumerates all $65^2$ basis pairs, checks all $65{,}536$ event cuts on each edge and verifies both exact deletion flows. General unrestricted priors with these two caps still require a proof or a counterexample.
