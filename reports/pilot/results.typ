#import "template.typ": ph, phnote, phcite, phref, phfig, phtab, phcode, phs, num, longdate, cnt, commas, nums, band-post, band-delays, delay-list, daily-tests, half-lives, out-of, or-none, of-five, in-words

// A number rounded to `d` places and padded with zeros to show all of them.
#let fixed(s, d: 2) = {
  let parts = str(calc.round(float(s), digits: d)).split(".")
  let frac = if parts.len() > 1 { parts.at(1) } else { "" }
  parts.at(0) + "." + frac + "0" * (d - frac.len())
}

= Results and Evaluation <ch-results>

Two controlled experiments isolate the effects of unequal observation windows and a known delay. The same procedure then measures the alignment of the three market records. The remainder of the chapter compares price behavior across the event, tests the original hypotheses and evaluates the daily exposure left after hedging.

#include "calibration.typ"
#include "correlations.typ"
#include "influence.typ"

== Descriptive Statistics <sec-descriptives>

// The last candidate date of the chronology: the memorandum to open the Strait.
#let memorandum = {
  let last = csv("../thesis/tables/T05_event_chronology.csv", row-type: dictionary).filter(r => r.candidate_break == "yes").last().date
  let p = last.split("-").map(int)
  datetime(year: p.at(0), month: p.at(1), day: p.at(2)).display("[month repr:long]\u{00a0}[day padding:none], [year]")
}

@fig-levels plots the front-month settlement prices of the three system series, in dollars per barrel, from #longdate("sample_start"),
to #longdate("sample_end"). SC is converted at the rate described in @sec-panel. The dashed lines mark the closure and the negative
WTI settlement.

WTI settles below zero once, on #longdate("wti_negative_settlement"), the single
non-positive price in the panel. A price below zero means that sellers paid buyers to take over the contract, which obliges its holder to receive oil. It stays in the panel because it was a real settlement, but it has no logarithm, so that observation and the two log returns either side of it are
absent from WTI's log statistics
(#num("desc_wti_log_excluded") observations in all, which is why WTI's counts in
@tab-descriptives are lower). The three series track each other closely for most
of the sample, and after the closure Brent is further on average from both SC and WTI.

#figure(
  image("../thesis/figures/F01_levels.svg", width: 70%),
  caption: [],
) <fig-levels>

@fig-spreads shows the same information as price differences, in dollars per barrel. A positive value means that Brent is the more expensive
of the two. The spike in Brent minus WTI in 2020 comes from the negative WTI settlement, not from a dislocation in Brent.

Brent minus SC averaged
\$#num("desc_spread_brent_sc_pre") per barrel in the pre-war window and
\$#num("desc_spread_brent_sc_post") in the post-break window, while Brent minus
WTI moved less, from \$#num("desc_spread_brent_wti_pre") to
\$#num("desc_spread_brent_wti_post"). The differences are plotted in dollars because
that is the unit in which published threshold bands are reported
(@sec-thresholds). The statistics that follow are of logarithms, whereas the main model of
the cointegrating relationship is estimated on prices in dollars (@sec-split). The means are only descriptive, since they cover windows of very different length and carry no standard error.

#figure(
  image("../thesis/figures/F02_spreads.svg", width: 70%),
  caption: [],
) <fig-spreads>

#assert(
  -nums.at("desc_spread_brent_sc_post_min") > calc.max(nums.at("desc_spread_brent_sc_post_max"),
    nums.at("desc_spread_brent_sc_pre_max"), -nums.at("desc_spread_brent_sc_pre_min"))
    and nums.at("review_main_gap_at_low") < nums.at("desc_spread_brent_sc_pre_min"),
  message: "the low of Brent minus SC after the closure is no longer the widest gap, or the main contract no longer shares it",
)
The means also hide a wide range. After the closure Brent minus SC ran from
#fixed(nums.at("desc_spread_brent_sc_post_max")) dollars per barrel on
#longdate("desc_spread_brent_sc_post_max_date"), to #fixed(nums.at("desc_spread_brent_sc_post_min")) on
#longdate("desc_spread_brent_sc_post_min_date"), when Shanghai was the more expensive. The latter is the widest gap between the two in the whole sample. It is not peculiar to the nearest contract, since on the same day Brent
minus the main contract was #fixed(nums.at("review_main_gap_at_low")). This thesis does not establish its cause.

#assert(nums.desc_gap_usd_wide_pct_post > nums.desc_gap_usd_wide_pct_worst and nums.desc_gap_pct_wide_pct_post < nums.desc_gap_pct_wide_pct_worst, message: "the share of wide gaps after the closure is no longer the largest in dollars, or no longer below the pre-war maximum as a share of the price")
Wide gaps were also frequent. The median size of the gap between Brent and SC, whichever was the more expensive, rose from \$#fixed(nums.desc_gap_usd_median_pre) per barrel before the closure to
\$#fixed(nums.desc_gap_usd_median_post) after it. Let a gap count as wide when it is larger than \$#fixed(nums.desc_gap_usd_wide), the size exceeded on 5 percent of the days before the closure. After the closure #num("desc_gap_usd_wide_days_post") of the
#num("desc_n_post") days, or #calc.round(nums.desc_gap_usd_wide_pct_post) percent, were wide. No stretch of #num("desc_n_post") sessions before the closure had as many, but one came close: from #longdate("desc_gap_usd_worst_start"), to
#longdate("desc_gap_usd_worst_end"), around the invasion of Ukraine, the share was #calc.round(nums.desc_gap_usd_wide_pct_worst) percent. Prices were also higher after the closure, and relative to them the gap is less unusual. Measured as a share of the price of
Brent, with the limit set in the same way at #fixed(nums.desc_gap_pct_wide, d: 1) percent, #calc.round(nums.desc_gap_pct_wide_pct_post) percent of the days after the closure were wide, against #calc.round(nums.desc_gap_pct_wide_pct_worst) percent in a
stretch of 2020. The shares describe the gap and are not a test, and they were computed after the analysis was complete (@sec-posthoc).
#assert(nums.desc_gap_pct_worst_start.starts-with("2020") and nums.desc_gap_pct_worst_end.starts-with("2020"))

@fig-closure-gap enlarges the months around the closure, which @fig-spreads shows only at its right edge. It plots Brent minus SC in 2026. The
dotted lines mark the size beyond which a gap counts as wide, the dots mark the wide gaps after the closure, and the dashed lines are the
four dates of @tab-chronology on which a break might be expected: the start of military operations, the closure, the ceasefire and the memorandum to open the Strait.

#assert(nums.desc_spread_brent_sc_post_min_date > "2026-06-18", message: "the widest gap no longer follows the memorandum")
#block(breakable: false)[#figure(
  image("../thesis/figures/F12_closure_gap.svg", width: 85%),
  caption: [],
) <fig-closure-gap>]

Shanghai was the more expensive in the first weeks, Brent from the middle of April to August, and Shanghai again in September. The gaps did not end with
the memorandum of #memorandum. Of the #num("desc_gap_usd_wide_days_post") wide gaps, #num("chron_gap_wide_days_late") fall in the #num("chron_gap_days_late") sessions from that day on, the widest of all among them. A
comparison of everything after the closure with everything before it therefore pools months in which the Strait was closed with months in which it was meant to
reopen, and the gap between the two crudes did not simply widen and then close.

Volatility rose across the closure in all three series, though not by the same
amount. Measured as the standard deviation of daily log returns over each whole window, scaled by the
square root of 252 trading days, pre-war volatility was
#num("desc_vol_pre_brent") percent for Brent,
#num("desc_vol_pre_wti") percent for WTI and #num("desc_vol_pre_sc") percent for
SC, and after the closure it was #num("desc_vol_post_brent"),
#num("desc_vol_post_wti") and #num("desc_vol_post_sc") percent. The pre-war
window opens on #longdate("sample_start"), and so includes the spring of 2020. SC
is the least volatile series in both windows. Part of this may come from how the prices are struck. The
settlement of SC averages a whole trading day's trades, while that of Brent averages two minutes near the
close (@sec-contract-terms), and an average over a longer period moves less from one day to the next. Because these are returns on the
unadjusted front-month series, each contract roll also contributes a jump of its own, and the volatilities describe the front-month series as it traded, which is not a single continuous contract.

@fig-volatility follows this volatility through time, as the standard deviation of daily log returns over the last
#num("desc_vol_window_days") sessions, annualized. The window tolerates the two undefined returns around the negative settlement.
Requiring every observation would leave WTI blank for more than a month, beginning on the most volatile day in the sample.

#figure(
  image("../thesis/figures/F03_volatility.svg", width: 70%),
  caption: [],
) <fig-volatility>

@tab-descriptives compares SC in dollars (USD) and yuan (CNY) with the two
Atlantic series. Every return series rejects normality in both windows.
Volatility clustering limits the accuracy of the test on returns, and its
usual reference distribution is inappropriate for integrated price levels
(@sec-risk-background).

The pre-war window ends on #longdate("prewar_end"). The post-break window
begins on #longdate("break_date"). Differencing within each window excludes
the return across the closure. SD denotes standard deviation and JB the
Jarque–Bera statistic. Excess kurtosis is zero for a normal distribution. A log level is the logarithm of a price in dollars or yuan per
barrel. The returns are per trading day and have no unit, so a standard deviation of 0.03 is about 3 percent a day.

