#import "template.typ": num, longdate, where, cont, nums

// Shared by the drawings of this appendix.
#let ink = rgb("#2166ac")
#let shade = rgb("#d6e6f4")
#let warm = rgb("#f6d9d5")
#let axis = 0.7pt
#let sketch(body) = {
  set par(first-line-indent: 0pt, justify: false, leading: 4pt)
  body
}

= Economic and Econometric Foundations <app-foundations>

This appendix explains the economic and econometric terms that the results use. It covers crude oil futures, market integration, the tests of a
long-run relation between prices, structural breaks, the band of inaction, and hedging and risk. The last section describes the earlier studies in more
detail than @ch-literature. The value of a series in period $t$ is written $y_t$ here, where @ch-background writes $y[n]$.

== Crude Oil Benchmarks and Futures <sec-benchmarks>

Crude oils differ in density, from light to heavy, and in sulfur content, from sweet to sour, and each type is called a grade. Light sweet grades normally
trade above heavy sour ones @fattouh2010dynamics. Sellers usually price a crude at a premium or a discount to a widely traded reference price, the
benchmark. This thesis compares three benchmarks: Brent, West Texas Intermediate (WTI) and Shanghai crude (SC).

=== Futures Contracts and Settlement Prices <sec-futures>

A futures contract is an agreement to buy or sell an asset in a named future month at a price fixed today. It is traded on an exchange, which sets
the quantity, the quality and the place of delivery #cite(<hull2022options>, supplement: [p.~30]). The buyer holds a long position, which gains when the price rises, and the
seller a short position, which gains when it falls.

*Settlement.* Every day the exchange publishes a settlement price, the official price at which open positions are valued #cite(<hull2022options>, supplement: [p.~51]).
The contract nearest to delivery is called the front month. Positions still open at expiration are settled by delivering the asset or by paying the difference in cash.

=== Contract Rolls <sec-rolls>

Because each contract expires, a long price history joins contracts with successive expirations into one series, and each change of contract is called a roll. A front-month series follows the nearest
delivery month. A main-contract series follows the most actively traded contract, which can lie several months ahead.

*Forward curve.* On any given day the contracts for different delivery months have different prices, and plotted by month these prices trace a curve. Two series of
futures prices can roll on different dates, so the spread between them can change as the contracts move to different points on the curve.

*Roll gap.* A switch between contracts can create a jump even if neither contract's price changes. The gap is the price of the new contract minus that of the old one on the same day, as a proportion of the old price.

*Roll yield.* A contract that costs more than the asset for immediate delivery loses this extra as expiration approaches, even if the price for immediate delivery does not move. A
contract that costs less gains. The roll yield is this difference between the gain on the futures and the change in the price for immediate delivery. It is not earned at the roll, because
replacing one contract with another brings no cash flow #cite(<bessembinder2018roll>, supplement: [abstract]).

*Price adjustment.* Leaving the gap in the joined series preserves the traded levels. Proportional back-adjustment multiplies every price before a roll by one plus
its gap, which removes the jump but changes the historical levels. For the analysis of returns, the observations that cross a roll can also be omitted.

=== Assessed Spot Prices <sec-spot-prices>

A spot price concerns prompt delivery. Some spot prices are assessed, which means that a price-reporting agency estimates them and that they are not the prices of trades on an exchange.
Quoting one price at a fixed differential to another can then create an apparent relationship between the two @weiner1993reply. Exchange settlement avoids this source of dependence,
although thin trading can still limit price discovery.

*Assessed benchmarks.* The agency Platts assesses Dated Brent, a price of physical crude and not the Brent futures price, and Dubai, a sour grade from the Gulf used as a benchmark for sales to Asia
@fattouh2010dynamics. In March 2026 it reduced the basket of grades eligible for the Dubai assessment, which changed what the price measures. The premium on physical cargoes over the Dubai swap, a paper contract settled in cash against the Dubai price, peaked that month #cite(<tchilinguirian2026brentdubai>, supplement: [pp.~40–41]). Futures prices alone cannot
establish whether buyers could obtain physical crude on the same terms.

=== The Brent, WTI and Shanghai Contracts <sec-contract-terms>

@tab-benchmarks sets the three contracts side by side. Brent futures trade on the Intercontinental Exchange (ICE), WTI futures on the New York Mercantile Exchange (NYMEX) and, since #longdate("sc_first_date"), SC on
the Shanghai International Energy Exchange (INE) @di2021shanghai. One contract, or lot, covers 1,000 barrels in all three markets @ine2024crudemanual. The table draws on
#cite(<fattouh2010dynamics>, form: "prose"), #cite(<pasula2023benchmark>, form: "prose"), #cite(<di2021shanghai>, form: "prose"),
#cite(<ice2026brent>, form: "prose"), #cite(<ine2024crudemanual>, form: "prose") and @sec-sources, which names the contract behind each price series.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: (auto, 1.3fr, auto, auto, 1fr),
    align: (left, left, center, center, left),
    table.header([Benchmark], [Crude priced], [Exchange], [Quoted in], [At expiration]),
    [Brent], [Light sweet crude: North Sea grades and, since 2023, WTI Midland], [ICE], [Dollars per barrel],
      [Cash settlement, or exchange for a physical cargo],
    [WTI], [Light sweet U.S. crude at Cushing, Oklahoma], [NYMEX], [Dollars per barrel],
      [Physical delivery at Cushing],
    [SC], [Medium sour crude: a basket of deliverable grades including Dubai],
      [INE], [Yuan per barrel], [Physical delivery],
    table.hline(),
  )),
  caption: [],
) <tab-benchmarks>]

