#import "template.typ": num, longdate, where, cont

#let Cov = math.op("Cov")
#let Var = math.op("Var")

= Oil Markets and Econometric Foundations <app-theory>

This appendix gives the market conventions behind the data, the economic interpretation of a persistent gap and the derivations used in the supplementary tests. The signal definitions and data sources appear in @ch-background.

== Crude Oil Markets <sec-benchmarks>

=== The Strait of Hormuz <sec-event>

Oil loaded inside the Persian Gulf can leave by sea only through the Strait of Hormuz. The Strait lies between Oman and Iran and connects the Persian Gulf with the
Gulf of Oman and the Arabian Sea. It is deep and wide enough for the largest crude oil tankers
in the world. A tanker loading at a terminal inside the Gulf must therefore pass through it to
reach a buyer elsewhere @eia2026chokepoints.

*Volume of oil.* The United States Energy
Information Administration (EIA) reports that total oil flows through the Strait averaged
20.9 million barrels per day (mb/d) in the first half of 2025. Of that total, 14.7 mb/d was
crude oil and condensate, a very light liquid produced with natural gas, and 6.1 mb/d was
petroleum products. In proportion, the total is equivalent to about 20 percent of global
petroleum liquids consumption and one quarter of the oil traded by sea. Saudi Arabia moves more
crude oil and condensate through the Strait than any other country. Oil is not the only cargo:
the Strait also carries liquefied natural gas (LNG), mostly from Qatar, which makes up over 20 percent of global LNG trade @eia2026chokepoints.

*Destination.* Most of the oil that passes through the Strait goes to Asia. In the first half of 2025,
89 percent of the crude oil and condensate went to Asian markets, and China, India, Japan and
South Korea together took 74 percent @eia2026chokepoints.

*Routes around the Strait.* Two pipelines can carry oil out of the Gulf by land: the East-West line of Saudi Arabia and the Abu
Dhabi line of the United Arab Emirates. Together they could move about 4.7 mb/d
@eia2026chokepoints. That is less than a quarter of the flow through the Strait, so rerouting
alone cannot replace the passage.

=== The 2026 Closure

In 2026 Iran effectively closed the Strait to shipping, during its war with the United States
and Israel. The war began on February 28, 2026, when the two countries started military operations against Iran
#cite(<tchilinguirian2026brentdubai>, supplement: [p. 40]). The EIA dates the effective closure
of the Strait from that day @eia2026steo. The closure was declared two days later. On March 2
Ebrahim Jabari, an adviser to the commander-in-chief of the Islamic Revolutionary Guard Corps
(IRGC), said according to Iranian state media that the Strait was closed. He added that the
Guards and the navy would set ablaze any ship that tried to pass @aljazeera2026closed. On
March 4 an official of the IRGC navy said that the Strait was under the complete control of
Iran's navy, and the IRGC claimed that more than ten oil tankers had been targeted
@aljazeera2026control. In its first days, then, the closure was a declaration by Iran
backed by the threat and, by the IRGC's own account, the use of force against shipping.

*Loss of shipping and output.* The closure left ships idle and cut the output of the Gulf.
By March 4 about 3,200 ships were idle inside the Gulf and about 500 were
waiting outside it @aljazeera2026control. The crude production
of the member states of the Gulf Cooperation Council (GCC) fell from 19.1 to 11.1 mb/d between
February and March 2026, and their exports of crude and refined products fell by 48 percent
#cite(<fattouh2026shock>, supplement: [p. 16]). The EIA offers a second gauge of the loss. It estimates that output shut in by the closure peaked at 11.2 mb/d in May
@eia2026steo. This is a different measure from the fall in GCC production above.

*Steps toward reopening.* A ceasefire on April 8 eased the closure only in part: Iran
declared the Strait open on conditions, and shipping stayed mostly halted
@mertzanis2026inflation @fattouh2026shock. On June 18 the United States
and Iran signed a memorandum of understanding to end the conflict and open the Strait
@eia2026steo. @tab-chronology in @sec-chronology lists the events of the study period by date, including those after the memorandum.

=== Crude Oil Benchmarks

*Grades.* Crude oils differ in density, from light to heavy, and in sulfur content, from sweet to sour, and each type is called a grade. Light sweet grades normally trade above heavy sour ones
@fattouh2010dynamics.

*Benchmarks.* Sellers usually price a crude against a widely traded reference price, the benchmark. They quote it at a premium or a discount to the benchmark, so it needs no price of its own. One crude can even be priced off different benchmarks for different buyers. In
1990, for example, the same Saudi crude was sold to Europe priced off Brent and to East Asia
priced off the average of Dubai and Oman @weiner1993reply. This thesis compares three
benchmarks, Brent, WTI and SC, and @tab-benchmarks in @sec-contract-terms sets them side by side.

*Brent.* Two related prices are called Brent. The first, Platts Dated Brent, is an assessment of
physical crude by the price-reporting agency Platts (@sec-spot-prices), which calls it the world's
most widely used physical crude oil benchmark, and
its basket holds six streams: five from the North Sea and, since May 2, 2023, WTI Midland, the
first stream from outside it @spglobal2023midland. The second is the Brent futures contract,
which traders use to hold a position in the price of Brent (@sec-contract-terms).

*WTI.* The American benchmark is close to Brent in quality, light and sweet, but it is delivered inland, at the hub of Cushing in Oklahoma @pasula2023benchmark.

*SC.* Crude oil futures have traded on the Shanghai International Energy Exchange (INE) since
#longdate("sc_first_date") @di2021shanghai. The contract was launched to build an Asian
benchmark for medium sour crude, and it is priced in Chinese yuan @yang2020transmission. The
crude it prices is not a single grade but a basket of grades, any of which can be delivered
against it, among them the Chinese grade Shengli and Dubai @di2021shanghai.

*Dubai.* For crude sold to Asia, as in the Saudi example above, one benchmark is Dubai, a sour grade from the Gulf @fattouh2010dynamics. Platts assesses its price from a set of crudes that a seller can nominate, that is, name for delivery, against it
#cite(<tchilinguirian2026brentdubai>, supplement: [p. 40]).

=== Futures Contracts and Settlement Prices <sec-futures>

A futures contract is an agreement to buy or sell an asset in a named future month at a price fixed today. It is traded on an
exchange, which sets every other term: the quantity, the quality and the place of delivery #cite(<hull2022options>, supplement: [p. 30]). Contracts for the same month
are therefore identical, and a position can be closed before expiration by taking the opposite one.

*Payoff.* The buyer holds a long position and the seller a short position. At expiration their payoffs per unit of the asset are #cite(<hull2022options>, supplement: [p. 29])
$ "long:" quad F_T - F_0, quad quad quad "short:" quad F_0 - F_T, $ <eq-payoff>
#cont where $F_0$ is the agreed price and $F_T$ the price at expiration, on day $T$. In @fig-payoff each line crosses zero at $F_0$, and what one side
gains the other loses. A buyer who needs the asset later can take the long side to fix the cost in advance, which is called hedging (@sec-cross-hedging).

#let payoff(title, long) = {
  let (w, h, pad) = (150pt, 92pt, 12pt)
  let (left, right) = if long { (h - pad, pad) } else { (pad, h - pad) }
  let (gain, loss) = (rgb("#d6e6f4"), rgb("#f6d9d5"))
  let half(from, to, fill) = place(polygon(fill: fill, (from * w, h / 2), (to * w, h / 2),
    if from == 0 { (0pt, left) } else { (w, right) }))
  block(width: w + 14pt, {
    align(center, text(weight: "bold", title))
    v(4pt)
    box(width: w + 14pt, height: h, {
      half(0, 0.5, if long { loss } else { gain })
      half(1, 0.5, if long { gain } else { loss })
      place(line(start: (0pt, 0pt), end: (0pt, h), stroke: 0.7pt))
      place(dx: 4pt, dy: -5pt, text(size: 8.5pt)[Gain or loss per unit])
      place(line(start: (0pt, h / 2), end: (w, h / 2), stroke: 0.7pt))
      place(line(start: (0pt, left), end: (w, right), stroke: 1.4pt + rgb("#2166ac")))
      place(dx: w / 2 - 2pt, dy: h / 2 - 2pt, circle(radius: 2pt, fill: black))
      place(dx: w / 2 - 5pt, dy: h / 2 + 5pt, $F_0$)
      place(dx: w + 3pt, dy: h / 2 - 5pt, $F_T$)
      place(dx: 6pt, dy: if long { h / 2 + 6pt } else { h / 2 - 16pt }, if long [Loss] else [Gain])
      place(dx: w - 26pt, dy: if long { h / 2 - 16pt } else { h / 2 + 6pt }, if long [Gain] else [Loss])
    })
  })
}

#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    set text(size: 10pt)
    grid(columns: (auto, auto), column-gutter: 28pt,
      payoff([Long position: $F_T - F_0$], true), payoff([Short position: $F_0 - F_T$], false))
  },
  caption: [],
) <fig-payoff>]

*Margin and daily settlement.* Neither side pays the price when the contract is opened. Each leaves a deposit, the margin, which is a small share
of the value of the contract. Every day the exchange publishes a settlement price, the official price at which
open positions are valued, and the gain or loss of the day is added to the deposit or taken from it #cite(<hull2022options>, supplement: [p. 51]). A holder whose deposit falls too low must pay in more, or the position is closed.

*Expiration.* The contract nearest to delivery is called the front month. Positions still open at expiration are settled by delivering the asset or
by paying the difference in cash.

=== Contract Rolls and Continuous Price Series <sec-rolls>

Because each contract expires, a long price history has to join contracts with
successive expirations into a continuous futures series. A front-month series
follows the nearest delivery month, while a main-contract series follows trading
activity, and the most active contract can lie several months ahead. The choice therefore changes the delivery date
represented by today's price.

*Forward curve.* On any given day the contracts for different delivery months have different prices, and plotted by month these
prices trace a curve. It is in contango when later delivery is
more expensive and in backwardation when it is cheaper. #cite(<hull2022options>, form: "prose", supplement: [p. 147]) defines the
two words more strictly, by comparing the futures price with the spot price expected at expiration, the price for
immediate delivery on that date.

*Roll gap.* Because the months differ in price, a switch between contracts can create a jump even if neither
contract's price changes. For an expiring contract with a non-zero settlement price,
the proportional gap on a day $tau$ on which both contracts are quoted is

$ g_tau = (F^"new"_tau - F^"old"_tau) / F^"old"_tau, $
#cont where $F^"old"_tau$ is the settlement price on that day of the contract that is about to expire and $F^"new"_tau$ that of the
contract that replaces it. The gap is a proportion of the old price, so it has no unit.
For positive prices it is positive in contango and negative in backwardation. Two series of futures prices can also roll on different dates, so
the spread between them can change as the contracts move to different points on the curve.

*Roll yield.* The slope of the curve also affects the return of a long position. A contract bought in contango costs more than the asset for immediate
delivery, and this extra shrinks as expiration approaches, so the position loses value even if the spot price does not move. In
backwardation it gains. The roll yield is this difference between the gain on the futures and the change in the spot price. Despite
its name it is not earned at the roll, because replacing one contract with another brings no cash flow
#cite(<bessembinder2018roll>, supplement: [abstract]). The step that a roll leaves in a spliced series is therefore neither a profit nor a loss.

*Price adjustment.* Leaving the roll gap in the joined series preserves traded levels. A proportional
back-adjustment anchored at the last observation instead gives

$ tilde(p)_s = p_s product_(k: tau_k > s) (1 + g_k), $
#where[
- $p_s$ is the price of the joined series on day $s$, and $tilde(p)_s$ the same price after the adjustment;
- $tau_k$ is the day of the $k$-th roll, the first trading day on the new contract, and $g_k$ the proportional gap of that roll, measured on the last day on which both contracts are quoted;
- the product runs over every roll $k$ that comes after day $s$.
]

Each adjusted price therefore incorporates all subsequent roll factors, which removes the jump
at every roll. With positive
prices this preserves proportional returns between rolls while changing
historical levels. An additive adjustment also changes the levels, but it preserves
the size of each price change between rolls. A third option for return analysis is to omit observations that cross
a roll.

=== Futures Prices and Assessed Spot Prices <sec-spot-prices>

