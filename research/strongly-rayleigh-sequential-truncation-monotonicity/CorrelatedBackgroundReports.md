# Two reports with a shared random background

Split two disjoint hands into active and background sites. The active sites and all exterior sites may have any joint strongly Rayleigh law. Independently of that law, draw the background sites of **both** hands together from a second strongly Rayleigh law. The two background counts can be dependent. Each report sees only its hand's *total* count. Sites outside the two hands are the exterior.

* With **one active site in each hand**, two log-concave report likelihoods with interval support preserve strong Rayleigh on the entire exterior.
* When both reports say **“the hand was not completely full,”** one active site in *either* hand suffices for full stochastic regression on the exterior. The other hand can have any number of active sites. This conclusion requires only nonpositive covariance between the two background fullness indicators.
* For **arbitrary log-concave reports** one active site in the second hand also suffices for full regression if the first background count takes at most two consecutive values. Both hands may still have size three or larger, and the first can have arbitrarily many active sites.
* With two active sites in one hand and one in the other, these same full-hand exclusions preserve strong Rayleigh for **every** active law exactly when the two background fullness indicators are independent. Strict negative correlation gives an explicit three-exterior-site witness to loss of stability. Both triples in the example below can be completely full in the same deal.

All conclusions about conditioning assume positive report mass. Full regression means that increasing a disjoint exterior query count between any two supported levels weakly lowers the conditional expectation of every increasing function on the rest of the exterior.

## The effective report likelihood

Let the background counts have unnormalized masses $g_{st}$ and let the two reports have product likelihood $u(s+i)v(t+j)$ given active counts $i,j$. Write
$$ m_{ij}=\sum_{s,t}g_{st}u(s+i)v(t+j). $$
Extend each likelihood by zero beyond its range. Suppose the active capacities are $d,e$. For a fixed nonzero effective table, the two reports preserve strong Rayleigh on the exterior for every admissible active law if and only if the following bivariate polynomial is real stable:
$$ W(X,Y)=\sum_{i,j}\binom di\binom ej m_{ij} X^i Y^j. $$

