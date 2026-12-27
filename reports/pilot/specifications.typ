#import "template.typ": ph, phnote, phcite, phref, phfig, phtab, phcode, phs, num, longdate, where, cnt, cont, nums

// A number to `d` decimals with the zeros kept.
#let fixed(v, d: 3) = {
  let parts = str(calc.round(v, digits: d)).split(".")
  let frac = if parts.len() > 1 { parts.at(1) } else { "" }
  parts.at(0) + "." + frac + "0" * (d - frac.len())
}

= Econometric Model Specifications <app-models>

The original tests address the four hypotheses in @sec-hypotheses. The following specifications preserve their choice of sample, fitted relation, lag selection and uncertainty calculations separately from the later correlation experiment.

== Cointegration Analysis <ch-methods>

=== Integration Order and Decision Rules <sec-rules>

The interpretation of rank in this study assumes I(1) prices, which wander but have stationary changes. No single test
settles this, so the ADF, PP, DF-GLS and KPSS tests are read together. The first three start from a unit root and the KPSS test starts from stationarity (@sec-stationarity). The classification rule is fixed in advance. A series is I(1) only if the ADF, PP
and DF-GLS tests all fail to reject a unit root at 5 percent and the KPSS test
rejects stationarity at 5 percent. The implementation also labels a series I(0) if all three
unit-root tests reject and KPSS does not, a convention added to make the tests on first
differences easier to read. All remaining combinations are ambiguous. A series classified as
ambiguous stays in the analysis, but the later models are then interpreted with more caution.

The tests are applied to log prices,
in levels and in first differences, and the replication window is tested on
dollar prices as well, because the replication is estimated on them. The baseline
specification has a constant and no trend, with the number of lagged differences of the ADF, DF-GLS and Zivot--Andrews tests
chosen by the Schwarz criterion @schwarz1978estimating. The PP and KPSS tests take no lag and use an automatic bandwidth. The Akaike criterion
@akaike1974new and a constant with a linear trend are reported beside this baseline, and
the verdict is read from the baseline alone. The Zivot--Andrews test
@zivot1992further, which allows one break at an unknown date under the
alternative, is reported with each verdict in levels and never changes it.

The proposal specifies Schwarz lag selection, with the Akaike criterion alongside it.
The adjustment comparison departs from this rule (@sec-posthoc). The trace test uses
the uncorrected statistic at 5 percent, and the corrected one beside it shows how sensitive
the result is to the length of the window. The separate likelihood-ratio test of zero
post-closure adjustment asks a different question from the test of a decline, because the
adjustment can fall without disappearing. Both tests rest on a coefficient that may be estimated imprecisely.

The proposal calls for a measure of uncertainty for every estimate, but the split-sample
equilibrium weights and the return variances are reported as point estimates only. The thesis
reports the specifications searched across lag orders, delays and trimming choices.
The bootstrap procedures use #cnt("reconcile_boot_draws") draws with fixed seeds, and
block resampling uses a mean length of #num("reconcile_boot_block") observations.

=== Rank and Adjustment <sec-vecm-method>

The vector in @eq-vecm contains Brent, Shanghai and WTI in that order.
The main model uses dollar levels, and an autoregression of order $p$ in
levels gives $k=p-1$ lagged differences. The constant is unrestricted and lies
outside the long-run relation. The proposal and the text of
#cite(<fanelli2026hmm>, form: "prose") describe a restricted constant, but the
critical values published in that study correspond to the unrestricted case, and
the replication follows those values. The restricted case was not searched. The values used are those for prices with a linear
trend @mackinnon1999numerical. For prices without one the values for the same constant are larger @hamilton1994time, so the test can then find too many
relations, and @sec-prewar reads the pre-war rank against both sets.

The number of lagged differences is chosen from zero to eight by the Schwarz
criterion, with the Akaike criterion reported beside it. No minimum is imposed, so a criterion may select none. Each specification is also estimated at zero,
one and two lagged differences and at the orders the two criteria select, so that
no result rests on a single order. The levels autoregression is also
checked for characteristic roots inside the unit circle, which would mean that a disturbance grows instead of
dying away (@sec-cointegration). The outcome is in @sec-rank-results and @sec-rank.

The trace procedure in @eq-trace starts at rank zero and uses the first
rank for which the null is retained at 5 percent @johansen1988statistical
@johansen1991estimation @mackinnon1999numerical. In small samples the test can find too many relations, and the Reinsel–Ahn factor @reinsel1992vector
@johansen2002small scales the statistic down to allow for this. The trace statistic uses
the regression sample, whereas the factor uses all rows in the window, including those lost
to lagging, and the difference matters most in the short weekly sample.
The results report both readings of the lag count, the order of the
levels autoregression and the number of lagged differences.

The replication estimates the model with one relation imposed, as
#cite(<fanelli2026hmm>, form: "prose") do, and reports the rank that the trace
test finds beside each estimate. Imposing one relation makes the estimates
conditional on a rank that the trace test does not always support (@sec-rank), so
the restriction test below is also run with two relations imposed, the setting in
which #cite(<di2021shanghai>, form: "prose") apply it. The vector $beta$ is normalized so that Brent has coefficient one, and the
spread is $beta^top bold(y)_t$ less its mean over the sample,
$ s_t = y_("Brent",t) + beta_"SC" y_("SC",t) + beta_"WTI" y_("WTI",t) - c, $ <eq-three-prices>
#cont where $y_("Brent",t)$, $y_("SC",t)$ and $y_("WTI",t)$ are the prices of Brent, Shanghai crude and WTI, $beta_"SC"$ and $beta_"WTI"$ are the weights of the last two, and $c$ is
the mean of the weighted sum. The spread is in dollars per barrel, the unit of Brent. When Shanghai crude is priced in yuan, its weight is in dollars per yuan and its adjustment coefficient in yuan for each dollar of the
spread. The sum of the weights measures the sensitivity of this spread
to a common price movement (@sec-cointegration).