#block(breakable: false)[
#figure(
  text(size: 9pt, table(
    columns: 10,
    align: (left,) + (center,) * 9,
    table.header(
      repeat: true,
      [Series], [Window], [Quantity], [$n$], [Mean], [SD], [Skew],
      [Exc. kurt.], [JB], [$p$],
    ),
        // Columns: 4 mean and 5 SD to four decimals, 6 skewness and 7 kurtosis to three, 8 JB to one.
    ..csv("../thesis/tables/T04_descriptives.csv").slice(1).map(r => (
      ..r.slice(0, 4), fixed(r.at(4), d: 4), fixed(r.at(5), d: 4), fixed(r.at(6), d: 3), fixed(r.at(7), d: 3),
      fixed(r.at(8), d: 1), r.at(9).replace("< ", "<"),
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-descriptives>
]

*Implications for estimation.* Three features of the data shape the interpretation of the results. First,
there are #num("desc_n_post") sessions after the closure compared with
#cnt("desc_n_pre") before it, and volatility rises in all three markets. Both can make a
change in adjustment harder to detect. Second, settlement times differ, so a delayed response in the daily
panel can reflect when information enters a settlement price. Third, the Shanghai contract rolls at the
split. The models of price levels retain the price gap between the two contracts, whereas the risk analysis excludes the return across
the split, and the two analyses therefore measure different aspects of the disruption.

#let ur-pval(s) = if float(s) < 0.001 { "<0.001" } else { fixed(s, d: 3) }
// The daily dollar series on the thesis's own panel, in logarithms, without a trend and with the lag by the Schwarz criterion (T06: 1 sample,
// 2 frequency, 3 form, 4 trend, 5 criterion, 28 verdict, 29 transform).
#let own-daily-usd = csv("../thesis/tables/T06_unit_roots.csv").slice(1).filter(r => (
  r.at(1) == "Full" and r.at(2) == "daily" and r.at(3) == "level" and r.at(4) == "c" and r.at(5) == "bic"
    and r.at(29) == "log" and r.at(0) != "Shanghai SC, CNY"
))
// The windows wholly before the closure whose adjustment, with the pre-war vector held, is no higher than after it.
#let low-fixed = {
  let rows = csv("../thesis/tables/T34_alpha_rolling.csv", row-type: dictionary)
  let last = float(rows.find(r => r.after_break == "true").alpha_fixed)
  rows.filter(r => r.after_break == "false" and r.straddles_break == "false" and float(r.alpha_fixed) <= last)
}

== Baseline Estimates <sec-prewar>

A change at the closure can be measured only against a pre-war response that is known. The weekly replication
first tests whether the data and model can recover an earlier finding, that of #cite(<fanelli2026hmm>, form: "prose"):
Shanghai responds to the spread, the weighted gap between the three prices, and Brent and WTI do not. The full
pre-war window then estimates the response against which the closure period is compared.

In dollar prices on the weekly replication panel, Shanghai's adjustment coefficient is #num("vecm_alpha_sc_full")
(standard error #num("vecm_se_sc_full")) at the headline order, against the published #num("vecm_ffr_alpha_sc")
(#num("vecm_ffr_se_sc")). At every lag order tried it lies between #num("vecm_gate_alpha_lo") and
#num("vecm_gate_alpha_hi"), which is two published standard errors either side of the published value, but in logarithms it
falls below that range at the longest orders. The trace test finds one relation in #cnt("jo_levels_rank1") of
#cnt("jo_levels_specs") specifications. The replication
therefore supports the adjustment pattern more consistently than the rank
(@sec-rank, @sec-adjustment).

#cite(<di2021shanghai>, form: "prose") report the opposite on daily data, where they detect no adjustment of Shanghai. The reconciliation, in
@sec-reconciliation, asks whether the frequency, the sample or the calendar explains this disagreement, and none of them does. In dollar prices the
asymptotic test finds that Shanghai adjusts at every lag order in #cnt("reconcile_cells_sc_all") of the #cnt("reconcile_cells") combinations of the three, and the
exception turns on a single week. The block bootstrap detects the adjustment in only #cnt("reconcile_boot_sig") of the #cnt("reconcile_boot_cells"),
all daily, so the weekly evidence depends on the inference method.

The replication and its reconciliation end on #longdate("reconcile_end_replication"). The same model is
therefore estimated on the whole pre-war sample, from
#longdate("sample_start"), to #longdate("prewar_end"), on the thesis's own panels,
daily and weekly, at the orders reported in @sec-rank. The sample has
#cnt("prewar_n_daily") daily and #num("prewar_n_weekly") weekly observations. The
weekly sample ends on #longdate("prewar_last_weekly"), because Shanghai was closed
on the Mondays of the #num("prewar_weeks_after") weeks after it. As in the reconciliation, each frequency is estimated
with the day on which WTI settled below zero, #longdate("wti_negative_settlement"),
kept and dropped, since the sample spans it. Logarithms are run only where it is
dropped, because the logarithm of a negative price does not exist. Two lagged
differences is the headline order of the replication, which was chosen there with
the published result in view (@sec-rank). Here the Schwarz criterion picks it in
#num("prewar_headline_sic_cells") of the #num("prewar_levels_cells") cells.

// T22, one row per cell, order and series. Columns: 1 frequency,
// 2 calendar, 4 holds the negative day, 7 lagged differences, 8 observations, 10 trace
// rank, 11 series, 12 alpha, 13 its standard error, 17 likelihood-ratio p-value,
// 22 Schwarz pick, 26 headline flag. Shown: the headline order, and the order the
// Schwarz criterion picks where it differs.
#let pw-all = csv("../thesis/tables/T22_vecm_prewar.csv").slice(1).filter(r => r.at(0) == "USD levels")
#let pw-cells = pw-all.filter(r => r.at(26) == "true" and r.at(11) == "Shanghai SC, USD")
// The row of a cell at `k` lagged differences, for one series.
#let pw-at(cell, k, series) = pw-all.find(r => (
  r.at(1) == cell.at(1) and r.at(2) == cell.at(2) and r.at(7) == k and r.at(11) == series
))
// The calendar as the table names it: the negative day kept or dropped.
#let pw-day(cell) = if cell.at(4) == "true" { "Day kept" } else { "Day dropped" }
// The order the Schwarz criterion picks in the cell.
#let pw-sic(cell) = pw-all.find(r => (
  r.at(1) == cell.at(1) and r.at(2) == cell.at(2)
  and r.at(11) == "Shanghai SC, USD" and r.at(22) == "true"
)).at(7)
// One line of the table: the cell at `k` lagged differences, labeled `order`.
#let pw-line(cell, k, order) = {
  let sc = pw-at(cell, k, "Shanghai SC, USD")
  (
    cell.at(1), pw-day(cell), order, sc.at(8), sc.at(10),
    fixed(sc.at(12), d: 3) + " (" + fixed(sc.at(13), d: 3) + ")",
    ur-pval(sc.at(17)), ur-pval(pw-at(cell, k, "Brent").at(17)),
    ur-pval(pw-at(cell, k, "WTI").at(17)),
  )
}
// The 5 percent values for an unrestricted constant and prices without a linear trend, as Liao and Wang print them, and the
// pre-war dollar trace statistics of T14 set against them.
#let nt-cv = ("31.52", "17.95", "8.18")
#let pw-trace = csv("../thesis/tables/T14_split_sample_johansen.csv", row-type: dictionary).filter(r => (
  r.currency == "USD" and r.transform == "USD levels" and r.window == "Pre-war"
))
#let pw-null(null) = pw-trace.filter(r => r.null == null)
#let pw-two = pw-null("r <= 1").filter(r => float(r.trace) > float(nt-cv.at(1))).len()
#assert(pw-null("r <= 2").len() == (nums.at("prewar_kept_specs"), nums.at("prewar_dropped_specs")).sum())
#assert(pw-null("r = 0").all(r => float(r.trace) > float(nt-cv.at(0))) and pw-null("r <= 2").all(r => float(r.trace) < float(nt-cv.at(2))))
// The headline order, and the Schwarz order where it differs.
#let pw-lines(cell) = {
  let head = cell.at(7)
  let k = pw-sic(cell)
  if k == head {
    (pw-line(cell, head, head + " (headline, Schwarz)"),)
  } else {
    (pw-line(cell, head, head + " (headline)"), pw-line(cell, k, k + " (Schwarz)"))
  }
}

@tab-prewar gives the estimates of this model in dollar prices, with an unrestricted constant and one cointegrating relation. It shows
the coefficient for Shanghai with its standard error, followed by the $p$-values of the likelihood-ratio test that a series does not adjust, for
Shanghai, Brent and WTI in turn. The rank is what the trace test finds. The second column says whether #longdate("wti_negative_settlement"), is kept
or dropped. The order is the number of lagged differences: the headline order of the replication and, where the Schwarz criterion picks
another, that order.

