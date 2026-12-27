#import "template.typ": num, longdate, where, cnt, cont, nums

// A number to `d` decimals with the zeros kept.
#let fixed(v, d: 3) = {
  let parts = str(calc.round(v, digits: d)).split(".")
  let frac = if parts.len() > 1 { parts.at(1) } else { "" }
  parts.at(0) + "." + frac + "0" * (d - frac.len())
}

// Chapter 3 continues with the price models, the risk analysis and the controls.
== Price Models <ch-methods>

The lag analysis works on returns. The question whether two prices stay together over months needs their levels, and is answered with the cointegration model of @sec-cointegration.

=== Decision Rules <sec-rules>

*Order of integration.* The model assumes prices that wander while their changes are stationary, called integrated of order one, or I(1). Four tests are read together: the augmented Dickey--Fuller (ADF) test, the Phillips--Perron (PP) test and the Dickey--Fuller test with generalized least squares (DF-GLS), whose null is a wandering series, and
the test of Kwiatkowski, Phillips, Schmidt and Shin (KPSS), whose null is a stationary one (@sec-stationarity). A series is called I(1) only if the first three do not reject at 5 percent and the last one does. It is called I(0), or stationary, in the opposite case. Every other combination is ambiguous. An ambiguous series stays in the analysis, and the results that depend on it are read with
more caution.

*Significance and reporting.* Tests are read at 5 percent. Every specification that was tried is reported, and not only the one that supports a claim. The intervals and bootstrap checks use #cnt("reconcile_boot_draws") draws from one fixed seed, in blocks with a mean length of #num("reconcile_boot_block") observations. Single rows are drawn as well, because long blocks can distort a bootstrap of model residuals in short samples.

*Fragmentation.* The absence of cointegration after the closure is not described as a fragmentation of the market unless the threshold model also finds no return of large gaps. A linear test can miss a gap that returns only when it is large. The rule has a blind spot, which was noticed only after the results were known. If Shanghai broke away while Brent and WTI stayed tied, one relation would remain and the rule would not be
met. The weight of Shanghai in the remaining relation is therefore read beside the number of relations (@sec-fragmentation-evidence).

=== Rank and Adjustment <sec-vecm-method>

*Model.* The vector error-correction model (VECM) of @eq-vecm is estimated for Brent, Shanghai crude and WTI in dollars per barrel. The number $k$ of lagged changes is chosen between zero and eight by the SIC, with the AIC beside it. Each model is also estimated with zero, one and two lagged changes, so that no result rests on one choice. An order takes part in the choice only if the sample can carry it. With three prices there must be at least three rows more than coefficients in one equation. Otherwise the three equations together fit the data without error, and the criteria have no finite value. This excludes one case, eight lagged changes on the weekly rows after the closure (@tab-lag-orders). The constant is
unrestricted.

*Rank.* The rank $r$ is the number of independent relations that tie the prices. The trace test of @eq-trace starts at zero and takes the first rank that is not rejected at 5 percent @johansen1988statistical @johansen1991estimation. The critical values are those for prices with a linear trend @mackinnon1999numerical. For prices without a trend they are larger @hamilton1994time, and the ranks before and after the closure are read against both sets. In
a short sample the test can find too many relations, so the statistic is also shown with the correction of #cite(<reinsel1992vector>, form: "prose").

*The gap.* The adjustment is estimated with one relation, as in the study that is replicated @fanelli2026hmm. The weight of Brent is set to one, and the gap is
$ s_t = y_("Brent",t) + beta_"SC" y_("SC",t) + beta_"WTI" y_("WTI",t) - c, $ <eq-three-prices>
#where[
- $y_("Brent",t)$, $y_("SC",t)$ and $y_("WTI",t)$ are the three prices;
- $beta_"SC"$ and $beta_"WTI"$ are the weights of Shanghai crude and WTI;
- $c$ is the mean of the weighted sum, so that the gap is zero on average.
]

The gap is in dollars per barrel of Brent. In the results it is also called the spread, the usual name in the literature.