The thesis's own panels leave out the days on which Shanghai was closed and carry a Brent or WTI
price forward for at most #num("fill_cap") Shanghai trading days, while the
replication panel follows the construction of the replicated study. The negative settlement of WTI on
#longdate("wti_negative_settlement"), is a valid price. The thesis's own panels keep it in the levels
estimates and the replication panel omits it, and the estimates that span it are also reported without it,
except the rolling windows, which mark it (@sec-reconciliation, @sec-split).

A likelihood-ratio test asks whether a price responds to the spread at all. Following
#cite(<di2021shanghai>, form: "prose"), the test in @eq-lr
sets the row of $alpha$ for each benchmark in turn to zero, and
the restricted system conditions on the current change of the series being tested.

The statistic is compared with a chi-squared distribution with $r$ degrees of freedom: one
for a single relation, and two when two are imposed, where the restriction is that
the row of $alpha$ is zero across both. It is preferred to the $t$-test
on the coefficient, whose standard error is taken conditional on the estimated
$beta$. Both are asymptotic, and the samples of this thesis are short. The shortest are the period after the closure
and a sample that ends on #longdate("reconcile_end_early"), used to compare the estimates with an
earlier study (@sec-reconciliation). Because the asymptotic approximation may be poor in samples this short, the
test is checked by a bootstrap. The model with the restriction imposed is
estimated, its residuals are resampled in rows by the stationary bootstrap, data
are generated from it recursively, and the statistic is recomputed on each. The
$p$-value is the share of statistics at least as large as the observed one, with
one added to the numerator and the denominator. The resampling is run at the mean
block length fixed in advance and with single rows resampled independently.
Both are reported, because a long block can inflate the null distribution of a residual bootstrap in samples of this size, while single rows discard any serial dependence left in the residuals (@sec-reconciliation). In samples this short a failure to reject is weaker evidence than a rejection.

The headline comparison is of Shanghai's coefficient, because in the study replicated here Shanghai is the price that
responds to the spread: its coefficient is #num("vecm_ffr_alpha_sc"), and those of Brent and WTI are not significant
#cite(<fanelli2026hmm>, form: "normal"). A weaker link after the closure is therefore looked for in Shanghai's response.
The same estimate is made separately before and after the closure. With $hat(alpha)_"SC"^"pre"$ and $hat(alpha)_"SC"^"post"$ the
adjustment coefficients of Shanghai crude in the two samples and "se" their standard
errors,

$ z = (hat(alpha)_"SC"^"pre" - hat(alpha)_"SC"^"post") / sqrt("se"_"pre"^2 + "se"_"post"^2). $ <eq-z>

The one-sided alternative in @eq-z is a lower post-closure coefficient, tested at
5 percent. The denominator treats the estimates from the two disjoint windows as
independent, which is an approximation if there is dependence across the boundary.
Each standard error also conditions on the estimated equilibrium relation.

With Brent's weight normalized to one, a positive spread raises the fitted change in
Shanghai when $alpha_"SC" > 0$. That response narrows the spread only if Shanghai's
weight is negative (@sec-cointegration), and its estimated weight changes sign across
the split (@sec-postbreak). The test therefore compares signed coefficients on two
potentially different spreads, and the sensitivity check holds the pre-war vector fixed
so that the spread is defined in the same way in both windows (@sec-split).

The persistence of the spread is measured separately. With Brent's weight
normalized to one, the speed of the spread, defined in @sec-cointegration, is $rho = alpha_"Brent" + beta_"SC" alpha_"SC" + beta_"WTI" alpha_"WTI"$,
which combines the responses of all three prices. The reported half-life, in trading
days or weeks according to the panel, ignores transient lagged changes and describes
decay only for $-2 < rho < 0$.

=== Split-Sample Estimation <sec-split>

A test of cointegration on the whole sample assumes the stability that the closure puts in question: one
cointegrating vector and one set of adjustment speeds for the entire period. The headline question is whether the
adjustment changed, so the system is estimated separately on the two sides of #longdate("break_date"). The window
before the closure runs from the start of the sample to #longdate("prewar_end"), and the window after it from
#longdate("break_date"), or the first complete row after it, to #longdate("sample_end"). The date is fixed in advance
(@sec-break-method).

In each window the trace test of @sec-vecm-method is applied to the dollar system in levels, and in logarithms where
every price is positive. That rules out logarithms in the earlier window on the calendar that keeps #longdate("wti_negative_settlement"). The trace test is applied at zero, one and two lagged differences and at the orders that the Schwarz and Akaike
criteria select, on the daily and on the weekly panel, and in the earlier window on both treatments of that day. The
window after the closure holds #num("split_n_post_daily", digits: 0) daily and #num("split_n_post_weekly", digits: 0)
weekly rows, so the rank found there is labeled descriptive wherever it is quoted: the asymptotic critical values do not
suit samples of that size. The correction of #cite(<reinsel1992vector>, form: "prose"), reported beside the
statistic, is only a partial remedy. When the regressors in each equation take up most of the rows on which the
statistic is computed, a specification is flagged as thin and reported, not dropped, because the search over orders is not
capped to avoid such cases. After the closure #num("split_thin_post_weekly", digits: 0) of the
#num("split_specs_post_weekly", digits: 0) weekly specifications are flagged. The flag is only indicative and does not rest on a formal test.

