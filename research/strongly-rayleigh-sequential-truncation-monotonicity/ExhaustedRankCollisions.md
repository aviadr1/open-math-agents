# Paying for simultaneous full-hand failures at exhausted rank

Fix a homogeneous determinant basis law of rank $D$ and two exterior probe columns. Impose full exclusions on any number of disjoint nonempty reported groups. Assume every feasible simultaneous failure of two groups exhausts all $D$ marks. For instance, take any number of $m$-site groups at rank $2m$. Discard vacuous reports. Assume the background columns (all columns except the probes) span the row space, whiten them to have sum of outer products $I$, and let $H$ be the plane spanned by the two transformed probe columns $u,v$. Dependent probes cannot give a positive reversal. A singular background gives zero unrestricted empty-probe mass, which also rules out a reversal.

**Theorem.** Draw an edge for every feasible simultaneous failure. Delete an edge if the orthogonal projections of **both** its reported spans onto $H$ have rank at most one. If the remaining graph has maximum degree at most one, the posterior probe covariance is nonpositive. In particular *every pair* of reported groups may fail together, in any number of groups, if each span projects to at most one probe direction. The test allows arbitrary interactions among the groups away from $H$. This is a fixed-pair theorem. The [full regression result](PairedViolations.md) for a matching of feasible failures allows an arbitrary increasing exterior test.

**One group.** For group $i$ let $p_i$ be the squared volume of its whitened columns, $S_i$ the compression to $H$ of the orthogonal projection onto their span, and $E_i$ the event that the group is fully selected. For the empty-probe cell, inserting one unit probe, and inserting two orthonormal probes, the losses have the form
$$
a_i=p_i,\qquad B_i=p_i(I-S_i),\qquad c_i=p_i\det(I-S_i).
$$
Here a single probe $w$ loses $w^*B_iw$. To obtain these expressions expand the determinant with every reported column already selected. Its squared volume factors out, leaving the determinant on the orthogonal complement of its span. In particular $P_i=B_i-c_iI$ is positive semidefinite by the eigenvalues of $I-S_i$ lying in $[0,1]$. [Volume and projection formulas](TwoFullBlocks.md)

**An edge whose endpoints each see at most one probe direction.** Write $g_{ij}$ for the squared volume of the two groups' concatenated columns, zero if they are dependent. This is their entire joint loss, all in the empty-probe cell. Feasible simultaneous failure here requires their sizes to add to $D$. Write $S_i=s_i h_i h_i^*$ for unit $h_i\in H$ when the compression has rank one, with $s_i=0$ allowed. Then $P_i=p_i s_i(I-h_i h_i^*)$. On such an edge
$$
g_{ij}\le p_ip_j s_i s_j(1-|h_i^*h_j|^2)
=\det(P_i+P_j)-\det P_i-\det P_j. \tag{1}
$$
Indeed, after extracting volumes $p_i,p_j$, choose an orthonormal basis of either span with just one column projecting nontrivially onto $H$. Its projection is $\sqrt{s_i}h_i$ up to phase. The other $D-2$ columns of the combined two bases belong to $H^\perp$. Expansion along the two rows of $H$ gives the projected two-column determinant times the determinant of those $D-2$ columns in $H^\perp$. The latter has absolute value at most one by Hadamard. A zero compression makes the combined determinant zero. The last identity in (1) is the Gram determinant of two lines on the plane, applied to their perpendicular lines.

**Combining all edges.** Use the components $g$ of the remaining matching, isolated vertices included. Denote by $a_g,B_g,c_g$ the losses for the union of failures in $g$. They are the sums of the corresponding single-group quantities, except that $a_g$ subtracts the internal pair volume at a paired component. Set $P_g=B_g-c_gI=\sum_{i\in g}P_i$ and $e_g=a_g+c_g-\operatorname{tr} B_g$. As in the [matching proof](PairedViolations.md), avoiding this one component gives
$$
\det P_g+(1-c_g)e_g\ge0
$$
by the one- or two-full-exclusion theorem on the orthonormal eigenprobes of $B_g$. No triple failure is possible, because two feasible violations exhaust the rank. Across components the only corrections to adding the losses are therefore the pair volumes in the empty-probe cell. The surviving normalized masses are $A,u^*Qu,v^*Qv,C\|u\wedge v\|^2$, where
$$
A=1-\sum_g a_g+\sum_{\rm cross} g_{ij},\qquad
Q=I-\sum_g B_g,\qquad C=1-\sum_g c_g .
$$
Here the cross sum runs over unordered pairs in different components with feasible joint failure. In particular $0\le C\le1-c_g$. Put $M(P,R)=\det(P+R)-\det P-\det R$ on Hermitian two-by-two matrices. This is bilinear and nonnegative on positive semidefinite arguments. The identity
$$
\det Q-AC=\sum_g(\det P_g+C e_g)
+\sum_{g<h}M(P_g,P_h)-C\sum_{\rm cross}g_{ij}
$$
has nonnegative right side. Each bracket is nonnegative by the component inequality and $\det P_g\ge0$. Every cross edge satisfies (1), and bilinearity allocates a different mixed term to each pair. The Gram identity finishes the probe comparison.

The same proof allows deleting an edge whenever the computed scalar inequality $C g_{ij}\le M(P_i,P_j)$ holds, even at two-dimensional projections. A strict reversal thus requires *two incident edges* each violating this scalar test. In particular, at rank six with cap-two triples, the proposed witness must contain three distinct triples exhibiting this obstruction for its chosen probes. No joint determinant representation for an arbitrary strongly Rayleigh input is assumed.

**Example with a complete failure graph.** In six dimensions, for distinct integers $z$ give group $z$ the three columns $e_1+ze_2+e_3$, $e_3+ze_5$, $e_4+ze_6$. Include six identity columns as unused background. Before whitening let $T$ be the sum of all background outer products and use $Te_1,Te_2$ as the probes. After whitening, the rank of the projection of each group onto the probe plane equals the rank of its first two unwhitened rows, since the probes transform to $T^{1/2}e_1,T^{1/2}e_2$. This rank is one. Every pair of triples is independent: its projected two-column determinant in the first two rows is nonzero, and the remaining four-column determinant on the last four rows is nonzero. All pairs can therefore fail together despite the regression sign. The [exact enumeration](check_exhausted_rank_collisions.py) tests this example with four reports and checks all six pair volumes.