*Settlement rules.* ICE takes the weighted average of Brent trades over two minutes from 19:28 London time @ice2026brent, whereas the INE normally takes the volume-weighted average of all the trades of the trading day @ine2026clearing[Art.~34]. When a contract does not trade, the INE calculates its settlement by other rules. The same news can therefore enter one of the three prices a day after another (@sec-contract-mechanics).

== Market Integration <sec-market-integration>

*Arbitrage.* When a good sells for less in one place than in another, someone can buy it where it is cheap and at the same time sell it where it is expensive. Locking in a riskless
profit in this way is called arbitrage #cite(<hull2022options>, supplement: [p.~39]). It raises the price where it is low and lowers it where it is high.

*Law of one price.* The same good sells at the same price in two places, once the prices are in one currency and one unit and
the cost of moving the good is allowed for @protopapadakis1983spot. This is the strong form of the law, in which the two prices move one for one. For goods that differ in quality only a weak form can hold, because the gap between their prices is
closed by buyers who switch to the cheaper good. The prices $y_(1t)$ and $y_(2t)$ are then tied by $y_(1t) = a + b thin y_(2t)$, where the constant $a$ allows for a lasting difference, in the unit of the prices, and the weight $b$ need not be one.

*Unified market.* #cite(<weiner1991pool>, form: "prose", supplement: [p.~96]) defines a market as unified, or integrated, if a change in supply or demand among any of its participants registers
among all buyers and sellers. Two regions can be one market with no trade between them, if trade would start when their prices diverged
#cite(<weiner1991pool>, supplement: [p.~97]).

*Spread.* If a change registers everywhere, the prices move together, so integration can be read from the relation between them. The amount by which the first price
departs from the weak form is the spread $s_t = y_(1t) - a - b thin y_(2t)$, in the unit of the first price. Prices are integrated in this sense if the spread keeps returning to a
stable level. The statistical form of this idea is cointegration (@sec-cointegration).

=== The No-Arbitrage Band <sec-no-arbitrage-band>

Moving a good has costs of carriage, such as shipping, insurance and tariffs @fattouh2010dynamics. Suppose that moving a unit costs $c_1$ from
the second place to the first and $c_2$ the other way. Arbitrage earns nothing inside the no-arbitrage band @obstfeld1997nonlinear,
$ -c_2 <= y_(1t) - y_(2t) <= c_1. $

*Half-width.* The edges of the band lie at a distance of #box[$theta = (c_1 + c_2) / 2$] on either side of the center #box[$a = (c_1 - c_2) / 2$]. With the spread measured from that center,
the band is $abs(s_t) <= theta$. All of these are in the unit of the prices.

*Effect on adjustment.* Inside the band arbitrageurs do not act, so the spread can drift without any force on it. Outside it arbitrage pulls the spread back. This is the dead zone of @sec-feedback. The threshold
models of @sec-bands are built on this idea. They estimate the size of the spread at which its behavior changes, which need not be the cost of moving the good.

=== Market Fragmentation <sec-market-fragmentation>

A market is fragmented, or in Weiner's word regionalized, when a change in one place no longer registers in the others #cite(<weiner1991pool>, supplement: [p.~96]).

*Patterns.* In terms of the spread, fragmentation can happen in three ways. First, the link can break: no weights and no constant keep the spread within bounds, and the prices
drift apart. Second, the adjustment can weaken: the spread still returns to its level but more slowly. Third, the band can widen, so that larger gaps persist before arbitrage acts.

*Causes.* Fragmentation follows from a barrier to moving the good, such as a restriction on trade or shipping, or from sellers pricing differently in each place. A cut in
what one place can supply does not by itself fragment a market. It does so only where it also removes the trade or the substitution that linked the places.

*Tests.* Cointegration tests ask whether the link holds, and the adjustment coefficients show whether the adjustment has weakened (@sec-cointegration). Tests for structural breaks ask whether
and where the relation changed (@sec-breaks), and threshold models estimate the band (@sec-bands). One pattern can have more than one cause. In a model that ignores the band, for example,
costlier arbitrage can show as weaker adjustment.

== Stationarity and Unit Roots <sec-stationarity>

Prices tend to wander, whereas the gap between two prices that stay linked does not. A series is stationary if its mean, its variance and the covariance between its values a fixed number of
periods apart do not change over time.

*Unit root.* The first-order autoregression ties each value of a series to the one before it, $y_t = c + phi y_(t-1) + epsilon_t$, where $c$ is a constant, $phi$ the autoregressive coefficient and
$epsilon_t$ a shock with mean zero and constant variance, uncorrelated over time. If $abs(phi) < 1$, a share $phi^h$ of a deviation from the mean is left after $h$ periods, so each shock fades and the series is stationary. If $phi = 1$, the series has a
unit root and no shock fades. With $c = 0$ it is the random walk of @sec-signals.

*Order of integration.* A stationary series is I(0). A series with a unit root whose change $Delta y_t = y_t - y_(t-1)$ is stationary is I(1), and one that must be differenced twice is I(2). Both the level and the change are therefore tested.

*ADF test.* The augmented Dickey--Fuller (ADF) test estimates
$ Delta y_t = c + rho y_(t-1) + sum_(i=1)^p gamma_i Delta y_(t-i) + epsilon_t, quad rho = phi - 1, $
#cont where $gamma_i$ is the coefficient of the change $i$ periods earlier and $p$ the number of lagged changes, which absorb serial correlation in the shocks and are chosen by an information criterion (@sec-inference). With lagged changes, $phi$ stands for the sum of the autoregressive coefficients. The null hypothesis is a unit root, $rho = 0$, and the alternative is $rho < 0$.
Under the null the $t$ statistic of $rho$ is not normally distributed @dickey1979distribution, so the test has critical values of its own @mackinnon1996numerical.

