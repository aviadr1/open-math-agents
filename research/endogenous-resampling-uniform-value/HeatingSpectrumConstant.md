# The leading constant for approximating the sender's matching sequence

Consider the masked stopping games with positive class weights $w_i$ summing to one and multiplicatively independent real algebraic rates $q_1,\ldots,q_d\in(0,1)$. Write $r_j=\sum_iw_iq_i^j$, $f_j=r_j/(1-r_j)$ for $j\ge1$, and $H_{mn}=f_{m+n+1}$ for $m,n\ge0$. This positive trace-class Hankel operator encodes the nonconstant part of the target matching probabilities. Write its eigenvalues in descending order starting at $h=1$. [Game and sender strategy](MultiplicativeRankMemory.md) · [Moment representation and earlier order bound](HeatingHankelSpectrum.md)

**Theorem.** With natural logarithms and $\ell_i=\log(1/q_i)$,
$$
\log(1/\lambda_h(H))
=\frac{2d}{d+1}\left(d!\prod_{i=1}^d\ell_i\right)^{1/d}h^{1+1/d}+O(h).
$$
The leading constant is independent of the positive mixture weights. For a single rate $q\in(0,1)$, including transcendental $q$, the sharper estimate is $\lambda_h(H)=\Theta_q(q^{h^2})$. In particular, if $K$ denotes the displayed leading constant, the minimum rank of a linear operator approximating $H$ within operator norm $\epsilon$ is asymptotic to $(\log(1/\epsilon)/K)^{d/(d+1)}$. This follows from the spectral theorem. The minimum register size of a secure stochastic strategy is a different optimization problem. Its known bounds determine the exponent, and an exact security constant remains open.

**Product nodes and their abundance.** List the distinct positive-degree products $t_j=\prod_iq_i^{\alpha_i}$ in decreasing order, and put $a_j=-\log t_j$. Independence gives one nonzero nonnegative integer vector per node. The geometric expansion of $f_j$ gives
$$
\langle Hu,u\rangle=\sum_i v_i\,|F(t_i)|^2,\qquad F(z)=\sum_{n\ge0}u_n z^n .
$$
Here $v_i$ is the corresponding multinomial weight times $t_i$. The total mass is $f_1<\infty$, and $v_i\ge\exp[-O(a_h+1)]$ for $i\le h$ since the product's degree is at most $a_h/\min\ell_i$. The trace is at most $f_1/(1-t_1^2)$.

The number of nodes with $a_j\le R$ is $R^d/(d!\prod\ell_i)+O((1+R)^{d-1})$. To see this, attach a unit cube to each nonnegative lattice point of the simplex $\ell\cdot\alpha\le R$. The union contains that simplex and lies in the simplex enlarged to $R+\sum\ell_i$. Removing the origin changes the count by one. Inverting gives $a_h=(d!\prod\ell_i)^{1/d}h^{1/d}+O(1)$. Set $S_h=\sum_{j<h}a_j$. Integration bounds for the sum of $j^{1/d}$ give the stated leading term for $2S_h$ with error $O(h)$.

**Upper bound on the eigenvalue.** On the subspace $F(t_1)=\cdots=F(t_{h-1})=0$, a unit vector satisfies
$$
|F(t)|\le (1-t^2)^{-1/2}\prod_{j<h}\left|\frac{t-t_j}{1-tt_j}\right|
\le (1-t_1^2)^{-1/2}e^{-S_h}\qquad(0\le t\le t_h).
$$
Indeed, the factors are finite Blaschke factors. Dividing out a zero leaves the Hardy-space norm unchanged: each factor has modulus one on the unit circle, and division at its interior zero is removable. Equivalently this follows by Parseval on circles of radius tending to one. Cauchy–Schwarz gives the first evaluation factor. For $0\le t\le t_j$ each displayed ratio is at most $t_j$. Min-max on this subspace of codimension at most $h-1$ gives $\lambda_h\le e^{-2S_h}\sum_{i\ge h}v_i/(1-t_1^2)$.

**Lower bound on the eigenvalue.** Use polynomials $F$ of degree less than $h$ as the trial subspace. Let $L_i(z)=\prod_{j\le h,\,j\ne i}(z-t_j)/(t_i-t_j)$ be the cardinal polynomials. Interpolation and weighted Cauchy–Schwarz imply
$$
\|F\|_2^2\le\left(\sum_{i\le h}\|L_i\|_2^2/v_i\right)\sum_{i\le h}v_i|F(t_i)|^2 ,
$$
where $\|\cdot\|_2$ is the Euclidean coefficient norm. The numerator coefficient norm of $L_i$ before division is at most $\prod_{j\ne i}(1+t_j)\le2^h$. For its denominator, write
$$
|t_i-t_j|=e^{-\min(a_i,a_j)}(1-e^{-|a_i-a_j|}).
$$
The sum of the minima over $j\ne i$ is at most $S_h$. Put $R=a_h$. For gaps at least one, the negative log of the second factor is bounded by an absolute constant. In the width-two slab $|a_i-a_j|<1$ there are $O((1+R)^{d-1})$ nodes. Fixing the first $d-1$ exponents leaves only a bounded number of last exponents. Each factor in the slab is at least $|t_i-t_j|\ge\exp[-O(1+R)]$. For this last bound, clear the fixed algebraic denominators to power $O(1+R)$ and take the nonzero integer field norm of the resulting difference. Its other conjugates have size at most $\exp[O(1+R)]$. [Number-field estimate in detail](HeatingHankelSpectrum.md)

The total logarithmic loss from the second factors is therefore $O(h+(1+R)^d)=O(h)$ uniformly in $i$. Thus $\log\|L_i\|_2\le S_h+O(h)$. The atom weight estimate and min-max give $\lambda_h\ge\exp[-2S_h-O(h)]$. Combining the bounds proves the theorem.

**One heating rate.** Now $t_i=v_i=q^i$. Define the convergent products $P=\prod_{j\ge1}(1-q^j)>0$ and $A=\prod_{j\ge1}(1+q^j)<\infty$. The interpolation numerator norm is at most $A$, and the product of the relative-gap factors in each denominator is at least $P^2$. If $m=h-i$ then $\sum_{j\le h,j\ne i}\min(i,j)=h(h-1)/2-m(m-1)/2$. Therefore
$$
\sum_{i\le h}\|L_i\|_2^2/v_i\le A^2P^{-4}q^{-h^2}\sum_{m\ge0}q^{m^2}.
$$
The upper estimate uses $\sum_{i\ge h}v_i=q^h/(1-q)$. Altogether,
$$
\frac{P^4}{A^2\sum_{m\ge0}q^{m^2}}\,q^{h^2}
\le\lambda_h(H)\le\frac{q^{h^2}}{(1-q)(1-q^2)} .
$$
These inequalities apply to every $h\ge1$. The [exact rational checks](check_heating_spectral_bounds.py) compare finite interpolation bounds and finite-section eigenvalue enclosures for several rates.