#block(breakable: false)[#figure(
  text(size: 7pt, table(
    columns: 9,
    align: (left,) + (center,) * 8,
    table.header(
      repeat: true,
      [Frequency], [#longdate("wti_negative_settlement")], [Order], [Obs.], [Rank],
      [$alpha$, Shanghai], [$p$], [$p$, Brent], [$p$, WTI],
    ),
    ..pw-cells.map(pw-lines).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-prewar>]

Here a series is said to adjust when the asymptotic test rejects a coefficient of zero. When the test does not reject, the series may still adjust by too little to be detected. With the day dropped, Shanghai adjusts at both frequencies and neither Brent nor
WTI does (@tab-prewar). With it kept, the weekly cell has Shanghai not adjusting
and WTI adjusting, the split the reconciliation found on the replication sample,
and the daily cell has all three series adjusting at 5 percent. The pattern is not
confined to the headline order. Without the day, Shanghai adjusts in
#out-of("prewar_dropped_sc_sig", "prewar_dropped_specs") dollar specifications, and Brent or WTI in
#out-of("prewar_dropped_others_sig", "prewar_dropped_specs"). With it, Shanghai adjusts in
#out-of("prewar_kept_sc_sig", "prewar_kept_specs") and Brent or WTI in #out-of("prewar_kept_others_sig", "prewar_kept_specs"). In logarithms, which exist only
without the day, Shanghai adjusts in #num("prewar_logs_sc_sig") of
#num("prewar_logs_specs") specifications. At the weekly frequency, as in the
replication window, a single observation decides whether the adjustment falls on
Shanghai or on WTI. At the daily frequency Shanghai adjusts either way, and at the headline order Brent and WTI
adjust as well when the day is kept.

The trace test does not support one relation in this window. Over the
#num("prewar_kept_specs") dollar specifications with the day and the
#num("prewar_dropped_specs") without it, the test finds rank three, which is full
rank, in #num("prewar_rank3_specs") and rank one in #or-none(nums.at("prewar_rank1_specs")).
The small-sample factor of Reinsel and Ahn can be computed with two lag counts. With the order of the levels
autoregression, rank three is found in #num("prewar_rank3_specs_ra") and rank one in
#num("prewar_rank1_specs_ra"). With the number of lagged differences the counts are
#num("prewar_rank3_specs_hr") and #num("prewar_rank1_specs_hr"). The critical values behind these counts are those for prices with a linear trend
(@sec-vecm-method). The mean daily returns before the war are close to zero (@tab-descriptives), so the values for the same constant and prices without a trend are
a reasonable alternative. They are #nt-cv.at(0), #nt-cv.at(1) and #nt-cv.at(2), as #cite(<liao2026smooth>, form: "prose") print them. Against them the null of at most two relations is not rejected in
any of the #pw-null("r <= 2").len() specifications, and #pw-two of them give rank two. The full rank therefore rests on the choice of critical values.

Full rank would make
the three prices stationary in levels, and the unit-root tests of @sec-integration do not support that. The
Zivot--Andrews test rejects there only with a trend and only on the training weeks, the part of the replication window before its final year, which favors a trend with a break over a
stationary level. Over the replication window the unit-root tests classify #out-of("ur_rep_lev_i1", "ur_rep_lev_series") price series as I(1), Shanghai crude in
yuan among them. On the thesis's own panels, in logarithms and over the full sample, the rule finds
the series I(1) in #num("ur_own_i1", digits: 0) of #num("ur_own_series", digits: 0) combinations and ambiguous in the rest, and
I(1) in all of them with a trend. #assert(own-daily-usd.len() == 3 and own-daily-usd.all(r => r.at(28) == "ambiguous"), message: "the daily dollar series are no longer all ambiguous without a trend")Without a trend, all three series of the daily dollar system are among the ambiguous ones, and that is the system on which
the headline model is estimated. The headline model also uses prices in dollars, not logarithms, and in that form they were tested only
on the replication window. No unit-root test of the prices was run on the pre-war window alone. In sum, the trace test on this
window supports neither the single relation imposed here nor, read against the unit-root tests, the
full rank it reports. The likelihood-ratio tests above are asymptotic, and no bootstrap of them has been run. In the daily headline
cell the residuals of the Shanghai equation before the war are serially correlated, and its adjustment
depends on how Shanghai's roll days and #longdate("wti_negative_settlement"), are treated. Both points are examined with the headline test
(@sec-postbreak). In the daily headline specification Brent and WTI already adjust before the closure, so a response from them
after it would not be new.

== Rank Before and After the Closure <sec-rank-results>

The cointegrating rank is the number of long-run relations that tie the three prices together (@sec-cointegration).
Hypothesis $H_1$ predicts a lower rank after the closure, since with fewer relations the prices have more freedom to drift apart.

// T15, one row per cell, specification and series, here the daily dollar headline cell. Columns: 0 frequency, 1 currency,
// 2 calendar, 3 window, 12 trace rank, 13 series, 14 alpha, 15 its standard error, 19 likelihood-ratio p, 21 rho, 22 its
// standard error, 23 half-life, 24 and 25 its interval, 29 headline flag.
#let vm = csv("../thesis/tables/T15_vecm_pre_post.csv").slice(1).filter(r => (
  r.at(0) == "Daily" and r.at(1) == "USD" and r.at(2) == "Nulls preserved" and r.at(29) == "true"
))
#let vm-row(window, series) = vm.find(r => r.at(3) == window and r.at(13) == series)
// The orders the Schwarz (column 26) and Akaike (27) criteria select in the daily dollar cell, from every order T15 runs.
#let vm-all = csv("../thesis/tables/T15_vecm_pre_post.csv").slice(1).filter(r => (
  r.at(0) == "Daily" and r.at(1) == "USD" and r.at(2) == "Nulls preserved" and r.at(8) == "USD levels"
    and r.at(13) == "Shanghai SC, USD"
))
#let picked(window, column) = vm-all.find(r => r.at(3) == window and r.at(column) == "true").at(9)
// A share in numbers.json as a whole percent.
#let share-pct(key) = {
  let v = nums.at(key)
  str(calc.round(v * 100))
}
#let with-se(value, se) = fixed(value, d: 3) + " (" + fixed(se, d: 3) + ")"
// T31, one row per specification of the test. Columns: 0 frequency, 1 currency, 2 calendar before, 3 transform, 4 lagged
// differences, 7 and 8 alpha before and its standard error, 9 and 10 after, 12 z, 13 p, 14 rejects, 17 and 18 Shanghai's
// coefficient in the vector, 23 rejects with the vector held, 26 headline flag.
#let spec = csv("../thesis/tables/T31_headline_test.csv").slice(1).filter(r => r.at(1) == "USD").sorted(
  key: r => (r.at(0), r.at(3), int(r.at(4)), r.at(2)),
)
#let spec-dropped = spec.find(r => r.at(0) == "Daily" and r.at(2) == "Nulls preserved, day dropped" and r.at(3) == "USD levels" and r.at(4) == "2")
#let spec-head = spec.find(r => r.at(0) == "Daily" and r.at(26) == "true")

The comparison of the two windows retains the two lagged differences chosen during replication (@sec-posthoc), although the
planned Schwarz rule selects #picked("Pre-war", 26) before the closure and #picked("Post-break", 26)
afterward.

The rank is lower after the closure: the trace test finds rank #num("split_rank_pre_daily", digits: 0) on the daily panel
before the closure and rank #num("split_rank_post_daily", digits: 0) after it at the headline order (@tab-rank-split), and the weekly panel gives #num("split_rank_pre_weekly", digits: 0) and
#num("split_rank_post_weekly", digits: 0).

// T14 at the headline order, dollar levels, with the day on which WTI settled below zero kept: one row per frequency, window and null.
#let t14 = csv("../thesis/tables/T14_split_sample_johansen.csv", row-type: dictionary).filter(r => (
  r.currency == "USD" and r.transform == "USD levels" and r.calendar == "Nulls preserved" and r.headline == "true"
))
#let trace-row(freq, window, null) = t14.find(r => r.frequency == freq and r.window == window and r.null == null)
#assert(t14.len() == 12 and t14.all(r => r.rank_ra == r.rank_ra_hr), message: "the two lag counts of the corrected trace now give different ranks")
#let post-trace(null) = trace-row("Daily", "Post-break", null)

For each null, the table gives the trace statistic before and after the closure and the same
statistic corrected for sample size, both to be compared with the 5 percent critical value.  The test starts from no relation,
$r = 0$, and the rank is the first null whose statistic lies below the critical value. On the daily panel after the closure the statistic
is #fixed(post-trace("r = 0").trace) against #fixed(post-trace("r = 0").cv5) at $r = 0$, and #fixed(post-trace("r <= 1").trace) against
#fixed(post-trace("r <= 1").cv5) at $r <= 1$, so the test stops at one relation.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: (auto, auto) + (1fr,) * 5,
    align: (left,) + (center,) * 6,
    table.header(
      table.cell(rowspan: 2)[Frequency], table.cell(rowspan: 2)[Null], table.cell(rowspan: 2)[5% critical value],
      table.cell(colspan: 2, align: center)[Before the closure], table.cell(colspan: 2, align: center)[After the closure],
      ..([Trace], [Corrected], [Trace], [Corrected]).map(strong),
    ),
    ..("Daily", "Weekly").map(freq => ("r = 0", "r <= 1", "r <= 2").map(null => {
      let a = trace-row(freq, "Pre-war", null)
      let b = trace-row(freq, "Post-break", null)
      (freq, eval(null, mode: "math"), fixed(a.cv5), fixed(a.trace), fixed(a.trace_ra), fixed(b.trace), fixed(b.trace_ra))
    })).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-rank-split>]

A lower rank is the direction the first hypothesis states, but the comparison can only be descriptive, for four reasons:

- a shorter sample tends to give a lower rank even if nothing changed, because the trace statistic is proportional to the number of observations (@eq-trace);
- the sample after the closure holds #num("split_n_post_daily", digits: 0) daily and #num("split_n_post_weekly", digits: 0)
  weekly rows, too few for the asymptotic critical values;
- the correction for sample size, the only allowance made, leaves the daily rank at
  #num("split_rank_ra_post_daily", digits: 0) and takes the weekly one to #num("split_rank_ra_post_weekly", digits: 0)\;
- #num("split_thin_post_weekly", digits: 0) of the #num("split_specs_post_weekly", digits: 0) weekly specifications leave too few rows for a reliable estimate.

The thin specifications, in dollars and in yuan, are also the only ones in either window whose levels autoregression
has a characteristic root inside the unit circle, the mark of an explosive system (@sec-cointegration).

The count before the closure also rests on critical values that assume a linear trend. Against those for prices without
one (@sec-prewar) the statistics of @tab-rank-split give rank two before the closure and rank one after it on both panels, so the direction is the
same. The corrected statistic after the closure would then fall short of the first value in the daily panel as well, #fixed(post-trace("r = 0").trace_ra) against #nt-cv.at(0),
which would leave no relation on either panel.
#for f in ("Daily", "Weekly") {
  let (a, b) = ("Pre-war", "Post-break").map(w => ("r = 0", "r <= 1", "r <= 2").map(n => trace-row(f, w, n)))
  assert(float(a.at(1).trace) > 17.95 and float(a.at(2).trace) < 8.18 and float(b.at(0).trace) > 31.52 and float(b.at(1).trace) < 17.95 and float(b.at(0).trace_ra) < 31.52)
}

A full rank in three series is also what stationary series give (@sec-cointegration, @sec-prewar), so neither rank is
read as the presence or the loss of a long-run relation.

== Price Adjustment <sec-postbreak>

=== The Daily Comparison