*Reading the coefficients.* The coefficient $alpha_"SC"$ is the gain of Shanghai in the feedback loop of @sec-feedback: the change of its price, in dollars, for each dollar of the gap one session earlier. It is not the share of the gap that is closed. Shanghai enters the gap with the weight $beta_"SC"$, so its response closes the part $-beta_"SC" alpha_"SC"$ of the gap. If $beta_"SC"$ is negative, a positive $alpha_"SC"$ works toward closing it. The speed of the whole loop is $rho = alpha_"Brent" + beta_"SC" alpha_"SC" + beta_"WTI" alpha_"WTI"$, from which @eq-halflife gives the half-life. The half-life leaves the lagged changes aside and is therefore approximate. A likelihood-ratio test asks whether the gain of one price is zero (@eq-lr).

=== The Estimate Before the Closure <sec-baseline-method>

*Why a replication comes first.* The published studies do not agree on whether Shanghai responds to the gap. A change after the closure can only be judged against a starting point that is understood, so the model is first applied to the data of a published study.

*Replicated study.* #cite(<fanelli2026hmm>, form: "prose") use weekly prices from #longdate("sample_start"), to #longdate("reconcile_end_replication"), in dollars, with two lagged changes and one relation. The replication uses the same settings and the calendar of that study. It counts as successful if the test finds one relation, if the gain of Shanghai is significant and within two published standard errors of the published value, and if the gains of Brent and WTI are not significant. The rule was fixed before the estimate
was made.

*Search for the source of the disagreement.* #cite(<di2021shanghai>, form: "prose") use daily data to the end of 2019 and find no response of Shanghai. Their study differs from the replicated one in the frequency, the period and the calendar at the same time. The model is therefore estimated for all combinations of the three, which changes one property at a time (@sec-reconciliation).

*Whole period before the closure.* The estimates that enter the comparison use all data before the closure, on the thesis's own calendar, with daily and weekly prices. The day of the negative WTI price is kept in the headline and left out in a second estimate, because one extreme value can decide the outcome of a least-squares fit.

=== Comparison of the Two Periods <sec-split>

*Test.* The model is estimated separately before and after the closure. The study that is replicated finds that Shanghai is the price that responds, with a gain of #num("vecm_ffr_alpha_sc") #cite(<fanelli2026hmm>, form: "normal"), so a weaker link is looked for in its gain. The statistic is
$ z = (hat(alpha)_"SC"^"pre" - hat(alpha)_"SC"^"post") / sqrt("se"_"pre"^2 + "se"_"post"^2), $ <eq-z>
#cont where $hat(alpha)_"SC"^"pre"$ and $hat(alpha)_"SC"^"post"$ are the gains before and after the closure and "se" their standard errors. The alternative is one-sided, a smaller gain after the closure.

*Headline specification.* It uses daily dollar prices with two lagged changes and keeps the negative WTI settlement. Two lagged changes come from the equation of the replicated study. The proposal had named the SIC as the rule for the lag order, and the test at the orders that the SIC selects is reported beside the headline.

*What is held fixed.* Each period has its own weights, so the two gains belong to two different gaps. The proposal fixed the test in this form, with a separate model for each period, and it stays the headline for that reason. The comparison is therefore repeated with the weights of the earlier period in both. It is also repeated on weekly data, in yuan, in logarithms, without the day of the negative settlement, on the most active Shanghai contract, with other dates of division, and with roll days taken out (@sec-adjustment-checks).

*Bootstrap check.* New price records are generated from the model fitted in each period, with its residuals drawn in blocks and singly. The model is estimated again on each record, weights included, and the studentized difference gives an interval and a $p$-value that do not rest on the normal distribution.

*Rolling windows.* The model is also estimated on windows as long as the period after the closure, moved through the whole sample (@sec-rolling). The sequence describes how the gain varies over time. It is not a test for a trend, because neighboring windows share rows.

=== Power of the Comparison <sec-weiner>

The period after the closure holds #num("split_n_post_daily", digits: 0) daily rows, so the test may miss a real change. With the standard errors of the headline taken as known, it rejects in about #num("head_power_full_loss_pct_daily", digits: 0) percent of samples even if the whole gain was lost. The gain has to fall by at least #fixed(nums.at("head_min_fall_daily")) for a rejection, while the gain before the closure is only
#fixed(nums.at("head_alpha_pre_daily")). These numbers were computed after the estimates were known. They explain why a test that does not reject says little here, and they are not evidence about the closure.