A spot price concerns prompt delivery, whereas a futures price reflects delivery
or cash settlement at a later date.

*Basis.* The spot price minus the futures price is called the basis #cite(<hull2022options>, supplement: [p. 76]).
As expiration approaches, the futures price moves close to its deliverable or settlement reference, because a gap that remained would offer traders a riskless profit #cite(<hull2022options>, supplement: [p. 50]).

*Assessed prices.* Some spot prices are estimates made by a price-reporting agency and not the prices of trades on an exchange. Quoting one price at a
fixed differential to another can then create an apparent relationship between the two @weiner1993reply. Exchange settlement avoids this particular
source of dependence, although thin trading can still limit price discovery.

=== The Brent, WTI and Shanghai Contracts <sec-contract-terms>

*Contract terms.* Brent futures trade on the Intercontinental Exchange (ICE), WTI futures on the New York Mercantile Exchange (NYMEX) and SC on the INE. One
contract, or lot, covers 1,000 barrels in all three markets @ine2024crudemanual. @tab-benchmarks sets the three side by side. It draws on #cite(<fattouh2010dynamics>, form: "prose"),
#cite(<pasula2023benchmark>, form: "prose"),
#cite(<di2021shanghai>, form: "prose"), #cite(<ice2026brent>, form: "prose"),
#cite(<ine2024crudemanual>, form: "prose") and @sec-sources.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: (auto, 1.3fr, auto, auto, 1fr),
    align: (left, left, center, center, left),
    table.header([Benchmark], [Crude priced], [Exchange], [Quoted in], [At expiration]),
    [Brent], [Light sweet crude: North Sea grades and, since 2023, WTI Midland], [ICE], [Dollars per barrel],
      [Cash settlement, or exchange for a physical cargo],
    [WTI], [Light sweet US crude at Cushing, Oklahoma], [NYMEX], [Dollars per barrel],
      [Physical delivery at Cushing],
    [SC], [Medium sour crude: a basket of deliverable grades including Dubai],
      [INE], [Yuan per barrel], [Physical delivery],
    table.hline(),
  )),
  caption: [],
) <tab-benchmarks>]

*Settlement prices.* Each exchange sets the settlement price by its own rule. ICE takes the weighted average of
Brent trades over two minutes from 19:28 London time @ice2026brent, whereas the INE takes the volume-weighted average of all the trades of the
trading day @ine2024crudemanual. The three prices recorded for one day are therefore not struck at the same moment, and the same news can
enter one of them a day after another (@sec-contract-mechanics, @sec-panel).

*The Dubai price.* Dubai has no such settlement price, because it is assessed by Platts (@sec-spot-prices). It has also been quoted at a fixed differential to Brent, in the example of
#cite(<weiner1993reply>, form: "prose") at Brent less \$1.50 a barrel. In March 2026 Platts reduced the basket of grades eligible for its Dubai assessment, which changed what the price measures. The premium
on physical cargoes over the Dubai swap for the second month ahead, a paper
contract settled in cash against the Dubai price, peaked that month
#cite(<tchilinguirian2026brentdubai>, supplement: [pp. 40–41]). Futures prices
alone cannot establish whether buyers could obtain physical crude on the
same terms.

== Market Integration <sec-market-integration>

This section sets out what it means for two prices to belong to one market, and what it would mean for that market to fragment.

=== Arbitrage and the Law of One Price

*Arbitrage.* When a good sells for less in one place than in another, someone can buy it where it is cheap and
at the same time sell it where it is expensive. Locking in a riskless profit in this way is called arbitrage
#cite(<hull2022options>, supplement: [p. 39]). Traders who can move a good between two places do this
whenever the gap between the prices exceeds the cost of moving it. In doing so they raise the
price where it is low and lower it where it is high.

*Law of one price.* Arbitrage keeps the prices of a good in different places close to each other. The same good, of the same quality and
for delivery at the same time, then sells at the same price in two places, once the prices are in one
currency and one unit and the cost of moving the good between them is allowed for
@protopapadakis1983spot. In symbols, let $y_(1t)$ be the price at time $t$ in the place that
imports the good and $y_(2t)$ the price in the place that supplies it. Let $c_1$ be the cost of
moving one unit from the second place to the first. The law then says
$ y_(1t) = y_(2t) + c_1. $
In words, the price in the importing place equals the supplier's price plus the cost of bringing
the good over. All three terms are amounts of money for one unit of the good. This is the
strong form of the law.

*Weak form.* Two goods that differ in quality are not the same good, so for them the law can hold only in a
weak form. If such goods are close substitutes, a gap between their prices can still be closed,
in a different way: buyers switch from the more expensive good to the cheaper one. The two prices, now
those of two different goods, are then tied by
$ y_(1t) = a + b thin y_(2t), $
#cont in which the constant $a$ allows for a lasting difference between the two prices. The weight $b$ need not be one,
and it lets the first price move by more or by less than the second. The constant is in the unit of the prices, and the
weight is a plain number when both prices share that unit.

*Costs and delays.* The law of one price holds exactly only where arbitrage is active. Moving the good costs something, so a small
gap earns nothing and survives, as @sec-no-arbitrage-band sets out. Moving a good between distant
places also takes time, so a gap can persist for at least as long as the journey takes.

=== Integration as a Long-Run Price Relation

#cite(<weiner1991pool>, form: "prose", supplement: [p. 96]) defines a market as
unified if a change in supply or demand among any of its participants registers among all buyers
and sellers, and he uses unified and integrated for the same thing. Unified does not mean that
prices are equal: a rise in one region of a unified market is a rise of the same proportion in
every region #cite(<weiner1991pool>, supplement: [p. 98]). Nor, he argues, is trade the test.
Two regions can be one market with no trade between them, if trade would start when their prices
diverged #cite(<weiner1991pool>, supplement: [p. 97]).

*Evidence from prices.* If a change in supply or demand registers in every region, the prices move together, so integration can be read from the relation between them. Because the prices of traded goods wander over time, the test is whether
the gap between two of them stays within bounds, however far each price drifts. If it does, the two prices
are like two walkers joined by an elastic cord, who can go anywhere but never far from each other.

*Spread.* The relation that holds between the prices on average over the long run is the weak form,
$y_(1t) = a + b thin y_(2t)$. The amount by which the first price departs from it is the
spread
$ s_t = y_(1t) - a - b thin y_(2t). $
The spread is in the unit of the first price. A positive spread means that the first price is above the
relation, a negative one that it is below. Prices are integrated in this sense if the spread keeps returning to a stable level. The statistical form of the idea, cointegration, is set out in
@sec-cointegration.

*Horizon.* Prices take time to adjust, so whether two of them are integrated depends on the period over which they are compared. A market integrated over a
short period is integrated over a longer one, but not the reverse. Where prices are set by
contracts that reprice infrequently, for example, a market can be integrated over a long period
and not over a short one #cite(<weiner1991pool>, supplement: [p. 99]).

=== Transaction Costs and the No-Arbitrage Band <sec-no-arbitrage-band>

The cost of moving a good also shapes how prices adjust. Moving a physical good from where it is
cheap to where it is expensive has costs of carriage: shipping, insurance, losses in transit, duties
and tariffs @fattouh2010dynamics. Suppose that moving a unit costs $c_1$ from the second place to
the first and $c_2$ the other way. Arbitrage then earns nothing while the price gap stays within
$ -c_2 <= y_(1t) - y_(2t) <= c_1, $
#cont which is the no-arbitrage band @obstfeld1997nonlinear. The upper edge is the cost of shipping
toward the first place and the lower edge the cost of shipping away from it, both in the unit of the prices. A gap between the
two edges cannot pay for a trip in either direction.

*Center and width.* The edges of the band can be written as a distance of #box[$theta = (c_1 + c_2) / 2$], the half-width, on either side of a center
$a = (c_1 - c_2) / 2$. With the weight set to one and the spread
$s_t = y_(1t) - y_(2t) - a$ measured from that center, the band is $abs(s_t) <= theta$. Once the
spread leaves the band, arbitrage earns $abs(s_t) - theta$ per unit, which is the part of the gap
that the cost of moving the good does not absorb.

*Effect on adjustment.* Inside the band arbitrageurs do not act, so the spread can drift without any force on it, while
outside the band arbitrage pulls it back, much as a thermostat is idle within a range of temperatures
and active only outside it. How fast a gap is corrected therefore depends on its size, which is why the models of adjustment in @sec-cointegration are
extended to thresholds in @sec-bands. Threshold models attribute a gap inside the band to the costs
of carriage and expect adjustment only beyond it @fattouh2010dynamics @obstfeld1997nonlinear.

*Limits of correlation.* If prices adjust only once a gap exceeds the cost of carriage, the
correlation of two prices says little about how closely their markets are tied, and the cost of
arbitrage between them is the better measure @kleit2001regional. The band is also
wider the more expensive it is to move the good in either direction, as $theta = (c_1 + c_2) / 2$ shows, so it
can change when the costs change.

=== Market Fragmentation <sec-market-fragmentation>

A market is fragmented, or in Weiner's word regionalized, when a
change in one place no longer registers in the others #cite(<weiner1991pool>, supplement: [p. 96]).
The idea applies to any good or asset that is priced in more than one place.

*Patterns.* In terms of the spread, fragmentation can happen in three ways. First, the link can break: no weights and no
constant keep the spread within bounds, and the prices drift apart. Second, the adjustment can
weaken: the spread still returns to its level but more slowly, because a smaller share of the gap
is closed in each period. Third, the band can widen, so that larger gaps persist before arbitrage
acts.

*Causes.* Fragmentation follows from a barrier to moving the good or asset, such as a restriction on trade
or shipping or a control on the movement of capital, or from sellers pricing differently in each
place. A cut in what one place can supply does not by itself fragment a market. While the places
stay linked, the cut registers in every price, which is integration in Weiner's sense
@weiner1991pool. It fragments the market only where it also removes the trade or the substitution
that linked the places. Each cause can be partial or temporary, so that a market fragments for a
period and then integrates again.

*Linking a pattern to its cause.* A good that cannot be moved at all would produce a broken
link, and costlier arbitrage would produce a wider band. In a model that ignores the band, however,
costlier or slower arbitrage can show instead as weaker adjustment, so one pattern can have more than one cause. Differences in pricing between places can persist only where buyers cannot resell
between them and the goods are not close substitutes. Otherwise a buyer charged more would turn
to the cheaper place or to the substitute.

A gap that is not corrected may be a gap inside the band of an
integrated market, where arbitrage would not pay, or a gap in a market where arbitrage has
stopped. The size of the gap alone does not tell the two apart.

*Tests.* Cointegration tests ask whether the link holds (@sec-cointegration). A comparison of the adjustment coefficients, or of the
half-lives, on either side of a date shows whether the adjustment has weakened (@sec-cointegration, @sec-inference). Tests for
structural breaks ask whether and where the relation changed (@sec-breaks). The band is estimated by threshold models (@sec-bands), which also separate a wider
band from weaker adjustment.

== Statistical Inference for the Models <sec-inference>

The estimates come from a single price history, and statistical inference asks how much
they could vary across comparable histories @hamilton1994time. In this section
$theta$ denotes a generic parameter and $alpha$ a significance level. Elsewhere $theta$ is the
threshold and $alpha$ the adjustment coefficient.

=== Estimates, Standard Errors and Confidence Intervals

*Estimators.* A rule that turns a sample into a number, such as the sample mean $overline(x) = sum_(t=1)^T x_t / T$, is called an
estimator. Its value in the observed sample is the estimate, and its sampling distribution describes
the values the rule would produce across repeated samples. The estimator is unbiased if
the mean of that distribution equals the parameter, and consistent if it converges in
probability to the parameter as the sample grows.

*Standard error.* Variance measures average squared deviation from the mean, and its square root, the
standard deviation, is in the original units. The standard deviation of an estimator is
called its standard error. For $T$ independent observations with common variance $sigma^2$,
$ "se"(overline(x)) = sigma / sqrt(T). $
Under independence, four times as many observations therefore halve the standard error.

