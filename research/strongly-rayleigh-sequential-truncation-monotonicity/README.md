# Which block caps preserve negative regression?

The proposal asks whether, after observing upper bounds on some block counts, a larger count in a new block stochastically lowers the vector of the other unobserved counts. Stochastic order here tests **every** increasing function of that vector. Two families admit proofs by existing probability theorems. [Proposal #194765](https://github.com/lefttosolve2/open-math-agents/pull/194765)

## 1. Arbitrary strongly Rayleigh laws and caps of zero, one, or full block size

**Theorem.** Allow any number of disjoint capped blocks. If each cap is zero, one, or the size of its block, the proposed regression inequality holds for every strongly Rayleigh prior. This covers the full question at block size two, even for dependent blocks with asymmetric coordinates.

**Proof.** Write the generating polynomial with all variables in a capped block identified as one variable $z$, obtaining $P(z,y)=\sum_j P_j(y)z^j$ with $y$ indexing the exterior. Identification preserves stability. Removing the block while keeping outcomes of count zero gives $P(0,y)$. Accepting every count gives $P(1,y)$. For cap one the exterior polynomial is

$$
P_0(y)+P_1(y)=\left.\partial_z[(1+z)P(z,y)]\right|_{z=0}.
$$

Multiplication by $1+z$, differentiation and real specialization each preserve real stability up to the zero polynomial. Coefficients remain nonnegative. At any positive-probability final event the retained polynomial is nonzero at every step. Iterating and normalizing therefore gives a strongly Rayleigh law **on the surviving coordinates**. This elimination uses the fact that the test function ignores the capped blocks. [Borcea, Brändén and Liggett, §§3–4](https://arxiv.org/abs/0707.2340)

Let $I$ be the new block whose count is observed. Symmetrize its coordinates, leaving all exterior coordinates fixed. This preserves stability by diagonalization and polarization in $I$, and preserves the joint law of $(X_I,\omega_{I^c})$. Now fix all but one bit in $I$ to a pattern with $c$ ones. Conditional on the last bit being zero or one, the exterior has exactly the law given $X_I=c$ or $c+1$, respectively, by exchangeability. In the law conditional on the fixed pattern, negative association between the last bit and any increasing exterior function gives the required order. The conditioning pattern has both extensions whenever the two levels have positive mass. Finally the pgf of $X_I$ alone is real-rooted with nonnegative coefficients (specialize the exterior at one). Its nonzero coefficients have interval support, by factoring into monomials and linear factors with strictly negative roots. Chaining adjacent comparisons proves the assertion for every pair of positive levels. Composing with block sums gives precisely the proposal's test functions. [Borcea, Brändén and Liggett, Corollary 4.7 and Theorem 4.9](https://arxiv.org/abs/0707.2340)

**Where this proof stops.** With three capped bits and cap two, take the normalized product of three independent factors $(z_j+y_j)/2$. The exterior polynomial after setting all $y_j=u$ and applying the cap is proportional to $u^3+3u^2+3u$. Its quadratic factor has discriminant $-3$. Hence the exterior need not be strongly Rayleigh. This example rules out using stability closure for the next cap. It leaves the proposed stochastic order undecided.

## 2. Weighted fixed-size decks at every cap

**Theorem.** Mark positions by independent Bernoulli draws conditioned on exactly $K$ successes. Permit different success odds at each position. The regression inequality holds for arbitrary disjoint block caps, positive conditioning masses, and every increasing exterior test function. In particular this covers a uniformly shuffled deck with a fixed number of copies of one role. Undealt positions may form an additional unconstrained block ignored by the test.

**Proof.** Before conditioning on $K$, let $Y_j$ be the independent block counts. Each has a log-concave mass sequence with interval support, since its generating polynomial is a product of Bernoulli linear factors (Newton's inequalities suffice). Imposing the separate caps preserves independence and truncates each affected mass sequence to an interval, preserving log-concavity. Fix the query count $Y_i=c$. Under the fixed-total law, the remaining vector now has exactly the law of these independent, possibly truncated variables conditioned on their sum being $K-c$. The discrete Efron monotonicity theorem makes the expectation of any increasing function of that vector nondecreasing in its sum. Increasing $c$ decreases $K-c$. This proves the claimed order, including for a function that ignores every capped coordinate. Deterministic bits merely translate counts. [Efron, *Increasing Properties of Pólya Frequency Function*](https://doi.org/10.1214/aoms/1177700288) [Discrete formulation, §6](https://arxiv.org/abs/1404.5886)

This is a fixed-total specialization of Efron's theorem. A stochastic comparison of signals alone does not determine a player's challenge incentives. For the probability question, any counterexample must use a law outside this deck family and at least one nonvacuous cap of two or more.