Whatever the trace test finds, the error-correction model of the headline comparison imposes one relation in each
window, as the replication does. The estimates of adjustment in both windows are therefore conditional on a rank that the test
does not always support. Before the war it finds full rank, or rank two with the critical values for prices without a trend (@sec-prewar). Full rank is also what stationary series produce, and with critical values that assume a
linear trend the test finds it too often when the prices have none, so it is read with caution. The headline keeps one relation all the same, so that its coefficients can be compared with those of the
replication. If more than one relation ties the prices, the imposed one is one of them or a mixture. The coefficient then leaves out the response to the others, and its standard error does not allow for the choice of rank. The headline comparison is not repeated at rank two, and the test of weak exogeneity at that rank is run only in the reconciliation. That is the part of the thesis that asks why
#cite(<fanelli2026hmm>, form: "prose") find that Shanghai adjusts and #cite(<di2021shanghai>, form: "prose") find
that it does not (@sec-reconciliation). Each window has its own cointegrating vector, because the two are
estimated apart, and the adjustment coefficients of the two windows are then the speeds of two spreads that need not be
the same. The comparison of @eq-z, which is the headline, uses each window's own relation. A second arm holds the vector of the earlier window fixed and estimates the adjustment after the closure with it, so that the two coefficients belong to the
same spread. It is reported beside the headline as a check.

The same model is also estimated on rolling windows of #num("rolling_width", digits: 0) daily rows, as long as the sample
after the closure. The windows are laid back from the end of the sample #num("rolling_step", digits: 0) rows at a time, with the vector
estimated again in each window and, as a second arm, held at the pre-war one. Each estimate carries a studentized
bootstrap band, and windows that straddle the closure or hold #longdate("wti_negative_settlement"), are marked but
kept. Consecutive windows share rows, so the sequence describes the adjustment over time and
cannot test for a trend (@sec-rolling).

In the bootstrap of the comparison each window is simulated from its own fitted rank-one model. Its residual rows are resampled by the stationary
bootstrap, independently for the two windows, at the block length fixed in advance and with single rows,
#cnt("reconcile_boot_draws") draws each. The cointegrating vector is estimated again on every draw. On each draw the statistic is the simulated difference less the observed one, divided by the standard error of that draw. The interval for the difference is the 5th to 95th percentile of the draws. It is not corrected for the
distance of the draws from the estimate, a distance that is large in the weekly cell.
The bootstrap checks of the headline comparison are run only on the cells of
the headline specification: dollar prices in levels, two lagged differences, #longdate("wti_negative_settlement"), kept, at each frequency.
The three checks are the studentized statistic, the interval for the difference of the two
coefficients and the likelihood-ratio test that the coefficient after the closure is zero.
The other specifications carry asymptotic $p$-values, which are not corrected for the number of specifications
tried. Every dollar specification estimated in both windows is reported in full (@sec-adjustment-checks).

Every cell and specification is estimated a second time with Shanghai crude priced in yuan, on the same rows, so that a
difference between the two sets of results comes from the currency. Brent and WTI stay in dollars. The statistic
$z$ is a ratio of an estimated difference to its standard error and does not depend on the units of Shanghai's price.
The cointegrating vector and the adjustment coefficients, by contrast, are in the units of their currency and are not compared
across currencies. The headline cell in yuan has its own bootstrap checks of the same kind. The dollar system is the headline and the
yuan system a check on it. Neither is taken to measure the adjustment of the contract better: the dollar price combines a Shanghai settlement with a New York
noon rate (@sec-panel), and the yuan price leaves out the currency in which the other two prices are quoted.

The strong form of the law of one price is tested inside the same system. The likelihood-ratio test of
#cite(<johansen1991estimation>, form: "prose") asks whether the single cointegrating vector equals the equal-weight
differential of a pair, Brent and Shanghai, Brent and WTI, or Shanghai and WTI, and is compared with a chi-squared
distribution with two degrees of freedom. What the test can show is whether the data are compatible with equal weights in the one relation that is imposed. It cannot show whether a pair is cointegrated, because
a pair can be cointegrated with unequal weights. A rejection is also to be expected when the estimated relation puts most of its weight on the third price, because the restriction sets that weight to zero. The three tests are
not corrected for their number.

The tests are run with Shanghai crude in dollars. A price in yuan is the dollar price multiplied by
the exchange rate, which is well above one, so equal weights would set one yuan against one dollar. A rejection is then expected even for two prices that are always equal in dollars, so the restriction has no clear economic meaning and is not tested. The pair of Brent and WTI is in dollars either way, and its restriction gives Shanghai no
weight. Its result can still depend on the currency, because the free vector it is compared with contains Shanghai's price, so this one test
is also run with Shanghai in yuan. That run was added after the analysis was complete (@sec-posthoc).

// "Weiner" is the author of the 1991 and 1993 papers (the objection that cointegration is
// silent on the short run), not the Wiener measure; the heading names the objection so it cannot be misread.
=== Interpreting a Change in Adjustment <sec-weiner>

The strongest published objection to a cointegration design for this question is that of
#cite(<weiner1993reply>, form: "prose"), for whom unity in the long run says nothing about the short run of a
supply disruption (@sec-origins). When spare capacity is scarce, a price gap may persist because suppliers cannot
redirect crude quickly enough. This motivates the directional alternative in @eq-z.
The post-closure estimate covers #longdate("break_date"), to #longdate("sample_end"),
including the partial reopening. Its equilibrium vector comes from this short sample,
so the comparison is repeated at the vector of the earlier window (@sec-split).