*Other unit-root tests.* The Phillips--Perron (PP) test @phillips1988testing leaves the lagged changes out and corrects the statistic with the
long-run variance of @eq-longrun. The Dickey--Fuller generalized least squares (DF-GLS) test @elliott1996efficient first removes the level or the trend by a regression designed for a root close to one,
where it has more power. #cite(<zivot1992further>, form: "prose") allow one shift in the mean at an unknown date under the alternative, because a stationary series whose mean shifts once can look like one with a unit root
@perron1989great.

*KPSS test.* The Kwiatkowski--Phillips--Schmidt--Shin (KPSS) test @kwiatkowski1992testing has the opposite null, that the series is stationary. It compares the running sum of the deviations
from the mean with the long-run variance. The sum grows for a series with a unit root, so large values reject stationarity.

*Reading the tests together.* A failure to reject by the unit-root tests together with a rejection by the KPSS test is evidence for a unit root, and the reverse is evidence for stationarity.
Both kinds of test may fail to reject when the sample is too uninformative, and both tend to point to a unit root when a stationary root is very close to one.

== Cointegration and Error Correction <sec-cointegration>

Cointegration is the statistical form of a long-run relation between series that each have a unit root. @sec-feedback introduces the idea for one gap, and this section states the model and the tests.

=== Long-Run Relations and Common Trends

Two I(1) series need not stay near each other. If some weighted combination of two or more of them is nevertheless stationary, the series are cointegrated @engle1987cointegration. For $N$ series
collected in a vector $bold(y)_t$, the combination is the weighted sum $beta^top bold(y)_t$, and the vector of weights $beta$ is a cointegrating vector. One weight is normalized to one.

*Rank and common trends.* The number of linearly independent cointegrating vectors is the rank $r$. Among $N$ series that are each I(1) there can be at most $N - 1$ of them. The series share wandering components, and each relation cancels one, so $N - r$ common stochastic trends are left. At $r = 0$ the series have no stable long-run
link. At $r = N - 1$ a single trend drives all of them and every pair is cointegrated.

=== The Vector Error-Correction Model

@eq-gain extends to any number of series and relations. A vector autoregression with $k + 1$ lags of the levels is the same model as the vector error-correction model
(VECM) with $k$ lagged changes @lutkepohl2005new,
$ Delta bold(y)_t = Pi bold(y)_(t-1) + sum_(i=1)^k Gamma_i Delta bold(y)_(t-i) + mu + bold(epsilon)_t, quad
  Pi = alpha beta^top, $ <eq-vecm>
#where[
- $bold(y)_t$ is the vector of the $N$ series in period $t$, and $Delta bold(y)_t$ its change;
- $beta$ holds the cointegrating vectors, and $alpha$ the adjustment coefficients of each series to each relation, so that $Pi bold(y)_(t-1)$ is the response to the gaps of the previous period;
- $Gamma_i$ is the matrix of the responses to the changes $i$ periods earlier;
- $mu$ is the vector of constants, and $bold(epsilon)_t$ the vector of shocks.
]

*Adjustment coefficient.* When a series and the gap are in the same unit, the coefficient $alpha$ of that series is its expected change over one period for each unit of the gap, so a daily and a weekly coefficient are not on the same scale. It is not the share of the gap that this change closes, because the weight of the series in the gap also matters. That share is $-beta_i alpha_i$ for series $i$, and the shares of all series add up to $-rho$, with $rho$ as defined below. A series whose coefficient is
zero ignores the gap and is called weakly exogenous for the long-run parameters.

*Weights.* For three series, with the weight of the first set to one, the gap or spread is $s_t = y_(1t) + beta_2 y_(2t) + beta_3 y_(3t) - c$, where $beta_2$ and $beta_3$ are the
weights of the other two and $c$ is the mean of the weighted sum. It is in the unit of the first series. A positive coefficient of the second series narrows a positive gap only when $beta_2$ is negative, and if the
weight is close to zero, even a large movement in that series contributes little. Two samples with different weights give coefficients that answer to different gaps. If the weights sum to zero, a common increase of all prices leaves the spread unchanged.

*Constant.* A restricted constant sits inside the long-run relation and gives the spread a fixed mean. An unrestricted constant sits outside it and also lets the series drift.

*Speed and half-life.* Leaving the lagged changes aside, the spread of a single relation changes by $Delta s_t = rho thin s_(t-1)$ with $rho = beta^top alpha$. All series contribute to
$rho$, so one coefficient can fall while the spread closes faster. Each period the gap is multiplied by $1 + rho$, and it closes when $rho$ lies between $-2$ and 0. The half-life $h$ is the number of periods until half of a gap is gone,
$ h = (ln 2) / abs(ln abs(1 + rho)), $ <eq-halflife>
#cont measured in the interval of the data. The ends of its confidence interval are the half-lives at the smallest and the largest $abs(1 + rho)$ in the interval for $rho$. Where that interval reaches
$rho = 0$ or $rho = -2$, the half-life has no upper end. @fig-decay sketches one gap that closes at two speeds, with no lagged changes and no new shocks. Each period removes the same share of what is left.