To see this, reverse both variables to form $S=X^dY^e W(1/X,1/Y)$. Simultaneous reversal preserves real stability in both directions by complex conjugation. Polarize $S$ separately in its two groups. Each monomial complementary to an active pattern of counts $i,j$ has coefficient $m_{ij}$. Multiply this polarization by the active generating polynomial on the same site variables and extract the coefficient of the product of all active variables. The output is the report-weighted exterior generating polynomial. Coefficient extraction preserves stability up to zero by differentiation and specialization at zero. For necessity, give each active site its own exterior partner and sample independently one site in every pair. Identifying the exterior variables within each group after the reports gives precisely $S$, up to normalization. This is the two-group specialization of the stability-preserver symbol criterion. [Borcea and Brändén](https://arxiv.org/abs/0809.0401) · [One-group test](SignalElimination.md)

## Why log-concave reports work with one active site per hand

Every ordered two-by-two minor of $g$ is nonpositive. Indeed, symmetrize the background sites separately within each hand, preserving stability by diagonalization and polarization. Conditioning on all but one bit in each hand gives the adjacent reverse-minor inequality for the mass of one specified pair of patterns. Multiplication by the two binomial factors gives the same inequality for count masses. For positive tables the adjacent inequalities chain to all ordered rectangles. In case of zeros, independently flip every background bit with probability $0<\epsilon<1/2$ before conditioning. This fills the table, preserves stability by a real upper-half-plane Möbius map, and converges to the original law. [Pattern conditioning and smoothing](TwoIndicatorReduction.md) · [Strongly Rayleigh closure and negative association](https://arxiv.org/abs/0707.2340)

Let $U_{is}=u(s+i)$ and $V_{jt}=v(t+j)$. All ordered two-by-two minors of both matrices are nonpositive. For instance, for $i<i'$ and $s<s'$, the two inner entries $u(i+s'),u(i'+s)$ have product at least the two outer entries $u(i+s),u(i'+s')$, by log-concavity and interval support. Since $m=UgV^{\mathsf T}$, Cauchy–Binet writes each ordered minor of $m$ as a sum of products of three nonpositive minors. Therefore every such minor is nonpositive, including for higher active capacities. When $d=e=1$ the symbol is multiaffine in two variables. Its stability is equivalent to exactly $m_{00}m_{11}\le m_{01}m_{10}$. This proves the first assertion.

## One background bit in the first hand and one active bit in the second

Suppose the first background count is supported on $k,k+1$. Remove the constant $k$ and denote the remaining bit by $h$. Keep every active site in the first hand and write $j$ for the single active bit in the second. Instead of deleting both hands at once, integrate only the second report $v$. The coefficient multiplying a given active configuration and a given value of $h$ is
$$ N_{hj}=\sum_t g_{k+h,t}v(t+j). $$
This two-by-two matrix has **nonnegative** determinant: it is the product of two matrices with nonpositive ordered minors, again by Cauchy–Binet. Thus the polynomial
$$ R(Z,Y)=N_{01}+N_{11}Z+N_{00}Y+N_{10}ZY $$
is stable or zero. Its multiaffine Rayleigh difference is exactly $\det N$. Here $Z$ is a new first-hand background bit and $Y$ is the second hand's active site. Multiply the original active law by $R$ and extract $[Y]$. The resulting stable polynomial carries the correct joint masses of $h$, the active first hand and the exterior after the second report. On this law the first report has likelihood $u(k+h+i)$, a single log-concave count report shifted by a constant. The one-report theorem now gives full regression. Only the reverse-minor property of $g$ was needed from the background. The argument also covers a deterministic first background count by allowing a zero row in $N$.

## Fullness indicators reduce one report to a cap of one

For full-hand exclusions, replace the entire background in each hand by a single bit, $H$ or $K$, indicating that **all** its background sites are occupied. An empty background has indicator one. A hand is full exactly when this bit and all its active sites are occupied. The replacement preserves both reports for each realization, hence every exterior cell mass. Negative association in the original background gives $\operatorname{Cov}(H,K)\le0$. A two-bit law is strongly Rayleigh exactly under that inequality. Its independent product with the active law is therefore strongly Rayleigh.

If the second hand has one active site its compressed hand has two bits. Excluding its full state is a cap of one. Summing out that hand preserves stability: if $P(t)$ records its count, the retained polynomial is $[t](1+t)P(t)$. The remaining first-hand report is a single cap and the [one-report regression theorem](SingleCapStronglyRayleigh.md) applies to every exterior query and increasing test. This proof works for arbitrary internal background laws as soon as the two fullness indicators have nonpositive covariance.

## A sharp distinction already on two triples

Take active capacities $(2,1)$. Write $T$ for total background mass, $A$ for the mass with $H=0$, $B$ for the mass with $K=0$, and $C$ for the mass with both zero. The effective weights are
$$
(m_{ij})=\begin{pmatrix}T&B\\ T&B\\ A&C\end{pmatrix}.
$$
Their symbol is $U(X)+YV(X)$, where $U=T(1+2X)+AX^2$ and $V=B(1+2X)+CX^2$. Direct expansion gives
$$ U'V-UV'=2(AB-TC)X(1+X). $$
For a stable polynomial of this form the left side must be nonnegative on the real axis. Indeed, at $V\ne0$ the excluded upper-half-plane root $Y=-U/V$ requires $U/V$ to have nonnegative imaginary part on the upper half-plane wherever defined. At a real point the inward derivative gives $(U/V)'\ge0$, with the resulting polynomial inequality extending by continuity. If $AB>TC$, evaluation at $X=-1/2$ gives a strict violation. Here $AB-TC=-T^2\operatorname{Cov}(H,K)$. When $AB=TC$, the symbol factors as $U(X)(1+(B/T)Y)$. The discriminant of $U$ is $4T(T-A)\ge0$, including the linear case $A=0$. This proves the stated classification under nonpositive covariance. In fact the sign change of $X(1+X)$ excludes either strict sign of $AB-TC$ for universal stability.

For two actual triples use the background polynomial
$$ G(z,w)=(1+2z+2w+zw)(1+w). $$
The first factor is the stable law of one bit in each hand ($2\cdot2>1\cdot1$). The second factor is another independent bit in the second hand. All background patterns have positive mass. Use independent complementary active/exterior pairs on the remaining three sites. Here $(T,A,B,C)=(12,6,9,4)$, so the signed derivative at $-1/2$ is $-3$. The full hand pattern occurs with positive mass, and this gives a nonstable posterior after the two caps of two. Nevertheless the compression argument proves full regression for **every** active law with this background.

The [Lean lemmas](CorrelatedBackgroundReports.lean) verify the signed minor composition identity for arbitrary finite index sets and the equivalence between the Wronskian sign and the background mass equality. The [exact checker](check_correlated_background.py) compares literal pattern summation with the compressed and symbol weights, checks report minors on dependent backgrounds, and enumerates all exterior increasing events and query blocks for the three-pair example. The full two-cap problem still permits arbitrary dependence between background and active sites. For full-hand exclusions any counterexample must avoid the independent decomposition above with at most one active site in either hand.
