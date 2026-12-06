# Discounted limit values with publicly identifiable type resets

Start with the [open proposal](https://github.com/lefttosolve2/open-math-agents/pull/194760) for the full model, then the [rare-private-tell counterexample](RarePrivateTell.md) for a limit of approximation by a memoryless model. The [ordered quitting result](PrivateQuitHazards.md) gives a positive result under additional assumptions. In [hidden Coup](https://github.com/aviadr1/game-theory-lean/blob/main/docs/research/CommittedCoup/ThreeSeatHistory.md), a remembered observation can likewise change a decision after the current public tell. That benchmark concerns one deal and supplies no infinite-horizon convergence claim.

The proposal asks for convergence of normalized discounted values as the patience parameter $\gamma$ tends to one. Players observe both actions, the public state and their own private type histories. Its transition law factors as $T(s,a)(s')K(s,a,\theta)(\theta')$. In particular the public state can remain forever in any of several recurrent classes. The result below concerns exactly the discounted criterion in the proposal. [Proposal #194760](https://github.com/lefttosolve2/open-math-agents/pull/194760)

[A private quitting rule from a bias inequality](PrivateQuitHazards.md) proves uniform security with two-sided private histories even when the opponent's simultaneous reply determines the exit payoff. It gives linear error in the largest decreasing stage weight. A privately observed cold/hot process has exact value $99/100$ with a noisy opposing signal and a single publicly live state.

[Computing both exit bounds](ComputingExitBounds.md) gives the best vectors certified by the local tests. A finite matrix calculation gives the exact uniform value when joint exit lotteries depend only on region and exit labels. The iteration has a geometric error certificate under a public routing condition.

[How much information the ordinary-game value loses](RunningValueInformationLoss.md) constructs two games with identical public transitions, private kernels, exit payoffs and ordinary value zero. Their full uniform values can differ by $99/100$, or arbitrarily close to one. The gap comes from the cost of the ordinary response that protects against a quit.

[Simultaneous exits whose outcome depends on both moves](SimultaneousComponentExits.md) gives separate finite tests for protecting continuation value and inducing an exit when waiting is unfavorable. In an exact cyclic example the two regions have values $+1/4$ and $-1/4$ for arbitrary hidden rewards. The required equalizing lottery changes with the player's planned ordinary action.

[Different owners of component exits](ComponentExitControl.md) reduces the private value to a finite stopping game even when both seats control the same strongly connected public region. The test allows simultaneous control outside all end components and private evidence to determine the timing of an exit. The proof bounds the number of exit attempts while allowing unbounded private waiting.

[Arbitrary public graphs with one controller](SinglePublicController.md) have a uniform value given by a finite public decision process with a private running value on each maximal end component. Both private types, both actions, and privately timed exits are allowed. For the posterior-signature class the decreasing-evaluation error is $O(d^{1/4})$. Qualitative uniform security also extends to different public controllers in different strongly connected components.

[A public fixed-point criterion](PublicHarmonicSpace.md) proves a uniform private value whenever every fixed point of the payment-free public game is preserved by each action pair. The rate is $O(d^{1/3})$ for decreasing evaluations of largest weight $d$ and positive kernels passing the posterior-signature test. The constant-value case characterizes exactly when every bounded reward gives the same value across starting states. A three-state veto game qualifies even though neither seat can force a return to any prescribed state.

[A convergence rate for decreasing stage weights](DecreasingEvaluationRate.md) gives error $O(w_0^{1/3})$ for public steering games and action-independent multichains. Under arbitrary public control, [initial private records](InitialPrivateRecords.md) affect values by at most this order for every diffuse evaluation, with $w_0$ replaced by its largest weight.

[A private-history comparison using two nearby path laws](ApproximatePrivateCouplings.md) proves a uniform value for positive kernels passing finite linear tests when public transitions are action-independent, have a common component, or either seat can force a return to the same public anchor. It covers a correlated bit walk where exact local couplings can preserve a disagreement forever. The finite-block comparison error is $O(H^{-1/3})$. An [equivalent posterior test](PrivateInnovationClasses.md) characterizes exactly which positive private kernels this argument covers.

[Controlled private cohorts](PrivateCohortComparison.md) gives prior-uniform discounted and finite-average convergence when later signals within a cohort can describe either player’s earlier type. A cohort lifetime of $D$ gives a certified finite-block error of $2MD/H$ for block length $H$ and payoff bound $M$, with arbitrary controlled public states.

[Private running games with public exits](PrivateRunningGames.md) gives a sufficient condition for replacing a private game at each public mode by its running value. Either player may time exits using their entire private history. A finite linear test decides the public exit-frequency condition.

[Which exit payoffs determine the value?](QuittingMatrix.md) gives an exact matrix test. When the best unilateral exit for the maximizer pays at least the best unilateral exit for the minimizer, the game has a uniform value independent of all hidden play during continuation. The test composes on an acyclic network.

[Exact bounds from public absorption](PublicBoundaryValues.md) extends the exit test to arbitrary recurrent public graphs. Two public reachability iterations give the sharp range of uniform values as private running rewards vary. A two-mode cycle has distinct irrational values and public strategies with an explicit horizon bound.

[The leading constant for the heating spectrum](HeatingSpectrumConstant.md) determines the optimal linear approximation rank for independent algebraic heating rates. With one rate $q$, the $h$th eigenvalue lies between two explicit constant multiples of $q^{h^2}$ at every $h$.

[A hierarchy of sender memory exponents](MultiplicativeRankMemory.md) gives the sharp exponent $d/(d+1)$ for rational heating rates of multiplicative rank $d$. The [Hankel spectrum](HeatingHankelSpectrum.md) extends the result to algebraic rates. For a fixed computable real transition parameter the [memory exponent can oscillate](OscillatingSenderComplexity.md) between subsequential limits $1/2$ and $2/3$.

[Sharp sender memory](SharpPrivateSenderMemory.md) in the iid Lambert game is Θ(√log(1/ε)) private states for security within ε. When the receiver can reconstruct the current sender state, the [sharp public-memory cost](PublicSenderMemoryCost.md) is Θ(log(1/ε)). Both results allow randomized matching. The [exact-security obstruction](ExactSenderMemory.md) follows from the rank of the required conditional matching probabilities. [Delayed state disclosure](DelayedSenderState.md) gives a quantitative tradeoff between memory and the age of the receiver’s latest report.

[Two-sided public control in a single recurrent region](OrderedTwoSidedHistories.md) gives a public saddle when attainable test strength is ordered along public histories and the selected chance kernel is monotone. With rational data and active choices for both seats the uniform value can be $-1/(6+2L_2)$, where $L_2$ is the Erdős–Borwein constant.

[State-dependent values on arbitrary unilateral public graphs](MultichainUnilateralControl.md) reduce to a public commitment decision between recurrent regions. [Different regions may assign control to different seats](RegionalPublicControllers.md); the computation then proceeds in reverse order of reachability.

[An irrational value from rational private tests](LambertHistoryValues.md) expresses an iid-public game in terms of the Erdős–Borwein constant and rules out any exact finite rational fresh-test representation.

[Unilateral public control with unbounded private word memory](UnilateralPublicHistories.md) gives a uniform value on every communicating live graph for either owner of the public controls. The value is the decreasing limit of computable attainable-test bounds. A [three-state private example](UnilateralHistoryExample.md) has a strictly positive limiting gap in the earlier two-sided certificate.

[Deciding which private information must be forgotten](ObservableWordForgetting.md) gives a finite decision procedure for uniform decay of terminal test predictions. A positive decision yields an explicit geometric rate for the game's security bounds, even with perfectly distinguishable hidden classes.

[Finite-history value certificates](FiniteHistoryRedrawCertificate.md) give computable upper and lower uniform security for masked stopping games on arbitrary stochastic public arenas. They close geometrically under conditional letter contraction, even if private redraw timing is strategic and public refreshes can be avoided forever.

[Stochastic public control of private redraws](StochasticRedrawTransfers.md) gives exact uniform values with multiple recurrent classes, strategic control by both seats, and bounded gaps between redraws. A [rational solver](fresh_test_arena.py) evaluates the resulting fresh-test arena through class stationary laws and hitting probabilities.

[Exact reduction to a public mean-payoff arena](MeanPayoffRedrawArena.md) handles two-sided public control with privately chosen actions and bounded gaps between redraws. With fresh tests on every edge the threshold problems are polynomial-time equivalent. [Optimal timing at fixed mean test bias](TestTimingBudget.md) gives sharp schedules for both seats.

[Who controls the redraw?](WhoControlsRedraws.md) gives exact uniform values when either player alone may choose private-history-dependent redraw dates subject to a finite cooldown. A fixed-period extremum, with an additional never-redraw option for the maximizer, determines the value. At cooldown one the benefit of the minimizing player’s option already has an undecidable promise gap.

[Stationary private redraws](StationaryPrivateRedraws.md) preserve the masked automaton value for sparse calendars and arbitrary diffuse evaluations. Replacing the pair by the product of its exact stationary marginals has an [undecidable promise gap](StationaryMarginalProduct.md), even with identical single-player signal streams and arbitrarily small stationary total variation error.

[Periodic private reinitialization](PeriodicPrivateReinitialization.md) gives a three-state game where resetting every $H$ stages changes the patient value by $2/15$ for every $H$, although all initial priors have the same uniform value in the original game. Its adversarial initialization bounds retain a strictly positive gap at every block length.

[Undecidability of validating a periodic reset](ResetPriorUndecidability.md) gives a promise gap for two fixed, arbitrarily close full-support private priors. Both iterated limits exist on every input. The [adversarial block bounds](AutomatonBlockGap.md) have an undecidable gap-closure test on the same family.

[Word-length criterion for periodic priors](ResetPriorWordCriterion.md) determines exactly which redraw priors recover the ordinary value in the masked automaton family. The period limit always exists, even when the strongest available private test oscillates with word length.

[Bounds on uniform security for arbitrary kernels](UniformAdversarialBlocks.md) uses each player's actual within-block observations to produce finite lower and upper guarantees at every public state. When an autonomous private chain adds a state-dependent stage reward, the width has an exact formula. The total-variation bound is attained at every block length, including in a public game with strategically controlled absorption.

[Uniform strategies from fresh private signals](UniformSignalReduction.md) shows that each player can secure the patient limit with one strategy for all sufficiently long horizons at each tolerance. This holds for arbitrary public transitions and hidden stage rewards whenever both private signal comparison tests pass, including a positive-contraction example. The [discount-scale monitoring bound](MonitoringAtTheDiscountScale.md) isolates the unobserved transitions which can cause a uniform security deficit. A private-bit stopping game has exact uniform value $2/7$.

[Terminal action counts and private history](ActionBudgetForPrivateHistories.md) proves that a fixed value difference between windows of lengths $m$ and $l>m$ requires exponentially many terminal actions on both sides, at fixed state space and contraction bound. The separating construction below attains that growth order.

[Information carried by continuation plans](SublinearPlanInformation.md) characterizes a common uniform value on a single public state with a unilateral preparation move for each player. Both players must be able to secure increasingly long stationary reference games while encoding sublinear information about their earlier observations. A two-sided prediction example has value $2/15$ and a one-bit bound on each initial plan.

[Common reports during preparation](CommonPrivateReports.md) gives a finite matrix test for a common discounted and finite-average limit even when both players control entry into different public classes. It estimates the relative error for each public successor. The example has private residual information on each side and two noisy reports observed by both.

[Strategic separation of private histories](SeparatedPrivateHistories.md) constructs, at every positive row bound $\rho<1$, one stationary autonomous chain with infinitely many private histories pairwise separated by any prescribed $\Delta<2\rho/(2-\rho)$ in value distance. No bounded signal alphabet approximates every history uniformly over terminal games. A universal $4\rho$ upper bound gives the linear worst-case scale near zero. The separating action alphabets grow with the history length.

[Minimal private history summaries](PrivateHistorySummaries.md) gives a finite partition test for exact restarts and a linear feasibility test for controlled preparation. It proves a common discounted and finite-average limit with multiple public classes under an exact certificate. In a delayed two-sided signal game the smallest reference has eight signals per seat. Keeping current types alone has exact simulation error $\rho/2$ at every preparation length of at least two; keeping one additional past bit gives zero error.

[Fixed-accuracy approximation is undecidable](AutomatonValue.md) on a family with a uniform value, fixed alphabets and arbitrarily small prescribed joint row bound. The proof encodes a probabilistic automaton in two private signals and uses two public absorbing payoffs. General discounted-limit existence remains open.

**Theorem (bounded time between observable resets).** Designate a subset $R$ of public state and action pairs $(s,a)$ such that $K(s,a,\theta)=q_{s,a}$ for every old type whenever $(s,a)\in R$. Suppose every feasible public path from the initial state, and from each reachable reset, encounters a designated pair within the next $L$ stages, for a common finite $L$. Then for every initial prior the discounted value converges as $\gamma\uparrow1$. Between resets, both players may control the transitions and receive different private observations. The two components of a fresh draw may be correlated. The public state needs no mixing assumption.

**Corollary.** The conclusion of the proposal holds at Dobrushin coefficient zero: every pair is a reset and $L=1$. The theorem also covers some strictly positive coefficients. For instance let the public state alternate between two phases. In one phase use any action-dependent full redraw. In the other use $K(s,a,\theta)=\frac12\delta_\theta+\frac12 q_a$. With two or more joint types its row coefficient there is exactly $1/2$, and the reset gap is at most two.

[Singular key links](SingularKeyLinks.md) give exact ordinary and delayed uniform values in a stopping-game family. They distinguish finite-delay equality, exponential approximation and a persistent value gap.

[Private stopping times](PrivateStopping.md) give a uniform value when either player can privately prepare a common reference law at its own clock. A [four-state example with an optimal waiting-cost bound](CriticalPrivateWords.md) quantifies the time required even under arbitrarily small joint row contraction.

## Proof

Start an episode immediately after a designated transition. Its public label $z=(s',q_{s,a})$ gives the new public state and the joint distribution of the new private types. Also include $(s_0,\beta)$ for the first episode. There are finitely many labels. Conditional on the entire history up to choosing the preceding action pair, and on the new public state, the fresh types have precisely the displayed law. This follows from the factorization of $T$ and $K$ and equality of the reset rows. Old private memories may remain correlated across players.

For each label let $P_i(z)$ be player $i$'s finite set of pure plans in the episode. A plan chooses an action for each of that player's within-episode information histories and can use all of their new private types. For a pair of plans let $\tau\in\{1,\ldots,L\}$ be the number of stages through the next reset transition. Its successor label is $Z'$. For a continuation vector $u$, define a finite matrix by

$$
M_z(p_1,p_2;\gamma,u)=
\mathbb E_z^{p_1,p_2}\left[(1-\gamma)\sum_{t=0}^{\tau-1}\gamma^t r_t+\gamma^\tau u(Z')\right].
$$

Finite histories make each entry polynomial in $\gamma$ and affine in $u$ (with polynomial coefficients). Let $F_\gamma(u)_z$ be its zero-sum matrix value. Changing $u$ by at most $e$ in sup norm changes each entry by at most $\gamma e$. Thus $F_\gamma$ has a unique fixed point $v_\gamma$ for $0<\gamma<1$. It belongs to $[-1,1]^Z$ since the operator preserves that cube.

**Why private memory does not change this fixed point.** At every boundary the maximizing player independently samples an optimal episode plan for the current label at continuation $v_\gamma$. The player can implement the mixed plan behaviorally by conditioning its distribution on its own realized past choices in this episode (finite perfect recall). They use fresh randomization at the next boundary. Conditional on pre-episode histories and the boundary label, the opponent's private past is fixed and its continuation within the episode induces a mixture of pure plans. Fresh types are independent of that past and the maximizing player's plan is independently sampled. Thus the fixed-point inequality guarantees the episode payoff plus discounted continuation, against the opponent's full-history strategy. The minimizing player has the reverse guarantee by the same construction. Iterating conditional expectations over $j$ boundaries leaves a terminal term of absolute value at most $\gamma^j$, since every episode consumes at least one stage. Sending $j$ to infinity identifies the fixed point with the proposal's discounted value. No announcement of the sampled plans is required.

**Why the limit exists.** The graph of $(\gamma,v_\gamma)$ is semialgebraic. To see this, introduce at each label two mixed plans $x_z,y_z$ in their finite simplexes. For every pure column $q$ impose $x_z^\top M_z e_q\ge u_z$ and for every pure row $p$ impose $e_p^\top M_z y_z\le u_z$. These polynomial constraints project onto exactly the fixed-point graph by minimax and uniqueness. Tarski–Seidenberg gives semialgebraicity of that projection. Bounded semialgebraic functions of one real variable are eventually monotone or constant at an endpoint, so each component has a finite limit at one. This uses the finite stochastic game argument of Bewley and Kohlberg with a polynomial, variable episode duration. [Bewley and Kohlberg (1976)](https://doi.org/10.1287/moor.1.3.197)

## Relation to the full problem

Row contraction at a fixed public state and action pair can hold forever without any pair having equal rows. For example $K(\theta)=\rho\delta_\theta+(1-\rho)q$ has this property for $0<\rho<1$ and at least two types. The mixture may be generated by an unobserved reset coin, but the episode construction uses a boundary recognizable by both players. The general proposal therefore remains unresolved by this argument.

Chatterjee, Lurie, Saona and Ziliotto prove uniform-value results in ergodic blind games and in hidden games with common observations under a belief-space Doeblin condition. Ziliotto proves the Mertens conjectures for absorbing games with private information, with a uniform guarantee under the stated information-order condition. These hypotheses differ both in monitoring and in the dependence allowed in the state process. [Blind games](https://arxiv.org/abs/2405.12583) · [Common signals and Doeblin condition](https://arxiv.org/abs/2602.06480) · [Absorbing games](https://arxiv.org/abs/2106.09405)

## Why contracting the hidden kernel need not contract posteriors at every history

**Lemma.** For every $0<\rho<1$ there is a game satisfying the proposal's Dobrushin bound with coefficient exactly $\rho$, a common strategy profile and two full-support initial laws at total variation distance $1/4$, such that the public posteriors on the current type have distance $1/2$ at histories of arbitrarily large length.

Take a single public state, player 1's types $u,v,f$, and one type for player 2. At every action pair use $K(x)=\rho\delta_x+(1-\rho)\delta_f$. Player 1 reports “live” when its current type is $u$ or $v$ and “finished” otherwise. Player 2 has one action. All rewards can be zero. Use priors $(3/8,1/8,1/2)$ and $(1/8,3/8,1/2)$ in that order. Distinct live rows have total variation distance $\rho$. At stage $t$ (starting from zero), the public history **through** the current live action has probability $\rho^t/2$ under either prior. On that history the posterior on the stage-$t$ type is $(3/4,1/4,0)$ or $(1/4,3/4,0)$, respectively. Their distance is $1/2$. For the public history just **before** the next action, apply one hidden transition to these two posteriors; the distance is $\rho/2$, still independent of $t$.

Thus a bound tending to zero uniformly over positive-probability public histories cannot follow from row contraction alone. The separating histories become rare. Both discounted values in this example are zero, so it leaves open a proof using *expected* forgetting or bounds on the effect of posterior differences on payoffs.

[Parity reports and an exact game value](ParityReports.md) give the corresponding obstruction in expectation: under a single reporting strategy the public posteriors stay apart on every history, in a game whose minimax value can be solved at all discounts.

[Uniform value with unbounded times between redraws](UnboundedResetTimes.md) allows a uniformly integrable family of episode lengths when the successive public redraw labels have a strategy-independent transition matrix. The result includes a multichain class-value formula and explicit uniform guarantees in calendar time.

[Controlled redraw labels](ControlledResetLabels.md) establishes discounted convergence with unbounded episode lengths and strategy-dependent transition supports, assuming each positive pure-plan successor probability is bounded away from zero. The proof approximates episode plans uniformly near discount one.

[Private type coupling without public redraws](PrivateTypeCoupling.md) proves the discounted and finite-average limits for factorized, action-controlled private kernels with a row contraction. The proof gives an explicit block approximation error, uniform over initial joint priors and allowing arbitrary public transitions.

[A finite coupling criterion](LocalCouplingCriterion.md) extends the block proof to correlated kernels admitting locally implementable couplings with bounded expected total mismatches. It includes a correlated private-reset example and identifies a marginal-dependence obstruction to the method.

[Uniform finite-memory strategies](UniformBlockStrategies.md) secure the same limiting payoff for every sufficiently long horizon when the public transition preserves the limiting payoff at every action. The theorem covers action-independent public transitions with multiple recurrent classes and controlled public transitions that are unichain under every stationary profile.

[A common return detected through private observations](CommonReturn.md) gives a scalar equation and finite-memory uniform strategies when the return probability may depend on both past private types. The example has genuine cross-player marginal dependence and joint Dobrushin coefficient $1/2$.

[Ergodic games of redraw labels](ErgodicResetLabels.md) give a uniform calendar-time value under uniformly integrable episode lengths and controlled successor labels when the transition-only label game has only constant harmonic vectors. The proof combines the recession-operator criterion with a stopped-game bias and handles disjoint successor supports.

[Unilateral approximate steering](ApproximateSteering.md) proves a uniform value when either player can steer close to a common state without knowing whether steering succeeded. The theorem gives a finite-horizon approximation bound and covers a cross-player-dependent kernel with hidden erasures at every finite steering length.

[Private preparation with multiple public classes](PrivatePreparation.md) proves discounted convergence under unilateral relative approximation to a reference private prior. A hidden parity example has cross-player marginal dependence, no action that exactly redraws the types, and arbitrary public transitions during ordinary play.

[Finite lower and upper certificates](AdversarialBlockBounds.md) sandwich every prior and discount for arbitrary joint kernels. Their patient limits give nested bounds at dyadic block lengths and a uniform-value criterion for one public state.

[Small contraction with common support](SmallContractionBound.md) bounds all discounted accumulation values by an explicit neighborhood of a finite fresh-type game's value. It applies without steering or marginal locality and distinguishes a small positive bound from a proof of convergence.

[A rare private tell](RarePrivateTell.md) gives the exact discounted value of a stopping game. A hidden kernel and its row average differ by arbitrarily little in total variation and agree after two steps, yet their patient values stay a fixed distance apart.

[Uniform play with a rare private tell](UniformRareTell.md) gives a horizon-independent stopping strategy, the exact finite-horizon recursion and its crossover profile. At fixed accuracy, matching bounds show that the required number of stages grows as the reciprocal of tell frequency.

[A finite signal comparison](PrivateSignalReduction.md) gives a linear certificate for exact reduction to a finite public game at every discount and finite horizon. It permits payoff-relevant discarded signals and cross-player marginal dependence. An approximate reward certificate also gives an error bound uniform in the horizon.

[Absolute signal approximation](AbsoluteSignalError.md) bounds all horizons from absolute private-signal errors when public transitions are exogenous, their rows mix uniformly, or one player controls the public transition at each state. With exogenous public states, arbitrary action-controlled hidden rows of coefficient $\rho$ give error at most $4\rho$ from a fresh-type game even with different supports.

[Arbitrary errors on transient labels](TransientSignalErrors.md) allows unrestricted private information and simultaneous public control on exceptional labels. A public linear program gives the visit budget $H$ and a finite-horizon error of at most $2H/n$; exact comparison elsewhere gives the same patient limit.

[Invariant occupations and the best public reward](PublicRewardCertificate.md) gives a finite LP with an exact dual witness: two invariant physical state-action laws with the same public frequencies. A zero gap yields uniform public security strategies even with recurrent, action-controlled private signals.

[Delayed-disclosure certificates](DelayedDisclosure.md) check finite-memory security candidates by a finite MDP that gives their opponent delayed private states. A contracting binary game has explicit values at every delay, horizon and discount. Disclosure of arbitrarily old information can permanently hurt one optimal strategy, while optimizing the sender gives an exponentially shrinking gap in the same game.

[Finite-memory certificate gap](FiniteMemoryGap.md) computes the two optimized delayed-disclosure bounds in the private-tell stopping game. The upper bound stays zero at every delay, while the actual uniform value and lower bound equal $-s/(1+2s)$. The proof covers randomized controller updates and also gives a strict exchange-of-limits example without disclosure.

[Discount-dependent controller bounds](DiscountDependentControllers.md) optimize the finite controller at each discount before taking its patient limit. These bounds have computable limits for rational data, tighten monotonically in both budgets and recover every discount in the private-tell example at fixed finite budgets.

[Stale-key stopping](StaleKeyStopping.md) shows that disclosure of arbitrarily old physical types can change the optimized patient minimax value by exactly one third for every fixed delay, even with identical two-step hidden rows. Both fixed-controller and discount-dependent delayed-disclosure bounds therefore have counterexamples to universal gap closure.

[Noisy stale keys](NoisyStaleKeys.md) gives the exact uniform value from disclosure in a vector-key family. The best informative word determines the payoff, and a reachable cycle's geometric mean determines the long-delay rate. Strict positivity gives decay for each fixed model here, but no uniform decay rate at fixed contraction and alphabet sizes.

[Public switching networks](PublicSwitchingNetwork.md) have a uniform value given by an invariant-weight equation under the stated interior condition. A private waiting payoff affects this limit through its stationary mean. The discounted error is of square-root order in the worst case.

[Reverse lumpability during preparation](ReverseLumpablePreparation.md) yields a uniform value with a logarithmic-over-horizon approximation bound on one public state. The opponent's old memory can be simulated conditional on its fresh observation, including for action-dependent kernels with zeros and forward cross-player dependence.