The threshold model (@sec-threshold) allows adjustment to depend on the size of the spread.
A change in the response to past spread changes can generate nonlinearity even if the
response to the level remains similar. The band only describes how the spread behaved, since the cost of arbitrage is not measured here.

The results are subject to three limits. The post-closure window spans several phases of one event, so a difference between the two windows cannot be separated from anything else that changed on the same date. The
rank found there is descriptive. The test of adjustment has little power in so short a sample, so a failure to reject
does not mean that nothing changed.

The third limit can be put in numbers. If the standard errors of the headline estimates are taken as known, the test in @eq-z rejects in only about
#num("head_power_full_loss_pct_daily", digits: 0) percent of samples even if the whole pre-war response was lost. It takes a fall of at least #fixed(nums.at("head_min_fall_daily"), d: 3) to reject, when the
pre-war coefficient is #fixed(nums.at("head_alpha_pre_daily"), d: 3). The figure is computed from the estimates themselves, so it explains a failure to reject and is not separate evidence about the closure. The test is kept all the same, because the proposal had fixed its form and its level, and one chosen after the estimates were seen would have no known error rate. Its lag order is not the one the proposal planned (@sec-posthoc).

The absence of cointegration after the closure is not described as a fragmentation of the
market unless the threshold test also finds no mean-reverting outer regime, because a linear test has little power against a band of inaction (@sec-thresholds). Even then the evidence would not be conclusive, because the threshold test may fail to detect a return that exists.


The rule also has a blind spot, which was recognized only once the results were known. It looks for a system in which no long-run relation is left. If Shanghai alone broke away while Brent and WTI stayed
tied, one relation would survive and the first condition would fail. The weight
of Shanghai in the surviving relation therefore has to be read beside the number of relations (@sec-fragmentation-evidence).

== Structural-Break Analysis <sec-break-method>

The split at #longdate("break_date"), is fixed in advance, so nothing in the
design depends on a break being found there. The searches of this section ask
instead where the data themselves place breaks, and whether one lies near that date. One search
looks for a break in the cointegrating relation, the other for breaks in the mean of
the spread that the relation leaves.

The first is the residual-based test of
#cite(<gregory1996residual>, form: "prose"). Brent is regressed on Shanghai crude
and WTI, and the relation is allowed to shift at an unknown date. The ADF and
Phillips $Z_t$ statistics of the residuals are computed at every candidate date
from 15 to 85 percent of the sample (@sec-breaks). The null is no cointegration and the alternative is
cointegration with one break, so a rejection does not show that a break exists or that the market fragmented. The test is run on the full sample in every combination of the following, #cnt("gh_specs") specifications in all:

- three models: a shift in the level, a shift in the level with a trend, and a shift in the coefficients;
- the two frequencies, each with and without #longdate("wti_negative_settlement"), the day of the negative WTI price;
- four lag rules: the Schwarz choice, or one, two or four lags fixed (the authors of the test step down from six
  lags by a $t$-test, and the critical values do not depend on the rule);
- three price forms: dollar levels, yuan levels and dollar logarithms, the last omitted where the negative
  price is kept.

Its headline cells are the dollar levels with the negative price kept and the lag chosen by the Schwarz criterion, one for each frequency and model, and each dates a break by both statistics. The search cannot reach the
closure: the #cnt("gh_post_rows_daily") daily and #cnt("gh_post_rows_weekly") weekly
rows from #longdate("break_date"), lie beyond the last date that can be tried, so it can only date earlier breaks.

The second is the search of Bai and Perron
@bai1998estimating, @bai2003computation
for several breaks in a mean. Its series is the spread: Brent less the
least-squares relation on Shanghai crude and WTI fitted to the rows up to
#longdate("prewar_end"), and evaluated on every row. The rows after that date are therefore
out of sample, and a change in the level or the weights of the relation could appear as a shift in the mean of the spread. The theory requires the spread to be stationary about its means, which the
thesis tests (@sec-break-premises). The break dates that minimize the squared deviations from
the regime means (@eq-breaks) are found exactly by dynamic programming, for every number of breaks $q$ up to
five. At a trimming of 15 percent a regime is at
least #num("bp_min_len_daily_t15") daily or #num("bp_min_len_weekly_t15") weekly rows,
more than the #cnt("gh_post_rows_daily") and #cnt("gh_post_rows_weekly") that follow
the closure. Trimmings of 10 and 5 percent are therefore run as well, down to
#num("bp_min_len_daily_t05") and #num("bp_min_len_weekly_t05") rows. With the two
frequencies, the two currencies and the negative price kept or dropped, that gives #num("bp_cells")
combinations, all of them reported.

The number of breaks is chosen by the Schwarz criterion
@schwarz1978estimating, which assumes uncorrelated errors; the spread is persistent,
so the criterion is expected to choose too many. The sup-F test of no
break against $q$ breaks is therefore reported for every $q$ from one to five. Its
critical values are simulated for each trimming and, in the headline cells, for the cell's
own persistence. The headline cells here are the dollar levels with the
negative price kept, at each frequency and trimming. Each break comes with a 90 percent interval from the
limiting distribution of the break date @bai1997estimation. Every break of the Bai--Perron search, and each of the #num("bc_gh_rows") dates that the
Gregory--Hansen search picks in its headline cells, is set against the candidate dates of the event chronology (@sec-chronology) and the roll dates of the three
contracts. It is near an event if it lies within #num("bc_near_days") days of it.