// A sketch of a gap that shrinks at two speeds, with the half-life of each marked (@eq-halflife). It carries no numbers.
#let decay-plot = {
  let (w, h, periods) = (300pt, 90pt, 12)
  let red = rgb("#b2182b")
  let at(t, share) = (t / periods * w, h - share * h)
  let path(rho, color) = place(curve(stroke: 1.4pt + color, curve.move(at(0, 1)),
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
      place(dx: 226pt, dy: 32pt, text(size: 9.5pt, fill: red)[slow correction])
      place(dx: 86pt, dy: 50pt, text(size: 9.5pt, fill: ink)[fast correction])
      for (share, label) in ((1, [initial gap]), (0.5, [half of it])) {
        place(dx: -58pt, dy: at(0, share).at(1) - 5pt, box(width: 54pt, align(right, text(size: 9pt, label))))
      }
      place(dx: 0pt, dy: h + 19pt, box(width: w, align(center, text(size: 9pt)[Time since the gap opened])))
    }))
  })
}

#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  sketch(decay-plot),
  caption: [],
) <fig-decay>]

*Stability.* The fitted system is checked through the roots of its characteristic polynomial, which is formed from the coefficients on the lagged series. A root outside the unit circle, the set of complex numbers of size one, belongs to a disturbance that dies away, a root on the circle to one that persists, and a root inside it to one that grows, the mark of an explosive system. These roots are the reciprocals of the poles of a digital filter, which lie inside the circle when the filter is stable. With integrated series, $N - r$ of the roots lie on or very near the circle.

*Residual checks.* Serial correlation left in the residuals is tested with the Ljung--Box statistic of @sec-autocorrelation. The test for autoregressive conditional heteroskedasticity (ARCH) @engle1982autoregressive regresses the squared residuals on their own lags, and a rejection
suggests that the variance of the errors changes over time.

=== The Trace Test

The method of #cite(<johansen1988statistical>, form: "prose") estimates the system by maximum likelihood and finds its rank at the same time @johansen1991estimation. It looks for the
combinations of the lagged levels that best predict the changes. A long-run relation predicts them, because the series move to close the gap, and any other combination predicts
nothing. The trace statistic for the null that the rank is at most $r$ is
$ Q(r) = -T sum_(i=r+1)^N ln(1 - hat(lambda)_i), $ <eq-trace>
#cont where $T$ is the number of observations used in the estimation and $hat(lambda)_i$ the $i$-th largest squared canonical correlation, a number between zero and one that measures how well a combination of levels predicts the
changes. The sum runs over the $N - r$ smallest, which the null treats as zero.

*Sequence of tests.* The first null is $r = 0$. If it is rejected, the next null is $r <= 1$, and the procedure stops at the first null it cannot reject. The statistic has critical values of its own @mackinnon1999numerical.
The test can also return $r = N$, full rank, which is what $N$ stationary series would produce and is not cointegration.

*Small-sample correction.* In small samples the test can select too many relations. The adjustment associated with #cite(<reinsel1992vector>, form: "prose") multiplies the
statistic by $(T - N kappa) / T$, where $kappa$ is the lag count, here the order of the autoregression in levels. Some authors use the number of lagged changes, one fewer. It cannot guarantee reliable inference in a short window.

=== Restrictions and Residual-Based Tests <sec-restrictions>

*Weak exogeneity.* A series does not respond to the gaps when its row of $alpha$ is zero, although it may still respond to lagged changes. This restriction is tested with a likelihood ratio (LR, @sec-inference). At rank $r$ the statistic is
$ "LR" = T sum_(j=1)^(r) ln((1 - hat(lambda)^*_j) / (1 - hat(lambda)_j)), $ <eq-lr>
#cont where $hat(lambda)_j$ and $hat(lambda)^*_j$ are the squared canonical correlations without and with the restriction and $T$ is as in @eq-trace. There is
one zero per relation, so the statistic has $r$ degrees of freedom.

*Weak and strong form.* The weak form of the law of one price is the same as cointegration and leaves $beta$ free. The strong form restricts $beta$ to the weights $1$ and $-1$ on a pair of prices and to
zero on every other series, which at rank one gives $N - 1$ degrees of freedom. It makes sense only when every price is in the same currency, and for goods of different quality it is a benchmark and not a law expected to hold.

*Residual-based tests.* The test of #cite(<engle1987cointegration>, form: "prose") regresses one series on the others and asks whether the
residual, the estimated spread, has a unit root. The null is no cointegration. The weights are chosen to make the residual small, so the
test has critical values of its own @mackinnon1996numerical. The test of #cite(<phillips1990asymptotic>, form: "prose") asks the same question with a correction of the PP kind.

== Structural Breaks <sec-breaks>

A structural break is a lasting change, at some date, in the relationship a model describes: its weights, its constant, its adjustment coefficients or the mean of the gap. A price jump that fades within days
is not a break.

*Known date.* An event can fix the date in advance, and the test then need not allow for a search. With $hat(mu)_1$ the average of a series before the date and $hat(mu)_2$ its average after it, the statistic is
$ z = (hat(mu)_2 - hat(mu)_1) / sqrt(hat(sigma)_("lr",1)^2 slash n_1 + hat(sigma)_("lr",2)^2 slash n_2), $ <eq-shift>
#cont where $n_1$ and $n_2$ are the numbers of observations in the two windows and $hat(sigma)_("lr",1)^2$ and $hat(sigma)_("lr",2)^2$ their long-run variances (@eq-longrun). When the mean did not change, $z$ is approximately standard normal. In a short sample
that approximation can be poor @kiefer2005new, and the distribution is then found by simulation. A rejection cannot show that the event caused the difference, because any other change near the date would have the same effect.

