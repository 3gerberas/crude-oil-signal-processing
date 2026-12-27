=== Following a Change Through the Filter

Suppose two instruments report an initial price of 100. A single change raises the price to 102 and it then stays there. The first instrument records the new price on session 1. The second has already closed its observation window and first reports the new price on session 2. Write $g=ln(102/100)$ for the size of the change. The dash in @tab-example means that the preceding sample is unavailable.

#figure(
  text(size:10.5pt,table(
    columns:(1.9fr,)+(1fr,)*6,align:(left,)+(center,)*6,
    table.header([Session $n$], [0],[1],[2],[3],[4],[5]),
    [First price],[100],[102],[102],[102],[102],[102],
    [Second price],[100],[100],[102],[102],[102],[102],
    [First return $x$],[—],[$g$],[0],[0],[0],[0],
    [Second return $y$],[—],[0],[$g$],[0],[0],[0],
    table.hline(),
  )),caption:[],
) <tab-example>

At zero lag the five return pairs have no simultaneous nonzero values. Their uncentered product sum is zero. Both means, however, are $g/5$. Subtracting the means makes the product sum $-g^2/5$. Each centered sum of squares is $4g^2/5$, giving

$ C_(x y)(0) = (-g^2/5)/(4g^2/5) = -1/4. $

A negative sample coefficient has appeared even though both instruments recorded the same increase. At lag one, the first four values of $x$ line up with the last four values of $y$. Both vectors are now $(g,0,0,0)$ and the coefficient is one. Only the pairing has changed.

There is a third possible outcome. Suppose session 2 is flagged because the second instrument changed contracts. The mask removes that row from consideration. All remaining values of $y$ are zero, so the denominator vanishes. A program that replaced this result with zero would report an apparent absence of association. A program that simply joined the remaining rows would change the length of a session. The implementation preserves the indices and rejects the coefficient. This example also explains why a test on the sample count alone cannot verify the calculation.