*Covariance.* The extent to which two variables $X$ and $Y$ move together is measured by $"Cov"(X,Y)$. It enters the comparison of two
estimates through
$ "Var"(X - Y) = "Var"(X) + "Var"(Y) - 2 "Cov"(X,Y). $ <eq-var-diff>
Adding the two variances alone is therefore correct only when the covariance is zero.

*Ordinary least squares.* The usual way to fit a regression is to choose the coefficients that make the sum of squared residuals
as small as possible.
In a regression with a constant and one regressor $x_t$, independent errors of common
variance $sigma^2$ conditional on the regressor give the estimated slope $hat(b)$ the standard error
$ "se"(hat(b)) = sigma / sqrt(sum_t (x_t - overline(x))^2). $
More variation in the regressor improves precision, other things equal. In practice
the residuals supply an estimate of the unknown error variance.

*Confidence interval.* An estimate can be reported as a range that reflects its uncertainty. For an approximately normal
estimator the conventional 95 percent interval is
$ hat(theta) plus.minus 1.96 thin "se"(hat(theta)), $
#cont where $hat(theta)$ is the estimate of the parameter $theta$ and $"se"(hat(theta))$ its standard error. A standard normal
variable lies between $-1.96$ and $1.96$ with a probability of 95 percent.
The percentage attached to the interval describes its coverage across repeated samples. Two individual intervals
may overlap even when the interval for their difference excludes zero, while
non-overlap is persuasive only to the extent that the intervals have their stated
coverage.

=== Hypothesis Tests and p-Values

*Test statistic and p-value.* A null hypothesis fixes a reference value $theta_0$. The statistic
$ t = (hat(theta) - theta_0) / "se"(hat(theta)) $
#cont expresses the discrepancy in standard errors. Under the null, the $p$-value is the
probability of a statistic at least as extreme in the direction or directions specified
by the alternative, the hypothesis that the test sets against the null. The null is rejected when the $p$-value is below the significance level, a small probability chosen in advance, often 5 percent. This is the
same as a statistic beyond the critical value, the value that the statistic passes with that probability when the null is true.

*Errors and power.* Rejecting a true null is a Type I error, and failing to reject a false one is a Type II error. The power of a test is the probability that it rejects a false null. A two-sided test allows departures in either direction, whereas a
one-sided test concentrates its power on a direction chosen before inspecting the estimates @hamilton1994time.

*Comparing two estimates.* For two independent, approximately normal estimates $hat(theta)_1$ and $hat(theta)_2$ with standard errors $"se"_1$ and
$"se"_2$, @eq-var-diff gives the statistic for a difference under the null of equality,
$ z = (hat(theta)_1 - hat(theta)_2) / sqrt("se"_1^2 + "se"_2^2). $
The approximation may be poor if dependence crosses the sample boundary or the
estimates come from very short windows.

=== Likelihood, Restrictions and Model Selection

*Likelihood-ratio test.* A likelihood is the probability density of the observed data under a proposed model, read as a
function of the parameters of the model. Let $ell_"u"$ and $ell_"r"$
be the maximized log likelihoods without and with a restriction. The likelihood-ratio
statistic $ "LR" = 2 (ell_"u" - ell_"r") $ #cont measures the cost of imposing it. Like the $z$ and $t$ statistics, it has no unit.

*Wald and F tests.* A restriction can also be judged by how far the unrestricted estimates lie from it, accounting for their
covariance. For one coefficient this gives the Wald statistic
$ W = ((hat(theta) - theta_0) / "se"(hat(theta)))^2. $
Under regularity conditions the likelihood-ratio and Wald statistics both have an asymptotic chi-squared
distribution with degrees of freedom equal to the number of independent restrictions. Asymptotic means that the distribution holds in the limit, as the sample grows without bound,
so in a short sample it is only an approximation.
An F test compares the increase in residual sum of squares per restriction with
the unrestricted residual variance in a linear regression.

*Supremum test.* Some models have a parameter that exists only if the null is false: the date at which a relation changes, or the threshold beyond which a
gap is corrected. Under the null of no change such a parameter has no unique value @davies1977hypothesis. Searching a set $Lambda$ of candidates produces the
supremum statistic $ "sup-"W = max_(lambda in Lambda) W(lambda), $
#cont where $lambda$ is one candidate value and $W(lambda)$ the Wald statistic computed at it.
Its reference distribution must account for the search, for example through critical
values for unknown breaks @andrews1993tests or simulation for thresholds
@hansen1996inference.

*Information criteria.* Adding a parameter never worsens the fit, so models of different size are compared with a penalty for
each one. For $d$ parameters, $T$
observations and maximized log likelihood $ell$, the Akaike information criterion
(AIC) @akaike1974new and Schwarz information criterion (SIC) @schwarz1978estimating are
$ "AIC" = -2 ell + 2 d, quad "SIC" = -2 ell + d ln T. $
The smaller value selects the model among candidates fitted to comparable data.
In time series the choice is usually the number of lags, the past values that enter the model. SIC penalizes an additional lag more heavily than AIC, and the difference grows with the sample.

For the treatment of serial correlation and resampling, see @sec-robust-errors and @sec-bootstrap.

=== Counts, Multiple Testing and Influential Observations

*Binomial and sign tests.* With independent events of constant probability $p_0$, the number $X$ observed
in $n$ trials is binomial. The exact one-sided probability of at least $k$ events is
$ P(X >= k) = sum_(j=k)^n binom(n, j) p_0^j (1 - p_0)^(n - j), $
#cont where $j$ runs over every count from $k$ to $n$, and $binom(n, j)$ is the number of ways in which $j$ events can fall among
the $n$ trials.
The sign test uses $p_0 = 1/2$ for equally likely signs @dixon1946statistical, and
a risk backtest uses the probability with which a loss should exceed its limit (@sec-risk-background). If the
events cluster, they are not independent and the binomial benchmark can be misleading.

*Multiple testing.* Trying many specifications increases the opportunity to obtain a small $p$-value
by chance. The Bonferroni correction divides the significance level by the number
of tests @dunn1961multiple. Reporting all specifications makes sensitivity visible
@leamer1983lets but does not control the probability of a false rejection across
the family. Closely related specifications also share most of their observations.

*Influential observations.* A data point with unusual regressor values has high leverage, and it is influential
if its removal materially alters an estimate @cook1977detection. Leaving out a
date or including an indicator for it can reveal whether an apparent relationship
depends on a single extreme price.

=== Statistical Power in Short Samples <sec-power>

Power is the probability of rejecting the null for a given alternative. A shorter
window, greater volatility or positive serial dependence can make a given change
harder to detect. In particular, the variance of the sample mean of a stationary series is
approximately the long-run variance divided by $T$ (@sec-robust-errors).

*Reading a failure to reject.* A substantial change may have occurred even when the null is not rejected, and intervals help identify which changes remain plausible. Simulation and bootstrap
checks in turn depend on how well the fitted model or resampling scheme represents
the short sample.

== Stationarity and Unit Roots <sec-stationarity>

Prices tend to wander, whereas the gap between two prices that stay linked does not. This section makes the difference precise: a
stationary series returns to a fixed mean, and a series with a unit root does not.

=== Stationary Processes

Many statistical tools rely on data that behave in the same way throughout the sample. A series is weakly stationary, called stationary from here on, if three things do not change over time: its mean, its variance, and the covariance
between its values at any two dates a fixed number of periods apart. Such a series fluctuates around
a fixed level, and the effect of a shock to it does not last.

*First-order autoregression.* The simplest model of a stationary series ties each value to the one before it,
$ y_t = c + phi y_(t-1) + epsilon_t, $ <eq-ar1>
#where[
- $y_t$ is the value of the series in period $t$, and $y_(t-1)$ its value one period earlier;
- $c$ is a constant;
- $phi$ is the autoregressive coefficient, which says how much of the previous value is carried into this period;
- $epsilon_t$ is a shock with mean zero and constant variance $sigma^2$, drawn afresh each period and uncorrelated over time. A series of such shocks is
  called white noise.
]

If $abs(phi) < 1$, each shock fades: a fraction
$phi$ of today's deviation from the mean survives into tomorrow, and $phi^h$ into the period $h$
steps ahead. The series then has a constant mean and a constant variance. Its correlation with its
own value $h$ periods earlier is $phi^h$, which fades as the distance grows. Put differently, a
stationary series keeps returning to its mean, and for such a series the tests of @sec-inference,
with standard errors that allow for serial correlation, have their usual large-sample distributions.

=== Random Walks and the Order of Integration

*Random walk.* If $phi = 1$ and $c = 0$ in @eq-ar1, shocks do not fade. Every shock is
carried forward in full, so the series is its starting value $y_0$ plus the sum of all the shocks up to period $t$,
$ y_t = y_0 + sum_(j=1)^t epsilon_j, $
#cont and its variance, $t sigma^2$, grows without limit as time passes. This is a random walk, and there is no
level to which it returns. The case $phi = 1$ is called a unit root. With $c != 0$ the series is a
random walk with drift, which adds $c$ to the series in every period.

*Differencing.* Although the level of a random walk is not stationary, its changes are. Replacing the level by its change,
$Delta y_t = y_t - y_(t-1)$, leaves only the shock $epsilon_t$, which is stationary. Written in changes, the autoregression is
$ Delta y_t = c + rho y_(t-1) + epsilon_t, quad rho = phi - 1, $ <eq-ar1-change>
#cont so that $rho = 0$ is a unit root, and $-1 < rho < 0$ is a series that returns to its mean step by
step. Between $-2$ and $-1$ the deviation still shrinks, but it changes sign each period, which is
not a gradual return. The coefficient on the lagged level in a regression of the change is therefore
a measure of the speed of return, a reading that @sec-cointegration uses.

*Order of integration.* Some series need more than one round of differencing before they settle down. A series that must be differenced $d$ times to become stationary is integrated of order $d$, written
I($d$). A stationary series is I(0), and a random walk is I(1). A series whose changes wander as
well, so that it must be differenced twice, is I(2). A level that has a unit root and whose change
is stationary is I(1), so both the level and the change are tested: a change that tests as I(0)
rules out I(2).

*Spurious regression.* Regression statistics can mislead when the series wander. Two independent random walks drift for long periods, and a regression of one on
the other will often report a strong and apparently significant relationship with no basis at all
@granger1974spurious. A claim that two series are linked must therefore rest on a method built for
wandering series, the subject of @sec-cointegration.

*Roots close to one.* A series with $phi$ just below one is hard to tell from a random walk in a sample of moderate length. Over a limited
stretch of data, a shock that fades very slowly looks much like one that never fades, so the choice
between the two cannot rest on the estimate of $phi$ alone.

=== Unit-Root and Stationarity Tests

*Dickey--Fuller test.* The choice between a unit root and stationarity can be put as a formal test. A unit-root test takes the unit root, $rho = 0$ in
@eq-ar1-change, as its null hypothesis, and stationarity, $rho < 0$, as its alternative. Under the null, however, the usual $t$ statistic on $hat(rho)$ does not have a standard
normal distribution, so the familiar critical values do not apply. Its distribution was derived by
#cite(<dickey1979distribution>, form: "prose"), and its critical values are computed from
response surfaces, formulas fitted to critical values simulated at many sample sizes, in the manner
of #cite(<mackinnon1996numerical>, form: "prose"). Four tests are in common use.
They differ in how they deal with what the simple autoregression leaves out.

*ADF test.* The simple autoregression assumes shocks that are uncorrelated over time. Those of real series are often serially correlated, and a test that ignores this has the wrong size. The augmented Dickey--Fuller (ADF) test adds lagged changes to the regression, enough of them to absorb the correlation,
$ Delta y_t = c + rho y_(t-1) + sum_(i=1)^p gamma_i Delta y_(t-i) + epsilon_t, $
#cont where $gamma_i$ is the coefficient of the change $i$ periods earlier and $p$ is the number of lagged changes, chosen by an
information criterion (@sec-inference). The test reads the $t$ statistic on $hat(rho)$, the estimate of $rho$, against the Dickey--Fuller
critical values.

*PP test.* Serial correlation can also be handled after the regression. The Phillips--Perron (PP) test @phillips1988testing leaves the lagged changes out and corrects the statistic with the long-run variance of @sec-robust-errors.