#let wti-weight(window) = fixed(vm-row(window, "WTI").at(20))
#let post-weight(lags) = float(spec.find(r => (
  r.at(0) == "Daily" and r.at(3) == "USD levels" and r.at(2) == "Nulls preserved" and r.at(4) == lags
)).at(18))
// The weight of WTI before the closure in the headline order without the day of the negative price (T15).
#let wti-weight-dropped = float(csv("../thesis/tables/T15_vecm_pre_post.csv", row-type: dictionary).find(r => (
  r.frequency == "Daily" and r.currency == "USD" and r.window == "Pre-war" and r.has_negative_day == "false"
    and r.transform == "USD levels" and r.k_ar_diff == "2" and r.series == "WTI"
)).beta)
#assert(
  calc.abs(float(spec-head.at(18))) < 0.1 and float(wti-weight("Post-break")) < -1
    and post-weight("0") < -0.5 and post-weight("1") > 0.1,
  message: "Shanghai's weight after the closure is no longer near zero at the headline order, or no longer moves with the lag order",
)
#assert(
  float(spec-dropped.at(17)) < wti-weight-dropped and float(spec-head.at(17)) > float(wti-weight("Pre-war")),
  message: "the day of the negative price no longer decides whether Shanghai or WTI has the larger weight before the closure",
)
Hypothesis $H_2$ predicts that Shanghai's adjustment coefficient fell at the closure, so that its price responded less to
the spread, the weighted gap between the three prices (@sec-cointegration). The estimate does fall, from #fixed(nums.at("head_alpha_pre_daily"), d: 3) to #fixed(nums.at("head_alpha_post_daily"), d: 3).
In the headline specification the adjustment of Shanghai crude is not detectably lower after the closure, however, and the test would detect even a complete loss of the response in only about #num("head_power_full_loss_pct_daily", digits: 0) percent of samples (@sec-weiner).
Of the #cnt("head_specs_daily") daily dollar specifications #cnt("head_rejected_daily") do reject at 5 percent, but they read the same days in different ways and are not separate pieces of evidence, and only #daily-tests.held of them reject when both windows use the relation from before the closure.
The fall is therefore possible but not established.

*What the second estimate measures.* The weights of the spread are estimated separately in each window, and they changed. With Brent's weight set to one, Shanghai's is
#fixed(spec-head.at(17), d: 2) before the closure and #fixed(spec-head.at(18), d: 2) after it, and WTI's is
#wti-weight("Pre-war") and #wti-weight("Post-break"). The spread after the closure is therefore almost entirely Brent against WTI, and a move in Shanghai hardly changes it. The second coefficient measures Shanghai's response to a spread it hardly belongs to,
so a value near zero is weak evidence that Shanghai stopped correcting its own distance from the other two.

The weights are not firm in either window, and they are reported without standard errors. After the closure Shanghai's is #fixed(post-weight("0")) with no lagged differences and #fixed(post-weight("1")) with one. A rise in Shanghai's price narrows a positive spread when its weight is negative and widens it when the weight is positive, so no statement is made about the direction of adjustment across the two windows. Before the closure the weights turn on one day: without #longdate("wti_negative_settlement"), Shanghai's is #fixed(spec-dropped.at(17), d: 2) and WTI's #fixed(wti-weight-dropped). One possible reason is that
a single relation is imposed where the trace test finds more than one (@sec-prewar), so that different samples settle on different relations.

*Headline estimate.* The adjustment of Shanghai crude is estimated with one relation imposed in each window
whatever the trace test finds, so the estimates and the test are conditional on that choice (@sec-split). With two lagged differences and #longdate("wti_negative_settlement"), kept,
$hat(alpha)_"SC"$ is #fixed(nums.at("head_alpha_pre_daily"), d: 3) (standard error
#fixed(nums.at("head_se_pre_daily"), d: 3)) before the closure and #fixed(nums.at("head_alpha_post_daily"), d: 3)
(#fixed(nums.at("head_se_post_daily"), d: 3)) after it. In money, a spread of one dollar was followed on the next day by a rise of about
#share-pct("head_alpha_pre_daily") cents in Shanghai's price before the closure, other things equal, and by almost no change after it. Part of the #share-pct("head_alpha_pre_daily") cents may be only a matter of hours: Brent and WTI settle after Shanghai's trading day has ended,
so later news reaches Shanghai's price a day after theirs (@sec-panel).

The difference, #fixed(nums.at("head_diff_daily"), d: 3), gives
#box[$z = #fixed(nums.at("head_z_daily"))$] and a one-sided $p$-value of #num("head_p_daily", digits: 3), so the test does not
reject at 5 percent. The bootstrap checks agree: #box[$p = #fixed(nums.at("head_boot_p_daily"))$] from blocks and
#fixed(nums.at("head_boot_p_iid_daily")) from independent draws, with a 90 percent interval for the difference from
#fixed(nums.at("head_boot_diff_lo_daily")) to #fixed(nums.at("head_boot_diff_hi_daily")) from blocks. The
likelihood-ratio test that $alpha_"SC"^"post"$ is zero does not reject either, with
#box[$p = #num("head_alpha_post_lr_p_daily", digits: 2)$] (#num("head_alpha_post_boot_p_daily", digits: 2) by bootstrap). The standard errors take the estimated relation as given and so understate the uncertainty, and no
$p$-value is corrected for the number of specifications tried.

By the
rule fixed in advance the fall is not detectable in this sample. This does not mean that nothing changed, since in a window this short the headline model cannot reliably tell a fall to zero from no fall at all.

@tab-postbreak-model sets out the error-correction model of the daily dollar system in the two windows, each with its own relation. For each series it gives the weight in the relation, the adjustment coefficient with its standard
error, and the $p$-value of the likelihood-ratio test that the coefficient is zero. Below them stand the speed of the spread, its half-life with a 90 percent
interval, and the trace rank, which is descriptive after the closure.

#block(breakable: false)[#figure(
  text(size: 8pt, table(
    columns: (auto, 1fr, 1.6fr, 1fr, 1fr, 1.6fr, 1fr),
    align: (left,) + (center,) * 6,
    table.header(
      repeat: true,
      table.cell(rowspan: 2)[Series],
      table.cell(colspan: 3, align: center)[Before the closure], table.cell(colspan: 3, align: center)[After the closure],
      ..([Weight], [$hat(alpha)$ (se)], [LR $p$], [Weight], [$hat(alpha)$ (se)], [LR $p$]).map(strong),
    ),
    ..(("Brent", "Brent"), ("Shanghai SC", "Shanghai SC, USD"), ("WTI", "WTI")).map(s => {
      let a = vm-row("Pre-war", s.at(1))
      let b = vm-row("Post-break", s.at(1))
      (
        s.at(0), fixed(a.at(20)), with-se(a.at(14), a.at(15)), ur-pval(a.at(19)),
        fixed(b.at(20)), with-se(b.at(14), b.at(15)), ur-pval(b.at(19)),
      )
    }).flatten(),
    ..{
      let a = vm-row("Pre-war", "Shanghai SC, USD")
      let b = vm-row("Post-break", "Shanghai SC, USD")
      // A value of the whole model, across the three columns of its window.
      let whole(value) = table.cell(colspan: 3, align: center, value)
      (
        [Speed, $rho$ (se)], whole(with-se(a.at(21), a.at(22))), whole(with-se(b.at(21), b.at(22))),
        [Half-life, days],
        ..(a, b).map(r => whole(fixed(r.at(23), d: 1) + " (" + fixed(r.at(24), d: 1) + " to " + fixed(r.at(25), d: 1) + ")")),
        [Trace rank], whole(a.at(12)), whole(b.at(12)),
      )
    },
    table.hline(),
  )),
  caption: [],
) <tab-postbreak-model>]

#assert(float(vm-row("Post-break", "Brent").at(14)) > 0 and float(vm-row("Post-break", "WTI").at(14)) * float(wti-weight("Post-break")) < 0, message: "after the closure Brent's response no longer widens the spread, or WTI's no longer closes it")
In the window before the closure every series adjusts to the relation. After it only the coefficient of WTI is distinguishable from zero, and those of Shanghai and Brent are not. WTI's response closes the spread, because its weight is negative. Brent's estimate points the other way:
with a weight of one, a positive coefficient widens the spread. It is about twice its standard error, yet the likelihood-ratio test, which does not take the relation as given, does not reject zero.

*The pre-war relation held fixed.* Holding the vector at its pre-war value keeps Shanghai in the spread, so that both windows measure the same spread, although the pre-war weights are themselves uncertain. The
coefficient after the closure is then #fixed(nums.at("head_common_alpha_post_daily"), d: 3) (standard error
#fixed(nums.at("head_common_se_post_daily"), d: 3)), with #box[$z = #num("head_common_z_daily", digits: 2)$] and a one-sided
$p$-value of #num("head_common_p_daily", digits: 2). In all #cnt("head_specs_daily") specifications it is positive, from #fixed(daily-tests.held-min, d: 3) to #fixed(daily-tests.held-max, d: 3), and below the estimate from before the closure, but only #daily-tests.held of them reject, both without #longdate("wti_negative_settlement"), and with fewer than two
lagged differences (@tab-postbreak-specs). Much of the evidence for a fall therefore rests on the change in the relation, although the estimate is still lower.

*Lag order.* @fig-alpha-compare draws Shanghai's coefficient before and after the closure in each of the #cnt("head_specs_daily") daily dollar specifications, with a 95 percent
interval and with the relation estimated in each window. Day kept and day dropped refer to #longdate("wti_negative_settlement"). The column on the right gives the one-sided $p$-value of the fall, with a star where the test rejects at 5 percent, and
the headline specification is in bold. The estimate after the closure is the lower of the two in every row, and with two or more lagged differences its interval
covers both zero and the estimate from before the closure.
#{
  let daily = spec.filter(r => r.at(0) == "Daily" and r.at(24) != "true").map(r => (k: int(r.at(4)), pre: float(r.at(7)), se-pre: float(r.at(8)), post: float(r.at(9)), se-post: float(r.at(10))))
  assert(daily.len() == nums.head_specs_daily and daily.all(r => r.post < r.pre and r.se-post > r.se-pre), message: "a daily estimate is no longer lower and less precise after the closure")
  assert(daily.filter(r => r.k >= 2).all(r => r.post - 1.96 * r.se-post < 0 and r.post + 1.96 * r.se-post > r.pre), message: "an interval after the closure no longer covers zero and the earlier estimate")
}

