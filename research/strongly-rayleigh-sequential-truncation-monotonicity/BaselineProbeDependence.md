# How much initial probe dependence can separate simultaneous reports?

Take two binary probes $X,Y$ of a strongly Rayleigh prior and reports on disjoint groups away from them. Use the [simultaneous-failure graph](PairedViolations.md). Suppose its $m\ge1$ components are isolated single upper caps or pairs of full exclusions. If $X,Y$ are independent before the reports, their covariance after all reports is nonpositive. This is a binary-probe conclusion for arbitrary strongly Rayleigh inputs. For dependent probes the following bound gives a necessary condition for a reversal. It also applies whenever the failures can be divided into mutually exclusive increasing events and avoiding each event separately gives nonpositive probe covariance.

Write the prior masses at $00,10,01,11$ as $a,b,c,d$, and $\theta=ad/(bc)\le1$. Assume all four masses are positive. Otherwise either a diagonal cell is absent, which rules out a reversal, or $bc=0$ forces $ad=0$ by negative correlation. For component $i$ let $a_i,b_i,c_i,d_i$ be its **conditional failure probabilities** in these four cells, and use $A,B,C,D$ for the respective sums. Distinct components cannot fail together, so the accepted masses are $a(1-A), b(1-B),c(1-C),d(1-D)$. The sign of their covariance is the opposite of the sign of
$$
S=(1-B)(1-C)-\theta(1-A)(1-D).
$$
If $D=1$ the double-occupancy cell is lost, and $S\ge0$. Otherwise
$$
S\ \ge\ \sum_{i\ne j}(b_i-d_i)(c_j-d_j)
             -(m-1)(1-\theta)(1-D). \tag{1}
$$
In particular independent probes ($\theta=1$) retain the required sign. More generally the sum of products on the right can certify a nonpositive covariance even at $\theta<1$. A strict positive covariance requires that sum to be strictly smaller than the second term. All quantities in the test come from the original four-cell law and one component at a time.

**Proof.** Each failure is increasing on sites away from the probes. After conditioning on $X=1$, negative association between $Y$ and the failure gives $b_i\ge d_i$. Conditioning on $Y=1$ gives $c_i\ge d_i$. The strong Rayleigh property holds under either pinning. Avoiding one failure component gives nonpositive covariance by the single-cap or two-full-exclusion result. Hence
$$
(1-b_i)(1-c_i)\ge\theta(1-a_i)(1-d_i).
$$
[Conditional negative association](https://arxiv.org/abs/0707.2340) · [Single-cap theorem](SingleCapStronglyRayleigh.md) · [Two full exclusions for arbitrary strongly Rayleigh priors](TwoCountDeterminantalReduction.md)

Set $L_i=(b_i-d_i)(c_i-d_i)\ge0$ and $e_i=a_i+d_i-b_i-c_i$. On expansion the last display says
$$
L_i+(1-d_i)e_i\ge-(1-\theta)(1-a_i)(1-d_i).
$$
Multiply by $(1-D)/(1-d_i)\le1$ and use $L_i\ge0$ to conclude $L_i+(1-D)e_i\ge-(1-\theta)(1-a_i)(1-D)$. For the full table one has the identity
$$
S=\sum_{i\ne j}(b_i-d_i)(c_j-d_j)
  +\sum_i[L_i+(1-D)e_i]+(1-\theta)(1-A)(1-D).
$$
Summing the component bounds proves (1), since $\sum_i(1-a_i)-(1-A)=m-1$.

**Sharpness for these scalar hypotheses.** Take $m\ge2$, $0<t<1/m$, and a probe table proportional to $(1,1,1,1-t)$, so $\theta=1-t$. Conditional on any pattern except $11$, choose failure label $i$ with probability $t$ each and choose no failure with probability $1-mt$. At $11$ choose no failure. Thus $a_i=b_i=c_i=t$, $d_i=0$ and all one-component inequalities are equalities. Avoiding all failures gives posterior odds $(1-t)/(1-mt)>1$. In fact $S=-(m-1)t(1-mt)$ and equality holds in (1). The coefficient $m-1$ is optimal even to first order as $t\downarrow0$. This abstract table establishes exactly what the scalar proof can certify. Realizability of such tables by strongly Rayleigh inputs with the indicated caps would require additional structure. [Lean check of the finite-component bound and the sharp family](BaselineProbeDependence.lean)

For a search over full exclusions, these results distinguish two necessary sources of a witness. A determinantal witness needs a vertex of degree at least two by the [matching theorem](PairedViolations.md). In the larger strongly Rayleigh class a binary witness on a matching needs a strictly negatively correlated probe pair before the reports, and its four conditional failure profiles must satisfy the strict obstruction in (1).