*Unknown date.* Without an event the test must search for the date. An F statistic compares the fit with and without a break at every candidate date, and the largest value, the supremum F (sup-F) statistic, is taken with its date @andrews1993tests.
A share of the sample at each end, the trimming, is left out, because each regime needs enough observations.

*Uncertainty of the date.* Each estimated date comes with an interval @bai1997estimation, which is narrow when the shift is large relative to the noise around it. Splicing two pieces of a series adds a jump that a
search can mistake for a break, so a break that is found is set against the dates of such joins.

*Cointegration with a regime shift.* #cite(<gregory1996residual>, form: "prose") extend the residual-based test to a relation that may shift once at an unknown date, in its level alone, in its level with a trend, or in its
level and its weights together. At each candidate date the shifted relation is fitted by least squares and a unit-root statistic is computed on the residual, either the ADF statistic or the $Z_t$ statistic of
#cite(<phillips1987time>, form: "prose"). The smallest value is the test statistic. The null is no cointegration, so a rejection says that the series are cointegrated once one shift is allowed for. It does not
show that a shift happened.

*Several breaks in a mean.* The search of #cite(<bai1998estimating>, form: "prose") divides the sample into regimes, each with its own mean, and chooses the break dates that make the squared deviations from those means as small as possible,
$ min_(T_1, dots, T_q) sum_(j=1)^(q+1) sum_(t in I_j) (x_t - overline(x)_j)^2, $ <eq-breaks>
#cont where $T_1 < dots < T_q$ are the $q$ break dates, $I_j$ is the set of periods in the $j$-th regime, $x_t$ is the series and $overline(x)_j$ its mean in that regime. The best division is found exactly for each $q$ up to a
maximum fixed in advance @bai2003computation. The search assumes that the series is stationary around the mean of each regime.

*Number of breaks.* The Schwarz criterion balances the fit gained from another break against the two parameters it costs, a mean and a date. It assumes uncorrelated deviations, so on a persistent series it tends to choose too many breaks. The sup-F test of no
break against each number of breaks is a second way to choose.

*Simulation of the search.* Tabulated critical values can reject too often in a short sample from a persistent series. Many series are therefore generated without a break but with the persistence of the data, and the
same search is run on each. The 95th percentile of their statistics is the 5 percent critical value. The share of such series in which the search places a break within a set window of a given date is the false-alarm rate at that date.

== Threshold Cointegration <sec-bands>

The error-correction model closes every gap at the same proportional rate. Under a no-arbitrage band only a gap outside the band is closed. A threshold model allows for these two regimes and estimates the
edge of the band from the data @balke1997threshold @obstfeld1997nonlinear.

*Band model.* With the spread $s_t$ measured from the center of the band, the band threshold autoregressive (band TAR) model is
$ Delta s_t = cases(
    c_- + rho_"out" s_(t-1) + epsilon_t & "if" s_(t-m) < -theta,
    c_0 + rho_"in" s_(t-1) + epsilon_t & "if" abs(s_(t-m)) <= theta,
    c_+ + rho_"out" s_(t-1) + epsilon_t & "if" s_(t-m) > theta,
  ) $
#where[
- $theta$ is the threshold, the distance from the center of the band to its edge, in the unit of the spread;
- $s_(t-m)$ is the threshold variable, the spread $m$ periods earlier, which decides the regime, and $m$ is the delay;
- $c_0$ and $rho_"in"$ are the constant and the slope inside the band, $c_-$ and $c_+$ the constants below and above it, and $rho_"out"$ the slope that the two sides share;
- $epsilon_t$ is the shock.
]

The full model also holds lagged changes of the spread, which absorb serial correlation. Each regime has its own constant, because under a band of inaction a spread returns to the edge of the band and not to its center.
@fig-band-model sketches such a spread. Inside the band it wanders, and beyond an edge it is pulled back.

// A sketch of a spread that wanders inside a band and is pulled back from beyond it (@sec-bands). It carries no numbers.
#let band-plot = {
  let (w, h, top, bound) = (330pt, 106pt, 6, 3)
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
      place(dx: 104pt, dy: 8pt, text(size: 9pt)[pulled back])
      place(dx: 252pt, dy: h - 18pt, text(size: 9pt)[pulled back])
      place(dx: 6pt, dy: edge(-1.7), text(size: 9pt, fill: ink)[band of inaction])
      place(dx: 0pt, dy: h + 5pt, box(width: w, align(center, text(size: 9pt)[Time])))
    }))
  })
}

#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  sketch(band-plot),
  caption: [],
) <fig-band-model>]

*Partial unit root.* A zero slope inside the band with reversion outside is called a partial unit root @fattouh2010dynamics. A failure to reject a unit root inside the band does not establish it, because slow correction is also possible.

*Estimation.* The threshold is found by a search over a grid of candidates. The model is fitted by least squares at each candidate, and the one that leaves the smallest sum of squared residuals is the estimate.
The candidates run between two percentiles of the size of the lagged spread, such as the 10th and the 90th. A spread that ranges more widely therefore moves the grid further out and can raise the estimate, with
no change in what arbitrage costs. The search is repeated at every delay, which shows how much the estimate depends on timing.

*Weak identification.* Where the sum of squared residuals is almost flat across the grid, the data hardly locate the edge of the band. The estimate may then sit at the end of the grid, or jump when the delay or a single observation changes.

*Test for a band.* The null is a linear model, in which every coefficient is the same in every regime, so the threshold exists only under the alternative. The Wald statistic of this restriction (@sec-inference) is computed at each candidate, and the largest value is taken (sup-Wald). Its distribution is not chi-squared @hansen1996inference and is found by the bootstrap of
#cite(<caner2001threshold>, form: "prose"), which regenerates the series under the null. The bootstrap can be run with a stationary spread and with a unit root, and the larger of the two $p$-values is the cautious reading. A rejection can come from the constants alone, so separate Wald tests say whether the constants, the slopes or the lagged changes differ.

