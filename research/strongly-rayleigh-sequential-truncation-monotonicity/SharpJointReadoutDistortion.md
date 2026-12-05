# The sharp cost of approximating two four-site caps with two readouts

An auxiliary strongly Rayleigh system has two disjoint input hands and two disjoint readout groups. Accept when both readouts are nonempty. Hidden sites and dependence across the hands and readouts are unrestricted. For each exact input pattern, its accepted auxiliary mass is the multiplier applied to that pattern in the [matching construction](JointExclusionRank.md). Require exactly the support of the two target caps. Define the distortion as the largest divided by the smallest multiplier on this rectangle of patterns. Symmetrizing the auxiliary input coordinates within each hand preserves stability and only averages these multipliers on count cells, so lower bounds for symmetric auxiliaries apply to all auxiliaries.

**Theorem.** For two four-site hands each capped at two, the minimum distortion is exactly $9/8$. More generally, for cap two on hands of respective sizes $h_1,h_2\ge3$, it is
$$
\sqrt{\frac{3(h_1-1)}{2h_1}}\sqrt{\frac{3(h_2-1)}{2h_2}}.
$$
For equal thresholds three or four, the separate construction is also optimal for every pair of hand sizes above the threshold. Two separate readouts attain these optima. A shared auxiliary, even of unbounded size, cannot improve the value. The $1/17$ upper bound on an increase of a conditional test mean for the four-site case therefore cannot be lowered merely by improving this same-support multiplier range. Whether such an increase can occur is a separate question.

## When all readouts are needed to lower one hand's rank

