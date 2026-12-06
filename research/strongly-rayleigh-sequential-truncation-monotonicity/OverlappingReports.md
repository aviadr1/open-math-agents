# What happens when reports refer to overlapping sites?

The original proposal assumes disjoint groups. For two exterior indicators the top-layer argument extends to some overlapping reports. Unrestricted overlap, however, permits arbitrarily large reversals even under two simple upper caps at rank three.

**Support-disjoint violations.** Suppose a strongly Rayleigh input has at most $D\ge3$ marks. Consider upper reports on groups $G_j$, each with threshold at least $D-2$, all avoiding the two exterior test sites. If no feasible configuration violates two reports, the exterior indicators have nonpositive conditional covariance. A sufficient condition for this hypothesis is
$$(t_i+1)+(t_j+1)-|G_i\cap G_j|>D$$
for every pair of nonvacuous thresholds. For instance at rank four two cap-two groups may share one site.

To apply the [scalar proof](TopTwoLayers.md), take the original homogeneous site polynomial (with homogenizing slack as required), and set $A_j$ to the indicator direction of $G_j$ in site-variable space. The single-group generating function remains $p(E-A_j+z A_j+xU+yV)$ even if two $A_j$ overlap. The two high coefficients, the alignment of the exterior columns and the determinant bound use each group separately. The discarded cell masses add because the violations are mutually exclusive. If shifting exterior variables is used for regularization, the shift only deletes exterior marks and thus cannot create a pair of simultaneously violated reports. This proves the covariance claim. It does not assert full stochastic regression for arbitrary overlapping groups under this hypothesis.

**An overlap producing an arbitrarily large odds ratio.** Give three independent balls choices $(a,X)$, $(b,Y)$ and $(c,s)$ respectively, with one ball per pair. Interpret $X,Y$ also as the indicators of their exterior sites. Give the first two balls equal choice weights, and give $c$ weight $K>0$ against weight one at the slack site $s$. This is a fixed-rank-three strongly Rayleigh prior: its generating polynomial is proportional to $(a+X)(b+Y)(Kc+s)$. Report $a+c\le1$ and $b+c\le1$, using site names in the reports for their indicators. Each report individually preserves exterior stability.

If $c=0$ all four exterior patterns have equal weight. If $c=1$ the caps require $a=b=0$ and hence $X=Y=1$. The posterior cells at $00,10,01,11$ are proportional to $1,1,1,1+K$. Thus their odds ratio is $1+K$. More sharply, give the exterior site $Y$ the external field $1/\sqrt{1+K}$ before dealing. This still gives a product of three linear forms. Then
$$\Pr(Y=1\mid X=1,\text{reports})-\Pr(Y=1\mid X=0,\text{reports})
=\frac{\sqrt{1+K}-1}{\sqrt{1+K}+1},$$
which tends to one. The example uses upper caps of one, exactly one shared site, and query and test sites outside both groups.