The shift in the mean of the spread at the closure date needs no search over dates, although it is reported across several bandwidths and baselines without a correction
for their number. It is the
difference between the mean from #longdate("break_date"), and the mean over a
baseline before it. The statistic $z$ in @eq-shift divides that difference by a
Newey--West standard error, which allows for serial correlation @newey1987simple. The null is
equal means, against a change in either direction. Three baselines are reported, because the spread was lower in the
last two years before the war than in 2018 and 2019: the last 250 daily rows (50 weeks), the last 500
and all pre-war rows.

The long-run variance in that standard error is estimated at two bandwidths at each frequency: 20 and 60 days on daily data, and 4 and 12 weeks on weekly data. The statistic is also
computed on two sub-windows after the closure, from the closure to the ceasefire and from the ceasefire on, at a shorter bandwidth. On windows this short the $z$ statistic rejects too often when nothing moved, at every one of
these bandwidths. Each reading is therefore compared with a reference simulated for its own window, baseline and
bandwidth, built in three steps:

+ The regimes of the pre-war spread are taken from the Bai--Perron search at 5 percent trimming, with the number
  of breaks chosen by the Schwarz criterion, keeping only the breaks dated more than 180 days before the closure.
+ Autoregressive noise is fitted to the residuals about those regimes, and #cnt("cl_null_reps") series are drawn
  from it with no change at the closure.
+ The noise after the closure is scaled by the observed ratio of its standard deviation to the pre-war one.

The critical value is the 95th percentile of
the absolute $z$ and the $p$-value is the share of simulated values at least as large as the observed one. A
second reference needs no model of the noise: the same statistic at every pre-war date
with as many rows on either side, a placebo in time. Because the test is two-sided, two shares of these dates are
reported: those with a rise at least as large, and those with a shift at least as large in either direction. The windows
overlap, and real shifts in the pre-war spread are among them, so the comparison is conservative.

Because the search can place a break near the closure even when nothing moved, its false-alarm rate
(@sec-breaks) is simulated. Each simulated series is built from the regimes of the pre-war spread, plus autoregressive
noise fitted to the residuals about them. Only the pre-war breaks dated more than 180 days before the closure are kept,
so that none is planted near it. The search and the selection are run on each of #cnt("cl_reps") such series.
In one version the mean after the closure is left at that of the last regime. This measures how often a break is placed near
the closure when nothing changed there. In the other it is set to the mean the data show, which measures how often a real shift of that
size is found. The noise after the closure is left as before the war or scaled by one of two observed ratios, that of its standard deviation to the standard deviation of the pre-war residuals or to that of the whole pre-war spread. A break counts as near the closure
if it lies within #num("cl_window_days") days of it. The same searches and the same count are run around the invasion of Ukraine in 2022, a date at which a break is documented, to check whether the method finds it. That validation and its design are set out with its results (@sec-validation).

Two checks concern the assumptions of the searches. The stationarity of the spread is
tested by the residual-based tests of Engle and Granger @engle1987cointegration and of
Phillips and Ouliaris @phillips1990asymptotic on the pre-war regression of Brent on
Shanghai crude and WTI of each cell. Their critical values allow for estimated
coefficients, and the first takes a lag chosen by the Schwarz criterion and by the Akaike
criterion @akaike1974new. The second check concerns the roll of the Shanghai contract,
which adds the gap between the two contracts to the unadjusted level, on
#longdate("break_date"), among other days. The gap is removed by scaling the level at each
roll, anchored at the closure, and the shift test and the search at 5 percent trimming are repeated.
A level adjusted in this way is not a price, and it carries the drift of the accumulated gaps, most of them positive (@sec-contract-mechanics), so the check removes the step at each roll but not
that drift. Brent and WTI are spliced front-month series and are not adjusted, because without a second contract's price on the roll day the gap cannot be told from the market's move on the day.

== Threshold Analysis <sec-threshold>

A linear adjustment coefficient averages across spreads that may differ greatly in size. To examine whether the adjustment depends on that size, the study fits the band TAR of
#cite(<balke1997threshold>, form: "prose") using the four steps of
#cite(<fattouh2010dynamics>, form: "prose")
on the spread before the war. The spread is the deviation of Brent from its fitted relation with Shanghai crude
and WTI, so that the threshold is a number of dollars per barrel. Fattouh's own model has two regimes on the
signed spread and a delay chosen by the largest statistic, whereas the model here has a symmetric band and a delay
fixed in advance.

The estimated model in @eq-band adds $k$ lagged changes of the spread $s_t$ to the band TAR of @sec-bands. The
spread $m$ periods earlier decides the regime. The slope and the coefficients on the lagged changes take one set of
values inside the band and another outside it, where the two sides differ only in their constants. With one constant for both sides, the estimated threshold was biased upward in
simulation. A test kept with the code checks that the separate constants recover a band planted in simulated data
(@app-code).

$ Delta s_t = cases(
  c_- + rho_"out" s_(t-1) + sum_(j=1)^(k) gamma_j^"out" Delta s_(t-j) + epsilon_t & "if" s_(t-m) < -theta,
  c_0 + rho_"in" s_(t-1) + sum_(j=1)^(k) gamma_j^"in" Delta s_(t-j) + epsilon_t & "if" |s_(t-m)| <= theta,
  c_+ + rho_"out" s_(t-1) + sum_(j=1)^(k) gamma_j^"out" Delta s_(t-j) + epsilon_t & "if" s_(t-m) > theta,
) $ <eq-band>
#where[
- $s_t$ is the spread, and $Delta s_t$ its change from the previous observation;
- $theta$ is the threshold, in dollars per barrel, and $m$ is the delay;
- $rho_"in"$ and $rho_"out"$ are the slopes on the lagged spread inside and outside the band;
- $c_0$, $c_-$ and $c_+$ are the constants inside, below and above the band;
- $gamma_j^"in"$ and $gamma_j^"out"$ are the coefficients on the change $j$ observations earlier, and $k$ is the number of such changes;
- $epsilon_t$ is the shock.
]