Homogenize the auxiliary law by adding hidden sites. The supports of the resulting homogeneous strongly Rayleigh laws are matroid bases. Marginalizing the added sites recovers the initial law. Write $I$ for one hand, $H$ for its matroid rank before the readouts, $r$ for the number of disjoint nonempty readouts required and $t$ for the largest accepted hand count. [Symmetric homogenization and stability](https://arxiv.org/abs/0707.2340) · [Homogeneous stable supports are matroid bases](https://arxiv.org/abs/math/0605678)

Pick one representative from each readout on an accepted basis. This independent set $R$ has size $r$. Extend it by $\operatorname{rk}(I\cup R)-r$ elements of $I$, then to a basis. The basis is accepted, so $H\le t+r$. If $H=t+r$, every feasible independent transversal $R$ must be contained in the closure of $I$, since otherwise the same extension would give more than $t$ input marks. In fact **all readout elements** are in this closure. If a readout contains an element outside the closure, replace its representative in a feasible transversal by that element. All the other representatives lie in the closure, hence the new transversal is independent, a contradiction.

Now fix any feasible exact pattern on $I$ of size $t$. Contract its selected elements and delete the others. The union of the readouts has residual rank at most $H-t=r$ because it lay in the closure of $I$. Thus on this slice the requirement that every readout be nonempty is exactly the requirement that every one have count one. Identify the variables in each readout and extract its linear coefficient in succession. These operations preserve stability. The accepted law on all remaining sites is strongly Rayleigh. This rank argument works for any $r$, with arbitrary hidden sites.

## Two bounds for a count slice

For $t\le m\le h$ put
$$
L(h,t,m)=\max_{0\le j\le t}
\frac{\binom mj}{\binom hj}
\left(\frac{\binom ht}{\binom mt}\right)^{j/t},
\qquad t\ge1 .
$$
Let $w_j>0$ be the common pattern multipliers at hand count $j$ in a symmetric slice. If $a_j=\binom hj w_j$ has $a_j/\binom mj$ log-concave, interpolation between $0$ and $t$ gives
$$
w_j\ge
\frac{\binom mj}{\binom hj}\left(\frac{\binom ht}{\binom mt}\right)^{j/t}
w_0^{1-j/t}w_t^{j/t}.
$$
For a strongly Rayleigh accepted slice, the univariate count polynomial is real-rooted of degree $t$, and Newton's inequalities give this with $m=t$. For a slice formed by our **two nonempty readouts**, use the [normalized count inequality](JointExclusionRank.md) with $m$ the prior hand degree in that slice. It follows by polarizing to the prior degree, pinning all but two bits and applying the two-full-exclusion theorem after complementation. Any larger $m\le h$ also works because the ratio of the two binomial coefficients (smaller upper index over larger) is log-concave.

For two caps $1\le t_i<h_i$ write $D_i=L(h_i,t_i,t_i+1)$ and $S_i=L(h_i,t_i,t_i)$. In any shared auxiliary let $H_i$ denote the prior rank of hand $i$. If both $H_i\le t_i+1$, every slice fixing all bits of the other hand has prior degree at most $t_i+1$ in this hand. Normalize the global minimum pattern mass to one. First interpolate along hand 2 with hand 1 at each endpoint. At the maximizing index for $D_2$ both endpoint masses are now at least $D_2$. Interpolate along hand 1 at that fixed index to obtain a mass at least $D_1D_2$. If instead $H_i=t_i+2$, the maximum-count slice proved above is strongly Rayleigh. Interpolation there forces distortion at least $S_{3-i}$. Feasibility at every count in every such slice follows from the required rectangular support. This proves the bounds
$$
\min\{D_1D_2,S_1,S_2\}\ \le\ D_{\rm joint}\ \le\ D_1D_2 .
$$
For the upper bound use the [separate equal-field constructions](CompletingReportSymbols.md), or their independent auxiliary realizations with $t_i+1$ balls each choosing either an input or a witness. In either hand symmetrize across its physical input sites, padding with zero input sites first. The endpoint-normalized multipliers are exactly the factors in the maximum defining $L$.

## Why separate readouts attain the optimum for every cap-two pair

Write $W$ for the union of the two readouts. If **both** hands have their maximum rank $H_i=t_i+2$, then $W$ lies in both hand closures. Some accepted basis contains $t_1+t_2$ input elements and two representatives, by the rectangular support. Hence the rank of the union of the hands is at least $t_1+t_2+2$. Submodularity on the two hand closures gives
$$
\operatorname{rk}W\le H_1+H_2-\operatorname{rk}(I_1\cup I_2)\le2.
$$
Every accepted basis therefore has exactly one mark in each readout, globally. The whole accepted input law is strongly Rayleigh by coefficient extraction. Interpolating on the two axes now gives distortion at least $S_1S_2$.

For $t_1=t_2=2$ define $q_m(h)=\sqrt{m(h-1)/((m-1)h)}$ for $m=2,3,4$. A normalized count inequality of index $m$ says that the middle multiplier is at least $q_m(h)$ times the geometric mean of its endpoints. Here $D_i=q_3(h_i)$ and $S_i=q_2(h_i)$. It remains to compare the cost when **exactly one** hand, say hand 1, has rank four. At count zero of hand 1, hand 2 has prior degree at most three. Its middle multiplier is at least $q_3(h_2)$ when the global minimum is one. At count two of hand 1 the slice is strongly Rayleigh, giving at least $q_2(h_2)$ at the same middle count. Now interpolate on hand 1 with hand 2 fixed at count one; the prior degree there is at most four. The center multiplier is at least
$$
q_4(h_1)\sqrt{q_3(h_2)q_2(h_2)}.
$$
Its ratio to $D_1D_2$ has fourth power $(8/9)^2(4/3)=256/243>1$, independent of the two hand sizes. If both hands have rank four the lower bound $S_1S_2$ is also strictly greater than $D_1D_2$. If neither does, the earlier interpolation gives $D_1D_2$ exactly as the lower bound, attained by the separate construction. This proves the theorem for every $h_i\ge3$.

There is also rigidity for a symmetric optimum. Both prior hand ranks must be at most three. At distortion $D_1D_2$, midpoint interpolation in the two possible orders forces all four corner multipliers to equal the global minimum, both edge midpoints on axis $i$ to be $D_i$ times that minimum, and the center to be $D_1D_2$ times the minimum. Thus the entire three-by-three count table factors, even if a particular auxiliary realizing it has dependent hidden sites.

## Equal thresholds three and four

The same joint optimum $D_1D_2$ holds when both thresholds are three, and when both are four, for every pair of sizes $h_i>t$. Here $D_i=L(h_i,t,t+1)$ as above. Write $f_m(h,j)$ for the expression inside the maximum defining $L(h,t,m)$. When exactly one prior hand rank is $t+2$, call it hand 1. Interpolating on hand 2 at the two endpoints of hand 1 and then at index $a$ on hand 1 gives the lower bound
$$
f_{t+2}(h_1,a) f_{t+1}(h_2,b)^{1-a/t} f_t(h_2,b)^{a/t}.
$$
Choose $a,b$ maximizing their respective separate factors $f_{t+1}$. On dividing by $D_1D_2$, all hand-size dependence cancels. The ratio raised to $t^2$ is the rational number
$$
\left(\frac{\binom{t+2}a}{\binom{t+1}a}\right)^{t^2}
\left(\frac{\binom{t+1}t}{\binom{t+2}t}\right)^{at}
\left(\frac{\binom tb}{\binom{t+1}b}\right)^{at}
\binom{t+1}t^{ab}.
$$
For threshold three choose both indices equal to two. The expression is $32000/19683>1$. For threshold four the indices may each be two or three; the smallest of the four expressions is $6561/6400>1$. If both hands have maximum rank, the global stable-slice argument gives $S_1S_2\ge D_1D_2$ directly (the normalized Newton inequalities of index $t$ imply those of index $t+1$).

To verify the maximizing-index choices, the factors are log-concave with both endpoints equal to one. For threshold three the cube of $f_4(h,2)/f_4(h,1)$ is $\tfrac98(1-1/(h-1)^2)$, at least one for $h\ge4$. For threshold four the fourth power of $f_5(h,2)/f_5(h,1)$ is $\tfrac{256}{120}(1-1/(h-1)^2)(1-2/(h-1))$, at least one for $h\ge5$. Thus indices two and three cover all needed maxima there. Either calculation includes the constant sequence when $h=t+1$.

[Exact checks of the rank alternatives, constants and an attaining construction](check_joint_readout_distortion.py)
