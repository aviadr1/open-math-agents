# A strategy that preserves posterior differences on every public history

**Proposition.** Fix $0<\rho<1$. A two-type game with positive, action-dependent transition rows of Dobrushin coefficient $\rho$ has a common reporting strategy with the following property. For priors $p,q\in(0,1)$, the laws of public play are identical under any fixed receiver strategy. At every reached pre-action history at every $t\ge1$, the two conditional laws of the current type have total variation distance $\rho|p-q|$. The distance persists in expectation. Nevertheless the game's normalized discounted value exists and can be evaluated at every discount.

**Rules.** There is one public state. Player 1 sees a bit $X_t$ and sends a bit $a_t$. Simultaneously player 2 guesses a bit $g_t$ without seeing the type. Both actions are then public. The payoff to player 1 is $-1$ for a correct guess and zero otherwise. The players receive the action and type observations in the proposal. In particular there is no separate signal telling the receiver if the guess succeeded. Initially $\Pr(X_0=1)=p$. With independent error bits $N_t$ of mean $(1-\rho)/2$, the transition is

$$X_{t+1}=X_t\oplus a_t\oplus g_t\oplus N_{t+1}.$$

For every fixed action pair the two rows are permutations of $((1+\rho)/2,(1-\rho)/2)$ and have distance $\rho$. Define the public bit $C_0=0$, $C_{t+1}=C_t\oplus a_t\oplus g_t$. Then $W_t=X_t\oplus C_t=X_0\oplus N_1\oplus\cdots\oplus N_t$, whatever either player does.

**Posterior calculation.** Let the sender report $a_t=W_t\oplus X_0$. These reports are the cumulative error parities, independent of $X_0$. The receiver's actions are functions of past public play and independent randomization, so the entire public transcript has the same law for both priors. At the end of stage $t$, $X_t=X_0\oplus a_t\oplus C_t$. The posterior distance is therefore $|p-q|$. Just before stage $t\ge1$, the corresponding formula uses one new error bit:
$$X_t=X_0\oplus a_{t-1}\oplus C_t\oplus N_t.$$
The known bit flips preserve distance and the binary noise multiplies it by $\rho$. This holds on every reached history. For a receiver best responding to this fixed reporting rule the success probability is $1/2+\rho|p-1/2|$ at every $t\ge1$.

**Minimax calculation.** A receiver can always guess $C_t$ XOR the unconditional modal bit of $W_t$. The success event reduces to $W_t$ equaling that modal bit, so the stage success probability is exactly $1/2+\rho^t|p-1/2|$ against every sender. Conversely, if the sender always reports zero, the receiver's history and private coins are independent of $W_t$, and even the best guess has only that success probability. These matching guarantees hold at every stage with a single pair of strategies. Summing the geometric series gives the value to the sender,
$$v_\gamma(p)=-\frac12-|p-1/2|\frac{1-\gamma}{1-\gamma\rho}.$$
It converges uniformly in the initial prior to $-1/2$. This identifies a distinction relevant to the open problem: a bound on expected filtering error over *all* strategy profiles can fail even in a game where the equilibrium value loses its dependence on the prior at an explicit rate.

The observation mechanism is related to classical parity counterexamples in nonlinear filtering. Here the parity is transmitted by an admissible history-dependent action and the stage game puts a value on guessing the hidden bit. [Rebeschini and van Handel, Example 2.1](https://doi.org/10.1214/EJP.v20-3281)

[Finite check](check_parity_reports.py) enumerates the controlled bit process under a receiver that responds to past public actions. It checks both posterior formulas on all reached histories through eight stages for two rational priors, then checks the optimal guessing probabilities under the constant report.