*Reversion outside the band.* Whether the spread returns from outside the band is read from the $t$ statistic of $rho_"out"$, with critical values bootstrapped under a unit root. The spread may revert there even when a linear test finds no cointegration.

*Bootstrap interval.* New series are simulated from the fitted model, the threshold is estimated again on each, and the range that holds the central 90 percent of the
estimates is the interval (@sec-bootstrap). Simulated series that run away from any plausible range are dropped, and an interval with too many dropped draws is marked as not reliable. No theory guarantees that the interval covers the true threshold at
its stated rate. If the intervals are too narrow, those of two periods can be disjoint even though the thresholds are not estimated precisely enough to tell them apart.

== Hedging and Risk <sec-risk-background>

A buyer may suffer a large loss before a long-run price gap closes, so the risk of a day is measured on returns and not on the gap.

*Distribution of returns.* Skewness $S$ and excess kurtosis $K$ are the third and fourth standardized central moments of a distribution, the fourth less three, and both are zero for a normal distribution. For $n$ observations the Jarque--Bera statistic
$"JB" = n (S^2 + K^2 slash 4) slash 6$ @jarque1980efficient tests both at once against a chi-squared distribution with two degrees of freedom. Volatility clustering, the tendency of large price moves to be followed by large ones @cont2001empirical, weakens this
approximation, which is not valid for integrated price levels.

=== Hedging with Futures and Cross-Hedging <sec-cross-hedging>

A hedge is a futures position that gains when the asset brings a loss. A holder of the asset loses when its price falls and can sell futures, and a buyer awaiting a purchase loses when the price
rises and can buy futures #cite(<hull2022options>, supplement: [p.~71]).

*Cross-hedge.* The futures contract is often written on a different asset from the one to be protected, because no contract on that asset exists or because it is hard to trade #cite(<hull2022options>, supplement: [p.~79]). The two prices can then
differ on the day of the purchase, and the gain on the futures no longer matches the rise in cost.

*Basis risk.* The basis is the price of the exposure minus the price of the futures, and basis risk is the uncertainty about what it will be when the hedge ends #cite(<hull2022options>, supplement: [p.~77]). The variance that is left after hedging measures it. Two prices can share a long-run relation
but respond to the same news at different times of day. A hedge can then leave substantial daily basis risk even when a price gap closes over a longer period.

=== Use of the Minimum-Variance Hedge Ratio <sec-hedge-ratio>

@sec-residual gives the hedged return (@eq-hedged), the ratio that makes its variance smallest (@eq-ratio) and the effectiveness of the hedge (@eq-he). The ratio is the value of the futures position for each dollar of the exposure #cite(<hull2022options>, supplement: [p.~83]).

*Holder and buyer.* The hedged return of a buyer is that of a holder with the sign reversed. The two have the same variance, so one ratio serves both. On the return of the holder, the loss of the holder lies in the lower tail and the loss of the buyer in the upper tail.

*Fixed and changing ratios.* Effectiveness is biased upward when the ratio is fitted to the same returns, and more so in a shorter window. A static ratio carries the fitted value into the next window. A dynamic hedge instead requires a model of variances and covariances that change over time, for example one built on a generalized autoregressive conditional heteroskedasticity (GARCH) model @bollerslev1986generalized.

=== Loss Limits and Backtests

*Value at risk.* At a confidence level $c$, the value at risk (VaR) is the loss over a set horizon, such as one trading day, that is exceeded with a probability of only $1 - c$ #cite(<hull2022options>, supplement: [p.~514]). At 95 percent it is the loss exceeded on one day in twenty.

*Expected shortfall.* The average loss on the days on which the loss is at least the VaR is called the expected shortfall (ES) #cite(<hull2022options>, supplement: [p.~516]). For the holder both are read on the lower tail of the return, as @fig-loss-limit shows, and for the buyer on the upper tail. The bell curve is drawn only for illustration, and its shaded tail holds the share $1 - c$ of the days.
The VaR and the ES are stated as positive losses, so they carry a minus sign on the axis of the figure. Neither has a unit, and multiplied by a price each becomes a loss in the unit of that price.

// The loss limit and the average loss beyond it, on a bell curve drawn for illustration (@sec-risk-background).
#let loss-plot = {
  let (w, h, reach) = (330pt, 88pt, 3.4)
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
      drop(limit, h - 58pt)
      drop(mean, h - 34pt)
      place(dx: at(limit).at(0) - 120pt, dy: h - 70pt, box(width: 118pt, align(right, text(size: 9.5pt)[limit: $-"VaR"_c$])))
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
  sketch(loss-plot),
  caption: [],
) <fig-loss-limit>]

*Estimation from past returns.* The VaR is estimated by the empirical quantile of the returns in a past window, and the ES by the mean of the returns beyond it. No distribution is assumed, but at 99 percent the estimate rests on a few days and is imprecise.

*Hits.* A backtest counts each later loss beyond the limit as a hit. If the limit is right for every day, hits are independent and each occurs with probability $1 - c$. The test treats the estimated limit as given and does not measure how large the losses are.

*Coverage test.* #cite(<kupiec1995techniques>, form: "prose") compares the likelihood of the observed number of hits under the stated probability $1 - c$ with their likelihood at the observed frequency. The test ignores when the hits occur, and it rejects for too many and for too few. Its chi-squared distribution, with one degree of freedom, can be inaccurate when few hits are expected. The binomial probability of at least as many hits is then a one-sided check. Both take the limit as given and the hits as independent. When hits come in clusters, their $p$-values are not exact.