#{
  let daily = csv("../thesis/tables/T31_headline_test.csv", row-type: dictionary).filter(r => r.frequency == "Daily" and r.currency == "USD" and r.thin_post == "false")
  let noise(r) = calc.sqrt(calc.pow(float(r.se_pre), 2) + calc.pow(float(r.se_post), 2))
  let short = daily.filter(r => int(r.k_ar_diff) < 2)
  assert(short.map(noise).fold(0, calc.max) < calc.min(..daily.filter(r => r.k_ar_diff == "2").map(noise)), message: "the shorter orders no longer have the smaller standard errors")
  assert(picked("Post-break", 26) == "1" and picked("Post-break", 27) == "7", message: "the orders the two criteria select after the closure changed")
}
Of the #num("head_rejected_daily", digits: 0) specifications that reject, #daily-tests.fewer use fewer than two lagged differences and one uses
#daily-tests.more.k_ar_diff. None of the specifications with two, the headline's order, rejects. The test has more power at the shorter orders, where the standard errors are smaller, but the residuals there are serially correlated, and with no lagged differences any catch-up on the next day has to appear in the adjustment coefficient.
The headline order is that of the replication, which was itself chosen after a preliminary run (@sec-posthoc), and in the headline cell neither criterion selects it. After the closure the Schwarz criterion selects #picked("Post-break", 26), where the test rejects, and the Akaike criterion #picked("Post-break", 27), where it does not. The count of rejections is not to be read as exact, because three $p$-values differ from 5 percent only in the
fourth or fifth decimal. It also depends on the standard errors. With those of White, which
allow the variance of the shocks to change over time, as it did in these markets, only #num("review_resid_rejects_white", digits: 0) of the #num("head_specs_daily", digits: 0) specifications reject. In
#num("review_resid_clean", digits: 0) specifications the diagnostic does not detect serial correlation in either window, and of these #num("review_resid_clean_rejects", digits: 0) rejects, by the narrowest of margins (@sec-adjustment-checks).
#{
  let near = spec.filter(r => r.at(0) == "Daily" and calc.abs(float(r.at(13)) - 0.05) < 0.0005)
  assert(near.len() == 3, message: "the specifications at the 5 percent line changed")
}

#block(breakable: false)[#figure(
  image("../thesis/figures/F10_headline_comparison.svg", width: 100%),
  caption: [],
) <fig-alpha-compare>]

*The planned rule.* The proposal let the Schwarz criterion choose the order in each window. It selects
#num("head_planned_k_pre_daily", digits: 0) lagged differences before the closure and #num("head_planned_k_post_daily", digits: 0) after it, a pair that
@fig-alpha-compare does not contain, because each of its rows uses one order for both windows. At those orders the test gives #box[$z = #fixed(nums.at("head_planned_z_daily"), d: 2)$] and #box[$p = #fixed(nums.at("head_planned_p_daily"), d: 3)$], and does not reject. Without #longdate("wti_negative_settlement"), the criterion selects #num("head_planned_k_pre_dropped_daily", digits: 0) lagged differences before the closure, and the test rejects, with
#box[$z = #fixed(nums.at("head_planned_z_dropped_daily"), d: 2)$] and #box[$p = #fixed(nums.at("head_planned_p_dropped_daily"), d: 3)$]. Under the planned rule the result therefore turns on one day, so the failure to reject is less firm than the headline test alone suggests. Only the lag rule is restored here, since the constant stays outside the relation (@sec-posthoc). #assert(nums.head_planned_p_cny_daily > 0.05 and nums.head_planned_p_dropped_cny_daily > 0.05 and nums.head_planned_p_daily > 0.05 and nums.head_planned_p_dropped_daily < 0.05, message: "the outcome of the planned rule changed")These tests were computed after the analysis was complete (@sec-posthoc).

*Speed of the spread.* If the link had weakened, the spread itself should also close more slowly. Measured on the relation of each window, the data do not show the spread correcting more slowly after the closure. In the headline model its half-life is
#fixed(nums.at("head_half_life_pre_daily"), d: 1) days before and #fixed(nums.at("head_half_life_post_daily"), d: 1) after, with 90 percent intervals that overlap (@tab-postbreak-model). In #half-lives.faster of the #cnt("head_specs_daily") daily dollar specifications the spread closes faster after the closure, and in
#half-lives.apart of these the intervals do not overlap. This is not proof of a stronger link. The two half-lives belong to different spreads, and a relation fitted to only #num("split_n_post_daily", digits: 0) days follows them closely, which by itself makes its spread look quick to
return. @sec-band follows the spread of the pre-war relation after the closure.

// T35: the checks that keep two lagged differences. The weekly and yuan rows are the headline rows of T31 in those cells.
#let review = csv("../thesis/tables/T35_review_checks.csv", row-type: dictionary).filter(r => r.k_ar_diff == "2")
#let review-row(check, arm) = review.find(r => r.check == check and r.arm == arm)
#let t31 = csv("../thesis/tables/T31_headline_test.csv", row-type: dictionary).filter(r => r.headline == "true" and r.pre_calendar == "Nulls preserved")
#let headline-row(frequency, currency) = t31.find(r => r.frequency == frequency and r.currency == currency)
#let check-rows = {
  let from(name, r, white: false) = {
    let tail = if white { "_white" } else { "" }
    (name, with-se(r.alpha_pre, r.at("se_pre" + tail)), with-se(r.alpha_post, r.at("se_post" + tail)), float(r.at("z" + tail)))
  }
  let head = headline-row("Daily", "USD")
  (
    from([Headline test], head),
    ([#longdate("wti_negative_settlement"), dropped], with-se(spec-dropped.at(7), spec-dropped.at(8)), with-se(spec-dropped.at(9), spec-dropped.at(10)), float(spec-dropped.at(12))),
    ([Pre-war relation held fixed], with-se(head.alpha_pre, head.se_pre), with-se(head.alpha_post_c, head.se_post_c), float(head.z_c)),
    from([Standard errors of White], review-row("roll_days", "none (headline)"), white: true),
    from([Most active Shanghai contract], review-row("main_contract", "main contract SC0")),
    from([Dummies on all roll days], review-row("roll_days", "A every roll day")),
    from([Dummies on Shanghai's roll days], review-row("roll_days", "C SC rolls only")),
    from([Weekly data], headline-row("Weekly", "USD")),
    from([Shanghai priced in yuan], headline-row("Daily", "CNY")),
  )
}
#let largest-check = calc.max(..check-rows.slice(1).map(r => r.at(3)))
#assert(largest-check < 1.6448, message: "one of the checks on the headline test now rejects")

*Checks on the headline test.* @tab-postbreak-checks repeats the test with one thing changed at a time and two lagged differences throughout. The test rejects at 5 percent when $z$ exceeds 1.64. The coefficients are per day, except in the weekly row, where
they are per week, and in the last row they are in yuan per dollar of spread. @sec-adjustment-checks describes each check.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: (auto, 1fr, 1fr, auto, auto),
    align: (left,) + (center,) * 4,
    table.header([Check], [Before: $hat(alpha)$ (se)], [After: $hat(alpha)$ (se)], [$z$], [Rejects]),
    ..check-rows.map(r => (r.at(0), r.at(1), r.at(2), fixed(r.at(3)), if r.at(3) > 1.6448 [Yes] else [No])).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-postbreak-checks>]

None of the checks rejects, and the largest statistic is #fixed(largest-check). Nor does the test reject at this lag order when the split is moved by up to #num("review_split_shift_max", digits: 0) trading days later or #str(-nums.review_split_shift_min) earlier. The rows also show how uncertain the starting point is. With dummies on Shanghai's roll days alone the coefficient before the closure falls to
#fixed(nums.at("review_roll_c_alpha_pre"), d: 3), so there is less adjustment left to lose, and in the weekly data and in yuan it is not distinguishable from zero. A cruder check, outside the table,
takes the measured price gaps at contract changes out of Shanghai's series, which is then no longer a price, and that coefficient turns slightly negative
(#fixed(nums.at("review_roll_gaps_alpha_pre"), d: 3)).

// T16 after the closure on daily dollar prices with at least one lagged difference: the restriction that leaves Shanghai out.
#let without-shanghai = csv("../thesis/tables/T16_lop_beta_restriction.csv", row-type: dictionary).filter(r => (
  r.currency == "USD" and r.frequency == "Daily" and r.window == "Post-break" and int(r.k_ar_diff) >= 1
))
#let only-atlantic = without-shanghai.filter(r => r.pair == "Brent and WTI")
#assert(only-atlantic.all(r => r.reject == "false") and without-shanghai.filter(r => r.pair != "Brent and WTI").all(r => r.reject == "true"), message: "after the closure a relation without Shanghai is now rejected, or a pair with Shanghai is not")
*Pairs of prices.* The strong form of the law of one price says that two prices move one for one. Tested on each pair, it does not show what the closure changed (@sec-adjustment-checks). One result does bear on Shanghai's place
after the closure: in all #only-atlantic.len() daily dollar specifications of that window with at least one lagged difference, a relation between Brent and WTI alone, with no weight on Shanghai, is not rejected, though at one order only narrowly (#box[$p = #fixed(calc.min(..only-atlantic.map(r => float(r.p))), d: 3)$]).

*Reading for fragmentation.* The results of this section do not show that the market fragmented. Under the rule fixed in advance, that reading needs two
findings together: no cointegration after the closure, and no return of the spread even outside the band
(@sec-weiner). The first is missing here, because the daily
trace test selects rank one after the closure, although a stricter reading of that test leaves no relation at all (@sec-rank-results). That one relation is mostly between Brent and WTI, however, so it is not evidence that
Shanghai stayed tied to them, and the rule would not notice if Shanghai alone had left. @sec-fragmentation-evidence returns to the rule once the second finding has been examined.

=== The Adjustment Through Time <sec-rolling>

// T34 with the vector held: the windows that end before the closure against the estimate of the whole pre-war period.
#let held-windows = {
  let v = csv("../thesis/tables/T34_alpha_rolling.csv", row-type: dictionary).filter(r => r.after_break == "false" and r.straddles_break == "false").map(r => float(r.alpha_fixed)).sorted()
  let mid = calc.quo(v.len(), 2)
  assert(v.len() == nums.at("rolling_prewar_windows") and calc.even(v.len()), message: "the windows before the closure changed")
  (n: v.len(), above: v.filter(x => x > nums.at("head_alpha_pre_daily")).len(), median: (v.at(mid - 1) + v.at(mid)) / 2)
}
#assert(held-windows.above > held-windows.n * 3 / 4 and held-windows.median > 2 * nums.at("head_alpha_pre_daily"), message: "most windows before the closure no longer lie above the estimate of the whole period")