== Structural Breaks <sec-break-method>

Two searches ask where the data themselves place a break, without being told the date of the closure. A separate test then asks whether the gap shifted at that date.

*Break in the relation.* The test of #cite(<gregory1996residual>, form: "prose") allows the weights or the constant of the relation to change once, at an unknown date. It tries every date between 15 and 85 percent of the sample. The closure lies outside that range, so the test can only find earlier breaks. It is run in #num("gh_specs") specifications.

*Breaks in the mean of the gap.* The method of Bai and Perron @bai1998estimating @bai2003computation divides the gap into regimes with different means. The gap is defined by the least-squares relation of Brent to Shanghai crude and WTI before the closure, and the same relation is applied to the days after it. A regime must hold a minimum share of the sample. The share is set to 15, 10 and 5 percent. The period after the
closure is too short to be found at 15 or at 10 percent, so only the search at 5 percent can place a break there. The number of regimes is chosen by the SIC, up to five breaks. The dates found are compared with the candidate dates of @tab-chronology and with the roll dates.

*Shift at the closure.* The mean of the gap after #longdate("break_date"), is compared with its mean in the last 250 sessions before it, in the last 500, and in the whole earlier period. The standard error allows for dependence between neighboring days (@eq-longrun, @eq-shift). This test was added after the first estimates were known (@sec-posthoc).

*Reference distributions.* In samples this short the statistic is too large too often. Three references are used in place of the normal distribution.

- _Simulated gaps._ #cnt("cl_null_reps") records are drawn with the dependence of the gap before the closure and no shift at the closure. The $p$-value is the share of them with a statistic at least as large as the observed one.
- _Earlier dates._ The same statistic is computed at every date before the closure that has enough rows on both sides. The share of dates with a statistic at least as large, in either direction, shows how unusual the shift is in the history of the gap.
- _False alarms of the search._ The Bai--Perron search is applied to #cnt("cl_reps") simulated records without a break at the closure, and the share is counted in which it reports one within #num("cl_window_days") days of it. The whole procedure is also applied to the invasion of Ukraine in 2022 (@sec-validation).

== Threshold Model <sec-threshold>

*Purpose.* A single gain averages over small and large gaps. If trade corrects only gaps that exceed its cost, the gap wanders inside a band and returns from outside it. The width of the band then tells how far the prices can move apart before something pulls them back.

*Model.* The band threshold autoregression (band TAR) of #cite(<balke1997threshold>, form: "prose") is fitted to the gap of the break analysis:
$ Delta s_t = cases(
  c_- + rho_"out" s_(t-1) + sum_(j=1)^(k) gamma_j^"out" Delta s_(t-j) + epsilon_t & "if" s_(t-m) < -theta,
  c_0 + rho_"in" s_(t-1) + sum_(j=1)^(k) gamma_j^"in" Delta s_(t-j) + epsilon_t & "if" |s_(t-m)| <= theta,
  c_+ + rho_"out" s_(t-1) + sum_(j=1)^(k) gamma_j^"out" Delta s_(t-j) + epsilon_t & "if" s_(t-m) > theta,
) $ <eq-band>
#where[
- $s_t$ is the gap, and $Delta s_t$ its change from the previous observation;
- $theta$ is the threshold, in dollars per barrel, and $m$ is the delay, the number of sessions after which the size of the gap decides the regime;
- $rho_"in"$ and $rho_"out"$ are the slopes on the last gap inside and outside the band;
- $c_0$, $c_-$ and $c_+$ are the constants inside, below and above the band;
- $gamma_j^"in"$ and $gamma_j^"out"$ are the coefficients on the change $j$ observations earlier, and $k$ is the number of such changes;
- $epsilon_t$ is the disturbance.
]

*Estimation.* The threshold is the value with the smallest sum of squared residuals among #num("tar_grid", digits: 0) candidates between the 10th and the 90th percentile of the size of the gap. The number of lagged changes is chosen by the AIC on the model without a band. The delay is one session in the headline, and delays up to #num("tar_daily_delays", digits: 0) sessions are all reported.

