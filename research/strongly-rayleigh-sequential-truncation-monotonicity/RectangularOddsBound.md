# A universal bound on the size of a possible reversal

Let $P(z_1,\ldots,z_r,x,y)$ have nonnegative coefficients, be real stable, and be affine in each of $x,y$. The $z_j$ record counts in disjoint groups. Restrict each count to an arbitrary integer interval and sum over those counts. Write the resulting four cell masses as $a+bx+cy+dxy$. If $D=\deg P\ge2$, then
$$ad\le 2(1-1/D)bc.$$
For degree at most one, $d=0$. Thus every admissible counterexample to two-indicator monotonicity has $1<ad/(bc)<2$, assuming positive diagonal masses. This works with any number of disjoint caps, arbitrary mixed degrees, and unused sites already marginalized. It is a corollary of known Lorentzian truncation and signature results.

**Proof.** Homogenize $P$ to degree $D$ with one new variable $t$. Homogenization of a real stable polynomial with nonnegative coefficients is stable, hence Lorentzian. Truncate the powers of the $z_j$ to the prescribed intervals by applying coordinate lower and upper truncations. These operations preserve the Lorentzian property by Ross, Süß and Wannerer, Proposition 3.3. Then identify every $z_j$ with $t$. This nonnegative linear substitution again preserves the Lorentzian property. The resulting polynomial is
$$Q=a t^D+(bx+cy)t^{D-1}+dxy t^{D-2}.$$
[Borcea, Brändén and Liggett, homogenization](https://arxiv.org/abs/0707.2340) · [Ross, Süß and Wannerer, truncations](https://doi.org/10.1007/s00605-025-02134-6) · [Brändén and Huh, Lorentzian polynomials](https://annals.math.princeton.edu/2020/192-3/p04)

The Hessian of $\partial_t^{D-2}Q/(D-2)!$, in the order $t,x,y$, is
$$\begin{pmatrix}D(D-1)a&(D-1)b&(D-1)c\\ (D-1)b&0&d\\ (D-1)c&d&0\end{pmatrix}.$$
It has at most one positive eigenvalue. If $d>0$, its $x,y$ principal block is indefinite, so its determinant is nonnegative. Expanding it gives $d(D-1)[2(D-1)bc-Dad]\ge0$. If $d=0$ the inequality holds directly.

**Probability interpretation.** Let $p_i$ be the conditional probability of $Y=1$ given $X=i$ after the caps, when both levels of $X$ have positive mass. With $k=2(1-1/D)$,
$$p_1-p_0\le \frac{\sqrt{k}-1}{\sqrt{k}+1}.$$
Indeed $p_1(1-p_0)\le kp_0(1-p_1)$, so $p_1\le kp_0/(1+(k-1)p_0)$. Subtract $p_0$ and maximize over $[0,1]$ to obtain the displayed bound. In particular any upward change is less than $3-2\sqrt2\approx0.1716$. This controls a binary exterior test. For a queried block of size $h$, first symmetrize its sites, preserving stability. Fix $h-1$ of those sites in a pattern with exactly $j$ ones and leave the last queried bit as $X$. By exchangeability the two conditional probabilities then coincide with those given query counts $j$ and $j+1$, respectively, whenever both levels occur. Coordinate conditioning before the caps preserves strong Rayleigh. Thus the same universal probability bound applies to each adjacent query-level increase for a single exterior indicator.

**What the relaxation loses.** For every $D\ge2$, the polynomial $Q=t^D+(x+y)t^{D-1}+kxy t^{D-2}$ is Lorentzian and attains equality. Its four exponent vectors satisfy symmetric exchange. The derivative using $D-2$ copies of $t$ has the displayed indefinite principal block and determinant zero. Other nonzero quadratic derivatives are a monomial or a product of two nonnegative linear forms, hence have at most one positive eigenvalue. For $D>2$ this gives $ad>bc$ already inside the Lorentzian class. Whether such a reversal can arise by truncating a strongly Rayleigh input is precisely the missing issue. The constant above is sharp for this relaxation.

[Lean arithmetic lemmas](RectangularOddsBound.lean) check the implication from nonnegative Hessian determinant to the odds bound and the conversion from odds to the probability bound. The homogenization, truncation and signature steps use the cited literature.