*DF-GLS test.* A root just below one is the hardest case to tell from a random walk. The Dickey--Fuller generalized least squares (DF-GLS) test @elliott1996efficient is built to have more power there. It first removes the level around which the series moves, or that level and a linear trend, by a generalized least squares
regression designed for a series whose root is close to one. It then runs the ADF regression on what is left.

*KPSS test.* The first three tests start from a unit root and ask whether the data are strong enough to reject it.
The Kwiatkowski--Phillips--Schmidt--Shin (KPSS) test @kwiatkowski1992testing has the opposite null, that the series is stationary. Let $e_t$ be the deviations of the series from its mean,
or from a fitted trend, and $S_t = sum_(j=1)^t e_j$ their running sum. The statistic is
$ eta = (T^(-2) sum_(t=1)^T S_t^2) / hat(sigma)_"lr"^2, $
#cont where $T$ is the number of observations and $hat(sigma)_"lr"^2$ is the long-run variance of @sec-robust-errors. The running sum of
deviations from a fixed mean stays small for a stationary series, whose deviations tend to cancel,
and grows for a series with a unit root, which can stay on one side for long stretches. Large values
of $eta$ therefore reject stationarity.

*Reading the tests together.* Using tests with opposite nulls side by side guards against some failures of power. A test can fail
to reject because its null is true, or because the sample is too uninformative to say. Where the
unit-root tests fail to reject only for the second reason, the KPSS test may fail to reject
stationarity too, and the conflict shows that the sample cannot decide. A failure to reject by the unit-root
tests together with a rejection by the KPSS test is evidence for a unit root, and the reverse is
evidence for stationarity. The pair does not, however, guard against a
stationary root very close to one, because the KPSS test then also tends to reject, so a series like
that is read as having a unit root. Nor does counting which way most of the tests lean settle an
ambiguous verdict, since the tests are computed from the same data and are not independent.

=== Deterministic Terms and Unit-Root Tests with a Break

*Deterministic terms.* Each test has to state what a stationary series is stationary around. With a constant only, a stationary series returns to a fixed level. With a constant and a
linear trend, it returns to a rising or falling line. The choice changes what counts as stationary
and changes the critical values, so it can change a verdict.

*Shift in the mean.* A further problem arises when the level itself moves. A stationary series whose mean shifts once can
look to these tests like a series with a unit root. The reason is that a test that allows no shift
reads the permanent move as a shock that never fades @perron1989great.

*Zivot--Andrews test.* #cite(<zivot1992further>, form: "prose") allow one shift at an unknown date under the
alternative, with the regression
$ Delta y_t = c + rho y_(t-1) + delta_1 t + delta_2 D_t (lambda) + sum_(i=1)^p gamma_i Delta y_(t-i) + epsilon_t, $
#where[
- $lambda$ is the break fraction, the share of the $T$ observations that lie before the candidate date;
- $D_t (lambda)$ is an indicator equal to $1$ for $t > lambda T$ and to $0$ otherwise, and $delta_2$ is its coefficient, which
  measures the shift;
- $delta_1$ is the coefficient of the linear trend $t$;
- $c$, $rho$, $gamma_i$, $p$ and $epsilon_t$ are as in the ADF regression.
]

The regression is run at every candidate $lambda$ in a range that leaves out the ends of the sample. The test
keeps the smallest $t$ statistic on $hat(rho)$, the one most favorable to the alternative. As for
the sup-Wald statistic of @sec-inference, taking the best of many candidate dates calls for critical
values of its own. A rejection is evidence against a unit root without a break, consistent with a
series that is stationary around a single break.

== Cointegration and Error Correction <sec-cointegration>

Cointegration is the statistical form of a long-run relation between series that each have a unit root. The error-correction model
built on it measures how each series responds when the relation is disturbed.

=== Cointegrating Relations and Common Stochastic Trends

An I(1) series wanders, and two such series need not stay anywhere near each other. If some weighted combination
of two or more I(1) series is nevertheless stationary, the series are cointegrated
@engle1987cointegration. Each series still wanders, but the
combination does not. The spread of @sec-market-integration is such a combination for two series,
$s_t = y_(1t) - a - b y_(2t)$.

*Cointegrating vector.* Cointegration can also hold among $N$ series, collected in a vector $bold(y)_t$. A combination
$beta^top bold(y)_t$, the weighted sum $beta_1 y_(1t) + dots + beta_N y_(N t)$, is a cointegrating
relation if it is stationary, and the vector of weights
$beta$ is a cointegrating vector. One weight is normalized to one. This costs nothing, since
multiplying a stationary combination by a constant leaves it stationary.

*Cointegrating rank.* A set of series can be tied by more than one cointegrating relation, so the next question is how many. The
number of linearly independent cointegrating vectors, none of them a weighted combination of the
others, is the cointegrating rank $r$. Among $N$ series that are each I(1) there can be at most $N - 1$ of them, since a rank of $N$ would make every series stationary.

*Common stochastic trends.* Cointegrated series share wandering components that drive all of them, and each cointegrating relation cancels one. With $r$ relations the series
therefore have $N - r$ common trends. The two ends of the range show what the
rank means. At $r = 0$ no combination is stationary, and the series have no stable long-run link. At
$r = N - 1$ a single trend drives all of them. This is the strongest form of integration of a set of
prices, and every pair is cointegrated.

=== Error Correction, Adjustment Speed and Half-Life

Cointegration implies that the gap between the series closes, but it leaves open how the gap closes and
which series moves to close it. The error-correction representation describes both: each series changes in response to the previous period's gap, plus short-run terms and a shock. For two
series with the spread $s_t$ of the previous subsection,
$ Delta y_(1t) &= alpha_1 s_(t-1) + "short-run terms" + epsilon_(1t), \
  Delta y_(2t) &= alpha_2 s_(t-1) + "short-run terms" + epsilon_(2t), $
#where[
- $Delta y_(1t)$ and $Delta y_(2t)$ are the changes in the two series from the previous period;
- $s_(t-1)$ is the gap in the previous period;
- $alpha_1$ and $alpha_2$ are the adjustment coefficients of the two series;
- $epsilon_(1t)$ and $epsilon_(2t)$ are the shocks to them, and the short-run terms are lagged changes of both series.
]

*Adjustment coefficient.* How strongly a series responds to the previous period's gap, and in which direction, is measured by
its $alpha$. A coefficient far from zero belongs to a series that reacts strongly to the
gap, and one near zero to a series that barely reacts. When the series and the gap are in the same unit, the coefficient is
the share of the gap by which the series moves in one period. A coefficient of 0.1, for example, means that the series
rises by a tenth of the gap in the next period, other things equal. A period is one day on daily data and one week on weekly data, so
a daily and a weekly coefficient are not on the same scale.

*Direction of adjustment.* With a positive weight $b$, a positive gap means that the first series is expensive relative to the
second. The gap then closes if the first series falls, $alpha_1 < 0$, or the second rises,
$alpha_2 > 0$. A series whose coefficient is zero ignores the gap altogether. Such a series is
weakly exogenous for the long-run parameters, and the others do the adjusting.

Written as a vector, the weights of this relation are $(1, -b)$, so a positive $b$ is a negative
weight on the second series. Were that weight positive, a positive $alpha_2$ would widen the gap
instead, so an adjustment coefficient is read together with the weights. A coefficient is also a
response to one particular spread. Two samples with different weights give coefficients that
answer to different gaps, and they compare like with like only when the weights are the same in
both or are held fixed.

*Speed of the spread.* Leaving the short-run terms aside, the spread changes by $Delta s_t = rho thin s_(t-1)$ with $rho = beta^top alpha$, which for two
series is $rho = alpha_1 - b alpha_2$. Both series therefore contribute to how fast the gap closes, and one coefficient can fall while the spread closes faster. This is the $rho$ of @sec-stationarity for a single series, now applied to the spread. Each period the
gap is multiplied by $1 + rho$, so it closes when $rho$ lies between $-2$ and $0$. Between $-1$ and $0$ the size of $rho$ is the share
of the gap that disappears in one period. Below $-1$ the gap also
changes sign each period, which is why the formula below uses the size of the multiplier, $abs(1 + rho)$.

*Half-life.* An easier way to read the speed of a spread is the number of periods $h$ until half of a gap is gone,
$ h = (ln 2) / abs(ln abs(1 + rho)). $ <eq-halflife>
The half-life is measured in the interval of the data, so a daily and a weekly half-life are compared only after
conversion. Its confidence interval comes from the interval for $rho$ (@sec-inference) through
$abs(1 + rho)$, and the half-life rises steadily with this quantity. The ends of the half-life interval are therefore the half-lives at the smallest
and the largest $abs(1 + rho)$ in the interval for $rho$, and an interval that contains $rho = -1$ has a
lower end of zero. Where that interval reaches $rho = 0$ or $rho = -2$, the gap does not shrink at
all, and the half-life has no upper end.

// Shared by the drawings of this chapter.
#let ink = rgb("#2166ac")
#let shade = rgb("#d6e6f4")
#let warm = rgb("#f6d9d5")
#let axis = 0.7pt

// A sketch of a gap that shrinks at two speeds, with the half-life of each marked (@eq-halflife). It carries no numbers.
#let decay-plot = {
  let (w, h, periods) = (300pt, 120pt, 12)
  let red = rgb("#b2182b")
  let at(t, share) = (t / periods * w, h - share * h)
  let path(rho, colour) = place(curve(stroke: 1.4pt + colour, curve.move(at(0, 1)),
    ..range(1, periods * 4 + 1).map(i => curve.line(at(i / 4, calc.pow(1 + rho, i / 4))))))
  let half(rho, label) = {
    let (x, y) = at(calc.ln(2) / calc.abs(calc.ln(1 + rho)), 0.5)
    place(line(start: (x, y), end: (x, h), stroke: (thickness: 0.6pt, dash: "dashed")))
    place(dx: x - 2.5pt, dy: y - 2.5pt, circle(radius: 2.5pt, fill: black))
    place(dx: x - 50pt, dy: h + 4pt, box(width: 100pt, align(center, text(size: 9pt, label))))
  }
  box(width: w + 70pt, height: h + 36pt, {
    place(dx: 58pt, dy: 6pt, box(width: w, height: h, {
      place(line(start: at(0, 0.5), end: at(periods, 0.5), stroke: (paint: gray, thickness: 0.6pt, dash: "dotted")))
      path(-0.3, ink)
      path(-0.1, red)
      half(-0.3, [shorter half-life])
      half(-0.1, [longer half-life])
      place(line(start: (0pt, h), end: (w, h), stroke: axis))
      place(line(start: (0pt, -4pt), end: (0pt, h), stroke: axis))
      place(dx: 226pt, dy: 44pt, text(size: 9.5pt, fill: red)[slow correction])
      place(dx: 86pt, dy: 67pt, text(size: 9.5pt, fill: ink)[fast correction])
      for (share, label) in ((1, [initial gap]), (0.5, [half of it])) {
        place(dx: -58pt, dy: at(0, share).at(1) - 5pt, box(width: 54pt, align(right, text(size: 9pt, label))))
      }
      place(dx: 0pt, dy: h + 19pt, box(width: w, align(center, text(size: 9pt)[Time since the gap opened])))
    }))
  })
}

@fig-decay sketches one gap that closes at two speeds, with no short-run terms and no new shocks. For $rho$ between $-1$ and 0, a value of larger size
makes the curve fall faster, so half of the gap is gone sooner. In both cases the gap closes fast at first and then ever more slowly, because
each period removes the same share of what is left.

#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    decay-plot
  },
  caption: [],
) <fig-decay>]

=== The Vector Error-Correction Model

The two equations extend to any number of series. The error-correction model is a rearrangement of a
vector autoregression (VAR), in which each series is explained by the past values of all of them
@lutkepohl2005new. The rearrangement leaves the model itself unchanged: a VAR with
$k + 1$ lags of the levels is the same model as the vector error-correction model (VECM) with $k$
lagged changes,
$ Delta bold(y)_t = Pi bold(y)_(t-1) + sum_(i=1)^k Gamma_i Delta bold(y)_(t-i) + mu + bold(epsilon)_t, quad
  Pi = alpha beta^top, $ <eq-vecm>