The procedure first applies the proposal's unit-root tests to the spread. It then tests linearity
using the largest Wald statistic over the candidate thresholds and examines the two unit-root
statistics, $t_1$ inside and $t_2$ outside, at the fitted threshold. Failure to reject a unit root
inside, coupled with rejection outside, is read as consistent with a partial unit root: the spread wanders while it is small and is pulled back once it is
large (@sec-bands). Finally, a Wald decomposition
compares the coefficients on the lagged level, the lagged changes and the regime intercepts.
The model can reject linearity even when the evidence for a difference in the level slopes is weak.
Because the threshold is not identified when the model is linear, none of these statistics has a standard
distribution (@sec-bands). They are read against the bootstraps of #cite(<caner2001threshold>, form: "prose"), one simulating the series as
stationary and one as a random walk. The linearity test and each component use the larger of the two $p$-values from these bootstraps.
Both reference models impose linearity throughout, so the component results help interpret
the joint rejection but do not test each restriction while allowing the other coefficients to differ. The unit-root statistics of the slopes are read against the second bootstrap alone, the random walk, under which their null holds. The threshold variable here is a level, where Caner and Hansen use a lagged change, so the second bootstrap is adapted from theirs and does not reproduce it. The $p$-values of these bootstraps are from independent draws; only the interval of the threshold is also drawn in blocks.
The spread is the residual of a least-squares relation whose coefficients are reported without standard errors, and the unit-root tests and the bootstraps of this section treat it as observed,
so their $p$-values are conditional on the estimated relation. The residual-based tests of the stationarity of the spread (Engle--Granger, Phillips--Ouliaris and Gregory--Hansen) use critical values that allow for the estimation. The search for breaks and the test of the closure shift,
by contrast, treat the spread as observed, as this section does.

The threshold is the value that minimizes the residual sum of squares over #num("tar_grid", digits: 0) candidates
between the 10th and 90th percentile of $|s_(t-m)|$. Because this trimming applies to the absolute size of the spread, it limits the combined size of the outer regimes
without ensuring enough observations on each side. The number of lags is chosen once for each cell by the Akaike
criterion, as fixed in advance for this model, from at most #num("tar_kmax_daily", digits: 0) lags on daily data and
#num("tar_kmax_weekly", digits: 0) on weekly data. The choice is made on the linear model, because the rows of
the band model move with the threshold. #let lag-row(t, f) = csv(t, row-type: dictionary).find(r => r.frequency == f and r.currency == "USD" and r.headline_cell == "true" and r.headline_m == "true")
#let (lags-day, lags-week, lags-post) = (lag-row("../thesis/tables/T17_tar_prewar.csv", "Daily"), lag-row("../thesis/tables/T17_tar_prewar.csv", "Weekly"), lag-row("../thesis/tables/T32_tar_postbreak.csv", "Daily"))
#assert(lags-post.k_bic == "0", message: "the Schwarz criterion no longer selects zero lags after the closure")#assert(float(lags-day.lam1) > 0, message: "the two separate thresholds are no longer on one side of zero")In the headline cells it gives #lags-day.k lags on daily and #lags-week.k on weekly data before the closure, where the Schwarz
criterion would give #lags-day.k_bic and #lags-week.k_bic. After the closure it gives #lags-post.k daily lags, where the Schwarz criterion would give none. Every delay is
reported, from 1 to #num("tar_daily_delays", digits: 0) on daily data, two trading weeks, and from 1 to
#num("tar_weekly_delays", digits: 0) on weekly data. This holds in each of the eight cells formed by the frequency, the treatment
of #longdate("wti_negative_settlement"), and the currency of Shanghai crude. A delay of 1 makes the threshold variable the lagged
level and assumes no delay in the response; it was fixed as the headline reading before any estimate was seen for this threshold model, and the
other delays serve as sensitivity checks. Once the delay exceeds the lag order, each additional
session of delay removes one observation. An unrestricted version, with a separate
threshold on each side, was also estimated. In the daily headline cell its two thresholds are \$#calc.round(float(lags-day.lam1), digits: 2) and \$#calc.round(float(lags-day.lam2), digits: 2), both on the same side of
zero, so what lies between them is not a band around the pre-war relation. This version also has no interval, and it is not compared with the symmetric band.

The interval for the threshold is the percentile interval of #cnt("tar_reps") draws of the threshold from the
fitted model. The model's residuals are resampled in blocks of mean length
#num("tar_block", digits: 0) and also one at a time, because a long block can inflate the null distribution of a residual bootstrap. The
bootstraps are run for the two headline cells, daily and weekly with #longdate("wti_negative_settlement"), kept, and, as a check on the
daily one, for the three other daily cells. For the three other weekly cells only the estimates are reported, without intervals. A fitted model can be unstable and simulate implausible series, so any simulated
series that exceeds #num("tar_runaway", digits: 0) times the range of the data is discarded. The comparison fixed in advance checks whether the pre- and post-closure intervals overlap,
separately for each resampling method. A reliability condition added later (@sec-posthoc) applies jointly
to the four intervals at each delay. If more than #num("tar_unreliable_pct", digits: 0) percent
of draws are discarded for any one interval, the entire comparison at that delay is marked
unreliable for both methods. The intervals describe sensitivity to resampling and are not exact confidence intervals, because their
coverage is uncertain for an estimated threshold.