Estimated on a window that slides along the daily panel, the adjustment of Shanghai crude varies widely before the war,
and the estimate for the sample after the closure lies within that variation (@fig-alpha-rolling). Each window holds as
many days as that sample, #num("rolling_width", digits: 0), and the windows are laid back from the end of the sample
#num("rolling_step", digits: 0) days apart, so that consecutive windows share half their days. With the cointegrating vector
re-estimated in each window the coefficient runs from #fixed(nums.at("rolling_prewar_alpha_min")) to
#fixed(nums.at("rolling_prewar_alpha_max")) over the #num("rolling_prewar_windows", digits: 0) windows that end before the
closure, against #fixed(nums.at("head_alpha_pre_daily"), d: 3) on the whole of that period. The
#num("rolling_level_pct", digits: 0) percent band from blocks lies wholly above zero in #num("rolling_prewar_positive", digits: 0)
of those windows. The window that is the sample after the closure gives #fixed(nums.at("rolling_last_alpha"), d: 3), with a band from
#fixed(nums.at("rolling_last_lo"), d: 3) to #fixed(nums.at("rolling_last_hi"), d: 3), and #num("rolling_prewar_below_last", digits: 0)
of the earlier windows have an estimate as low or lower. With the vector held at its value before the war, the coefficient
runs from #fixed(nums.at("rolling_prewar_alpha_min_fixed")) to #fixed(nums.at("rolling_prewar_alpha_max_fixed")) before the
closure. With the vector still held, the last window gives #fixed(nums.at("rolling_last_alpha_fixed"), d: 3), with a band from
#fixed(nums.at("rolling_last_lo_fixed"), d: 3) to #fixed(nums.at("rolling_last_hi_fixed"), d: 3), and
#num("rolling_prewar_below_last_fixed", digits: 0) of the earlier windows are as low or lower. #assert(low-fixed.len() == nums.at("rolling_prewar_below_last_fixed") and low-fixed.filter(r => r.negative_day == "true").len() == 2, message: "the low windows at the held vector no longer include exactly two with the negative day")Two of
them hold #longdate("wti_negative_settlement"), so only one ordinary window before the war was as low. The estimate for the whole pre-war period is itself low for a window of this length: #held-windows.above of the #held-windows.n earlier windows lie above it, with a median of #fixed(held-windows.median). Against windows of its own length the last one therefore looks lower than the headline comparison suggests.

In @fig-alpha-rolling each estimate stands at the end of its window. The upper panel re-estimates the cointegrating vector in each
window and the lower one holds it at its value before the war, and the two panels have their own vertical scales. The shaded band is
the #num("rolling_level_pct", digits: 0) percent studentized bootstrap interval from blocks of mean length
#num("rolling_block", digits: 0), and the dotted lines are the interval from independent draws. A hollow marker is a window that straddles
the closure, the square is the window after it, and a purple marker is one of the
#num("rolling_negative_day", digits: 0) windows that hold #longdate("wti_negative_settlement"), the day of the negative WTI price.

Because the windows overlap, the points are not independent. The figure therefore describes the estimates and cannot be used to test for a trend. Of the #num("rolling_windows", digits: 0) windows,
#num("rolling_straddling", digits: 0) straddle the closure and mix the two periods, and the last is the only one wholly after it. One relation is imposed in
every window, although the trace test before the war does not support it (@sec-prewar). A window of this length cannot tell a fall in
adjustment from the variation that is there without one.

#block(breakable: false)[#figure(
  image("../thesis/figures/F05_alpha_rolling.svg", width: 90%),
  caption: [],
) <fig-alpha-rolling>]

== Structural Breaks

=== Break Dates <sec-break-dates>

// A date kept as an ISO string, as a date.
#let iso(v) = {
  let p = v.split("-").map(int)
  datetime(year: p.at(0), month: p.at(1), day: p.at(2))
}
#let isolong(v) = iso(v).display("[month repr:long]\u{00a0}[day padding:none], [year]")
// A share in a table as a whole percent.
#let whole(s) = str(calc.round(float(s) * 100))
// T26, one row per reading. Columns: 0 frequency, 1 calendar, 2 currency, 3 window, 4 baseline,
// 6 lags, 7 shift, 9 z, 10 normal p, 13 5 percent value of |z|, 14 simulated p,
// 15 rejection rate of the normal rule, 18 placebo share of rises, 24 placebo share in either direction.
#let t26 = csv("../thesis/tables/T26_closure_shift.csv").slice(1)
#let t26-head(freq, base, lags) = t26.find(r => (
  r.at(0) == freq and r.at(1) == "Nulls preserved" and r.at(2) == "USD"
  and r.at(3) == "from closure" and r.at(4) == base and r.at(6) == str(lags)
))

The split date was fixed from the events. This section asks whether the data also place a break near it, first in the
relation between the prices and then in the mean of the spread. The mean of the spread did move between #nums.at("sample_start").slice(0, 4) and #nums.at("sample_end").slice(0, 4), and it was higher
after the closure than in the year before it. Neither the searches nor a direct comparison, however, establishes that it moved at the closure. @sec-break-details gives the counts behind this section.

*Search in the relation.* The Gregory--Hansen test rejects the null of no cointegration on the ADF statistic
in #out-of("gh_specs_reject_adf", "gh_specs") specifications and on the
$Z_t$ statistic in #out-of("gh_specs_reject_zt", "gh_specs"). That is evidence of cointegration
once one shift in the relation is allowed or, as the full rank found before the war allows (@sec-prewar), of prices that are
stationary themselves. The test says nothing about the closure. Its trimming leaves out the last rows of the sample, so the latest date it can try, #longdate("gh_range_last_daily"), on
daily data, comes before the closure.

*Search in the mean of the spread.* The Bai--Perron search finds several breaks in every cell. In
the daily headline cell at 5 percent trimming the sup-F test rejects a constant mean
against #of-five("bp_head_daily_t05_supf_rejects") alternatives, and with critical values simulated for the persistence of that cell it
also rejects against #of-five("bp_ar_supf_rejects_daily_t05"). How many times the mean moved is less
clear, since the criterion is expected to choose too many breaks in so persistent a
series, and the intervals of the earlier breaks overlap (@fig-break-dates).

#let candidates = csv("../thesis/tables/T05_event_chronology.csv", row-type: dictionary).filter(
  r => r.candidate_break == "yes"
).map(r => isolong(r.date))
#assert(candidates.len() == 4 and candidates.at(1) == longdate("break_date"))

@fig-break-dates plots the daily spread of the headline cell, in dollar prices with #longdate("wti_negative_settlement"), kept. The vertical lines
are the breaks of the 5 percent search, with bands for their 90 percent intervals, and the horizontal lines are the mean of each regime. The
markers along the top are the breaks of the 15 and 10 percent searches, and the ticks along the bottom are roll dates. The dashed
lines mark the candidate dates in @tab-chronology: the start of military operations on #candidates.at(0), the closure announcement on
#candidates.at(1), the ceasefire on #candidates.at(2), and the memorandum on #candidates.at(3). The lower panel shows the last 270 days.

#let bd-last = nums.bp_head_daily_t05_dates.split(",").last()
#let bd-cell = csv("../thesis/tables/T12_bai_perron.csv").slice(1).find(r => (
  r.at(0) == "Daily" and r.at(1) == "Nulls preserved" and r.at(2) == "USD"
  and r.at(3) == "0.05" and r.at(7) == bd-last
))
#let cal = csv("../thesis/tables/T27_closure_calibration.csv").slice(1)
// T27, one row per scenario. Columns: 0 frequency, 3 scenario, 9 share with a break near the
// closure in the chosen partition.
#let cal-share(freq, scenario) = str(calc.round(float(cal.find(r => r.at(0) == freq and r.at(3) == scenario).at(9)) * 100))
#assert((nums.bc_bp_after_n, nums.bc_bp_before_n).sum() == nums.bp_cells_t05, message: "a cell of the 5 percent search no longer has exactly one break near the closure")
Only the 5 percent search places a break near the closure: at 15 and 10 percent a regime that started near it would be shorter than the minimum length. At 5 percent each of the #num("bp_cells_t05")
cells places one break within #num("bc_near_days") days of an event of 2026. In #num("bc_bp_before_n") of them, however, the break falls #num("bc_bp_before_min") to #num("bc_bp_before_max") days before the closure, which no
response to the closure can explain. In the daily headline cell the break is on
#isolong(bd-last), #((iso(bd-last) - iso(nums.break_date)).days()) days after the closure,
with an interval from #isolong(bd-cell.at(9)), to #isolong(bd-cell.at(10)), and the mean
of the spread rises there by \$#fixed(bd-cell.at(11), d: 2) a barrel.

Two checks weaken this break. At this trimming the same search misses a documented event, the invasion of Ukraine, in the same cell (@sec-validation). A noisier spread is also enough to produce such a break: with
the noise raised as much as it rose after the closure, and no shift in the mean, the search still places a break
near the closure in #cal-share("Daily", "no shift, noisier") percent of
simulated daily series and #cal-share("Weekly", "no shift, noisier") percent of weekly ones (@sec-break-calibration).

*Direct comparison at the closure.* The mean of the spread can also be compared on the two sides
of the known date, without a search. The mean daily spread after it is
\$#num("cl_shift_daily", digits: 2) per barrel higher than over the last 250
observations before it. The usual test cannot say how surprising that is. The normal approximation gives #box[$z = #num("cl_z_daily", digits: 1)$],
but with a bandwidth of 60 lags it rejects in #whole(t26-head("Daily", "last 250 rows", 60).at(15))
percent of simulations with no shift, where a correct test would reject in 5 percent.

#block(breakable: false)[#figure(
  image("../thesis/figures/F04_spread_breaks.svg", width: 80%),
  caption: [],
) <fig-break-dates>]

For this reason @tab-shift reports simulated probabilities. Each row is one comparison of the mean, with the shift in dollars per barrel. In the period column, Full is the whole
window after the closure, and Early and Late split it at the ceasefire. The base is the number of pre-war observations just before the
closure with which that period is compared, or all of them, and the lags are the Newey–West bandwidth. The critical value of $|z|$ at 5
percent and the first $p$-value come from simulations, and the second $p$-value from the normal approximation. The placebo column gives the share
of comparable pre-war dates with a statistic at least as large in either direction.

The outcome depends on the bandwidth and on the baseline. At the shorter bandwidth
the comparison rejects at 5 percent against the last 250 and 500 daily
observations and the last 50 weeks. At the longer bandwidth it does not reject, and relative to the entire pre-war sample the
daily increase of \$#fixed(nums.at("cl_shift_all_daily"), d: 2) is
indistinguishable from zero. With Shanghai priced in yuan a few comparisons with the whole pre-war sample do reject (@sec-break-checks). The early window, with only #num("cl_sub_n_early_daily", digits: 0) days, gives no precise
estimate. After the ceasefire the shift is detectable on weekly data and borderline on daily data. Of the comparable dates before the war, #whole(t26-head("Daily", "last 250 rows", 60).at(24)) percent have a change as large once it is standardized (@sec-break-details).