#where[
- $bold(y)_t$ is the vector of the $N$ series in period $t$, and $Delta bold(y)_t$ its change from the previous period;
- $beta$ is the matrix that holds the cointegrating vectors as its columns, and $beta^top$ is its transpose;
- $alpha$ is the matrix that holds the adjustment coefficients of each series to each relation;
- $Pi$ is the product of the two, so that $Pi bold(y)_(t-1)$ is the response to the gaps of the previous period;
- $Gamma_i$ is the matrix of the short-run responses to the changes $i$ periods earlier, and $k$ is the number of lagged changes;
- $mu$ is the vector of constants, and $bold(epsilon)_t$ the vector of shocks.
]

*Rank and lag order.* The advantage of the VECM is that the whole long-run part of the system sits in the single matrix $Pi$. The rank of $Pi$ is the
cointegrating rank $r$. It is zero when there is no cointegration, and $Pi$ has full rank when the
series are stationary. The number of lagged changes is the lag order, chosen by an information
criterion (@sec-inference). The model is estimated with a chosen rank imposed, and its $alpha$ and
$beta$ are conditional on that choice.

*Place of the constant.* When $mu$ sits inside the long-run relation it is called a restricted constant, and it gives the spread a
fixed mean and nothing more. When it sits outside, it is an unrestricted constant, and it also lets the series drift over time.

*Precision of the weights.* In a correctly specified cointegrated system, estimates of the long-run weights can
converge at rate $T$ @stock1987asymptotic. That is faster than the $sqrt(T)$ rate of the adjustment
coefficients, so in a large sample the error in the weights becomes negligible. Treating them as known when estimating
adjustment is therefore an asymptotic approximation and can understate uncertainty in a short
sample.

*Reading a system of three series.* With the weight of the first series set to one, a single equilibrium gap takes the form
$ s_t = y_(1t) + beta_2 y_(2t) + beta_3 y_(3t) - c, $
#where[
- $s_t$ is the equilibrium gap, or spread, in period $t$;
- $y_(1t)$, $y_(2t)$ and $y_(3t)$ are the three series;
- $beta_2$ and $beta_3$ are the weights of the second and the third series, relative to a weight of one on the first;
- $c$ is the mean of the weighted sum over the sample, so that the gap is zero on average.
]

The gap is in the unit of the first series. When all three series share that unit, the weights are plain numbers. Otherwise each weight converts the unit of its series into
that of the first, and the adjustment coefficient of a series is in its own unit for each unit of the gap.

If the first series rises while the others are unchanged, the gap increases. A positive adjustment coefficient of the second series
predicts a rise in it following that gap, other things equal. The rise narrows the gap only when $beta_2$ is negative.
If the weight is close to zero, even a large movement in the second series contributes
little to closing the gap. Imposing one relation makes this comparison
possible, but evidence on the number of relations comes from a separate test.

=== The Johansen Trace Test

The rank, the number of long-run relations, has to be found from the data. The method of
#cite(<johansen1988statistical>, form: "prose") estimates the system by maximum likelihood and finds
its rank at the same time @johansen1991estimation. It looks for the combinations of the lagged
levels that best predict the changes, once the lagged changes are allowed for. It measures how
strongly each combination does so by a squared canonical correlation $hat(lambda)_i$: the squared
correlation between the best such combination of levels and the best combination of changes, a
number between zero and one.

*Trace statistic.* A combination that is a genuine long-run relation predicts the changes, because the series move to
close the gap. A combination that is not a long-run relation predicts nothing, and its squared correlation lies close to zero. The trace statistic for the null that the rank is at most $r$ adds
up the evidence from the weakest combinations,
$ Q(r) = -T sum_(i=r+1)^N ln(1 - hat(lambda)_i), $ <eq-trace>
#where[
- $T$ is the number of observations used in the estimation, and $N$ the number of series;
- $hat(lambda)_i$ is the $i$-th squared canonical correlation, numbered from the largest to the smallest;
- the sum runs over the $N - r$ smallest of them, those that the null treats as zero.
]

Each term is near zero when its $hat(lambda)_i$ is, so a large statistic says that some of the
combinations the null treats as non-relations do predict the changes.

*Sequence of tests.* The first null is that there is no relation, $r = 0$. If that is rejected, the next null is that there is at
most one, and the procedure stops at the first null it cannot reject. Like the Dickey--Fuller statistic, the trace
statistic has a non-standard distribution with its own critical values @mackinnon1999numerical. The
test can also return $r = N$, full rank, which is what $N$ stationary series would produce and is not
cointegration.

*Small-sample correction.* In small samples the trace test can select too many relations. The
adjustment associated with #cite(<reinsel1992vector>, form: "prose")
multiplies the statistic by $(T - N kappa) / T$, where $T$ is the sample
size, $N$ the number of series and $kappa$ the lag count. The reduction
is larger when many parameters are estimated relative to the available
observations, but the adjustment alone cannot guarantee reliable inference in a
short window. The lag count can be the order of the autoregression in levels or the number of lagged differences,
one fewer.

=== Weak Exogeneity and Law-of-One-Price Restrictions

Hypotheses about the system are posed as restrictions on $alpha$ and $beta$ and tested with the
likelihood-ratio test of @sec-inference. The model is estimated with and without the restriction,
and the statistic is chi-squared with one degree of freedom for each restriction. A large statistic
means that the restricted model fits markedly worse.

*Weak exogeneity.* When one row of $alpha$ is restricted to zero, the corresponding series does not respond to the equilibrium errors, although
it may still respond to lagged changes. Write $hat(lambda)_j$ for
the squared canonical correlations of the unrestricted model and
$hat(lambda)^*_j$ for those under the restriction. At rank $r$ the
likelihood-ratio statistic is

$ "LR" = T sum_(j=1)^(r) ln((1 - hat(lambda)^*_j) / (1 - hat(lambda)_j)), $ <eq-lr>
#cont where $T$ is the number of observations used in the estimation and the sum runs over the $r$ relations.

The restriction imposes one zero per relation, so its asymptotic reference
distribution has $r$ degrees of freedom.

*Sum of the weights.* When all prices are in the same unit, a common increase of $d$ changes the spread by $d sum_i beta_i$. When the weights sum to zero, the spread
measures relative prices and is invariant to that common movement.

*Law of one price.* The two forms of the law (@sec-market-integration) put different restrictions on $beta$. Its weak form says that
prices are tied in the long run with weights that need not be equal. This is the same as cointegration, so $beta$ is not restricted. Its strong form says that two prices move one for one, so that their
plain difference is stationary. Here $beta$ is restricted to the weights $1$ and $-1$ on the pair
and $0$ on every other series, $(1, -1, 0)$ for three series. The restriction fixes all $N - 1$
weights left free by the normalization, so the test has $N - 1$ degrees of freedom. For goods of
different quality, the restriction is a benchmark against which the weights are measured, not a law
expected to hold (@sec-market-integration).

*Common units.* A one-for-one restriction on price levels makes sense only when every price is in the same currency. When two prices are in different currencies, a unit change in one series
has a different value from a unit change in the other. Even after conversion,
a rejection within a rank-one system concerns the imposed cointegrating
vector, and does not rule out a separate stationary pairwise difference if the true rank is higher than one.

=== Residual-Based Cointegration Tests

The trace test works on the whole system at once. A relation can also be tested one equation at a
time.

*Engle--Granger and Phillips--Ouliaris tests.* The test of #cite(<engle1987cointegration>, form: "prose") regresses one series on the others
by least squares and asks whether the residual, the estimated spread, has a unit root. The null is
no cointegration. Because the weights are chosen to make the residual as small as possible,
the residual looks more stationary than a combination with weights fixed in advance would, so the test
has critical values of its own @mackinnon1996numerical. The test of #cite(<phillips1990asymptotic>, form: "prose") asks the same question with a correction of the PP
kind (@sec-stationarity).

*Comparison with the trace test.* A residual-based test finds at most one relation,
and its answer depends on which series is regressed on the others. The trace test, by contrast,
treats the series symmetrically and finds the rank. A relation that shifts once is the subject of
@sec-breaks.

=== Stability, Price Units and Rolling Estimation

*Stability.* Before its estimates are read, the fitted system is checked through the roots of its characteristic
polynomial, a polynomial formed from the coefficients on the lagged series. For the autoregression in @eq-ar1 it is $1 - phi z$, with the single root $1 slash phi$. This root lies outside the unit circle,
the set of numbers of size one, if and only if $abs(phi) < 1$, which is the condition under which a
shock fades. The same reading carries over to a system. The roots say whether a
disturbance dies away, persists or grows. With the polynomial written in the usual way, a root
outside the unit circle belongs to a disturbance that dies away. A root on the circle belongs to one
that persists, and a root inside it to one that grows. In signal processing the poles of a filter are the reciprocals of these roots, so the same condition is stated there as poles inside the circle. With integrated series, $N - r$ of the roots sit on or
very near the unit circle. Those roots are the common
trends, which never die away. They sit exactly on the circle only in a model that imposes the rank.
The check, then, is that no root lies inside the circle.

*Levels and logarithms.* The model can be fitted to prices or to their logarithms, and the choice changes how the weights
read. In levels a weight converts a unit of one series into units of another, and the spread is a
gap in those units. In logarithms the relation is in proportions, and the spread is a gap in
percentage terms. A logarithm exists only where every price is positive. Weights estimated on series
in different units or currencies cannot be compared with one another.

*Rolling estimation.* To show how the estimates change over time, the same model is fitted on a window of fixed length that slides
along the sample. Each estimate carries a bootstrap band
(@sec-bootstrap). Neighboring windows share many of their observations, so their estimates are not
independent. A run of similar values is therefore not a run of separate confirmations, since largely
the same data are counted again. The band around each estimate holds for that window alone, not for
the whole path at once.

== Structural Breaks <sec-breaks>

A structural break is a lasting change, at some date, in the relationship a model describes: the
weights, the constant, the adjustment coefficients or the mean of the gap take one value before the
date and another after it. A price jump that fades within days is not a break, because it leaves the relationship as it
was. If the sample contains a break, the estimates of a model fitted to the whole of it mix the two
regimes.

=== Break Tests at a Known Date

Sometimes an event fixes the date of a possible break in advance. The model can then be estimated on
each side of the date and the two estimates compared. Because the date was not chosen from the data,
the test need not allow for a search.

*Comparing two means.* Let $hat(mu)_1$ be the average of a series $x_t$ before the known date and $hat(mu)_2$ its average after it. The statistic of @sec-inference becomes
$ z = (hat(mu)_2 - hat(mu)_1) / sqrt(hat(sigma)_("lr",1)^2 slash n_1 + hat(sigma)_("lr",2)^2 slash n_2), $ <eq-shift>
#cont where $n_1$ and $n_2$ are the numbers of observations in the two windows and $hat(sigma)_("lr",1)^2$ and $hat(sigma)_("lr",2)^2$ their
long-run variances (@sec-robust-errors), used because the observations are correlated. The statistic measures
the change in the mean in units of its standard error, so a value far from zero says that the
windows differ by more than noise would usually produce. When the mean did not change, the statistic
is approximately standard normal. In a short sample, and especially when the bandwidth of the long-run variance is a large share of
the window, that approximation can be poor @kiefer2005new, and the distribution of the statistic is then found by simulation (@sec-bootstrap).

*Reading a rejection.* A rejection is evidence that the mean differs between the two windows. It cannot show that the event caused the difference, because anything else that changed near the date would produce the same result.

=== Break Tests at an Unknown Date

Often no event fixes the date, and the test must search for it. An F statistic $F(lambda)$ compares
the fit with and without a break, much as the LR test of @sec-inference does. It is computed for every
candidate break fraction $lambda$, the share of the sample that lies before the
candidate date, and the largest value is taken, with its date,
$ F_"sup" = max_(lambda in [lambda_0, 1 - lambda_0]) F(lambda), $
#cont a supremum statistic @andrews1993tests like the sup-Wald statistic of @sec-inference. The search
cannot try dates too close to either end of the sample, because a regime needs enough observations
to be estimated. The fraction $lambda_0$ that is left out at each end is called trimming.

*Cost of the search.* Among many candidate dates one may produce a large statistic by chance, so the largest statistic must be judged against larger critical values than a test at one date needs. A search
also asks where the data themselves place a change, so it can find breaks that the analyst did not name in
advance.

