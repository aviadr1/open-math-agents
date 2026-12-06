# How much exterior information can one replacement preserve?

Work with the equal-rank families of [adjacent reported spans](CompressingAdjacentSpans.md). In whitened coordinates their total covariance is the identity on their range, and the loss from accepting only deals where no group saturates is a positive matrix $G$ on the span $L$ of their volume vectors. Write $r=\operatorname{rank}G$ and $0<\tau=\operatorname{tr}G\le1$. All vectors in $L$ are decomposable. Every single replacement of weight $q\in[0,1]$ in a unit direction $z\in L$ is physically feasible: its reported columns have covariance $q^{1/m}\Pi_{U(z)}$, and unused columns complete the original total covariance. Allowing $q$ to vary gives a stronger bound on the number of observable quantities that one replacement can preserve.

## Exact exterior law under every extension

For a real input family and arbitrary **real** exterior columns, the least number of branches needed to reproduce all exterior pattern masses, allowing a complex single full exclusion in each branch, is $\lceil r/2\rceil$. With arbitrary complex exterior columns the minimum is $r$, also for a complex input. Requiring all replacements to be real for a real input and real extensions likewise requires $r$. Each branch keeps the total family covariance fixed. Draw its lottery before observing acceptance.

For a real input the exterior loss forms $H_J$ are real symmetric. Diagonalize $G$ over the reals. For two orthonormal eigenvectors $u,v$ with eigenvalues $a,b>0$, set
$$
z=(\sqrt a\,u+i\sqrt b\,v)/\sqrt{a+b}.
$$
The real part of $(a+b)zz^*$ is $auu^*+bvv^*$. Give this branch probability $(a+b)/\tau$ and physical weight $\tau$. Use the same formula with $b=0$ for an unpaired eigenvalue. The averaged losses agree for every real $H_J$. All unrestricted masses agree branch by branch. Averaging the accepted masses *before* normalizing therefore gives the entire conditional law whenever acceptance has positive mass. With complex tests keep one eigenvector per branch.

For necessity, choose any unit $w\in L$ over the field of the exterior and insert as exterior columns an orthonormal basis for the ambient orthogonal complement of its $m$-plane. Selecting all those columns leaves exactly $m$ places for the family. The measured loss is $w^*Gw$, by the maximal-minor formula. Hence a replacement valid for every extension must give the same quadratic form on $L$, even if it uses directions outside $L$. A single complex direction has complex rank at most one after compression to $L$. On real vectors its real quadratic form has rank at most two, since it is the sum of the squares of its real and imaginary linear forms. A real direction contributes at most one. Ranks are subadditive under mixing, giving the three lower bounds.

## Five real observables or three complex-input observables

For a fixed exterior, prescribe $k$ real-valued linear statistics of its **unnormalized accepted pattern masses**. One complex single report preserves all $k$ exactly for $k\le5$ on real inputs (including real exterior columns), or for $k\le3$ on complex inputs. In particular a real instance can preserve all four cells of a two-probe table and a fifth statistic with one physical report. A prescribed statistic may incorporate other reports, by assigning zero to patterns that violate them.

To prove this, restrict the $k$ linear loss forms to the support of $G$. On a support of dimension $s$, the variable positive matrix has $s(s+1)/2$ real symmetric parameters or $s^2$ Hermitian parameters. Whenever this number exceeds $k$, choose a nonzero self-adjoint perturbation orthogonal to the $k$ forms. Choose its sign to have nonpositive trace. It then has a negative eigenvalue, so moving in that direction from the current positive definite restriction reaches the positive semidefinite boundary at finite positive distance. This preserves the $k$ evaluations and weakly decreases trace. Repeat on the smaller support. This is the elementary rank-reduction argument for semidefinite feasibility. [Pataki, 1998](https://pubsonline.informs.org/doi/10.1287/moor.23.2.339)

At $k\le5$ the final real matrix has rank at most two. The preceding complex-vector construction matches its real quadratic form with one physical report of weight equal to its trace. At $k\le3$ the final complex matrix already has rank at most one. In either case the trace is at most $\tau$, so even a changed weight is feasible. A zero matrix means the report never fails and can simply be omitted. If the replacement must retain exactly the original weight, include trace as an additional equality; this gives four real or two complex-input observables.

## Sharpness from physical exterior patterns

For real inputs, take three rank-two groups, one on each coordinate plane in dimension three, with a separate copy of each site and whitened columns $e_j/\sqrt2$. Their total covariance is the identity. Identify the volume lines with their coordinate normals in the Hodge basis. The loss is $G=I_3/4$. Add six real exterior columns in directions
$$
e_1,\ e_2,\ e_3,\ e_1+e_2,\ e_1+e_3,\ e_2+e_3.
$$
Selecting each of these alone and excluding the other five gives the six directional evaluations of the real loss matrix. The first three fix the diagonals and the last three fix the off-diagonals. A real rank-three matrix is required. One complex direction has real rank at most two, even with free weight. Thus six actual exterior cell masses can require two branches. If the weight is fixed, the trace supplies the third diagonal and five of these cells suffice for the obstruction.

For complex inputs use two rank-two groups with whitened columns $(e_1/\sqrt2,e_2)$ and $(e_1/\sqrt2,e_3)$ in dimension three. The total covariance is the identity and the loss is half the identity on the two-dimensional span of the two normals. Use both coordinate normals, their sum, and their sum with relative phase $i$ as four exterior probes, again measuring the four singleton patterns. Their evaluations fix both diagonals and both parts of the off-diagonal on that two-space (conjugating the probe convention only reverses the sign of the imaginary measurement). No rank-one compression has this restriction. These examples show that the five and three bounds are sharp with free physical weight.

[Exact comparison of all 64 exterior patterns in a rank-six example](check_real_report_compression.py)