A rise in this spread is also not a statement about Shanghai alone. The spread is Brent less a weighted sum of the
other two prices. On daily data the weight subtracted is #num("bp_spread_daily_wti", digits: 2) for WTI and
#num("bp_spread_daily_sc", digits: 2) for Shanghai, by least squares, almost the weights of the headline error-correction model before the closure (@tab-postbreak-model). A rise means that Brent rose against
the two together, and does not show that Shanghai changed relative to them.

// Every reading of the headline cell (dollars, nulls preserved): three baselines at two bandwidths, and the
// two sub-windows. Columns of T26: 3 window, 4 baseline, 6 lags, 7 shift, 9 z, 10 normal p, 13 the 5 percent
// value of |z|, 14 simulated p, 24 placebo share in either direction (empty where no placebo is run).
#let shift-rows = t26.filter(r => r.at(1) == "Nulls preserved" and r.at(2) == "USD")
#let shift-window = (
  "from closure": "Full",
  "closure to ceasefire": "Early",
  "after ceasefire": "Late",
)
#let shift-base(b) = if b.starts-with("last ") { b.split(" ").at(1) } else { "All" }

#block(breakable: false)[#figure(
  text(size: 8pt, table(
    columns: 10,
    align: (left,) + (center,) * 9,
    table.header(
      repeat: true,
      [Freq.], [Period], [Base], [Lags], [Shift (\$/bbl)], [$z$], [Crit.],
      [Sim. $p$], [Norm. $p$], [Placebo (%)],
    ),
    ..shift-rows.map(r => (
      r.at(0), shift-window.at(r.at(3)), shift-base(r.at(4)), r.at(6), fixed(r.at(7), d: 2), fixed(r.at(9), d: 1), fixed(r.at(13), d: 1),
      fixed(r.at(14), d: 3), ur-pval(r.at(10)),
      if r.at(24) != "" { fixed(float(r.at(24)) * 100, d: 1) } else { "–" },
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-shift>]

=== The 2022 Validation <sec-validation>

// T13, one row per cell and, for the Gregory--Hansen search, per frequency and statistic. Columns: 0 method,
// 1 frequency, 2 calendar, 3 currency, 4 trimming, 6 nearest break, 7 its distance in days, 12 simulated series,
// 13 share with a break near the date when nothing moved, 15 share when the partition is as found.
#let t13 = csv("../thesis/tables/T13_validation_dates.csv").slice(1)
#let v22-head(freq, trim) = t13.find(r => (
  r.at(0) == "Bai-Perron" and r.at(1) == freq and r.at(2) == "Nulls preserved"
  and r.at(3) == "USD" and r.at(4) == trim
))

The search is checked on the invasion of Ukraine on #longdate("v22_event_date"), a date known in advance. The question is whether the full-sample searches of this
chapter date the invasion, and whether they do so more often than chance would. A second check asks whether the baseline of the study
closest in design to this thesis, that of #cite(<liao2026smooth>, form: "prose"), is reproduced from the same free data. Its data and its tests are, and its estimated
coefficients are not (@sec-liao-replication), so that check says nothing about the adjustment estimates of this thesis.

In the daily headline cell the Bai--Perron search places a break on #longdate("v22_bp_daily_t15_date"),
#num("v22_bp_daily_t15_days") days after the invasion, at 15 and at 10 percent trimming (@tab-validation), and the 90
percent interval of both holds the date. A break that close is not rare when nothing
moved. With the mean of the spread left unchanged at the date and noise fitted to the data, the same
search puts one within #num("bc_near_days") days of it in #num("v22_null_daily_t15_pct", digits: 0) and
#num("v22_null_daily_t10_pct", digits: 0) percent of simulated series. The hit is about #num("v22_lr_daily_t15", digits: 0) times as likely if a break is there, which is
only moderate evidence. At 5 percent trimming, the only trimming at which the search places a break near the closure of 2026, the nearest break is #num("v22_bp_daily_t05_days") days from the date, and the weekly
headline cell has none within #num("bc_near_days") days at any trimming. Of all #num("v22_bp_cells") cells of
frequency, calendar, currency and trimming, #num("v22_bp_near_cells") have a break within #num("bc_near_days")
days, but the cells share one sample and do not count as separate confirmations.

#let v22-rows = (
  ("Daily", "0.15", "15"), ("Daily", "0.1", "10"), ("Daily", "0.05", "5"),
  ("Weekly", "0.15", "15"), ("Weekly", "0.1", "10"), ("Weekly", "0.05", "5"),
)

@tab-validation gives the break of the Bai--Perron search nearest to #longdate("v22_event_date"), in the headline cell, in dollar
prices with #longdate("wti_negative_settlement"), kept. Its last two columns come from #commas(v22-head("Daily", "0.15").at(12)) simulated series
and give the share of them, in percent, in which the search places a break within #num("bc_near_days") days of the date: first when nothing moved there, and then
when the series carry the breaks the search found, including the one near the date.

No Gregory--Hansen specification dates a break within #num("bc_near_days") days of the invasion, though this is weak evidence against that search, because the dates it picks pile up on a few days (@sec-break-details).

The Bai--Perron search can therefore date the invasion, but not reliably, and it fails in the headline cell at the only trimming that places a break near the closure of 2026. The dates
found at that trimming are therefore not to be read as a response to the closure.

#block(breakable: false)[#figure(
  text(size: 8pt, table(
    columns: 5,
    align: (left,) + (center,) * 4,
    table.header(
      repeat: true,
      [Search], [Nearest break], [Days from the date], [Nothing moved (%)], [Breaks as found (%)],
    ),
    ..v22-rows.map(((f, t, label)) => {
      let r = v22-head(f, t)
      (
        [#f, #label% trimming], isolong(r.at(6)), r.at(7).replace("-", "−"),
        fixed(float(r.at(13)) * 100, d: 1), fixed(float(r.at(15)) * 100, d: 1),
      )
    }).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-validation>]

== The Band of Inaction <sec-band>
// The dollar rows of T33 by delay (4 is the threshold before the closure), and half the bid--ask spread of Shanghai crude, 53.71
// basis points of the price (Fanelli et al.), in dollars at the mean Brent price of the pre-war window.
#let cmp-usd(delay) = csv("../thesis/tables/T33_tar_comparison.csv").slice(1).find(r => r.at(0) == "USD" and r.at(1) == delay)
#let half-spread = {
  let mean-price = nums.at("tar_mean_brent")
  53.71 / 10000 * mean-price
}
#assert(("5", "6").all(m => float(cmp-usd(m).at(4)) < half-spread), message: "the thresholds at five and six days are no longer below half the bid-ask spread")
#{
  let weekly = csv("../thesis/tables/T17_tar_prewar.csv").slice(1).filter(r => r.at(0) == "Weekly" and r.at(3) == "true")
  assert(weekly.len() == 4 and weekly.all(r => float(r.at(24)) < -1), message: "a weekly outside slope before the war is no longer below minus one")
}

The threshold model describes a band of inaction: a spread smaller than the threshold is left alone, because closing it
would not pay, and a larger one is pulled back. The model is estimated on the spread before the war and then on the spread after
the closure, to see whether the band widened.

=== The Band Before the Closure

The window before the war supports the idea of a band, but only weakly, and the estimated band
cannot be read as a measured cost of arbitrage.

*Evidence of a band.* Linearity is rejected at the 5 percent level at every one of the #num("tar_daily_delays", digits: 0) delays of the daily headline cell and at every one of the #num("tar_weekly_delays", digits: 0) delays of the weekly one. At the headline delay, which is #in-words("tar_headline_m") observation, the two
regimes also differ in the way a band predicts, with small spreads left to wander and large ones pulled back. Inside the band the test does not reject a unit root (bootstrap
#box[$p = #num("tar_daily_p_t_in", digits: 2)$] daily and $#num("tar_weekly_p_t_in", digits: 2)$ weekly), and outside it the test does
(#box[$p = #num("tar_daily_p_t_out", digits: 3)$] and $#num("tar_weekly_p_t_out", digits: 3)$). How far that reading holds
depends on the delay: the outside slope rejects at #num("tar_daily_t_out_sig", digits: 0) of the
#num("tar_daily_delays", digits: 0) daily delays and #num("tar_weekly_t_out_sig", digits: 0) of the
#num("tar_weekly_delays", digits: 0) weekly ones. All four weekly slopes are below minus one, so the weekly
rejections do not show a gradual return.

*Size of the band.* At the headline delay the estimated threshold is \$#num("tar_daily_lam", digits: 2) a barrel on daily data, which is
#num("tar_daily_lam_pct", digits: 1) percent of the mean Brent price in the
window, and \$#num("tar_weekly_lam", digits: 2) on weekly data. The band of inaction runs from minus to plus that
amount (@fig-band). The 90 percent interval of the daily threshold is \$#num("tar_daily_lo", digits: 2) to
\$#num("tar_daily_hi", digits: 2) with independent draws and \$#num("tar_daily_lo_block", digits: 2) to
\$#num("tar_daily_hi_block", digits: 2) with blocks. The daily interval from independent draws is narrow, but the estimate lies at the edge of the range the trimming allows and the interval from blocks is much wider, so its width is not a measure of precision.

These thresholds are small. #cite(<fattouh2010dynamics>, form: "prose") reports about twelve to fifteen dollars for pairs of light and
heavy crude, although his spreads are between two prices and the one here combines three (@sec-thresholds).
At delays of five and six days the threshold here is only \$#fixed(cmp-usd("5").at(4)) and \$#fixed(cmp-usd("6").at(4)), when half the
bid--ask spread on a barrel of Shanghai crude is about \$#fixed(half-spread) at the mean Brent price (@sec-contract-mechanics). A threshold no larger than the cost of trading itself
cannot mark the point at which arbitrage begins to pay.

*Limits of the estimate.* The threshold is not pinned down by the data. At #num("tar_daily_bound_headline", digits: 0) of the
#num("tar_daily_delays", digits: 0) daily delays and #num("tar_weekly_bound_headline", digits: 0) of the
#num("tar_weekly_delays", digits: 0) weekly ones it sits at the edge of the range that the trimming allows, so that the trimming rule decides it. It also moves with the delay, from \$#num("tar_daily_lam_min", digits: 2)
to \$#num("tar_daily_lam_max", digits: 2) on daily data, and with the treatment of #longdate("wti_negative_settlement"), and the currency, by more than its interval
does (@sec-band-checks). The threshold before the war is therefore better read as a range of dollars than as the single value of the headline cell. The spread itself is ambiguous under the pre-registered unit-root rule in all #num("tar_ambiguous_cells", digits: 0)
cells, because the three unit-root tests reject a unit root and the KPSS test rejects stationarity as well.#{
  let cells = csv("../thesis/tables/T17_tar_prewar.csv", row-type: dictionary)
  assert(cells.all(r => ("adf_p", "pp_p", "dfgls_p", "kpss_p").all(t => float(r.at(t)) < 0.05)), message: "the four unit-root tests no longer all reject on the spread before the war")
}

@fig-band shows the pre-war spread of the daily and weekly headline cells, in dollar prices with #longdate("wti_negative_settlement"), kept. The left
panels draw the band of inaction at every delay, with the headline delay in color, and the right panels plot the estimated threshold
against the delay. A hollow marker is an estimate pinned at the trimming bound, and an arrow marks a value beyond the axis. The dark
bar is the 90 percent interval from independent draws and the gray bar the interval from blocks. A dotted bar is an interval that rests on
too many dropped draws to be reliable.

#block(breakable: false)[#figure(
  image("../thesis/figures/F06_threshold_prewar.svg", width: 95%),
  caption: [],
) <fig-band>]