*Tests.* The threshold has no meaning if there is no band, so the test for a band and the tests of the slopes are read against the bootstraps of #cite(<caner2001threshold>, form: "prose"). A slope of zero inside with a negative slope outside is the pattern that a trading cost would produce.

*Comparison of the periods.* The gap after the closure is measured with the relation from before it, so the two thresholds are in the same unit. Each threshold has two 90 percent bootstrap intervals, one from residuals drawn singly and one from residuals drawn in blocks. The text says that the band widened only if the intervals of the two periods do not overlap. If more than #num("tar_unreliable_pct", digits: 0) percent of the simulated records behind an interval had to be discarded, the comparison at that delay is marked as unreliable and does not count as a wider band. The comparison of intervals was fixed in the proposal. This second condition was added after the results to #longdate("original_cutoff"), were known. The model is not estimated on the few weekly rows after the closure.

*Two cautions.* The candidates are percentiles of the gap itself, so a more dispersed gap gives a wider band even if the cost of trade is unchanged. A lasting shift in the mean also widens a band that is centered on zero. The model is therefore estimated a second time on the gap less its new mean, and the dispersion is shown beside the threshold.

== Hedging and Loss Limits <sec-hedging>

*Exposure.* A refiner in Asia buys crude at a price that follows the Gulf. The purchase prices of refiners are not public, so the exposure is represented by the dollar value of Shanghai crude futures. The hedge is a position in Brent futures, and WTI is the second instrument. Both are cross-hedges, because the futures are written on a different crude (@sec-cross-hedging).

*Returns.* The hedge uses the same returns and the same valid rows as the lag analysis at lag zero. A gain on the futures offsets a loss on the crude only if both fall on the same dates. Rows on which either contract rolled are dropped, and the results with those rows are reported as a check (@sec-held).

*Hedge ratio and effectiveness.* The ratio of @eq-ratio is estimated in each period, and @eq-he gives the share of the variance that the hedge removes. The intervals come from the stationary bootstrap with #cnt("hedge_reps") draws of pairs. For the backtest the ratio before the closure is kept, because that is the ratio a hedger would have had when the closure came.

*Loss limits.* The Value at Risk (VaR) at confidence level $c$ is the loss that is exceeded with probability $1 - c$. The expected shortfall (ES) is the mean of the losses beyond it @artzner1999coherent. Both are estimated from the empirical returns at 95 and 99 percent. A buyer loses when the price rises and a holder of crude when it falls, so both tails are computed. For a barrel the measures are stated in dollars,
$ "VaR"_c^"USD" = P_"ref" "VaR"_c, quad "ES"_c^"USD" = P_"ref" "ES"_c, $ <eq-dollar-loss>
#cont where $P_"ref"$ is the last Shanghai price before the closure, \$#num("var_ref_price", digits: 2) per barrel. The same price is used in both periods, so a difference between them comes from the returns.

*Backtest.* The limits estimated before the closure are applied to the returns after it. A hit is a loss beyond the limit. Let $T$ be the number of returns and $x$ the number of hits. A correct limit is exceeded with probability $1 - c$, so $(1 - c) T$ hits are expected. The test of #cite(<kupiec1995techniques>, form: "prose") compares the observed share $hat(pi) = x \/ T$ with that probability through
$ "LR" = -2 ln ((c^(T - x) (1 - c)^x) / ((1 - hat(pi))^(T - x) hat(pi)^x)). $ <eq-kupiec>
In a long sample this follows a chi-squared distribution with one degree of freedom if the limit is correct. The approximation is poor when only one or two hits are expected, so the exact binomial probability is given beside it. Both treat the hits as independent events with one constant probability. When hits come in groups, the true uncertainty can be larger than either of them states. The test of #cite(<christoffersen1998evaluating>, form: "prose") asks whether hits follow one another. A limit can pass the first test and fail the second, if the right number of hits falls into a few days. Both tests check a limit that is never updated. They do not judge a risk system that is estimated again every day.

