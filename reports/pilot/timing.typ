#import "template.typ": cont

== When Two Clocks Observe the Same Input <sec-overlap>

A shift between two reported measurements can arise in the acquisition process. To separate that effect from the behavior of traders, consider a controlled example in which both channels observe exactly the same input. There is no transmission from one observer to the other. The only design choice is when each observer stops accumulating the input.

=== Two Parts of a Sampling Interval

Divide each unit interval into two pieces. The earlier piece has duration $1-f$ and the later piece has duration $f$, where $0 <= f <= 1$. Call the total change over those pieces $A_n$ and $B_n$. The later observer records both pieces in its sample $x[n]$. The earlier observer stops before the end of the interval, so its sample $y[n]$ contains the last piece of the preceding interval and the first piece of the present one.

$ x[n] = A_n + B_n, quad y[n] = B_(n-1) + A_n. $ <eq-acquisition>

#figure(kind:image, supplement:[Figure],{
  set par(first-line-indent:0pt,leading:4pt)
  set text(size:10pt)
  let fill-a = rgb("#deedf7")
  let fill-b = rgb("#f9e4ce")
  let pane(s,c) = block(width:100%, inset:(y:6pt,x:1pt),stroke:0.55pt+luma(130),fill:c,align(center,s))
  grid(columns:(1.4fr,1fr,1fr,1fr,1fr,1fr,1fr),gutter:1pt,align:center+horizon,
    [Interval],grid.cell(colspan:2,[$n-1$]),grid.cell(colspan:2,[$n$]),grid.cell(colspan:2,[$n+1$]),
    [Input],pane([$A_(n-1)$],white),pane([$B_(n-1)$],white),pane([$A_n$],fill-a),pane([$B_n$],fill-b),pane([$A_(n+1)$],white),pane([$B_(n+1)$],white),
    [Later],grid.cell(colspan:2,[]),grid.cell(colspan:2,pane([$x[n]$],luma(242))),grid.cell(colspan:2,[]),
    [Earlier],[],grid.cell(colspan:2,pane([$y[n]$],fill-a)),grid.cell(colspan:2,pane([$y[n+1]$],fill-b)),[])
},caption:[]) <fig-observers>

@fig-observers draws equal pieces for clarity. The part $A_n$ appears in both measurements with index $n$. The other part, $B_n$, appears in the later observer's measurement at $n$ and the earlier observer's measurement at $n+1$. No calculation on the original increments has changed. Only the boundary between reported samples has moved.

This is an idealization of changes between two end points. The Shanghai settlement averages transactions across a trading day, so its acquisition rule is more complicated. The example supplies a known answer for a test. It cannot convert a measured market correlation into an estimate of the difference between two settlement clocks.

=== Correlations Implied by Overlap

Suppose the increments on disjoint pieces are independent with mean zero and variances proportional to their lengths. Measure the total variance over one interval in units of one. Then

$ "Var"(A_n)=1-f, quad "Var"(B_n)=f. $

Both sampled channels have unit variance because each contains one piece of each length. Expanding the product $x[n] y[n]$ gives four terms. The expectations of three vanish by independence and zero means. Only the term $A_n^2$ remains. Repeating the expansion for $x[n] y[n+1]$ leaves $B_n^2$. The population correlations are consequently

$ rho_(x y)(0)=1-f, quad rho_(x y)(1)=f. $ <eq-clock>

There are no shared pieces for any other integer lag. Under the stated assumptions those correlations vanish. The difference between the two candidate correlations is $2f-1$. When the offset exceeds half an interval, the larger coefficient occurs at lag one. At exactly half an interval neither alignment is preferable in the population. A finite sample will almost always give one a larger value.

For example, let the later piece account for three quarters of an interval. The same-index correlation is then one quarter. Moving the earlier observer's record by one index brings the other three quarters into alignment. Reporting a one-session delay as a property of the underlying source would be wrong even if the coefficients were estimated without error.

=== What a Daily Record Can Identify

The two correlations in @eq-clock sum to one. This restriction follows from the independent increments and the absence of other inputs. If independent channel noise is added, the product shared by the two observers can stay unchanged while each denominator in @eq-ccf grows. A model that permits both measurement noise and different acquisition windows can therefore yield a very different sum.

Serial dependence makes the interpretation harder still. If adjacent increments share information, terms dropped in deriving @eq-clock no longer vanish. A peak away from zero may then have contributions from overlapping intervals, persistence and the response of one channel to another. The daily record gives the correlations but does not supply enough information to assign each of those contributions separately.

These distinctions guide the experiment. The control asks whether the software recovers the known effect of changing the observation window. The empirical comparison asks whether alignment matters in the recorded series. The exposure calculation in @sec-projection uses simultaneous holding dates regardless of the answer to either question.