The same model is applied to the spread after the closure. The relation of Brent to Shanghai crude and WTI is fitted on
the days up to #longdate("prewar_end"), and applied, out of sample, to the days from #longdate("break_date"). The
threshold after the closure is then in the same dollars per barrel as the one before it, and the two can be compared. A
relation fitted on the later days would be a different object, with a threshold that could not be compared with the earlier one. Two arms are estimated. In
the first the spread is taken as it stands, so that the band is centered on zero, which is the model fixed in advance. In
the second the mean of the spread after the closure is subtracted first. This shows how much of any
difference in the band comes from a shift in the mean rather than from a change in its width. The bootstrap is run on the first arm only.
The model is estimated with Shanghai crude in dollars and in yuan. The threshold is in dollars per barrel of
Brent in both cases, because Brent is the dependent variable of the relation, and each currency is
compared only with itself. No threshold is
reported on weekly data after the closure, because the window holds too few weeks for a model with three regimes. The
number of observations in the smaller outer regime is reported with the results (@sec-band).

The band is read at every delay, on the intervals from independent draws and on those from blocks. The intervals describe only the size of the threshold, and a return from outside the band is read from the slope there. The band is also read
beside the dispersion of the spread in each window, which can move the threshold on its own. The candidate thresholds are percentiles of the size of the spread,
so a more dispersed spread gives larger candidates even if the cost of arbitrage is unchanged (@sec-bands).

== Risk Analysis <sec-hedging>

=== Exposure and Returns

The risk analysis asks how much of a buyer's daily price risk a futures position removed before and after the closure,
and whether loss limits set before the closure still held after it. The exposure is the dollar value of Shanghai crude futures. It
stands in for the cost of crude to a refiner in Asia, whose own cargo prices are not observed (@sec-hypotheses).
Brent is the primary hedge, as the risk question Q3 specifies, and WTI the second. Both are cross-hedges, because the futures are on a different crude (@sec-cross-hedging). One hedge ratio serves both a holder of
crude and a buyer such as the refiner, because the buyer's return is the holder's with the sign reversed
and so has the same variance (@sec-risk-background). Their loss quantiles are estimated separately,
because the holder loses in the lower tail of the hedged return in @eq-hedged
and the buyer in the upper tail.

All returns are daily log returns between consecutive complete rows of the daily panel (@sec-panel), so
that both legs of a hedge span the same dates. Where Brent or WTI did not trade on a Shanghai trading day, its
price is carried forward for at most #num("fill_cap") days (@sec-panel) and kept. The hedge leg then has a return of
zero on that day and a return over two sessions on the next. Few returns are affected, and the effect on the
measured effectiveness is small. After
a Shanghai holiday the return spans the holiday for both legs. Each window is differenced within itself.
The return from the last pre-war day to the first post-break one, across the closure, therefore belongs
to neither window.

A return spanning a contract switch can combine a market movement with the price gap between
delivery months (@sec-contract-mechanics). Dropping the return removes both components.
The gap can be measured for Shanghai, for which the vendor's feed carries
every listed contract, but not for Brent or WTI, whose vendor publishes no per-contract history. The one
adjustment the three legs can share is to drop every row on which either leg rolled, and that is the
headline arm. A roll of the other Atlantic contract is not a roll of the hedge and is kept. The arm that
keeps every row is reported beside it as a sensitivity check, in full for effectiveness
(@tab-change) and in words for the measures of risk, where @sec-var names the readings that change with it. The Brent and WTI roll
dates are computed from the expiration rule (@app-roll-dates). If the vendor changed contract on another day, that change stays in the data and an ordinary return is dropped in its place. A log return into or out of a price at or below zero is undefined: the #num("hedge_wti_pre_dropped_undefined") returns into and out of the day on which WTI settled below zero
are dropped in both arms. @tab-returns gives the returns each window keeps and the roll rows each arm
drops.

=== Hedge Ratios and Loss Limits

The least-squares slope in @eq-ratio is fitted separately in each window
to compare the attainable variance reductions in @eq-he
@ederington1979hedging. In the backtest, both the ratio and the loss
limits are estimated on pre-war returns and held fixed, so the post-closure
returns used to score those limits play no part in fitting them.

For hedge effectiveness the stationary bootstrap resamples paired returns, which
preserves the contemporaneous dependence within a pair, in blocks of mean length
#num("hedge_block") for #cnt("hedge_reps") draws. Each #num("hedge_level_pct") percent interval
uses percentiles of the draws, and the interval for the change between the windows pairs
independent draws from the two samples.

The loss quantiles are estimated at 95 and 99 percent. The empirical mean
beyond each window's own quantile estimates expected shortfall
@artzner1999coherent. The stationary bootstrap @politis1994stationary
uses #cnt("var_reps") draws of mean block length #num("var_block") for
#num("var_level_pct") percent intervals. A separate interval for the
difference between periods shows how precisely the change in expected shortfall is estimated.

A return has no unit, whereas a buyer thinks of a loss in dollars. The results therefore state both measures in dollars per barrel,
$ "VaR"_c^"USD" = P_"ref" "VaR"_c, quad "ES"_c^"USD" = P_"ref" "ES"_c, $ <eq-dollar-loss>
#cont where $"VaR"_c$ and $"ES"_c$ are the measures of @sec-risk-background at confidence level $c$, the superscript marks the same measure in
dollars per barrel, and $P_"ref"$ is the last Shanghai price before the closure, \$#num("var_ref_price", digits: 2) per barrel. The same
price is used in both windows, so any difference between them comes from the returns.