*Role of volatility.* A fixed limit fails when the returns become larger, whatever happens to the relation between the prices. To separate the two, the returns before the closure are multiplied by the ratio of the standard deviations after and before it. The share of these stretched returns beyond the old limit shows how many hits a rise in volatility of this size would give. The ratio uses the returns after the closure, so the comparison describes the hits afterward. It is neither a forecast nor a division of the hits into causes.

== Controls and Sensitivity Analysis <sec-robustness>

A correlation that is largest at a lag of one session can come from a program error, from chance, from the settlement times or from a real delay. The controls test the program and show what chance and the settlement times can produce. In each of them the true answer is known, because the signals are made artificially. Every record is as long as the real one before or after the closure.

*Requirements on the measurement.* The program has to meet five requirements, each of which is checked by a result that is known beforehand.

+ An invalid row must not make two distant sessions neighbors (@tab-masks).
+ A planted delay must be found at the lag where it was planted.
+ Two clocks that read one price must give the contrast that follows from their offset.
+ An interval must hold the true value about as often as its level says.
+ On the same rows, the squared correlation at lag zero must equal the effectiveness of the fitted hedge (@eq-identity).

@tab-masks shows the first on the real data. @sec-verification reports on the second, third and fourth, and @tab-ratios gives both sides of the fifth.

=== Known Delay and Known Clocks <sec-known-clocks>

*Planted delay.* A random signal and a copy of it that arrives #num("ctl_delay") sessions later are given to the program, with independent noise added to the copy. The standard deviation of the noise is zero, one, two and four times that of the signal, and in a last case the copy is removed and only noise is left. For #cnt("ctl_reps") records each, the share is counted in which the correlation is largest at the planted lag.
The expected correlation at that lag is $1 slash sqrt(1 + nu^2)$, where $nu$ is the ratio of the two standard deviations.

*Two clocks.* One random walk is read by two observers a fraction $f$ of a session apart, for $f$ between zero and one. Neither reacts late. By @eq-clock the contrast must be $2 f - 1$, and the estimated values are compared with it.

*Coverage.* The interval of the contrast is computed on #cnt("ctl_reps") artificial records of the two clocks, with normally distributed news, an offset of three quarters of a session and hence a true contrast of 0.5. Each interval uses 500 draws. The share that holds the true value should be #num("hedge_level_pct") percent.

=== Settlement Windows <sec-window-method>

*Model.* The two clocks are now given the settlement times of @fig-sessions, rounded to half hours. One price, followed in steps of half an hour, is read by both. The Atlantic observer takes it at 02:30 in Beijing. The Shanghai observer takes the average over the night session and the two day sessions. Nobody reacts late, so every correlation away from lag zero comes from the clocks and the averaging.

*Calculation.* Let the news of half hour $i$ have the variance $q_i$, and let $a_i$ and $b_i^((k))$ be the weights with which it enters the Atlantic change of session $n$ and the Shanghai change of session $n + k$. For the Atlantic observer a weight is one between its two readings and zero elsewhere. For the Shanghai observer let $W_(m,i)$ be the share of the volume of session $m$ that trades after half hour $i$, which is the weight of that news in the average price of session $m$. The change of the average has the weight
$ b_i^((k)) = W_(n+k,i) - W_(n+k-1,i), $
#cont as in @fig-average-weights. The correlation at lag $k$ is
$ C_"clock" (k) = (sum_i q_i a_i b_i^((k))) / (sqrt(sum_i q_i a_i^2) sqrt(sum_i q_i (b_i^((k)))^2)). $ <eq-window-model>
The result is exact for a price whose news in different half hours is unrelated, so no random numbers are needed, and no parameter is fitted to the data.

*Assumptions.* Two properties of the trading day are not observed in daily data and are varied over a grid. The night session holds 30, 50 or 70 percent of the volume. The variance of the news in the hours of the American trading day is one, three or six times that of the other hours. A second Shanghai observer who reads only the last price of the day shows how much of the result comes from the averaging.

*Comparison.* Independent noise lowers all correlations by one common factor (@sec-sampling). The model is therefore compared with the data through the ratio of the correlation at lag zero, or two, to the one at lag one.

=== False Adjustment Gain