=== The Band After the Closure

After the closure the estimated threshold is higher at every delay. This does not establish a wider band, because the comparison
fails at the headline delay of one day and because at half of the delays the data do not show that there is a band at all.

The same model is estimated on the daily spread after the closure. The spread is the deviation of Brent from the relation
with Shanghai crude and WTI that is fitted on the days up to the end of the pre-war window and applied from
#longdate("break_date"), onward. The threshold after the closure is then in the same dollars per barrel as the one
before it, so the two can be compared. No weekly threshold is reported after the closure: the window has
#num("tarpost_weekly_nobs", digits: 0) weeks, and in a trial fit the smaller outer regime holds between
#num("tarpost_weekly_outer_min", digits: 0) and #num("tarpost_weekly_outer_max", digits: 0) observations across the
delays, too few for a three-regime model.

@fig-threshold-compare draws the dollar threshold before and after the closure at every delay, with the 90 percent interval from independent draws on the left and from blocks on the right. A dotted interval rests on too
many dropped draws to be reliable. A star marks a delay that meets the criterion for a wider band set out below, and the star is solid where the data after the closure also reject linearity.

#block(breakable: false)[#figure(
  image("../thesis/figures/F11_threshold_comparison.svg", width: 95%),
  caption: [],
) <fig-threshold-compare>]

#let component-row = csv("../thesis/tables/T32_tar_postbreak.csv", row-type: dictionary).find(r =>
  r.arm == "Pre-war relation, centred at zero" and r.frequency == "Daily" and
  r.currency == "USD" and r.headline_cell == "true" and r.headline_m == "true")
#assert(float(component-row.p_wald_lags) < 0.05 and float(component-row.p_wald_level) >= 0.05
  and float(component-row.p_wald_intercept) >= 0.05, message: "Recheck the threshold component tests")
#let post-gap = csv("../thesis/tables/T32_tar_postbreak.csv", row-type: dictionary)
#assert(post-gap.all(r => r.ur_verdict == "I(0)"), message: "the spread after the closure is no longer stationary by the unit-root rule in every arm")
*The headline delay.* At a delay of one day the threshold is \$#num("tarpost_lam", digits: 2) a barrel after the closure,
#num("tarpost_lam_pct", digits: 1) percent of the mean Brent price in that
window, against \$#num("tarpost_lam_pre", digits: 2) before it. It is higher
than the threshold before the war at all #num("tarpost_higher", digits: 0) delays. That reading is weakest at the headline
delay, however, for three reasons. The two outer regimes together hold only #num("tarpost_n_out", digits: 0) of the #num("tarpost_nobs", digits: 0) observations, and #num("tarpost_dropped_pct", digits: 1) percent of the
independent draws of the threshold run away and are dropped, so that the interval is marked as not reliable. The test of linearity does reject
(bootstrap #box[$p = #num("tarpost_p_sup_wald", digits: 3)$]), but the tests of its components trace the difference between the regimes to the response to past changes in the spread
(#box[$p = #fixed(component-row.p_wald_lags, d: 4)$]) and not to the adjustment slope (#box[$p = #fixed(component-row.p_wald_level, d: 2)$]) or the intercepts
(#box[$p = #fixed(component-row.p_wald_intercept, d: 2)$]). The result may also depend on the days on which contracts change.
// The largest one-day change in this spread after the closure (T02 columns: 0 series, 6 roll date).
#let switch-day = "2026-04-01"
#assert(("BZ=F", "SC").all(s => csv("../thesis/tables/T02_roll_dates.csv").slice(1).any(r => r.at(0) == s and r.at(6) == switch-day)), message: "Brent and Shanghai no longer roll together on the day of the largest change in the spread")The largest one-day change in this spread
is its fall on April 1, 2026, when Brent and Shanghai crude both rolled to a new contract (@tab-roll-dates). Part of that fall may come from the change of contract and not from a correction of the spread, and no estimate
without the roll days is reported.

*The other delays.* The proposal required a higher threshold and 90 percent intervals that do not overlap, and a check that the
intervals are reliable was added later. It is not met at the headline delay on either kind of interval, because the interval after the closure is not reliable
and the intervals from blocks overlap. Without the added check it would be met there on independent draws. At the other delays it is met at
#num("tarpost_claim", digits: 0) on independent draws and at #num("tarpost_claim_block", digits: 0) on blocks (the stars in @fig-threshold-compare).

A band can have widened only if there is a band after the closure, so the data after it should also reject linearity. Among the delays that meet the criterion they do so at
#delay-list(band-delays.lin) days on independent draws and at #delay-list(band-delays.lin-block) on blocks. The delay of #band-delays.weak days is the weakest of these. Its lower outer regime holds only #band-delays.weak-n observations, its threshold is pinned at the trimming bound, and its
slope outside the band is below minus one. What is left of the case for a wider band is a response delayed by #delay-list(band-delays.kept) days, or by #delay-list(band-delays.kept-block) days if blocks are used. Whether the spread also returns from outside the band is a separate question, taken up below.

Even there the comparison finds a widening more easily than it should. The threshold before the war moves with the specification by more than its interval does. The spread is also more dispersed after the closure, with a standard deviation of
\$#num("tarpost_spread_sd", digits: 2) against \$#num("tarpost_prewar_spread_sd", digits: 2) before it, and the candidate thresholds are percentiles of its size, so a more dispersed spread gives a higher threshold even if the cost of arbitrage is
unchanged (@sec-bands). The shift in the mean is not what raises it: centering the spread on its new mean leaves the threshold at
\$#num("tarpost_rc_lam", digits: 2).

*Shanghai priced in yuan.* The threshold is again higher at all #num("tarpost_cny_higher", digits: 0) delays, but this is weaker evidence than in dollars. At every delay that meets the criterion the lower outer regime holds
#in-words("tarpost_cny_n_low") observation, too thin a regime to count (@sec-band-checks).

Whether the band widened therefore depends on the delay, on how the intervals are built and on the currency in which Shanghai crude is priced. The thresholds describe how the spread behaved in
each window, more dispersed after the closure, and do not give the cost of arbitrage in dollars, so a higher threshold is not taken as evidence that
the market fragmented.

*Return from outside the band.* The rule for fragmentation also asks whether the spread returns once it is outside the band (@sec-weiner). In dollars the
slope outside the band rejects a unit root after the closure at #num("tarpost_t_out_sig", digits: 0) of the
#num("tarpost_delays", digits: 0) delays, though not at the headline delay (#box[$p = #fixed(nums.at("tarpost_p_t_out"))$]). At one of these delays the slope is below minus one, so a gradual return
is found only at #delay-list(band-delays.revert) days.

Taken as a whole, however, the same spread is classed as stationary after the closure by the rule of @sec-rules, in dollars and in yuan. In dollars all three unit-root tests
reject (ADF #box[$p = #fixed(component-row.adf_p, d: 3)$]) and the KPSS test does not reject stationarity
(#box[$p = #fixed(component-row.kpss_p)$]), though in a window this short it may fail to reject for lack of data (@sec-stationarity). The three rejections carry more weight, because a short sample makes a false unit root harder to reject and not easier.

*What the comparison establishes.* Five findings about the band are easily taken for one another:

+ a higher estimated threshold, found at all #num("tarpost_higher", digits: 0) delays;
+ reliable intervals that also do not overlap, found at #num("tarpost_claim", digits: 0) delays on independent draws and at #num("tarpost_claim_block", digits: 0) on blocks;
+ a rejection of linearity after the closure, found at #band-post.at("USD-claim") of those #num("tarpost_claim", digits: 0) delays and at #band-post.at("USD-claim-block") of those #num("tarpost_claim_block", digits: 0)\;
+ a return of the spread once it is outside the band, gradual only at delays of #delay-list(band-delays.revert) days; and
+ a band that is wider in the economic sense, because arbitrage needs a larger gap before it pays.

The first three do not by themselves establish the fourth or the fifth. Linearity can be rejected because the regimes respond differently to past changes in the spread, as the component tests suggest at the headline delay, without any pull from outside the band. At the delays that remain on blocks, #delay-list(band-delays.kept-block) days, the slope outside the band does not reject a unit root (#box[$p = #fixed(band-delays.kept-block-p.at(0), d: 3)$] and #box[$p = #fixed(band-delays.kept-block-p.at(1), d: 3)$], the second only just). The delay of #band-delays.full days has the first four together, but only on independent draws. The fifth is not established at any delay, because the spread is more dispersed after the closure and no cost of arbitrage is measured. This is a reading of the results and not a further condition: the criterion stays as it was fixed, and its counts do not change.