The coverage test counts the hits, the losses beyond the fixed pre-war quantile
@kupiec1995techniques. The independence test compares consecutive
retained observations @christoffersen1998evaluating. The two tests address
how often hits occur and whether they follow one another. Expected
shortfall describes the average loss beyond a threshold set separately for each
period (@sec-var).

== Robustness Checks <sec-posthoc>

The sensitivity checks vary frequency, currency, lag order, treatment of
the negative WTI settlement and construction of the price relation. The
threshold estimates also vary by delay, and their intervals by resampling method. For risk,
the comparison retains roll days as a check on their exclusion. @tab-sweeps
records which choices remained fixed.

*Changes to the research design.* The constant is unrestricted, where the proposal placed it inside the long-run relation
(@sec-vecm-method), and the comparison with spot prices that the proposal planned was not made (@sec-sources), so the results do not show
whether spot prices behaved in the same way. The headline
specification of the replication, two lagged differences in dollar prices, follows the equation printed in the replicated study, but it was chosen after a preliminary run had shown that it came closest to the published
statistics. The comparison before and after the closure carries that order into both windows, although the
Schwarz criterion selects a different order in each, and the pre-war residuals of the headline cell are serially
correlated (@sec-postbreak).  The test at the orders that the planned rule selects was computed after the analysis was complete, from estimates already made, because the proposal named that rule.

The reconciliation of the adjustment estimates (@sec-reconciliation) was designed before it was run, but several of its parts were added after earlier estimates had been seen:

- a third calendar, the thesis's own panel without #longdate("wti_negative_settlement")\;
- the estimates at a larger lag order, in logarithms and in yuan;
- the test with two long-run relations imposed, in the setting of #cite(<di2021shanghai>, form: "prose")\;
- the checks that leave out one observation or add a dummy for the negative price, a variable equal to one on the chosen day and zero on every other, which takes that day out of the estimate;
- the residual diagnostics;
- the bootstrap.

They serve as checks on the estimates and cannot be counted as further tests with a known error rate.

Four parts of the comparison before and after the closure were also added after earlier estimates had been seen: the
reliability condition on a claim that the band widened, the flag on lag specifications that are thin (@sec-split), the bootstrap of three
further daily cells of the threshold model before the closure, and the arm that re-centers the spread after it. The reliability
condition makes a claim harder to reach.  The $p$-values of the threshold model's tests come from residuals resampled one at a time, and only
the interval of the threshold is also drawn in blocks, although the rules of @sec-rules set blocks for the bootstraps.
The checks of the headline comparison in @sec-postbreak were also added after the headline had been
estimated, and each first reproduces it. They test its residuals for serial correlation, use standard errors
robust to heteroskedasticity, take Shanghai from its main contract, move the split date and add dummies on roll days, with dummies on other days as a placebo (@sec-adjustment-checks). The reading of the pre-war rank against the critical values for prices without a trend (@sec-prewar) and the test of Brent and WTI with Shanghai priced in yuan
(@sec-split) were added after the original results were known. So were the power of the headline test (@sec-weiner), the count of days on which the gap between Brent and Shanghai crude was wide (@sec-descriptives), the count of specifications in which the spread closes faster (@sec-postbreak), the comparison of the rolling estimates with that of the whole pre-war period (@sec-rolling) and the comparison of the breaches with the rise in volatility (@sec-var).

Part of the break analysis (@sec-break-method) was likewise added after the two
break searches had been run and read:

- the test of the shift at the known date of the closure, with its simulated reference, its placebo and its
  sub-windows;
- the simulation of how often the search places a break by chance near the closure, and near the invasion of
  2022;
- the tests of the stationarity of the spread;
- the spread with the roll gaps of Shanghai taken out;
- the critical values that allow for persistence.

In the risk analysis the refiner's tail was added on November 11, 2026, after November 8, the date from which no new analysis was to be run, and
after the first tables had measured the holder's tail only (@sec-hedging).

The proposed momentum variant, in which the latest change in the spread determines
the regime, was omitted. The estimated model uses the lagged level alone to assign regimes, so the results do not show
whether adjustment depends on the direction in which the spread last moved.

*Correction after the analysis was complete.* In December 2026, a check of the calculations against the exchanges' rules showed that
the Brent and WTI roll dates had been set to the last trading day of the old contract, or to the day of a large price move
near it, and not to the first trading day of the new one. Public holidays had also been counted as business days. All #num("roll_contract_months_brent_wti") dates now follow the
exchanges' rules, and every result that uses them was computed again. The comparison of the shift at the closure with earlier dates had also counted
only rises, and falls are now reported beside them.

A second check in the same month compared the prices themselves with outside sources and found the five Brent prices described in
@app-roll-dates. They were replaced by the published ones, and every result of the thesis was computed again. Most estimates moved in the third digit
or later. The count of daily dollar specifications that reject in the headline comparison moved more, from 5 of 10 to #cnt("head_rejected_daily") of
#cnt("head_specs_daily"): one $p$-value crossed the 5 percent line in its fifth decimal, and the Akaike criterion selected another lag order in the sample without the day of the negative
price, which added a specification that rejects narrowly. None of these corrections changed the answer to a hypothesis, and the headline test still does not reject.

*Timing experiment added after the analysis deadline.* The correlation profiles, the comparison on matched dates, the sampling controls and the deletion check were added in December 2026 after the risk estimates were available. They fall outside the November 8 rule and the original hypotheses. They use the corrected daily observations. The lag range and the choice to compare zero with one session are exploratory. None of the original tests or decisions was revised on the strength of these results.

#include "hypotheses.typ"