*Design.* The same clocks are applied to two prices that share their news and differ by a gap that closes by itself. With half hours $i$ as steps, the prices are
$ g_i &= delta thin g_(i-1) + u_i, \
  P_i^"SC" &= P_(i-1)^"SC" + e_i + kappa (1 - delta) g_(i-1), \
  P_i^"A" &= P_i^"SC" + g_i, $ <eq-false-model>
#where[
- $P_i^"A"$ and $P_i^"SC"$ are the Atlantic and the Shanghai price, and $g_i$ is the gap between them;
- $e_i$ is the common news and $u_i$ the disturbance of the gap, both drawn at random;
- $delta$ is the share of the gap that is left after half an hour, set by the half-life;
- $kappa$ is the part of each correction that Shanghai makes, zero or one half.
]

 In half of the settings Shanghai makes no correction at all, so its true gain is zero, and any gain that is estimated is false (@sec-feedback). The half-life of the gap is 4, 8 or 20 sessions. The standard deviation of its daily disturbance is 0.5, 1, 1.25 or 1.5 times that of the common news. The news of the American hours has one of the three weights of @sec-window-method, and the night session holds half of the volume. The news and the disturbance are independent of each other and over time. Each setting is simulated #num("fg_reps") times. The gain is the least-squares coefficient of Shanghai's change on the last gap, with zero, one and two lagged changes.

*Reading rule.* The rule uses only the settings in which Shanghai makes no correction. Such a setting counts if its correlation at lag one lies within 0.05 of the value for Brent before the closure. The whole range of the gains from the settings that count is reported beside the estimated gain. If the range includes that gain, the text says that the settlement times alone can produce it. The rule was written down before the simulation was run, although a rough trial had already shown that the clocks can create a positive gain.

*Limits.* The simulated gap uses known weights and two prices, whereas the estimated model has three prices and estimates its weights. The simulated prices change by amounts, as in the model in dollars, while the correlation they are matched to is one of log returns. The comparison is one of size and does not correct the estimate.

=== Sensitivity to the Choices

The contrast is computed with the stricter sample, with other block lengths, and with one return left out at a time (@sec-signal-checks). The price models are varied in frequency, currency, lag order, calendar and contract (@app-robustness). @tab-sweeps lists the choices that were varied and those that were not. The main results are given at the earlier and at the later cutoff date (@tab-cutoffs).

*Later checks.* The following checks were added on December 27, 2026, after all results were known. The contrast is computed with Shanghai in yuan and on sessions with a minimum volume of the Shanghai contract. The correlations are compared with published ones on the same dates. The coverage of the interval is simulated, for a single contrast (@sec-known-clocks) and for the change between the periods. The correlation of each return with the one before it is compared with the one that the settlement windows imply. The range of the false gain is computed under other choices than those of the reading rule. The share of hits of the loss limits gets a bootstrap interval that allows for clusters (@sec-var). They qualify the results and replace none of them (@sec-signal-checks).

== Software and Reproducibility <sec-software>

The analysis is written in Python. The unit-root tests and the stationary bootstrap come from the package arch, the replication model from statsmodels, and the calculations use NumPy, SciPy and Polars. The lagged correlation, the circular bootstrap, the settlement model, the comparison of the two periods, the break searches, the threshold model and the coverage tests were written for this
thesis. Each of them is tested on data with a known answer, such as a simulated record with a break planted at a chosen date. @tab-software lists the versions.

All tables, figures and quoted numbers are produced by one program from the archived files. The random numbers start from one fixed seed, 20260925, and the linear algebra uses one processor thread, so a second run on the same machine gives the same draws. @app-code describes the program and what is available to a reader.

#block(breakable: false)[
#heading(level: 2, numbering: none, outlined: false)[Chapter Summary]

The three settlement records are placed on the Shanghai index, and rows that hold a roll or an undefined return are marked and kept in place. Returns go into a lagged correlation and a hedge. Price levels go into models of the gap between the prices. The division at the closure comes from the chronology of events.

Two features limit what can be learned. The period after the closure is short, and the exchanges do not settle at the same time. The controls show what each of them can produce by itself. @ch-results gives the results.
]