*Independence test.* A limit can have the right frequency of hits even when losses cluster. #cite(<christoffersen1998evaluating>, form: "prose") compares the likelihood of one common hit rate with that of two separate rates, one for the days after a hit and one for the days after no hit. The statistic also has one
degree of freedom. The sum of the two statistics is the joint test of conditional coverage, with two degrees of freedom.

== Earlier Studies in Detail

This section adds the detail that @ch-literature leaves out. It also says which sources could be read only as an abstract, a preprint or a working paper.

=== Global and Regional Markets <sec-origins>

#cite(<weiner1991pool>, form: "prose") tested whether prices in different regions move together. Trade flows cannot settle the matter, since two regions can share a market without trading, so the evidence had to come from prices #cite(<weiner1991pool>, supplement: [pp.~96--97]).

*Weiner's evidence.* The first method was the correlation of monthly percentage changes in landed prices, computed grade by grade #cite(<weiner1991pool>, supplement: [pp.~98--101]). For Saudi Light between January 1980 and March 1987 it was 0.20 between the United States and
Japan and 0.79 between northern and southern Europe #cite(<weiner1991pool>, supplement: [p.~100]). A switching regression, the second method, estimated the cost of shipping between two regions and the probability that they are separate markets #cite(<weiner1991pool>, supplement: [pp.~103--105]).

*Reply from the antitrust view.* #cite(<rodriguez1993test>, form: "prose") argued that regionalization matters for policy only if it gives sellers market power #cite(<rodriguez1993test>, supplement: [p.~122]). They applied the method of Johansen to monthly spot prices of WTI, Brent, Alaska North Slope and Dubai
and found three cointegrating relationships, the most that four such prices can have #cite(<rodriguez1993test>, supplement: [pp.~126--128]).

*Long run and short run.* #cite(<weiner1993reply>, form: "prose") accepted that the result implies unity in the long run but denied that it answered the original question, which was about supply disruptions and a horizon of at most a few months. In a crisis the capacity that has not been disrupted is strained to its limit, so unity in the long run says nothing about the short run.
The reply also objected that the spot prices were trade-press assessments and not transaction prices #cite(<weiner1993reply>, supplement: [pp.~225--229]). Futures settlement prices meet this objection in part, although they are not the regional landed prices that Weiner studied. Estimating how quickly prices correct goes some way toward the objection about the horizon.

=== Cointegration Studies <sec-wave>

#cite(<plante2019closer>, form: "prose") summarize the later literature as having found that oil prices tend to be cointegrated. #cite(<sauer1994measuring>, form: "prose") reports results that support Adelman's "one great pool." #cite(<gulen1997regionalization>, form: "prose") tested fifteen crudes between 1980 and 1995 and
concluded that the world market is unified, and a follow-up on weekly data agreed @gulen1999further.

*Qualified results.* #cite(<kleit2001regional>, form: "prose") estimated arbitrage costs for light crude markets in the 1990s and found substantial but mixed support for convergence. #cite(<liu2013pool>, form: "prose") related the prices of China to four major markets and report that
the long-run relationship exists in one regime only, and that international prices pull China's back toward equilibrium and not the reverse. #cite(<gronwald2024efficiency>, form: "prose") measure how far each of seven crude price series departs from a random walk and find that the departure converges across regions after 2006. The studies of Sauer, of Gülen, of Kleit, and of Liu, Chen and Wan are described here from their published abstracts, because the full texts were not available.

=== Nonlinear Adjustment <sec-thresholds>

#cite(<balke1997threshold>, form: "prose") let the equilibrium error follow a threshold autoregression that has a unit root inside a band and reverts to its mean outside it. #cite(<caner2001threshold>, form: "prose") supplied the inference for a threshold autoregression with a unit root.
#cite(<hammoudeh2008threshold>, form: "prose") report a long-run relationship between WTI, Brent, Dubai and Maya with asymmetry in how prices return to it. Balke and Fomby are described from their abstract and a 1992 working paper, and Hammoudeh, Ewing and Thompson from their abstract only.

*Thresholds in crude oil prices.* The study closest to the band analysis of this thesis is that of #cite(<fattouh2010dynamics>, form: "prose"), who applied the tests of Caner and Hansen to weekly differentials of ten crude pairs from January 1997 to October 2007. The figures quoted here are those of the working paper that preceded the article. Pairs of similar quality were stationary, two of
them with small thresholds of \$0.25 and \$0.32. Four of the five pairs of a light and a heavy crude showed a partial unit root, with thresholds from \$11.70 to \$14.70. The threshold may reflect transaction costs, in Fattouh's view, but its size is not derived.

*Effect of futures contracts.* Among pairs of similar quality, a futures contract on one side goes with the disappearance of the threshold from the adjustment. For pairs of different quality the picture is mixed @fattouh2010dynamics. Brent and Shanghai crude differ in quality, but each has an exchange-settled contract, so the
thesis holds no prior on the size of the band.

=== Structural Breaks <sec-breaks-lit>

The tests of Gregory and Hansen and of Bai and Perron are set out in @sec-breaks. Bai and Perron are cited for the method without a full reading.