*Uncertainty of the date.* Each estimated date comes with an interval @bai1997estimation.
The interval is narrow when the shift is large relative to the noise around it and wide when it is
not, so a break is located within a range of dates rather than on a single day.

*Artificial jumps.* Splicing two pieces of a series, or switching between two sources, adds a jump that a
search can mistake for a change in the relationship. A break that is found is therefore set against
the dates of such joins.

=== Cointegration with a Regime Shift

The residual-based test of @sec-cointegration assumes that the relation is the same throughout the
sample. A relation that moved part of the way through would violate that assumption. The test of
#cite(<gregory1996residual>, form: "prose") extends the residual-based test to a relation that may
shift once.

*Kinds of shift.* A relation can shift in its level alone, in its level with a trend, or in its level and its weights together. For the last, the relation is
$ y_(1t) = mu_1 + mu_2 D_t (lambda) + b_1 y_(2t) + b_2 y_(2t) D_t (lambda) + e_t, $
#where[
- $y_(1t)$ and $y_(2t)$ are the two series;
- $D_t (lambda)$ is a switch that turns on after the candidate date: it is $1$ for $t > lambda T$ and $0$ otherwise;
- $mu_1$ and $b_1$ are the constant and the weight before the date;
- $mu_2$ and $b_2$ are the amounts added to them after it;
- $e_t$ is the residual, the departure from the shifted relation.
]

Both the constant and the weight can therefore change at the date.

*Test statistic.* At each candidate date the shifted relation is fitted by least squares and a unit-root statistic is
computed on the residual. That statistic is either the ADF statistic or the $Z_t$ statistic of
#cite(<phillips1987time>, form: "prose"), which corrects for serial correlation in the manner of the
PP test of @sec-stationarity. The smallest, most negative, value over the dates is the test
statistic, since it is the strongest evidence against a unit root, and its date is the estimated
break.

*Reading a rejection.* The null hypothesis is that the series are not cointegrated, so a rejection says that they are cointegrated
once one shift is allowed for. It does not show that a shift happened or that the market fragmented (@sec-market-fragmentation).

=== Multiple Breaks in a Mean

A series may change its mean more than once. The search of #cite(<bai1998estimating>, form: "prose")
looks for several breaks in the mean of a series. It divides the sample into regimes, each with its
own mean, and chooses the break dates that make the squared deviations from those means as small as
possible,
$ min_(T_1, dots, T_q) sum_(j=1)^(q+1) sum_(t in I_j) (x_t - overline(x)_j)^2, $ <eq-breaks>
#cont where $T_1 < dots < T_q$ are the $q$ break dates, $I_j$ is the set of periods in the $j$-th regime, $x_t$ is the series and
$overline(x)_j$ is its mean in that regime. Put differently, each choice of dates
cuts the series into pieces, each piece is summarized by its own average, and the best dates are
those that leave the series closest to those averages. The best division is found exactly for each
number of breaks $q$ up to a maximum fixed in advance, and every regime must be at least as long as
the trimming allows @bai2003computation. The search assumes that the series is stationary around
the mean of each regime. A series with a unit root drifts, and the search would place a break
wherever it drifts far.

*Number of breaks.* One way to choose $q$ is the Schwarz criterion of @sec-inference, which balances the fit gained from another break against the
parameter it costs. The criterion assumes, however, that the deviations are uncorrelated. A persistent series wanders slowly, and a run of its deviations on one side of its
mean looks like a new regime. On such a series the criterion tends to choose too many breaks. A
second way to choose is the supremum F (sup-F) test of no break against each number of breaks, with
the F statistic taken at its largest over the candidate dates.

=== Simulated Critical Values under Persistence

A supremum statistic needs its own critical values, which depend on the trimming, on the number of breaks searched for, and on how persistent the series is. Tabulated large-sample values hold when the deviations from the mean are uncorrelated, or when the statistic corrects for their correlation. In a short sample from a persistent series they can reject too often, which is a size
distortion (@sec-bootstrap).

*Monte Carlo critical values.* Critical values that suit the sample at hand can be found by simulation. A series is generated without a break but with the persistence of the data, from an autoregression of
the order the data need, in the simplest case
$ x_t = mu + phi (x_(t-1) - mu) + epsilon_t, $
#cont where $mu$ is the mean of the series, $phi$ its autoregressive coefficient and $epsilon_t$ the shock, with $phi$ and the variance of
$epsilon_t$ set to their estimates. In this equation each period
keeps the fraction $phi$ of the previous deviation from the mean and adds a new shock, so the closer
$phi$ is to one, the longer a deviation lasts. The search is run on each artificial series with the
same trimming and the same maximum number of breaks. None of these series has a break, so their
statistics show how large the search makes the statistic by chance, and the 95th percentile of these statistics is the 5 percent critical value.

*False-alarm rate.* The Monte Carlo experiment also shows how often the search places a break near a given date by chance. Series are generated with no change at that date, keeping the persistence of the data and
any breaks the data had before that date. The chosen partition is the division of the sample into regimes that the
search selects. The share of the generated series in which the chosen partition has a break within a set
window of the date is the false-alarm rate.
Set beside the share found when the mean does move at the date, it says how much a break found there
is worth (@sec-bootstrap).

== Threshold Cointegration <sec-bands>

The error-correction model of @sec-cointegration treats every gap alike: however small a gap is, it
is closed at the same proportional rate. Under the no-arbitrage band of @sec-no-arbitrage-band,
in contrast, only a gap outside the band is closed. A threshold model allows for these two regimes.

=== The Band Threshold Autoregressive Model

To describe a band, a model must let the gap behave in one way within it and in another way outside
it. A threshold model does this, and the edge of the band is itself estimated from the data
@balke1997threshold @obstfeld1997nonlinear. Let the spread $s_t$ of @sec-no-arbitrage-band be
measured from the center of the band. The band is then $abs(s_t) <= theta$, and the band threshold
autoregressive (band TAR) model is
$ Delta s_t = cases(
    c_- + rho_"out" s_(t-1) + epsilon_t & "if" s_(t-m) < -theta,
    c_0 + rho_"in" s_(t-1) + epsilon_t & "if" abs(s_(t-m)) <= theta,
    c_+ + rho_"out" s_(t-1) + epsilon_t & "if" s_(t-m) > theta,
  ) $
#where[
- $s_t$ is the spread in period $t$, and $Delta s_t$ its change from the previous period;
- $theta$ is the threshold, the distance from the center of the band to its edge, in the unit of the spread;
- $s_(t-m)$ is the spread $m$ periods earlier, called the threshold variable, which decides the regime of period $t$;
- $c_0$ and $rho_"in"$ are the constant and the slope inside the band;
- $c_-$ and $c_+$ are the constants below and above the band, and $rho_"out"$ is the slope that the two sides share;
- $epsilon_t$ is the shock.
]

@fig-band-model sketches a spread that behaves in this way. Between $-theta$ and $theta$ it wanders with no pull toward the center. When it passes an edge, it is pulled back into the band.

// A sketch of a spread that wanders inside a band and is pulled back from beyond it (@sec-bands). It carries no numbers.
#let band-plot = {
  let (w, h, top, bound) = (330pt, 130pt, 6, 3)
  let path = (0.2, 0.9, 0.4, 1.3, 2.0, 1.6, 2.4, 1.9, 2.7, 4.6, 3.9, 3.3, 2.6, 2.8, 2.1, 1.2, 1.7, 0.8, -0.1, 0.5, -0.6, -1.4, -0.9, -1.8, -2.5, -2.1, -4.9, -4.0, -3.4, -2.8, -2.3, -2.6, -1.7, -2.0, -1.1, -0.4, -0.8, 0.3)
  let at(i, s) = (i / (path.len() - 1) * w, h / 2 - s / top * h / 2)
  let edge(s) = h / 2 - s / top * h / 2
  box(width: w + 70pt, height: h + 20pt, {
    place(dx: 36pt, dy: 4pt, box(width: w, height: h, {
      place(dy: edge(bound), rect(width: w, height: edge(-bound) - edge(bound), fill: shade))
      for s in (bound, -bound) { place(line(start: (0pt, edge(s)), end: (w, edge(s)), stroke: (paint: ink, thickness: 0.9pt, dash: "dashed"))) }
      place(line(start: (0pt, h / 2), end: (w, h / 2), stroke: 0.5pt + gray))
      place(line(start: (0pt, 0pt), end: (0pt, h), stroke: axis))
      place(curve(stroke: 1.3pt, curve.move(at(0, path.at(0))), ..path.enumerate().slice(1).map(((i, s)) => curve.line(at(i, s)))))
      for (s, label) in ((bound, $theta$), (0, text(size: 9pt)[center]), (-bound, $-theta$)) {
        place(dx: -34pt, dy: edge(s) - 6pt, box(width: 30pt, align(right, text(size: 10pt, label))))
      }
      place(dx: 6pt, dy: -3pt, text(size: 9pt)[Spread $s_t$])
      place(dx: 104pt, dy: 10pt, text(size: 9pt)[pulled back])
      place(dx: 252pt, dy: h - 20pt, text(size: 9pt)[pulled back])
      place(dx: 6pt, dy: edge(-1.7), text(size: 9pt, fill: ink)[band of inaction])
      place(dx: 0pt, dy: h + 5pt, box(width: w, align(center, text(size: 9pt)[Time])))
    }))
  })
}

#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    band-plot
  },
  caption: [],
) <fig-band-model>]

Lagged changes of the spread are left out here for clarity. In the full model they are present, and
they absorb serial correlation as in the ADF regression of @sec-stationarity. When the spread is
itself estimated, as the residual of a fitted relation, and is then modeled as if it had been
observed, the tests that follow ignore that estimation, and their $p$-values are conditional on the
estimated weights.

*Constants of the regimes.* The band is symmetric around the center, but the constants need not be. Under a band of inaction a spread reverts to the edge of the band, and not to its center. Giving each
regime its own constant allows such a spread to be fitted.

*Relation to the linear model.* The linear error-correction model is the special case in which the constants and the
slopes are the same in every regime. The band then plays no role.

=== Inner and Outer Regimes, the Delay and Regime Half-Lives

*Inner and outer slopes.* Both $rho_"in"$ and $rho_"out"$ describe the response to the lagged level, conditional on
past changes. A zero inner slope with reversion outside is the partial unit-root
case @fattouh2010dynamics: a small gap is left alone and a large one is pulled back, as a band of inaction implies. A failure to reject a unit root inside the band does not
establish this case, because slow correction there is also possible. Separate intercepts permit different centers of reversion on each side.

*Half-life in a regime.* Holding the regime fixed and setting aside the short-run terms, the fraction of
a deviation remaining after one step is $1 + rho$. When #box[$0 < abs(1 + rho) < 1$],
the implied half-life is $ln 2 slash abs(ln abs(1 + rho))$. At $rho = -1$ correction
is immediate in this approximation, and at $rho = 0$ there is no finite half-life.
The actual path can differ, because the regime can switch and lagged
changes also move the spread.

*Delay.* The value of $m$ sets how far back the model measures the gap that assigns the regime, so reporting every delay shows how much the estimated threshold depends on
timing.

*Reading a higher threshold.* A threshold that rises could reflect greater dispersion of the spread or
costlier arbitrage, whereas a loss of reversion for large deviations would suggest that arbitrage had stopped closing even
wide gaps, which is the broken link of @sec-market-fragmentation.

=== Grid-Search Estimation of the Threshold

No formula gives the threshold, so it is found by a search over
a grid of candidate values. For each candidate $theta$ the band TAR model is fitted by least
squares, and the candidate that leaves the smallest sum of squared residuals is the estimate,
$ hat(theta) = arg min_(theta in Theta) "SSR"(theta), $
#cont where $"SSR"(theta)$ is the sum of squared residuals of the model fitted at $theta$, $Theta$ is the grid of candidates, and arg min
stands for the candidate at which the sum is smallest.
In words, the estimate is the edge of the band at which the model fits the data best.

*Trimming of the grid.* Each regime needs enough observations to be estimated. The candidates may therefore run between two percentiles of the size of the lagged spread, such as the 10th and 90th, since a
candidate near either extreme would leave almost no observations on one side of it. Because the
grid follows the spread, a spread that ranges more widely moves the grid further out and can move the
estimate with it, with no change in what arbitrage costs. That is one reason the threshold is not a measure of
those costs. The search is repeated at every
delay.

