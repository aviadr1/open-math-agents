# A cap of three with independent observations: exact hand-size boundaries

Consider the [full-exclusion compression test](CompletingReportSymbols.md) for a count report supported on $0,1,2,3$ with $w_0>0$. Let $h\ge4$ be the number of active sites. The test asks whether four nonnegative fields have elementary symmetric sums $s=\binom h1 w_1/w_0$, $e=\binom h2 w_2/w_0$, $f=\binom h3 w_3/w_0$. Here is a finite radical test for arbitrary such weights, together with the sharp hand-size boundaries it gives for fair independent sites.

| Independent fair sites also counted by the cap | Active sizes $h\ge4$ passing compression |
|---|---|
| 0 | 4 |
| 1 | None |
| 2 | 4 |
| 3 | 4 through 13 |
| 4 or more | All |

In particular two hands, each with **thirteen arbitrarily dependent active sites and three independent fair sites**, have decreasing exterior stochastic regression after both report counts at most three. The six fair sites are independent of each other and of the active law. Any number of the active sites can be shared sources of information about the exterior through the strongly Rayleigh prior; the hands themselves are disjoint. The failure at fourteen is for the polynomial compression. It does not give a counterexample to regression. The nonmonotone first rows also concern this specific representation.

## Three moments on the nonnegative simplex

Set $u=s^2-2e$ and $v=(6f-s^3+3su)/2$, the proposed sums of squares and cubes. Among four nonnegative numbers of sum $s$ and sum of squares $u$, the set of possible cube sums is a closed interval whenever nonempty. Its endpoints are the smallest and largest entries in the following list.

* Include $s^3$ if $u=s^2$.
* For support sizes $r=2,3,4$ and $1\le k<r$, let $d=ru-s^2$. If $d\ge0$ and $kd\le(r-k)s^2$, put $\delta=\sqrt{d/[k(r-k)]}$. Include
$$ \frac{s^3+3sd+(r-2k)d\delta}{r^2}. $$

Accept exactly when the list is nonempty and brackets $v$ (with $s,e,f\ge0$). This also tests all active sizes at once by substituting $s=w_1/w_0$, $e=w_2/(2w_0)$ and $f=w_3/(6w_0)$ in the [all-sizes criterion](CompletingReportSymbols.md).

**Proof of the extrema.** The feasible set is compact. At either extreme restrict to its positive support. If the positive entries are not all equal, the gradients of their sum and sum of squares are independent. Lagrange multipliers give a single quadratic satisfied by every positive entry, so there are at most two values. With $k$ at the higher value they are $(s+(r-k)\delta)/r$ and $(s-k\delta)/r$. Their nonnegativity and cube sum give exactly the tests and expression above. The equal-entry case occurs at $d=0$ or on a singleton. Conversely every entry listed is attained, allowing zero lower entries.

**Why there are no gaps.** Sort the fields in descending order; this leaves all three moments unchanged. Unless the four fields are equal, subtract their common mean and normalize to length one. This gives a sorted vector $y$ with zero sum. Nonnegativity of the original fields imposes a fixed lower bound on $y_4$. In this sphere join $y$ to $z=(3,-1,-1,-1)/\sqrt{12}$ by the shorter great-circle arc, using normalized nonnegative combinations of $y,z$. It is well defined since $y\cdot z=4y_1/\sqrt{12}>0$. Order is preserved. At any interior point of the arc its tangent towards $z$ is a positive multiple of $z-(y\cdot z)y$, writing $y$ now for that point. The last component of the tangent is nonnegative: $\sum_i(y_i-y_4)(y_1-y_i)=-1-4y_1 y_4\ge0$. The smallest coordinate therefore never falls. Every feasible sorted vector joins the same endpoint while respecting the lower bound. Compactness, continuity and path connectedness give the full interval of cube sums.

## Verifying the thresholds

For $n$ fair sites take $w_j=\sum_{k=0}^{\min(n,3-j)}\binom nk$ for $0\le j\le3$, dropping the common factor $2^{-n}$. Feasibility descends in the active size: if the fields work at $h>4$, differentiate $X^{h-4}\prod_{i=1}^{4}(X+x_i)$ once and divide by $h$. The coefficient at distance $j$ from the leading term is multiplied by $(h-j)/h$, converting $\binom hj$ to $\binom{h-1}j$. Strip the spare power $X^{h-5}$ and use derivative interlacing. Thus each finite row only requires checking its last passing and first failing sizes, or just size four if none passes. For $n\ge4$ the [stronger stability-preserving test for independent noise](IndependentCountNoise.md) gives a real-rooted polynomial of degree three for each size. Pad its field list by zero for the degree-four completion.

The [exact checker](check_three_mark_compression.py) verifies the finite boundaries and the all-sizes test at four fair sites. Each comparison is the sign of a rational plus a rational times a square root. It also recovers feasible triples from all 625 four-field vectors with entries in $\{0,1,2,3,4\}$. This calculation concerns the two-report regression method with arbitrary private site dependence on the active coordinates.
