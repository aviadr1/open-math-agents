# When independent hidden counts make a report preserve strong Rayleigh stability

Suppose a report depends on $B+S$, where $B$ counts occupied sites in a reported group of a strongly Rayleigh law. The hidden count $S$ is the sum of independent Bernoulli bits independent of that law. Only the report is observed. Write $h$ for the size of the group counted by $B$. For a realized likelihood $w(j)$ its effective weight at $B=j$ is $f_j=\mathbb E[w(j+S)]$. The [block elimination criterion](SignalElimination.md) says that the exterior law stays strongly Rayleigh for **every** prior on these active sites and an arbitrary exterior exactly when
$$ W_h(x)=\sum_{j=0}^h\binom hj f_j x^j $$
has only real zeros, assuming the report has positive probability. The converse uses independent fair complementary pairs for the active group and its exterior. Below, thresholds refer to this universal stability property. Failure of the test alone does not disprove count regression.

**Cap two with arbitrary group sizes.** For a report $B+S\le2$, take the independent noise bits to have odds $\alpha_i=p_i/(1-p_i)$, initially $p_i<1$. Put $s_1=\sum_i\alpha_i$ and $s_2=\sum_i\alpha_i^2$. For $h\ge2$ the exact criterion is
$$ (2-h)+2s_1+s_1^2+(h-1)s_2\ \ge\ 0. $$
Indeed $f_2,f_1,f_0$ up to the same positive factor are $1,1+s_1,1+s_1+\sum_{i<j}\alpha_i\alpha_j$, respectively. The quadratic $W_h$ is real-rooted exactly when $h f_1^2\ge2(h-1)f_0f_2$. Expansion gives the stated expression. For one noise bit this factors as $(1+\alpha)(h\alpha+2-h)$: the sharp threshold is $p\ge(h-2)/(2(h-1))$. One fair independent bit therefore suffices for **every** group size. For an arbitrary fixed collection of noise bits, $s_2\ge1$ is necessary and sufficient for all sizes simultaneously: the expression is nonnegative at $h=2$ and has slope $s_2-1$. Deterministic ones reduce the cap before applying the test; $h=0,1$ are automatic.

Arbitrarily many disjoint cap-two reports of this kind can be eliminated, with a separate independent noise source for each report, even though the active groups may be strongly dependent. Then any one further ordinary log-concave report is covered by the [single-report regression theorem](SingleCapStronglyRayleigh.md). For example take two four-site groups capped at two. If one of the first group's four sites is an independent bit of probability at least $1/4$, its other three sites and the entire second group can have an arbitrary joint strongly Rayleigh law. Both groups can violate their caps simultaneously. For full regression of an exterior query, only one of these two reports needs the independent bit.

**Within a determinantal group.** The extra Bernoulli bit need not be an independent physical site in the given basis. If a unit vector $v$ supported on the reported group satisfies $K_{GG}v=pv$ and $K_{OG}v=0$, rotate it to a coordinate inside the group. The rotation preserves the count jointly with all exterior configurations. The new marginal kernel splits off the one-dimensional block $p$, giving exactly the required independence. Any invariant subspace of $K_{GG}$ annihilated by $K_{OG}$ similarly gives several independent bits after diagonalization. In the four-site example the other three directions can all couple to the exterior, beyond the [rank-two cut theorem](LowRankReport.md). For several determinantal groups the qualifying rotations act on disjoint sites and preserve the independent modes already split off.

## Every finite cap has a sharp smoothing threshold

For a fixed cap $t\ge1$ let $m$ be the number of independent fair hidden bits included in its count. There is a least finite $m_t$ such that **every** $m\ge m_t$ preserves exterior stability for all active group sizes and all strongly Rayleigh priors. For $m<m_t$ some group size and a complementary-pair prior give a nonstable exterior. There is an exact finite-degree test, independent of the number of active sites:
$$ P_{t,m}(x)=t!\,[z^t]\frac{(1+z)^m e^{xz}}{1-z} . $$
The test is that $P_{t,m}$ has only real zeros. For example $m_2=1$ and $m_3=4$. The sharp thresholds through cap twelve are

| cap $t$ | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 | 9 | 10 | 11 | 12 |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| least $m_t$ | 0 | 1 | 4 | 8 | 11 | 15 | 18 | 22 | 26 | 30 | 34 | 38 |

**Why one polynomial tests all active sizes.** More generally for a likelihood of finite support through $t$, use $P(x)=\sum_{j=0}^t f_j x^j/j!$. If $P$ has only real roots then these roots are nonpositive. The polynomial $P(D)x^h$ (with $D$ differentiation) has only real roots because each factor $D+a$, $a\ge0$, preserves real-rootedness by interlacing or Rolle's theorem. Its reversal in degree $h$ is $W_h$. Conversely $W_h(x/h)$ converges coefficientwise to $P(x)$ as $h\to\infty$; nonreal roots of $P$ exclude real-rootedness for all sufficiently large $h$. For the indicated cap, $2^m f_j=\sum_{i\le t-j}\binom mi$ over $0\le i\le m$, giving the displayed formula up to a positive constant.