*Weak identification.* How well the data locate the threshold depends on how sharply the fit changes from one candidate to
the next. If the sum of squared residuals drops clearly at one value, that value stands out. Where
the sum is almost flat across the grid, the data hardly locate the edge of the band, and the threshold is said to be weakly identified. The estimate may then sit at the edge
of the grid, where it is chosen by the trimming rather than by the data. It may also jump when the
delay, the units of the series or the treatment of a single observation changes.

=== Testing for a Threshold

Before a threshold is interpreted, the prior question is whether a band exists at all. Under
the null there is no band, and so no threshold to estimate: the threshold is a parameter that appears
only under the alternative. The test therefore takes a linear model as its null, in which every
coefficient, the constants, the slopes and the lagged changes, is the same in every regime. This null is tested by a sup-Wald statistic computed over the grid of candidate thresholds
(@sec-inference): the Wald statistic is calculated at each candidate, and the largest value is
taken.

*Bootstrap critical values.* The distribution of the sup-Wald statistic is not chi-squared @hansen1996inference. Its
critical values are found instead by the bootstrap of @sec-bootstrap, which regenerates the series
from the model fitted under the null and recomputes the statistic. This bootstrap for a threshold
autoregression, and the test for a unit root in one, are set out by #cite(<caner2001threshold>, form: "prose"). The distribution of the statistic depends on whether the
spread is stationary or has a unit root, which is not known in advance. The bootstrap can therefore
be run both ways, and the larger of the two $p$-values is the cautious reading.

*Which coefficients differ.* A rejection of the null can come from the constants alone, which is a
shift in the level of the spread and not a change in how the spread adjusts. Wald tests of each
group of coefficients, the constants, the slopes and the lagged changes, then say which of them
differ between the regimes.

*Reversion in the outer regime.* A separate question is whether the spread returns from outside the band. The answer is read from
the $t$ statistic on $rho_"out"$. The critical values of that statistic are not the standard normal
ones, and they too are found by bootstrap, with the series simulated under a unit root, the null of this
test. This test is needed even when a linear test finds no cointegration, because the spread may still revert from outside a band.

=== Bootstrap Intervals for the Threshold

The uncertainty of the threshold estimate is measured by a bootstrap percentile interval of the kind
described in @sec-bootstrap. New series
are simulated from the fitted model, the threshold is re-estimated on each, and the range that holds
the central 90 percent of the estimates is the interval. The interval is wider the more the
estimate varies from one simulated sample to the next.

*Unstable draws.* A fitted model can have a root inside the unit circle (@sec-cointegration), so that some of the series simulated from it run away from any
plausible range. These draws are dropped and counted. An interval that rests on too many dropped
draws is marked as not reliable.

*Coverage of the interval.* No theory guarantees that the interval covers the true threshold at its stated rate, so it shows how much the estimate varies between simulated samples, and its 90 percent is not an exact level of confidence. This matters
when two thresholds, one before and one after a date, are compared by whether their intervals
overlap. For intervals that do have their stated coverage, requiring them to be disjoint is a
stricter standard than testing the difference (@sec-inference). Where the intervals have no such
guarantee, they may be too narrow, and two of them can then be disjoint even though the thresholds are
not estimated precisely enough to tell them apart.

== Hedging and Risk <sec-risk-background>

A buyer may suffer a large loss before a long-run price gap closes. The
relevant quantities for a daily hedge are the returns on the exposure and
the futures position, and the distribution of the losses that remain.

=== Log Returns and Their Moments

*Log return.* For positive prices the return of a day is measured by the change in the logarithm of the price,

$ r_t = ln p_t - ln p_(t-1), $
#cont where $p_t$ is the price on day $t$, $p_(t-1)$ the price on the day before and $ln$ the natural logarithm.
The return has no unit: a value of 0.01 is a rise of about 1 percent. It approximates the proportional change for small movements and adds over
time @campbell1997econometrics. A non-positive settlement makes the return of
that day and of the next undefined.

*Volatility.* The size of a typical price move is measured by the standard deviation of returns. Multiplying the daily value by
$sqrt(252)$ converts it to an annual scale. This takes 252 trading days in a year, a constant variance and uncorrelated returns. A moving window shows how volatility changes.

*Test of normality.* Skewness $S$ and excess kurtosis $K$ are the third and fourth standardized
central moments, with three subtracted from the fourth. Both vanish for
a normal distribution. The Jarque–Bera statistic @jarque1980efficient is

$ "JB" = n / 6 (S^2 + K^2 / 4). $

For $n$ independent and identically distributed normal observations, its
large-sample reference is chi-squared with two degrees of freedom.
Volatility clustering, the tendency of large price moves to be followed by large ones @cont2001empirical, weakens this approximation even
when returns are serially uncorrelated, and the reference is inappropriate
for integrated price levels (@sec-stationarity).

=== Hedging with Futures and Cross-Hedging <sec-cross-hedging>

*Hedging with futures.* Someone who will buy or sell an asset can take a futures position that gains when the asset brings a loss,
so that the two offset each other. Such a position is a hedge. A holder of the asset loses when its price falls and can sell futures to offset that loss. A buyer awaiting a purchase loses when the price rises
and can buy futures #cite(<hull2022options>, supplement: [p. 71]). Suppose that a buyer takes the long side today at the price $F_0$. If the asset costs $F_T$ on the day of the
purchase, the buyer pays $F_T - F_0$ more than planned and gains the same amount on the futures (@eq-payoff). If the price has fallen, the buyer pays less and loses that amount on the futures. In both cases the
asset costs $F_0$ in total. The hedge fixes the price in advance,
and it gives up the benefit of a fall in return for protection against a rise. It works out exactly because the price of the asset
and the price of the futures are the same on the day of the purchase.

*Cross-hedging.* The asset to be protected is often not the one that the futures contract delivers. A hedge of this kind is a cross-hedge, and it involves two assets: asset A, which is
to be protected, and a different asset B, on which the futures are written #cite(<hull2022options>, supplement: [p. 79]). It is used when no contract on asset A exists or when that contract
is hard to trade. The two prices can then differ on the day of the purchase, and the gain on the futures no longer matches the rise in cost (@fig-cross-hedge).

*Size of the hedge.* When the hedge is measured in returns, the hedge ratio $h$ is the value of the futures position for each dollar of the exposure #cite(<hull2022options>, supplement: [p. 83]), so it is a plain number. At
$h = 0.2$, an exposure of one dollar is hedged with futures worth 20 cents.
Converting this ratio into a number of contracts requires the exposure value and the value of one
futures contract. Here $h$ denotes the hedge ratio, distinct from the half-life in @sec-cointegration.
With $r^s_t$ the return of the exposure and $r^f_t$ that of the futures, the holder's hedged return is
$ r^h_t = r^s_t - h thin r^f_t. $ <eq-hedged>
A buyer is short the asset and long the futures, so the buyer's hedged return is the same series
with the sign reversed. The two have the same variance, and the ratio that makes that variance
smallest therefore serves both. What differs is the tail in which the loss lies: the lower tail of
$r^h_t$ for the holder, and the upper tail for the buyer.

*Basis risk.* A hedge removes risk only to the extent that the futures price moves with the price of the
exposure. The basis is the price of the exposure minus the price of the futures. When the exposure is the very asset that
the contract delivers, the basis narrows as the contract nears expiration, and little risk remains.
The basis of a cross-hedge can move for
reasons of its own: a change in the relative supply of the two assets, in the cost of moving one to
the market of the other, or in the premium for quality. Basis risk is the uncertainty about what the
basis will be when the hedge ends #cite(<hull2022options>, supplement: [p. 77]). It can be measured by the variance that is left after
hedging.

*Horizon of the hedge.* Two prices can share a long-run relation (@sec-market-integration) but respond to the same news at different times of day.
A hedge can then leave substantial daily basis risk even when a price gap closes
over a longer period.

=== Minimum-Variance Hedge Ratio and Hedge Effectiveness <sec-hedge-ratio>

*Minimum-variance hedge ratio.* A hedger who holds too few futures contracts leaves part of the exposure unprotected, and one who holds
too many creates a new exposure in the opposite direction. By @eq-var-diff, the variance of the hedged
return is
$ "Var"(r^s - h r^f) = "Var"(r^s) + h^2 "Var"(r^f) - 2 h "Cov"(r^s, r^f). $
The last term is the gain from hedging and the middle one its cost. The variance is smallest at
$ h^* = "Cov"(r^s, r^f) / "Var"(r^f), $ <eq-ratio>
#cont the minimum-variance hedge ratio @ederington1979hedging. It is the slope of a least-squares
regression of the exposure's returns on the futures returns (@sec-inference), so it is the number of
units by which the exposure moves, on average, for each unit that the futures move.

@fig-cross-hedge sketches this regression line for two hedges, in the manner of #cite(<hull2022options>, form: "prose", supplement: [p. 80]), with one dot for each day. On the left asset A is hedged with futures
on asset A itself, and the two returns are taken to be equal. Every dot lies on the line, the slope is one, and the hedge removes all of the risk.
On the right asset A is hedged with futures on asset B, so the dots scatter around the line. The vertical distance from a dot to the line is the part of that
day's return of asset A that the futures do not offset. The wider the scatter, the larger the basis risk of the cross-hedge.

// A sketch of the regression behind the hedge ratio, for the same asset and for a cross-hedge. It carries no numbers. The heights on
// the right were chosen so that the line drawn is the least-squares line of the dots.
#let hedge-plot(title, underlying, slope, heights) = {
  let (w, h) = (176pt, 136pt)
  let futures = (-0.87, -0.71, -0.59, -0.46, -0.35, -0.21, -0.09, 0.09, 0.21, 0.34, 0.46, 0.59, 0.71, 0.87)
  let at(x, y) = (w / 2 * (1 + x), h / 2 * (1 - y))
  block(width: w, {
    align(center, text(weight: "bold", title))
    v(6pt)
    box(width: w, height: h + 6pt, {
      place(line(start: (0pt, h / 2), end: (w, h / 2), stroke: axis))
      place(line(start: (w / 2, 0pt), end: (w / 2, h), stroke: axis))
      for (x, y) in futures.zip(heights) {
        place(line(start: at(x, slope * x), end: at(x, y), stroke: 1pt + rgb("#b2182b")))
      }
      place(line(start: at(-0.97, -0.97 * slope), end: at(0.97, 0.97 * slope), stroke: 1.4pt + ink))
      for (x, y) in futures.zip(heights) {
        let (left, top) = at(x, y)
        place(dx: left - 2pt, dy: top - 2pt, circle(radius: 2pt, fill: black))
      }
      place(dx: 0pt, dy: 0pt, box(width: w / 2 - 5pt, align(right, text(size: 9pt)[Return of\ asset A])))
      place(dx: w - 80pt, dy: h / 2 + 5pt, box(width: 80pt, align(right, text(size: 9pt)[Return of futures\ on asset #underlying])))
    })
  })
}

#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    set text(size: 10pt)
    grid(columns: (auto, auto), column-gutter: 30pt,
      hedge-plot([Futures on the same asset], [A], 1, (-0.87, -0.71, -0.59, -0.46, -0.35, -0.21, -0.09, 0.09, 0.21, 0.34, 0.46, 0.59, 0.71, 0.87)),
      hedge-plot([Cross-hedge], [B], 0.55, (-0.64, -0.02, -0.37, -0.56, -0.15, 0.06, -0.24, -0.09, 0.09, 0.58, 0.05, 0.64, 0.18, 0.4)))
  },
  caption: [],
) <fig-cross-hedge>]

*Hedge effectiveness.* A hedge ratio is judged by the share of the exposure's variance that it removes,
$ "HE"(h) = 1 - "Var"(r^s - h r^f) / "Var"(r^s). $ <eq-he>
Within the estimation window effectiveness at the fitted minimum-variance
ratio equals the regression $R^2$, or the squared sample correlation. Fitting
a ratio to noise can therefore give positive effectiveness even when the
population correlation is zero. For independent observations from a bivariate
normal distribution with zero correlation, the expected sample $R^2$ is
$1/(n-1)$, so the scope for upward bias is greater in a shorter window. For
dependent returns this value is only a guide.