*Breaks in oil price relations.* #cite(<caporin2019persistence>, form: "prose") tested monthly prices of WTI and Brent from 2000 to 2017 and report breaks in February 2011 and October 2014. The two were cointegrated before the first break but not while the spread was wide. This account follows the authors' preprint, not the
published article. #cite(<plante2019closer>, form: "prose") find that many differentials between crudes of different quality had a break in or around 2008. Some variant of the unit-root test fails to reject at 1 percent for 34 of 59 monthly differentials, but with one break allowed and the lag chosen by the Schwarz criterion the test rejects for all of them. These figures are
those of the working paper of 2019, which was published as an article in 2021. A break can thus pass for missing mean reversion.

*Change after a known date.* #cite(<liao2026smooth>, form: "prose") identify the cointegrating rank from a stable sample before a known date and then let the adjustment coefficients and the cointegrating vectors evolve smoothly after it. Their results for Brent, the dollar price of the euro and gold around the invasion of Ukraine on February 24, 2022, suggest that the relationship changed
smoothly. In their simulations with 200 observations after the date, the test of whether the parameters stay at their earlier values rejects a true null at a rate of 0.101 against a nominal 0.05, and a false one at a rate of 0.252 @liao2026smooth.
#assert(nums.desc_n_post < 200 and nums.desc_n_post_weekly < 200, message: "the sample after the closure is no longer smaller than the smallest of Liao and Wang")The sample after the closure in this thesis, #num("desc_n_post") daily and #num("desc_n_post_weekly") weekly observations, is smaller still.

=== Shanghai Crude Oil <sec-baselines>

The studies that include Shanghai disagree about how many trends link the prices and about whether Shanghai responds to the gap.

*Number of common trends.* @tab-rank gives the cointegrating rank $r$ and the number of common trends $N - r$ from the Johansen test of each study. The studies differ in frequency, sample and set of series, so a disagreement cannot be traced to any one of these. #cite(<fanelli2026hmm>, form: "prose") and
#cite(<zanatta2025statarb>, form: "prose") hold back a final portion of their data and do not state clearly which portion enters the test, so the table gives the whole period. The order is the one that each study states. Fanelli et al. state an order of two but print an equation with two lagged changes, which is an order of three (@sec-rank).

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: (2.7cm, 1fr, auto, auto, auto, auto, auto),
    align: (left, left) + (center,) * 5,
    table.header(repeat: true, [Study], [Series], [Sample], [Frequency], [VAR order], [$r$], [$N - r$]),
    [#cite(<rodriguez1993test>, form: "prose")], [WTI, Brent, Alaska North Slope, Dubai], [1982 to 1992], [Monthly], [4], [3], [1],
    [#cite(<yang2020transmission>, form: "prose")], [WTI, Brent, INE], [Mar to Jun 2018], [5-minute], [By AIC], [1], [2],
    [#cite(<di2021shanghai>, form: "prose")], [Nine, including SC], [Mar 2018 to Dec 2019], [Daily, 461], [4], [2], [7],
    [#cite(<fanelli2026hmm>, form: "prose")], [Brent, SC, WTI], [Mar 2018 to Jun 2023], [Weekly], [2], [1], [2],
    [#cite(<zanatta2025statarb>, form: "prose")], [Brent, SC, Dubai, WTI], [Mar 2018 to Mar 2025], [Weekly], [2], [3], [1],
    table.hline(),
  )),
  caption: [],
) <tab-rank>]

The result of Zanatta rests on a classification that is not clear-cut. The text calls the series non-stationary, while the table lists DF-GLS $p$-values below 0.05 for all four #cite(<zanatta2025statarb>, supplement: [p.~44]). The ADF, PP and KPSS tests in the same table point to a unit root, so under the rule of @sec-rules the
result would be reported as ambiguous.

*Response of the Shanghai price.* @tab-alpha sets out the second dispute, on which the headline test is built. For #cite(<fanelli2026hmm>, form: "prose") it gives the adjustment coefficients, with standard errors in parentheses and three asterisks for significance at 1 percent. For #cite(<di2021shanghai>, form: "prose") it gives the two statistics they report for the test of $alpha = 0$ and says whether they
mark them as significant at 5 percent. The paper labels the two only 1 and 2. Their size and order fit a test with one and then with two relations imposed (@sec-reconciliation). On that reading the second statistics of Brent and WTI, 5.46 and 5.88, fall just short of 5.99, the 5 percent critical value for two relations, although the paper marks them as significant. #cite(<yang2020transmission>, form: "prose") report only whether the error-correction term is significant.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: (auto, auto, 1fr, 1fr, 1fr),
    align: (left,) + (center,) * 4,
    table.header(repeat: true, [Study], [Data], [Brent], [WTI], [Shanghai]),
    [#cite(<fanelli2026hmm>, form: "prose")], [Weekly], [0.059 (0.151)], [0.063 (0.149)], [0.419\*\*\* (0.121)],
    [#cite(<yang2020transmission>, form: "prose")], [5-minute, 2018], [Not significant], [Not significant], [Significant, but not in INE daytime trading],
    [#cite(<di2021shanghai>, form: "prose")], [Daily, 461], [Rejects $alpha = 0$ \
      (5.45, 5.46)], [Rejects $alpha = 0$ \
      (4.40, 5.88)], [Does not reject \
      (1.09, 1.22)],
    table.hline(),
  )),
  caption: [],
) <tab-alpha>]

*Sources and data choices.* The account of Fanelli et al. follows the arXiv preprint, version 3, and was not compared with the published article. The paper of Yang and Zhou was read as the working paper that carries the text of the published article. Zhang et al. carry prices forward when one of their nine markets is closed @di2021shanghai. A carried price
records a zero change and shifts the measured response to the next trading day (@sec-sampling). @sec-reconciliation compares the calendars.
