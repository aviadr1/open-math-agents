# Removing mandatory holes by differentiation

Suppose a strongly Rayleigh law has at most $D$ holes (unmarked sites). An upper cap on marks in hand $i$ requires at least $d_i$ holes there. The hands are disjoint. Let $s=D-\sum_i d_i\ge0$ and assume the reports have positive joint mass. All variables below count holes; complementing the exterior order and reversing the query levels returns the equivalent regression statement for marks.

**The comparison.** There is an explicit strongly Rayleigh comparison law whose support on accepted counts and exterior patterns is exactly that of the reported law. Before normalization the true-to-comparison multiplier is between one and
$$ R_{d_*}(s)=\frac{(d_*+1)^s}{\binom{d_*+s}{s}},\qquad d_*=\max_i d_i. $$
At a query level containing $j$ holes replace $s$ by $s-j$. These bounds depend on the spare hole budget and largest requirement, and hold for any number of disjoint reports. When $s\le2$, **only the mass of the empty exterior configuration can change** after the report sites have been marginalized. This gives an exact per-prior test for the full stochastic regression inequality at $s=2$.

**Construction.** Complement all bits and identify the hole variables in hand $i$ at $z_i$. Keep all unreported variables $x$ individually; irrelevant sites may also be marginalized first. The resulting polynomial $P(z,x)$ is real stable, nonnegative and of degree at most $D$. Apply $\prod_i\partial_{z_i}^{d_i}/d_i!$ and substitute $z_i/(d_i+1)$ for $z_i$. A surviving monomial of original exponent $d_i+k_i$ in that variable becomes one of exponent $k_i$ with coefficient multiplied by $1/R_{d_i}(k_i)$. Thus the resulting polynomial and its specialization at all $z_i=1$ are nonzero and real stable. The latter is multiaffine on the exterior. These operations only need the degree bound; the prior may mix total sizes. [Stability operations](https://arxiv.org/abs/0707.2340)

Now $R_d(0)=R_d(1)=1$ and $R_d(k+1)/R_d(k)=(d+1)(k+1)/(d+k+1)$. These ratios are at least one, nondecreasing in $k$, and nondecreasing in $d$. It follows that $R_d(k)R_d(l)\le R_d(k+l)$. On an accepted configuration $\sum k_i+|x|\le s$, so the product of multipliers is at most $R_{d_*}(s-|x|)\le s!$ (each successive ratio is at most $k+1$). The ratio range survives exterior marginalization and normalization at a fixed query level. In particular the [path transfer lemma](SimultaneousQueryCouplings.md) now applies using $D_j=R_{d_*}(s-j)$, with the strongly Rayleigh comparison as reference. If at least $s$ hands all have requirement $d>0$ and the surplus supports both concentration of all $s$ in any of these hands and one unit in each of $s$ distinct hands, the worst-case range $R_d(s)$ cannot be improved on those patterns just by changing the coordinate scales: the geometric mean of the $s$ concentrated-to-comparison multipliers divided by that of the split pattern is $R_d(s)$ for any positive scales on those $s$ coordinates.

## Exact calculation with two spare holes

Write $H_0(x)$ for the comparison polynomial after setting all $z_i=1$, and $H(x)$ for the true unnormalized exterior polynomial after summing all accepted coefficients. If $s=2$ every correction comes from $k_i=2$ in a single hand with no exterior hole. Thus
$$ H(x)=H_0(x)+c,\qquad c=\sum_i\frac{d_i}{2(d_i+1)}\,[z^{d+2e_i}x^0]P. $$
Here the coefficient fixes **every** report exponent and an empty exterior. The coefficient formula uses the true masses since $1-1/R_d(2)=d/(2(d+1))$. All nonempty physical configurations have precisely their comparison mass. The cases $s=0,1$ have $c=0$.

For a fixed query set $Q$ and any set $T$ of other physical sites aggregate $H_0$ at query and test variables $q,t$, evaluating the remaining variables at one. Denote the six resulting coefficients by $p_{ij}$ for $i+j\le2$. The full regression property for this $Q$ holds **if and only if** for every $T$,
$$ (p_{00}+c)p_{11}\ \le\ p_{10}(p_{01}+p_{02}). $$
Indeed, at query level two the exterior is empty. At level one it is empty or a singleton. For any increasing event excluding the empty configuration, take $T$ to consist of the singletons in the event. On level one the event equals hitting $T$; on level zero it contains the hit event. Thus checking hits is both necessary and sufficient, and thresholding increasing functions gives the expectation version. Cross multiplication for the hit event gives the display. If a level is missing the inequality is automatic. This argument also covers an empty test or query.

In particular the exact largest **additional empty mass** compatible with full regression on this exterior is
$$ c_{\rm reg}=\min_{Q\cap T=\varnothing,\ p_{11}>0}
       \left(\frac{p_{10}(p_{01}+p_{02})}{p_{11}}-p_{00}\right) $$
with an empty minimum interpreted as infinity. It is nonnegative because $H_0$ is strongly Rayleigh. The original problem on this budget reduces to proving $c\le c_{\rm reg}$ for all admissible inputs or exhibiting a violation. For a fixed $Q$ and rational tables, checking the level-one against level-zero stochastic order also takes one finite flow calculation: an upper singleton can be matched to any lower configuration containing it, and an upper empty set to every lower configuration. This checks all increasing exterior tests at once.

**The comparison can be at the exact regression boundary.** Let each of three independent complementary pairs place one hole uniformly on a reported site or its matched exterior site. Require at least one reported hole. With unnormalized unit configuration weights the reported exterior polynomial is $H=1+e_1(x)+e_2(x)$ on three sites, while $H_0=3/4+e_1(x)+e_2(x)$ and $c=1/4$. The one-cap theorem gives full regression for $H$. Taking two sites in $Q$ and the remaining site in $T$ gives $p_{00}=3/4$, $p_{10}=2$, $p_{11}=2$, $p_{01}=1$, $p_{02}=0$. Therefore $c_{\rm reg}=1/4$ exactly. The diagonal $1+3t+3t^2$ has nonreal roots, so exterior stability already fails at this regression boundary.

[Exact three-hand calculation and threshold checks](check_residual_holes.py)

In the check the three disjoint four-site reported hands of a weighted product of two Vámos laws require two holes each. The total is eight. The exact added mass is 2,308, while the first regression threshold over the four unreported sites is $65{,}597{,}156/3{,}185$ in the same normalization.

[Three-by-three matrix test for the two-hand case](SpareHoleMatrix.md) gives a rational reversal criterion over all positive hand fields.