*Fixed and changing ratios.* A static ratio carries the fitted value into the next window, where its
effectiveness can be negative if it increases variance. Rolling
estimates show how the fitted ratio changes over time. A dynamic hedge
would instead require a model of conditional variances and covariances,
for example a generalized autoregressive conditional heteroskedasticity
(GARCH) model @bollerslev1986generalized.

*Uncertainty of the estimates.* The standard error of a slope
given in @sec-inference assumes independent shocks with a constant variance, which volatility
clustering breaks. A stationary bootstrap (@sec-bootstrap) that resamples the pairs of returns
together keeps both the link between the two returns on the same day and the dependence across
neighboring days. It gives percentile intervals for the ratio and for its effectiveness alike.

=== Value at Risk and Expected Shortfall

The share of variance that a hedge removes says little about the size of large losses. Two measures
describe these through the tail of the distribution of returns.

*Value at risk.* At a confidence level $c$, the value at risk (VaR) is the loss over a set horizon, such as one trading day, that is exceeded with a probability of only $1 - c$
#cite(<hull2022options>, supplement: [p. 514]). At 95 percent it is the loss exceeded on one day in twenty.

*Expected shortfall.* The average loss on the days on which the loss is at least the VaR is called the expected shortfall (ES) #cite(<hull2022options>, supplement: [p. 516]).

*Calculation.* Let $Q_(1 - c)$ be the $(1 - c)$-quantile of the return, the value below which that share of returns
falls. For the holder, whose loss lies in the lower tail,
$ "VaR"_c = -Q_(1 - c)(r), quad "ES"_c = -E[r | r <= -"VaR"_c], $
#cont where $r$ is the return and $E[r | r <= -"VaR"_c]$ its average on the days on which the loss is at least the VaR.
For the buyer the same measures are read on the upper tail, with the sign of every return
reversed. Both are returns and have no unit. Multiplied by a price, they become a loss in the unit of that price.

@fig-loss-limit marks both measures for the holder on the distribution of daily returns, drawn as a bell curve only for illustration. The shaded tail holds the share $1 - c$ of the days. The VaR is the loss at which this tail
begins and the ES is the average loss within it, so the ES is never the smaller of the two.

// The loss limit and the average loss beyond it, on a bell curve drawn for illustration (@sec-risk-background).
#let loss-plot = {
  let (w, h, reach) = (330pt, 110pt, 3.4)
  let bell(z) = calc.exp(-z * z / 2)
  let at(z) = ((z + reach) / (2 * reach) * w, h - bell(z) * h * 0.92)
  let limit = -1.645
  let mean = -2.063
  let steps(from, to) = range(0, 41).map(i => at(from + (to - from) * i / 40))
  let drop(z, from) = place(line(start: (at(z).at(0), from), end: (at(z).at(0), h), stroke: (thickness: 0.8pt, dash: "dashed")))
  box(width: w + 100pt, height: h + 36pt, {
    place(dx: 50pt, dy: 4pt, box(width: w, height: h, {
      place(polygon(fill: warm, (at(-reach).at(0), h), ..steps(-reach, limit), (at(limit).at(0), h)))
      place(curve(stroke: 1.3pt + ink, curve.move(at(-reach)), ..steps(-reach, reach).slice(1).map(p => curve.line(p))))
      place(line(start: (0pt, h), end: (w, h), stroke: axis))
      drop(limit, h - 62pt)
      drop(mean, h - 34pt)
      place(dx: at(limit).at(0) - 120pt, dy: h - 74pt, box(width: 118pt, align(right, text(size: 9.5pt)[limit: $-"VaR"_c$])))
      place(dx: at(mean).at(0) - 120pt, dy: h - 46pt, box(width: 118pt, align(right, text(size: 9.5pt)[average beyond it: $-"ES"_c$])))
      place(dx: 0pt, dy: h + 5pt, text(size: 9pt)[worst days])
      place(dx: at(0).at(0) - 30pt, dy: h + 5pt, box(width: 60pt, align(center, text(size: 9pt)[no change])))
      place(dx: 0pt, dy: h + 18pt, box(width: w, align(center, text(size: 9pt)[Daily return of the holder])))
    }))
  })
}

#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    loss-plot
  },
  caption: [],
) <fig-loss-limit>]

*Historical simulation.* The VaR can be estimated by the empirical quantile of the returns in a past window, and the ES by the mean
of the returns beyond it. This assumes no distribution, so the fat tails of
daily returns enter as they occurred. Its weakness is that a kind of loss that did not occur in
the window is missing from the estimate. At 99 percent the estimate also rests on the few
worst days of the window, so it is imprecise, and a stationary bootstrap of the returns
(@sec-bootstrap) gives it a percentile interval.

*Comparison of the two measures.* The VaR says nothing about how far a loss goes beyond it, so two positions with the same VaR can have very different worst days.
The VaR of two positions combined can also exceed the sum of their separate VaRs, which penalizes
diversification. In its standard form the ES has neither of these faults, and it is a coherent measure of risk in the sense of #cite(<artzner1999coherent>, form: "prose"). Computed as the mean of a few
returns beyond the VaR in a short window, it keeps that property only approximately.

=== Backtesting Value at Risk

A backtest compares a loss limit with subsequent losses and counts each loss above
the limit as a hit. If the limit at confidence level $c$ is right for every day, given what was known before that day, hits are
independent and each occurs with probability $1 - c$.

*Coverage test.* For $x$ hits in $n$ days, #cite(<kupiec1995techniques>, form: "prose") compares the likelihood under the stated probability $1 - c$ with the likelihood at the observed
frequency $x slash n$,
$ "LR"_"uc" = -2 ln (c^(n - x) (1 - c)^x) / ((1 - x slash n)^(n - x) (x slash n)^x), $
#cont where the numerator is the first of these likelihoods and the denominator the second. The subscript uc stands for unconditional
coverage: the test counts the hits and ignores when they occur.

The test rejects for either too many or too few hits, and its chi-squared
reference distribution with one degree of freedom can be inaccurate when
few hits are expected. At 99 percent confidence, for example, only one hit
is expected in a hundred days. Under independent hits, the exact binomial
probability of at least $x$ hits provides a one-sided check (@sec-inference).
When the observed rate exceeds $1 - c$, the corresponding one-sided
asymptotic $p$-value is half the two-sided value.

*Independence test.* A limit can have the right average frequency of hits even when losses
cluster. #cite(<christoffersen1998evaluating>, form: "prose") tests whether
a hit is more likely or less likely after another hit. Each day is put in state 1 if it is a hit and in state 0 if it is not, and the
statistic compares the likelihood of one common hit rate with that of two separate rates, one for the days after a hit and one for the
days after no hit,
$ "LR"_"ind" = -2 ln ((1 - pi)^(n_00 + n_10) pi^(n_01 + n_11)) / ((1 - pi_01)^(n_00) pi_01^(n_01) (1 - pi_11)^(n_10) pi_11^(n_11)), $
#where[
- $n_(i j)$ is the number of days in state $j$ that follow a day in state $i$;
- $pi_01 = n_01 slash (n_00 + n_01)$ is the share of hits among the days that follow no hit;
- $pi_11 = n_11 slash (n_10 + n_11)$ is the share of hits among the days that follow a hit;
- $pi = (n_01 + n_11) slash (n_00 + n_01 + n_10 + n_11)$ is the share of hits among all of these days;
- the subscript ind stands for independence.
]

When hits do not cluster, the two shares are close to each other and the statistic is small. It has an asymptotic chi-squared distribution
with one degree of freedom.

*Conditional coverage test.* Adding the independence statistic to the coverage statistic gives the test of conditional coverage,
$ "LR"_"cc" = "LR"_"uc" + "LR"_"ind", $
#cont where the subscript cc stands for conditional coverage. It has two degrees of freedom, and it rejects if the hits are too many, too few or
clustered. The independence test considers only consecutive days, and neither test measures how large the losses are.

*What the backtest leaves out.* A limit that is estimated once and then held fixed is a static forecast, and the
backtest treats the estimated limit as given. Uncertainty in that estimate can
still affect coverage, and a rejection alone cannot identify the
cause of the change in losses.


== Studies Used for Comparison <ch-literature>

=== Long and Short Horizons <sec-origins>

#cite(<weiner1991pool>, form: "prose") asks whether regional prices move together during disruptions. The response to #cite(<rodriguez1993test>, form: "prose") distinguishes this question from a long-run restriction on levels @weiner1993reply. This thesis keeps a session correlation, a long-run adjustment estimate and a daily loss measure separate for that reason.

=== Nonlinear Responses <sec-thresholds>

#cite(<fattouh2010dynamics>, form: "prose") compares adjustment across crude grades using price differences in dollars. Evidence varies across pairs. The comparison here concerns the same spread before and after the split. Its estimated threshold does not measure transport costs directly.

=== A Dated Intervention <sec-breaks-lit>

The comparison in @sec-validation takes its known intervention from #cite(<liao2026smooth>, form: "prose"). Their model allows a gradual change after the invasion of Ukraine. The break searches here instead select dates from the record, so failure to recover the date is informative about timing accuracy.

=== Shanghai Crude Oil <sec-baselines>

The SC contract was listed on the INE on #longdate("sc_first_date"), as a
benchmark for medium sour crude, settled in yuan. According to #cite(<di2021shanghai>, form: "prose"), seven grades
can be delivered against it, among them Dubai and Shengli. The studies that have tested
whether it belongs to the same market as Brent and WTI disagree about two things.

The studies differ in the number of common trends and in which market responds to a price gap. @sec-reconciliation varies those choices explicitly.

*Response of the Shanghai price.* The second dispute, on which the headline test is built, is whether Shanghai adjusts at all
(@tab-alpha).
#cite(<fanelli2026hmm>, form: "prose") estimate an adjustment coefficient for
Shanghai of 0.419, significant at 1 percent, against insignificant coefficients
for Brent and WTI. #cite(<yang2020transmission>, form: "prose") on five-minute
data reach the same ordering, with the error-correction term significant for INE
and not for WTI or Brent. In INE daytime trading, however, it is not significant at the
5 percent level, and INE returns predict WTI and Brent returns instead, which
they read as China's market carrying more information in its own trading hours. Their paper was read here as the working paper that carries the text of the published article.
#cite(<di2021shanghai>, form: "prose") reach the opposite conclusion on daily
data: the restriction that Shanghai's adjustment coefficient is zero is not
rejected, which they read as weak exogeneity, while they report it as rejected for Brent and WTI at the
5 percent level.

@tab-alpha sets these findings side by side. The adjustment coefficient $alpha$ measures how strongly a series responds to its
departure from the long-run relationship, and the three studies report it in different forms. For Fanelli et al. the table gives the coefficients,
with standard errors in parentheses and three asterisks for significance at 1 percent. For Zhang et al. it gives the two statistics they report for the
test of $alpha = 0$, and states in words whether they mark them as significant at the 5 percent level. The paper labels the two only 1 and 2.
Their size and order fit a test with one and then with two cointegrating relations imposed. In that case the second has two degrees of freedom (@sec-vecm-method), and for Brent and WTI it falls just short of
the 5 percent value. For Shanghai neither statistic rejects under either reading.
Yang and Zhou report only whether the error-correction term is significant.

#block(breakable: false)[#figure(
  table(
    columns: (auto, auto, 1fr, 1fr, 1fr),
    align: (left,) + (center,) * 4,
    table.header(repeat: true, [Study], [Data], [Brent], [WTI], [Shanghai]),
    [#cite(<fanelli2026hmm>, form: "prose")], [Weekly], [0.059 (0.151)], [0.063 (0.149)], [0.419\*\*\* (0.121)],
    [#cite(<yang2020transmission>, form: "prose")], [5-minute, 2018], [Not significant], [Not significant], [Significant, but not in INE daytime trading],
    [#cite(<di2021shanghai>, form: "prose")], [Daily, 461], [Rejects $alpha = 0$ (5.45, 5.46)], [Rejects $alpha = 0$ (4.40, 5.88)], [Does not reject (1.09, 1.22)],
    table.hline(),
  ),
  caption: [],
) <tab-alpha>]