**Why a finite threshold exists.** Adding another fair bit sends $P_{t,m}$ to $(1+D)P_{t,m}$. Hence real-rootedness persists once attained. For fixed $t$, after the shift and rescaling $x=-m+\sqrt m\,u$, the coefficients of $m^{-t/2}P_{t,m}(x)$ converge to those of the probabilists' Hermite polynomial $\mathrm{He}_t(u)$. Indeed substituting $z=y/\sqrt m$ reduces the generating function to
$$ (1+y/\sqrt m)^m e^{-y\sqrt m+uy}/(1-y/\sqrt m)\ \longrightarrow\ e^{uy-y^2/2} $$
through degree $t$ in $y$. The limiting polynomial has $t$ distinct real roots, so sign changes in disjoint small intervals around them force $t$ real roots for all sufficiently large $m$. This uses the standard Hermite limit method for eventual real-rootedness. [Related Jensen polynomial method](https://arxiv.org/abs/1902.07321)

The same argument applies to **any fixed nonzero nonnegative likelihood of finite support**. Starting from $\sum_j w(j)x^j/j!$, fair hidden bits act by $(1+D)^m$ up to scaling. On each monomial $x^j$, the shifted and scaled limit uses the same calculation with numerator $(1+z)^m e^{xz}$ and coefficient $j![z^j]$. After division by $m^{t/2}$ only the highest degree $t$ survives, giving a positive multiple of $\mathrm{He}_t$. This result concerns the conditional law given a positive-mass transcript. For fixed $t$ the report $B+S\le t$ can become very unlikely as $m$ grows.

[Exact threshold verifier](check_noisy_caps.py) uses rational polynomial division, Sturm sign variations at infinity and repeated-root checks. Persistence under $1+D$ allows binary search. Each nonzero table entry is verified on both sides of the claimed threshold. For the cubic, shifting $x=y-(m+1)$ gives $y^3+3(1-m)y+2(m+1)$; its discriminant is $108[(m-1)^3-(m+1)^2]$, which changes sign between three and four.

## The number required grows linearly with the cap

For every $t\ge2$,
$$t-1\le m_t\le16t,\qquad \liminf_{t\to\infty}m_t/t\ge2.$$
In particular the order is linear **uniformly over the size of the active group**. The constants in the asymptotic upper and lower bounds do not coincide.

**Lower bounds.** If the degree-$t$ polynomial $\sum f_j x^j/j!$ has only real zeros, Newton's inequality gives $f_1^2\ge[t/(t-1)]f_0f_2$. With $m\le t-2$ the first three effective probabilities all equal one. This proves the first lower bound. More generally, fix $0<e<1$ and take $m=\lfloor(2-e)t\rfloor$. For $S\sim\mathrm{Bin}(m,1/2)$ the three probabilities $\Pr(S\le t-j)$, $j=0,1,2$, equal $1-O_e(\exp(-c_e t))$ for some $c_e>0$ by the binomial tail bound, since $t-2-m/2$ grows linearly in $t$. Hence their Newton inequality also fails for all sufficiently large $t$. Monotonicity in $m$ gives the liminf claim.

**An upper bound from the extrema of a Laguerre polynomial.** Let $m\ge16t$, $\alpha=m-t$, and define $Q(x)=t![z^t](1+z)^m e^{xz}=t! L_t^{(\alpha)}(-x)$. Expanding both sides in coefficients gives $P_{t,m}=\sum_{j=0}^t Q^{(j)}$. We will show that $P_{t,m}$ has the sign of $Q$ at each extremum of $Q$.

The positive zeros of $L_t^{(\alpha)}(y)$ are at least $(\sqrt m-\sqrt t)^2$. Here is a short bound with the constants used below. The monic Laguerre recurrence has diagonal coefficients $\alpha+1+2j$ and squared off-diagonals $b_j^2=j(\alpha+j)$, with $0\le j<t$. Equivalently its degree-$t$ polynomial is the characteristic polynomial of this real symmetric tridiagonal matrix; the recurrence also follows by coefficient comparison from $L_j^{(\alpha)}(y)=\sum_{k=0}^j\binom{j+\alpha}{j-k}(-y)^k/k!$. All interior off-diagonals are nonzero, giving simple eigenvalues since the first component determines an eigenvector by the recurrence. Put $b_0=0$ and use $b_t$ also as an upper bound on the missing last off-diagonal. Since $b_{j+1}-b_j\ge1$ (square, using $\alpha+2j\ge2b_j$), the left endpoint of each Gershgorin interval is at least
$$\alpha+1+2j-b_j-b_{j+1}\ \ge\ (\sqrt{\alpha+j+1}-\sqrt{j+1})^2\ \ge\ (\sqrt m-\sqrt t)^2.$$
Every critical point $y$ of $L=L_t^{(\alpha)}$ lies between two successive roots and obeys the same lower bound.

At any such critical point $L(y)\ne0$. Let $r_j=L^{(j)}(y)/L(y)$, so $r_0=1$, $r_1=0$. Differentiating $yL''+(\alpha+1-y)L'+tL=0$ gives
$$|r_{j+2}|\le A|r_{j+1}|+B|r_j|,\qquad B=t/y,\quad A=\max_{0\le j\le t-2}|\alpha+1+j-y|/y.$$
Here $A+2B<1$. Indeed each $u=\alpha+1+j$ satisfies $u>2t$ and $u+2t\le m+2t-1<2y$. For the latter use $2(\sqrt m-\sqrt t)^2\ge m+2t$ when $m\ge16t$. These two inequalities give $|u-y|+2t<y$. Summing the recursion for $j=0,\ldots,t-2$ now yields
$$\sum_{j=2}^t |r_j|\le B/(1-A-B)<1.$$
Thus $|\sum_{j=1}^t Q^{(j)}(-y)|<|Q(-y)|$ at each of its $t-1$ critical points. The signs there alternate, and the leading terms of $P_{t,m}$ and $Q$ at both ends agree. There is a root of $P_{t,m}$ in each of the $t$ intervening intervals, including the two unbounded ones. This proves the upper bound.
