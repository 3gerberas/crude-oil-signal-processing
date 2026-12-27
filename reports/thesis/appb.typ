#import "template.typ": num, nums, longdate, cnt, commas, out-of, in-words, daily-tests, band-delays, delay-list

= Supplementary Results <app-robustness>

This appendix gives the estimates and checks that @ch-results summarizes. It starts with the unit-root tests, the weekly replication and the
reconciliation of earlier estimates. The checks on the adjustment test, the break searches and the threshold model follow. The last
sections give the checks on the signal analysis, and list what the checks vary and what they leave fixed.

// A number to `d` decimals with the zeros kept, from a number or from a CSV cell, minus sign included.
#let fixed(v, d: 2) = {
  let r = calc.round(float(v), digits: d)
  let parts = str(calc.abs(r)).split(".")
  let frac = if parts.len() > 1 { parts.at(1) } else { "" }
  (if r < 0 { "−" } else { "" }) + parts.at(0) + "." + frac + "0" * (d - frac.len())
}
// A key of numbers.json to `d` decimals, and a p-value from a CSV cell.
#let fx(key, d: 3) = fixed(nums.at(key), d: d)
#let ur-pval(s) = if float(s) < 0.001 { "<0.001" } else { fixed(s, d: 3) }
// A date kept as an ISO string, as a date and as prose writes it.
#let iso(v) = {
  let p = v.split("-").map(int)
  datetime(year: p.at(0), month: p.at(1), day: p.at(2))
}
#let isolong(v) = iso(v).display("[month repr:long]\u{00a0}[day padding:none], [year]")
#let yes(s) = if s == "true" [Yes] else [No]

// T06, one row per series, sample, form and specification. Columns: 0 series, 1 sample, 2 frequency, 3 form, 4 trend, 5 lag
// criterion, 6 n, 8 ADF p, 12 PP p, 16 DF-GLS p, 20 KPSS p, 24 Zivot-Andrews p, 28 verdict, 29 transform. The table below is of log
// prices on the thesis's own panels and the replication window; the price levels and the training window are reported in the text.
#let ur = csv("tables/T06_unit_roots.csv").slice(1).filter(r => (
  r.at(29) == "log" and r.at(1) != "Replication training"
))
#let ur-base = ur.filter(r => r.at(3) == "level" and r.at(4) == "c" and r.at(5) == "bic")
#let ur-own = ur-base.filter(r => r.at(1) == "Full")
#let ur-own-aic = ur.filter(r => r.at(3) == "level" and r.at(4) == "c" and r.at(5) == "aic" and r.at(1) == "Full")
#let ur-own-trend-aic = ur.filter(r => r.at(3) == "level" and r.at(4) == "ct" and r.at(5) == "aic" and r.at(1) == "Full")
#let ur-i1 = ur-own.filter(r => r.at(28) == "I(1)")
#{
  let i1 = ur-i1.map(r => (r.at(0), r.at(2)))
  assert(i1 == (("Shanghai SC, CNY", "weekly"),) and nums.ur_own_i1 == 1 and nums.ur_own_i0 == 0, message: "the only I(1) verdict on the thesis's own panels is no longer weekly Shanghai crude in yuan")
  assert(ur-own.filter(r => r.at(28) == "ambiguous").all(r => float(r.at(8)) > 0.05 and float(r.at(12)) > 0.05 and float(r.at(16)) < 0.05 and float(r.at(20)) < 0.05), message: "an ambiguous verdict no longer comes from DF-GLS alone")
  assert(ur-own-aic.len() == 8 and ur-own-aic.all(r => r.at(28) == "ambiguous") and nums.ur_changed_under_aic == 1, message: "the Akaike verdicts are no longer all ambiguous")
  assert(nums.ur_own_i1_marginal == 1 and nums.ur_i1_with_trend == nums.ur_own_series and nums.ur_diff_i0 == nums.ur_diff_total, message: "a unit-root count stated in words changed")
}

// T08, one row per specification and null. Columns: 0 transform, 1 window, 2 lagged changes, 5 null, 6 5 percent critical value,
// 7 trace, 9 trace with the Reinsel--Ahn factor, 15 rank, 18 headline flag, 19 published trace, 20 published critical value.
#let tr = csv("tables/T08_johansen.csv").slice(1)
#let tr-head = tr.filter(r => r.at(18) == "true")
#let tr-first = tr.filter(r => r.at(5) == "r = 0")
// The log-price cell at the order the Akaike criterion selects, beyond the three orders run in every cell: rank, with its order.
#let tr-extra(window) = {
  let r = tr-first.find(r => (
    r.at(0) == "Log levels" and r.at(1) == window and int(r.at(2)) > 2
  ))
  r.at(15) + " (" + r.at(2) + ")"
}
#let tr-rank(transform, window, k) = tr-first.find(r => (
  r.at(0) == transform and r.at(1) == window and r.at(2) == str(k)
)).at(15)
// T09, one row per specification and series. Columns: 1 window, 6 series, 7 alpha, 8 its standard error, 11 likelihood-ratio
// statistic, 14 standard error of the weight, 17 headline flag, 18 published alpha, 19 its published standard error.
#let vc = csv("tables/T09_vecm_replication.csv").slice(1)
#let vc-head = vc.filter(r => r.at(17) == "true")
// The replication verdict of the end of the replication section is stated in words: stop the build if the table changes it.
#{
  let usd-sc = vc.filter(r => r.at(0) == "USD levels" and r.at(6) == "Shanghai SC, USD")
  let usd-other = vc.filter(r => r.at(0) == "USD levels" and r.at(6) != "Shanghai SC, USD")
  let log-sc = vc.filter(r => r.at(0) == "Log levels" and r.at(6) == "Shanghai SC, USD")
  assert(usd-sc.len() == 6 and usd-sc.all(r => float(r.at(10)) < 0.05 and float(r.at(7)) > 0.177 and float(r.at(7)) < 0.661), message: "Shanghai no longer adjusts within the published range in every dollar cell")
  assert(usd-other.all(r => float(r.at(10)) >= 0.05), message: "Brent or WTI now adjusts in a dollar cell")
  assert(usd-sc.filter(r => r.at(5) == "1").len() == 4, message: "rank one is no longer found in four of the six dollar cells")
  assert(log-sc.len() == 8 and log-sc.filter(r => r.at(5) == "1").len() == 1, message: "rank one is no longer found in one of the eight logarithm cells")
}
#let vc-se(window, series) = fixed(vc-head.find(r => r.at(1) == window and r.at(6) == series).at(14), d: 3)

// The Zivot--Andrews test with a trend on the training weeks (T06): every combination rejects, on one date.
#let za-trend = csv("tables/T06_unit_roots.csv", row-type: dictionary).filter(r => (
  r.sample == "Replication training" and r.trend == "ct" and r.za_p != ""
))
#let za-date = {
  let d = za-trend.map(r => r.za_break_date).dedup()
  assert(d.len() == 1 and za-trend.all(r => float(r.za_p) < 0.05), message: "the Zivot-Andrews test with a trend no longer rejects on one date everywhere on the training weeks")
  isolong(d.first())
}

== Unit-Root Diagnostics <sec-integration>

Cointegration describes prices that each contain a unit root, so the order of integration of every series is tested first. The result also
bears on the trace test, which finds full rank before the closure (@sec-prewar). Full rank would mean that the three prices are
stationary, and the tests of this section do not support that.

@sec-rules defines the classification, which is applied to the prices and to their first differences. The baseline uses a constant and
the lag order chosen by the Schwarz criterion. The Akaike criterion and a linear trend are tried as alternatives, and the test of Zivot and Andrews allows one
break without changing the classification. The weekly window of the replication is tested as well, because the replicated study assumes
integrated series there. It carries stale prices forward without a limit, as that study did, so its verdicts are kept apart from those for
the thesis's own panels and are left out of the counts below.

@tab-integration gives the tests on log prices: the #box[$p$-value] of each at the baseline specification, and the verdict that they imply together.
ADF, PP, DF-GLS and Zivot--Andrews take a unit root as the null, and KPSS takes stationarity. The replication rows are
those of the weekly window just described.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 10,
    align: (left,) + (center,) * 9,
    table.header(
      repeat: true,
      [Series], [Sample], [Frequency], [$n$], [ADF], [PP], [DF-GLS], [KPSS],
      [Zivot--Andrews], [Verdict],
    ),
    ..ur-base.map(r => (
      r.at(0).replace("Shanghai ", ""), r.at(1).replace(" window", ""), r.at(2),
      r.at(6), ur-pval(r.at(8)), ur-pval(r.at(12)),
      ur-pval(r.at(16)), ur-pval(r.at(20)), ur-pval(r.at(24)), r.at(28),
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-integration>]

*The thesis's own panels.* Of the #num("ur_own_series") combinations of series and frequency, the rule classes one as I(1), Shanghai crude in
yuan on weekly data, and the other #num("ur_own_ambiguous") as ambiguous. None is classed as I(0). In each ambiguous case ADF and PP fail to reject and
KPSS rejects, which is the pattern of a unit root, but DF-GLS rejects at 5 percent, and the rule requires all three tests that share the
unit-root null to agree. The one I(1) verdict is itself close to the margin, because its DF-GLS #box[$p$-value] is #fixed(ur-i1.first().at(16), d: 3).
The first difference is classed as stationary in all #num("ur_diff_total") combinations, on every sample, so no series is treated as integrated of
order two.

*Other specifications.* The verdict depends mainly on the deterministic term. With a linear trend all #num("ur_i1_with_trend") combinations are classed as
I(1) under the Schwarz criterion, and #ur-own-trend-aic.filter(r => r.at(28) == "I(1)").len() of #ur-own-trend-aic.len() under the Akaike criterion. With a constant and the Akaike criterion all #ur-own-aic.len() are ambiguous. The thesis
keeps the constant as its baseline and reports the trend beside it.

*The replication window.* All #num("ur_rep_spec_rows") combinations of series and specification are classed as I(1) there, so the replication treats
the series as integrated. @sec-rank estimates on dollar prices and on two windows, the whole replication window and the training weeks,
which are the part before the final year that the replicated study holds back for testing. On price levels, in dollars and, for Shanghai crude, in yuan,
#out-of("ur_rep_lev_i1", "ur_rep_lev_series") series are I(1) over the whole window and #out-of("ur_train_lev_i1", "ur_train_lev_series") over the training weeks. In logarithms over the training weeks
#num("ur_train_log_i1") of #num("ur_train_log_series") are I(1). The exception is Shanghai crude in yuan, where none of the four tests rejects, KPSS included, so the
data do not choose between the two readings.

*Breaks.* The Zivot--Andrews test does not reject a unit root in any of the #num("ur_za_total") combinations of series, frequency and sample at the baseline. With a trend it
rejects on the training weeks for every series, in prices and in logarithms and with either lag criterion, and places the break on #za-date, each time, so on that window one break in a trend is
an alternative that the data do not rule out.

*Limits.* Shanghai crude enters as unadjusted front-month levels, so the tests treat each contract change as an ordinary
movement. The logarithm does not exist on #longdate("wti_negative_settlement"), when WTI settled below zero, so that observation is
removed and the series joined across the gap. The verdicts describe the full sample. In the short sample after the closure a failure to
reject a unit root would carry little weight, so the tests of the prices are not reported for it, and they do not show whether the order of integration changed
at the closure. The thesis proceeds on the assumption that the prices are I(1). On its own panels the rule supports this in all
#num("ur_i1_with_trend", digits: 0) combinations with a trend and the Schwarz criterion but in only one of #num("ur_own_series", digits: 0) without a trend, and it classes none as I(0).

== Lag Order and Rank in the Replication <sec-rank>

The replication of #cite(<fanelli2026hmm>, form: "prose") starts from a vector autoregression in the levels of weekly Brent, Shanghai crude and WTI prices in
dollars, with a lag order chosen by the Schwarz criterion. A Johansen trace test then counts the cointegrating relations. Both steps are repeated here
on a panel built to reproduce the study's published observation counts. A model with $k$ lagged changes is an autoregression of order $k + 1$ in levels, and both
descriptions are used below.

*Choices left open by the study.* Four points of the published description can be read in more than one way:

- the study's text places the constant in the cointegrating relation, but its tabulated critical values are those of an unrestricted
  constant, which is what is used here;
- it does not say whether the estimates use the whole sample or only the training sample, so both are used, with #num("jo_n_full") and #num("jo_n_train") weeks;
- it describes a second-order autoregression but writes the error-correction form with two lagged changes, so zero, one and two lagged changes are
  all run, together with the orders that the two criteria select; and
- it uses raw dollar prices, which are the headline here, with logarithms as a check.

The headline order of two lagged changes follows the equation that the study prints. It was chosen after a preliminary run on this panel had shown that it came closest to the
published statistics, so the headline is not an independent test of them, and the evidence is the whole of @tab-rank-grid. Neither window was designated primary before the data were seen.

*Lag order.* On the training window the Schwarz and Akaike criteria both select #in-words("jo_sic_k_train") lagged change, a second-order autoregression, as the study
reports. On the full window the Schwarz criterion selects none, though its value for one is almost the same, and the Akaike criterion selects
#in-words("jo_aic_k_full"). #assert(nums.jo_sic_k_full == 0) The estimated autoregressions are not explosive: in no model on these two windows does a characteristic root lie inside the unit circle.

@tab-trace gives the Johansen trace test at the headline specification. The corrected trace applies the small-sample factor of Reinsel and Ahn @reinsel1992vector, known here
through #cite(<johansen2002small>, form: "prose"), who credits it to an earlier paper by the same authors. The published values are those of
#cite(<fanelli2026hmm>, form: "prose") and refer to the study's own window.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 7,
    align: (left,) + (center,) * 6,
    table.header(
      repeat: true,
      [Window], [Null], [Trace], [5% critical value],
      [Corrected trace], [Published trace], [Published critical value],
    ),
    ..tr-head.map(r => (
      r.at(1), eval(r.at(5), mode: "math"), fixed(r.at(7)), fixed(r.at(6)),
      fixed(r.at(9)), fixed(r.at(19)), fixed(r.at(20)),
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-trace>]

On both windows the first null is rejected and the second is not, so the rank is #num("jo_rank_train") on the training window and #num("jo_rank_full") on the full one. The training statistics are
above the published ones by a small margin. On the full window the second statistic, #fx("jo_trace_r1_full", d: 2), falls only just below its critical value of #fx("jo_cv5_r1", d: 2). The small-sample correction lowers
every statistic and leaves the rank unchanged.

@tab-rank-grid gives the rank that the trace test finds at 5 percent in every specification searched, in the two estimation windows.
Logarithms are also tried at the order the Akaike criterion selects, which the table shows in brackets beside the rank.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 4,
    align: (left,) + (center,) * 3,
    table.header(
      repeat: true,
      [Prices], [Lagged differences], [Full window], [Training window],
    ),
    ..for (name, transform) in (("Dollars", "USD levels"), ("Logarithms", "Log levels")) {
      (0, 1, 2).map(k => (
        name, str(k), tr-rank(transform, "Full", k), tr-rank(transform, "Training", k),
      )).flatten()
    },
    ..("Logarithms", [Akaike order], tr-extra("Full"), tr-extra("Training")),
    table.hline(),
  )),
  caption: [],
) <tab-rank-grid>]

With dollar prices #num("jo_levels_rank1") of the #num("jo_levels_specs") combinations give rank one: the training window at every order, and the full window only with two
lagged changes. With logarithms only #in-words("jo_logs_rank1") of the #num("jo_logs_specs") does. The disagreement between a single relation and several, which @sec-baselines reports across
studies, therefore also appears within this one panel when only the treatment of the prices changes.

*Conditions of the replication.* The replication was to be judged by three conditions fixed in advance:

- the trace test finds one relation at 5 percent;
- the coefficient of Shanghai is significant at 5 percent and lies within two published standard errors of the
  published #num("vecm_ffr_alpha_sc", digits: 3), from #num("vecm_gate_alpha_lo", digits: 3) to
  #num("vecm_gate_alpha_hi", digits: 3)\; and
- neither the coefficient of Brent nor that of WTI is significant.

The first condition is met only in some of the specifications of @tab-rank-grid. The trace test is also known to reject too often in samples of this length, and the
small-sample scaling lowers the statistics without supplying critical values for them.

*The panel.* Stale prices are carried forward without a limit, as in the study, so some weekly observations are not trades. The panel also omits the week of
#longdate("wti_negative_settlement"), so that its weekly count equals the published one. The omission was inferred from the counts and is not documented in the study, and it
leaves a two-week step that the autoregression treats as one. These results do not describe the thesis's own panels.

== Adjustment and Spread <sec-adjustment>

With one cointegrating relation imposed, as the replication does, the error-correction model gives the adjustment coefficient $alpha$ of each series and the
vector $beta$ that defines the spread. The windows and the orders are those of the weekly replication. Whether a series adjusts at all is tested
twice: by the #box[$t$-test] of its coefficient, and by the likelihood-ratio (LR) test that the coefficient is zero. The second does not rest on a standard error taken
conditional on the estimated spread. In every dollar cell the two give the same verdict.

@tab-adjustment gives the estimates at the headline specification. The LR statistic is compared with a 5 percent critical value of #num("vecm_lr_cv5", digits: 2). The
published values are those of #cite(<fanelli2026hmm>, form: "prose").

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 7,
    align: (left,) + (center,) * 6,
    table.header(
      repeat: true,
      [Window], [Series], [$alpha$], [Standard error], [LR statistic],
      [Published $alpha$], [Published standard error],
    ),
    ..vc-head.map(r => (
      r.at(1), r.at(6).replace("Shanghai SC, USD", "Shanghai SC"),
      fixed(r.at(7), d: 3), fixed(r.at(8), d: 3), fixed(r.at(11)),
      fixed(r.at(18), d: 3), fixed(r.at(19), d: 3),
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-adjustment>]

*Dollar prices.* In both windows the adjustment of Shanghai crude is significant and those of Brent and WTI are not. The same holds in all #num("vecm_levels_specs") dollar
specifications, zero and one lagged change included, and the coefficient of Shanghai always lies inside the band from #num("vecm_gate_alpha_lo", digits: 3) to
#num("vecm_gate_alpha_hi", digits: 3). The trace test finds one relation in only #num("jo_levels_rank1") of these specifications. In the others, on the full window with fewer than two
lagged changes, it finds two, and one is imposed regardless.

*Logarithms.* Neither Brent nor WTI adjusts significantly in any of the #num("vecm_logs_specs") specifications. The adjustment of Shanghai is significant in #num("vecm_logs_sc_cells") of them: with
no lagged change in both windows, and at the long order that the Akaike criterion selects on the full window. The published pattern is therefore found for dollar prices at every order, and for
logarithms at some orders only.

*Cointegrating vector.* Normalized on Brent, the vector is (1, #num("vecm_beta_sc_train", digits: 3), #num("vecm_beta_wti_train", digits: 3))
on the training window and (1, #num("vecm_beta_sc_full", digits: 3), #num("vecm_beta_wti_full", digits: 3))
on the full window, against the published (1, #num("vecm_ffr_beta_sc", digits: 4), #num("vecm_ffr_beta_wti", digits: 4)).
The standard errors of the weights of Shanghai and WTI are #vc-se("Training", "Shanghai SC, USD") and #vc-se("Training", "WTI") on the training window and
#vc-se("Full", "Shanghai SC, USD") and #vc-se("Full", "WTI") on the full one. The coefficients sum to #num("vecm_sum_beta_train", digits: 3) and
#num("vecm_sum_beta_full", digits: 3), against #num("vecm_ffr_sum_beta", digits: 3) for the published ones, so all three sums are close to zero. The published constant is not compared, because the
constant of the model used here lies outside the relation.

*Verdict.* At the headline specification the replication meets all three conditions of @sec-rank in both windows. In the other dollar specifications the two conditions on adjustment hold as well, but
the condition on rank does not always. The tests are asymptotic, on #num("jo_n_train") to #num("jo_n_full") weekly rows of a panel that carries stale prices forward, so they are less
reliable than their values suggest.

== Reconciling the Adjustment Estimates <sec-reconciliation>

The studies reviewed in @sec-baselines disagree about whether Shanghai adjusts. #cite(<fanelli2026hmm>, form: "prose") report that it does, on weekly data to 2023.
#cite(<di2021shanghai>, form: "prose") report that it does not, on daily data from 2018 to 2019 that they carried forward across markets trading on different
days. Three differences could account for this: the frequency of the data, the length of the sample, and the treatment of the calendar. The same model, dollar
prices with one relation imposed, is therefore estimated for every combination of frequency (daily or weekly), sample (to #longdate("reconcile_end_early"), or to
#longdate("reconcile_end_replication")) and calendar. One such combination is a cell.

None of the three explains the disagreement. In this system of three series Shanghai adjusts at every order in #num("reconcile_cells_sc_all") of the
#num("reconcile_cells") cells, and the exception turns on a single week. A bootstrap supports the result less firmly than the asymptotic test does.

*Three calendars.* The first carries prices forward on padded weekdays without a limit, as the replication does. The second is the thesis's own panel, which leaves out the days on which Shanghai was
closed and carries a Brent or WTI price forward for at most #num("fill_cap") Shanghai trading days. The third is that panel without #longdate("wti_negative_settlement"), when WTI settled below zero.
It was added after the first estimates, because the padded panel omits that day and the thesis's panel keeps it, so with two calendars its effect would have been taken for that of the carry-forward.
Before 2020 the last two are the same rows, so the short sample has two. Each cell is run at zero, one and two lagged changes, and at any further order that the Schwarz or the Akaike
criterion selects.

// T10, one row per cell, order and series. Columns: 0 frequency, 1 sample, 2 calendar, 6 lagged changes, 7 observations, 9 trace
// rank, 10 series, 11 alpha, 12 standard error, 16 likelihood-ratio p-value, 18 standard error of the weight, 21 headline flag. Shown:
// the headline order, and for the short sample not the third calendar, which repeats the second.
#let rc-csv = csv("tables/T10_alpha_reconciliation.csv").slice(1)
#let rc = rc-csv.filter(r => r.at(21) == "true")
#let rc-sc = rc.filter(r => (
  r.at(10) == "Shanghai SC, USD"
  and not (r.at(1) == "Early" and r.at(2) == "Nulls preserved, day dropped")
))
#let rc-row(cell, series) = rc.find(r => (
  r.at(0) == cell.at(0) and r.at(1) == cell.at(1) and r.at(2) == cell.at(2)
  and r.at(10) == series
))
#let rc-p(cell, series) = ur-pval(rc-row(cell, series).at(16))
#let rc-a(cell, series) = {
  let r = rc-row(cell, series)
  fixed(r.at(11), d: 2) + " (" + fixed(r.at(12), d: 2) + ")"
}
// The same cells at each fixed order: the likelihood-ratio p-value for Shanghai and, in brackets, the rank the trace test finds.
#let rc-all = rc-csv.filter(r => r.at(10) == "Shanghai SC, USD" and r.at(6) in ("0", "1", "2"))
#let rc-k(cell, k) = {
  let r = rc-all.find(x => (
    x.at(0) == cell.at(0) and x.at(1) == cell.at(1) and x.at(2) == cell.at(2) and x.at(6) == k
  ))
  ur-pval(r.at(16)) + " (" + r.at(9) + ")"
}
// The cells in which each Atlantic series adjusts at the headline order, and where Brent lies just above the line.
#let rc-in(series, lo, hi) = rc-sc.filter(r => {
  let p = float(rc-row(r, series).at(16))
  p >= lo and p < hi
}).map(r => r.slice(0, 3).join(" "))
#assert(rc-in("WTI", 0, 0.05) == ("Daily Early Forward-filled", "Daily Early Nulls preserved", "Daily Replication Nulls preserved", "Weekly Replication Nulls preserved"))
#assert(rc-in("Brent", 0, 0.05) == ("Daily Early Nulls preserved",))
#assert(rc-in("Brent", 0.05, 0.06) == ("Daily Early Forward-filled", "Daily Replication Nulls preserved"))

@tab-reconciliation gives the coefficients at two lagged changes. Early is the short sample. Forward-filled is the padded calendar, and Nulls preserved is the thesis's panel, with or
without the negative settlement. Each coefficient is shown with its standard error, followed by the #box[$p$-value] of the LR test that it is zero. The rank is what the trace test finds in the cell.

#block(breakable: false)[#figure(
  text(size: 7pt, table(
    columns: (auto, auto, 1fr) + (auto,) * 8,
    inset: (x: 2pt, y: 3pt),
    align: (left,) + (center,) * 10,
    table.header(
      repeat: true,
      [Frequency], [Sample], [Calendar], [Obs.], [Rank],
      [$alpha$, Shanghai], [$p$], [$alpha$, Brent], [$p$], [$alpha$, WTI], [$p$],
    ),
    ..rc-sc.map(r => (
      r.at(0), r.at(1), r.at(2), r.at(7), r.at(9),
      rc-a(r, "Shanghai SC, USD"), ur-pval(r.at(16)),
      rc-a(r, "Brent"), rc-p(r, "Brent"), rc-a(r, "WTI"), rc-p(r, "WTI"),
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-reconciliation>]

@tab-orders gives the #box[$p$-value] of the LR test for Shanghai at each of the three fixed orders, with the rank that the
trace test finds in brackets. The cells are those of @tab-reconciliation.

#block(breakable: false)[#figure(
  text(size: 8pt, table(
    columns: 6,
    align: (left,) + (center,) * 5,
    table.header(
      repeat: true,
      [Frequency], [Sample], [Calendar],
      [No lagged change], [One], [Two],
    ),
    ..rc-sc.map(r => (
      r.at(0), r.at(1), r.at(2), rc-k(r, "0"), rc-k(r, "1"), rc-k(r, "2"),
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-orders>]

*Counts.* Shanghai's adjustment is significant at 5 percent in #num("reconcile_sc_fixed") of the #num("reconcile_fixed_cells") runs at the three fixed orders, and in all
#num("reconcile_early_fixed") runs on the short sample. The runs use the same data and are not independent tests. The trace test supports the single relation in few of them: of the
#num("reconcile_specs") distinct runs it finds rank one in #num("reconcile_rank_1_pairs"), rank two in #num("reconcile_rank_2_pairs") and rank three in
#num("reconcile_rank_3_pairs"). Where it finds rank one at a fixed order, Shanghai adjusts in #out-of("reconcile_rank1_fixed_sc", "reconcile_rank1_fixed").

#let boot = csv("tables/T23_alpha_robustness.csv", row-type: dictionary).filter(r => r.check == "bootstrap")
#let boot-line = boot.filter(r => float(r.boot_p) >= 0.04 and float(r.boot_p) < 0.06)
#assert(boot-line.len() == 1 and boot-line.first().frequency == "Daily" and float(boot-line.first().boot_p) < 0.05)
#{
  // The bootstrap at the block length: the cells below 5 percent are all daily (T23).
  let sig = boot.filter(r => float(r.boot_p) < 0.05)
  assert(sig.len() == nums.at("reconcile_boot_sig") and sig.all(r => r.frequency == "Daily"), message: "a weekly cell is now significant on the block bootstrap")
  // In logarithms and with Shanghai in yuan, the runs in which Shanghai does not adjust are all weekly.
  let other = csv("tables/T23_alpha_robustness.csv", row-type: dictionary).filter(r => r.check in ("logarithms", "yuan") and r.series.starts-with("Shanghai") and float(r.lr_p) >= 0.05)
  assert(other.len() == nums.reconcile_logs_runs - nums.reconcile_logs_sc + nums.reconcile_yuan_runs - nums.reconcile_yuan_sc and other.all(r => r.frequency == "Weekly"), message: "an exception in logarithms or yuan is no longer weekly")
}
*Reliability of the tests.* At the headline order the residuals of #num("reconcile_resid_lb") of the #num("reconcile_resid_series") equations are serially correlated at 5 percent by the Ljung and
Box test, and #num("reconcile_resid_arch") show conditional heteroskedasticity. A bootstrap of the LR test, which does not rely on the chi-squared approximation, draws
#cnt("reconcile_boot_draws") samples from the restricted model in which Shanghai does not adjust. It is read first at the block length fixed in advance (@sec-rules). There the #box[$p$-value] for
Shanghai is below 5 percent in #num("reconcile_boot_sig") of the #num("reconcile_boot_cells") cells, all of them daily, and one of these, at #fixed(boot-line.first().boot_p, d: 3), lies within the simulation error
of that level. With independent resampling of the residuals it is below 5 percent in #num("reconcile_boot_iid_sig") cells.

The two readings differ because a long block inflates the distribution of the statistic. Its median across the cells runs from #num("reconcile_boot_med_block_min", digits: 2) to
#num("reconcile_boot_med_block_max", digits: 1) with blocks, against #num("reconcile_boot_med_iid_min", digits: 2) to #fixed(nums.at("reconcile_boot_med_iid_max")) with independent
resampling, so the block bootstrap is conservative here. Independent resampling is not valid either where the residuals are serially correlated, so neither set of #box[$p$-values] is treated as the correct
one. In samples this short the test has little power, and a #box[$p$-value] above 5 percent does not show that Shanghai does not adjust.

@fig-alpha-forest plots the coefficient of Shanghai crude with its 95 percent interval in each cell, at two lagged changes. Daily and weekly coefficients refer to one day and to one week, so the
two panels have separate scales. The two cells that hold #longdate("wti_negative_settlement"), are marked in reddish purple.

#block(breakable: false)[#figure(
  image("figures/F09_alpha_forest.svg", width: 80%),
  caption: [],
) <fig-alpha-forest>]

*The week of the negative price.* Only one interval in @fig-alpha-forest reaches zero, that of the weekly cell that runs to 2023 and keeps the day. Its coefficient for Shanghai is
#num("reconcile_alpha_sc_wk_kept", digits: 2), with a #box[$p$-value] of #num("reconcile_p_sc_wk_kept", digits: 2), and it is WTI that adjusts there, with a coefficient of
#num("reconcile_alpha_wti_wk_kept", digits: 2) and a standard error of #num("reconcile_se_wti_wk_kept", digits: 2). Without the day the coefficient for Shanghai is
#num("reconcile_alpha_sc_wk_dropped", digits: 2), with a #box[$p$-value] of #num("reconcile_p_sc_wk_dropped", digits: 3), and WTI does not adjust
(#box[$p = #num("reconcile_p_wti_wk_dropped", digits: 2)$]). The weight of WTI in the cointegrating vector moves from #num("reconcile_beta_wti_wk_dropped", digits: 2) to
#num("reconcile_beta_wti_wk_kept", digits: 2) when the day is kept, so one observation re-centers the relation.

No other week has this effect. When each of the #num("reconcile_loo_n") weeks of the cell is left out in turn, the adjustment of Shanghai is significant after only #in-words("reconcile_loo_sig") deletion,
that of this day. Dropping a week leaves a gap that the model reads as one step, so the week was also taken out with dummies, which keep the spacing. The coefficient for Shanghai is then
#num("reconcile_dummy_alpha_sc", digits: 2), with a standard error of #num("reconcile_dummy_se_sc", digits: 2). The sample before the closure contains this day. The thesis's own panels keep it in
the levels models. The headline estimates that span it are reported beside the same estimates without it, and the rolling windows of @sec-rolling mark it.

*Other forms of the model.* In logarithms, on the cells without the day, Shanghai is significant in #num("reconcile_logs_sc") of the #num("reconcile_logs_runs") runs, and the exceptions are weekly.
With Shanghai in yuan and Brent and WTI in dollars it is significant in #num("reconcile_yuan_sc") of #num("reconcile_yuan_runs") runs, and the exceptions are again weekly. At three lagged changes, as in the study of
#cite(<di2021shanghai>, form: "prose"), the weekly cell to 2023 splits in the same way, with a #box[$p$-value] for Shanghai of #num("reconcile_k3_p_sc_kept", digits: 2) with the day and
#num("reconcile_k3_p_sc_dropped", digits: 3) without it.

*Closest match to the opposite study.* The padded daily rows of the short sample number #num("reconcile_di_n"), as in #cite(<di2021shanghai>, form: "prose"), though not necessarily on the same days. On them the
model is estimated with two relations imposed and up to three lagged changes, and an LR test is made at each order of the hypothesis that a series adjusts in neither relation. The largest
#box[$p$-value] for Shanghai is #num("reconcile_di_sc_p_max", digits: 4), so Shanghai adjusts, which is the opposite of what that study reports. For Brent and WTI the two nearly agree. The smallest #box[$p$-value] here is
#num("reconcile_di_others_p_min", digits: 4). The study marks both prices as significant, but the second statistic it gives for each, which fits a test with two relations, also falls just short of the 5 percent value for two degrees of freedom (@sec-baselines).

In the cells of @tab-reconciliation neither Brent nor WTI adjusts significantly in #num("reconcile_others_cells") of the #num("reconcile_cells"). WTI adjusts in the two daily cells on the short sample, as
#cite(<di2021shanghai>, form: "prose") found, and in the two cells to 2023 that hold the day. Brent adjusts in one daily cell on the short sample, and in two other daily cells its #box[$p$-value] lies just above 5 percent.

*Conclusion.* In the three-series dollar system the asymptotic tests detect Shanghai's adjustment across frequencies, samples, calendars and lag orders once the negative WTI settlement is excluded or
controlled for. The block bootstrap detects it in daily cells only, and in no weekly cell, the replication's own included. The other series in the study of #cite(<di2021shanghai>, form: "prose"), such as the OPEC basket and
Dubai, are not tested here, because no complete daily source for them was freely accessible.

== Checks on the Adjustment Test <sec-adjustment-checks>

// T31, dollar rows: 0 frequency, 2 calendar before the closure, 3 prices, 4 lagged changes, 7 to 10 the coefficients with their
// errors, 12 z, 13 p, 14 reject, 23 reject with the vector held, 24 thin, 26 headline.
#let with-se(value, se) = fixed(value, d: 3) + "\u{a0}(" + fixed(se, d: 3) + ")"
#let share-pct(key) = str(calc.round(100 * nums.at(key)))
#let spec = csv("tables/T31_headline_test.csv").slice(1).filter(r => r.at(1) == "USD").sorted(
  key: r => (r.at(0), r.at(3), int(r.at(4)), r.at(2)),
)
#let spec-daily = spec.filter(r => r.at(0) == "Daily")
#let spec-dropped = spec-daily.find(r => r.at(2) == "Nulls preserved, day dropped" and r.at(3) == "USD levels" and r.at(4) == "2")
#let z05 = 1.6448
// T35, one row per check, arm and order, and the headline rows of T31 in the weekly and yuan cells.
#let t35 = csv("tables/T35_review_checks.csv", row-type: dictionary)
#let review-row(check, arm, k: "2") = t35.find(r => r.check == check and r.arm == arm and r.k_ar_diff == k)
#let roll-arms = (
  every: "A every roll day",
  every-dropped: "B every roll day, negative settlement day left out",
  atlantic: "D Brent and WTI rolls only",
  shanghai: "C SC rolls only",
  held: "A, vector held at the headline's",
  gaps: "SC measured gaps removed from its level",
)
#let roll(name) = review-row("roll_days", roll-arms.at(name))
#let t31-head(frequency, currency) = csv("tables/T31_headline_test.csv", row-type: dictionary).find(r => (
  r.headline == "true" and r.pre_calendar == "Nulls preserved" and r.frequency == frequency and r.currency == currency
))
The comparison of @sec-postbreak rests on one daily specification: dollar prices, two lagged changes, a cointegrating vector estimated in each window, and the closure as the split. @tab-postbreak-checks collects the variations that keep the two lagged changes. This section gives
every specification that was run and explains the checks on currency, standard errors, contracts, roll days and pairs of prices.

=== Lag Orders in the Two Periods

@tab-lag-orders shows how the lag orders of the split were chosen. The search tries zero to eight lagged changes and compares all of them on the same rows, which are fewer than the rows of the window because the longest order uses up nine of them. The next column gives the longest order that these rows can carry, by the condition of @sec-vecm-method. The last two give the choices of the SIC and the AIC.

#let t49 = csv("tables/T49_lag_orders.csv", row-type: dictionary)
#{
  let short = t49.filter(r => r.longest_estimable != r.longest_searched)
  assert(short.len() == 4 and short.all(r => r.frequency == "Weekly" and r.window == "Post-break" and r.longest_estimable == "7"), message: "the orders that cannot be estimated changed")
}
#block(breakable: false)[#figure(
  text(size: 8.5pt, table(
    columns: 9, inset: (x: 4pt, y: 3pt),
    align: (left, left, left) + (center,) * 6,
    table.header(
      [Frequency], [Period], [Prices], [#longdate("wti_negative_settlement")], [Rows], [Rows compared], [Longest order], [SIC], [AIC],
    ),
    ..t49.map(r => (
      r.frequency,
      if r.window == "Pre-war" [Before] else [After],
      if r.transform == "Log levels" [Logs (#r.currency)] else [Levels (#r.currency)],
      if r.window != "Pre-war" [–] else if r.calendar == "Nulls preserved" [Kept] else [Dropped],
      commas(r.nobs), commas(r.rows_compared), r.longest_estimable, r.sic, r.aic,
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-lag-orders>]

Only the weekly window after the closure cannot carry eight lagged changes. There #t49.find(r => r.frequency == "Weekly" and r.window == "Post-break").rows_compared rows remain, and one equation with eight lagged changes has 28 coefficients. The seven lagged changes that both criteria then select for the price levels still use 25 coefficients on 30 rows. Statistics from such a model exist, but they carry almost no information. Such specifications are marked as thin in the tables of the program and left out of every count in this thesis.

=== Every Specification

@tab-postbreak-specs gives the test in every specification with zero to two lagged changes, all in dollar prices. The daily rows are those of @fig-alpha-compare. Its columns give the coefficient before and after the closure with its
standard error, the statistic $z$, its one-sided asymptotic #box[$p$-value], whether the test rejects at 5 percent, and whether it does
when the cointegrating vector is held at its pre-closure value. The headline specification at each frequency is in bold.

#block(breakable: false)[#figure(
  text(size: 8pt, table(
    columns: 10, inset: (x: 2pt, y: 3pt),
    align: (left,) + (center,) * 9,
    table.header(
      repeat: true,
      [Frequency], [Prices], [Lags], [#longdate("wti_negative_settlement")],
      [Before: $hat(alpha)$ (se)], [After: $hat(alpha)$ (se)], [$z$], [$p$], [Rejects], [Rejects, \ vector \ held],
    ),
    ..spec.map(r => {
      let cells = (
        r.at(0),
        if r.at(3) == "USD levels" [Levels] else [Logs],
        r.at(4),
        if r.at(2) == "Nulls preserved" [Kept] else [Dropped],
        box(with-se(r.at(7), r.at(8))),
        box(with-se(r.at(9), r.at(10))),
        fixed(r.at(12), d: 2),
        ur-pval(r.at(13)),
        yes(r.at(14)),
        yes(r.at(23)),
      )
      if r.at(26) == "true" { cells.map(c => strong(c)) } else { cells }
    }).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-postbreak-specs>]

#let long = review-row("split_date", "shift +0", k: "7")
#{
  let rejects = spec-daily.filter(r => r.at(14) == "true")
  assert(spec.all(r => r.at(24) == "false"), message: "a thin specification is back in the comparison and the table has to mark it")
  assert(rejects.len() == nums.head_rejected_daily and rejects.all(r => int(r.at(4)) < 2), message: "a daily rejection no longer uses fewer than two lagged changes")
  assert(rejects.filter(r => r.at(4) == "0").len() == 2 and rejects.filter(r => r.at(4) == "0").all(r => r.at(3) == "USD levels") and rejects.filter(r => r.at(4) == "1").len() == 2, message: "the four daily rejections are no longer two without lagged changes and two with one")
  assert(nums.review_resid_rejects_unclean == nums.review_resid_rejects and nums.review_resid_rejects == nums.head_rejected_daily, message: "a rejecting specification now has clean residuals")
  assert(nums.review_resid_clean == 1 and nums.review_resid_clean_rejects == 0, message: "the specification without detected serial correlation changed")
  let clean = t35.filter(r => r.check == "residuals" and float(r.lb_p_pre) > 0.05 and float(r.lb_p_post) > 0.05)
  assert(clean.len() == 1 and clean.first().arm == "Log levels" and clean.first().k_ar_diff == "2")
  assert(spec.all(r => r.at(0) == "Daily" or (r.at(14) == "false" and r.at(23) == "false")), message: "a weekly specification now rejects")
  let held = spec-daily.filter(r => r.at(23) == "true")
  assert(held.len() == daily-tests.held and held.all(r => r.at(2) == "Nulls preserved, day dropped" and int(r.at(4)) < 2))
  assert(long.reject == "true" and float(long.lb_p_pre) > 0.05 and float(long.lb_p_post) > 0.05 and float(long.z_white) < z05, message: "the test at seven lagged changes changed")
  assert(nums.first_specs == 11 and spec-daily.all(r => r.at(4) != "7"))
}
*Rejections and lag order.* Of the #num("head_specs_daily", digits: 0) daily specifications #num("head_rejected_daily", digits: 0) reject: both in dollar levels without a lagged change, and two of the three with one. All of them have fewer lags than the headline, and in all of them the
residuals of Shanghai's equation before the closure are serially correlated. The headline specification leaves serial correlation there as well (Ljung and Box, ten lags,
#box[$p = #num("review_lb_pre_headline", digits: 4)$]). In only one specification, in logarithms with two lagged changes, is none detected in either window, and it does not reject.

*A longer order.* Seven lagged changes were part of the comparison at the first cutoff, because the Akaike criterion selected them then for the window after the closure. With the longer window it
selects five there. @tab-postbreak-specs holds only the orders that are estimated in both windows, which are zero, one and two, so it contains neither five nor seven. At seven, in dollar prices with every day kept, the test does reject (#box[$z = #fixed(long.z)$], #box[$p = #fixed(long.p, d: 3)$]), and no serial correlation is detected in either
window. With the standard errors of White it does not (#box[$z = #fixed(long.z_white)$]). The failure to reject at the headline order is therefore not shared by all longer orders, and better residuals do not settle the test.

#assert(nums.head_planned_p_daily > 0.05 and nums.head_planned_p_dropped_daily < 0.05, message: "the outcome of the planned rule changed")
*The planned rule.* The original plan let the Schwarz criterion choose the order in each window. It selects #in-words("head_planned_k_pre_daily") lagged changes before the closure and #in-words("head_planned_k_post_daily") after it, a pair that
@tab-postbreak-specs does not contain, because each of its rows uses one order for both windows. The test then does not reject (#box[$z = #fx("head_planned_z_daily", d: 2)$], #box[$p = #fx("head_planned_p_daily")$]). Without
#longdate("wti_negative_settlement"), the criterion selects #in-words("head_planned_k_pre_dropped_daily") before the closure, and the test rejects by a small margin (#box[$z = #fx("head_planned_z_dropped_daily", d: 2)$],
#box[$p = #fx("head_planned_p_dropped_daily")$]). Under the planned rule the result therefore turns on one day.

*Relation held fixed, and weekly data.* With the vector held at its pre-closure value, #daily-tests.held of the daily specifications reject. Both drop #longdate("wti_negative_settlement"), and use fewer than two lagged changes.
None of the #num("head_specs_weekly", digits: 0) weekly specifications rejects in either form. The weekly sample after the closure has only #num("split_n_post_weekly", digits: 0) rows, and the standard error of the headline weekly
coefficient after it is #fx("head_se_post_weekly", d: 2).

=== Currency, Standard Errors, Contract and Split Date

*Shanghai priced in yuan.* The coefficients are now in yuan per dollar of spread, so their size cannot be compared with those in dollars. Before the
closure $hat(alpha)_"SC"$ is #fx("head_alpha_pre_cny_daily") with a standard error of #fx("head_se_pre_cny_daily"), not distinguishable from zero, whereas in dollars it is significantly positive. After
the closure it is #fx("head_alpha_post_cny_daily") (#fx("head_se_post_cny_daily")). None of the #num("head_specs_cny_daily", digits: 0) daily or
#num("head_specs_cny_weekly", digits: 0) weekly specifications rejects, and neither does the planned lag rule, with #longdate("wti_negative_settlement"), kept or dropped. The half-lives,
#fx("head_half_life_pre_cny_daily", d: 1) days before the closure and #fx("head_half_life_post_cny_daily", d: 1) after it, are close to those in dollars.
#assert(nums.head_rejected_cny_daily == 0 and nums.head_rejected_cny_weekly == 0 and nums.head_planned_p_cny_daily > 0.05 and nums.head_planned_p_dropped_cny_daily > 0.05 and nums.head_alpha_pre_cny_daily < 1.645 * nums.head_se_pre_cny_daily, message: "a test in yuan now rejects")
#assert(calc.abs(nums.head_half_life_pre_cny_daily - nums.head_half_life_pre_daily) < 1 and calc.abs(nums.head_half_life_post_cny_daily - nums.head_half_life_post_daily) < 1)

#let other-cells = ("weekly", "cny_daily", "cny_weekly")
#let boot-p = other-cells.map(c => nums.at("head_boot_p_" + c))
#assert(other-cells.all(c => ("", "iid_").all(d => nums.at("head_boot_diff_lo_" + d + c) < 0 and nums.at("head_boot_diff_hi_" + d + c) > 0 and nums.at("head_boot_p_" + d + c) > 0.05 and nums.at("head_alpha_post_boot_p_" + d + c) > 0.05)), message: "a bootstrap check outside the daily dollar cell now rejects")
*Bootstrap checks of the other cells.* The headline specification was also bootstrapped on weekly data and with Shanghai priced in yuan
(@sec-split). None of these checks rejects. The #box[$p$-values] of the one-sided test from blocks run from #fixed(calc.min(..boot-p)) to #fixed(calc.max(..boot-p)), and every 90 percent
interval for the difference includes zero.

*Standard errors.* The formula of White allows the variance of the shock to move with the regressors, but it does not allow for serial correlation. It gives a larger error after the closure (#fx("review_se_post_white") against
#fx("head_se_post_daily")) and lowers the headline statistic to #fx("review_z_white_headline", d: 2). It also reduces the number of daily dollar specifications that reject from #num("review_resid_rejects", digits: 0) to #num("review_resid_rejects_white", digits: 0) of
#num("review_resid_specs", digits: 0).

#let main-arms = t35.filter(r => r.check == "main_contract" and r.arm == "main contract SC0")
#assert(main-arms.filter(r => r.reject == "true").map(r => r.k_ar_diff) == ("0", "7") and main-arms.len() == nums.review_main_orders, message: "the orders at which the main contract rejects changed")
*Main contract.* Taking Shanghai from its most active contract instead of the nearest gives #box[$z = #fx("review_main_z", d: 2)$] at the headline order. The test does not reject at one lagged change either, but it does
with none and with seven.

// T35: the comparison at split dates other than the closure, at one, two and seven lagged changes.
#let split-moved = t35.filter(r => r.check == "split_date" and r.arm != "shift +0")
#assert(split-moved.map(r => r.k_ar_diff).dedup().sorted() == ("1", "2", "7") and split-moved.filter(r => r.k_ar_diff == "2").all(r => r.reject == "false"), message: "the orders of the moved splits changed")
*Split date.* The two samples were also divided earlier and later than the closure, by
#num("review_split_shift_min", digits: 0) to #num("review_split_shift_max", digits: 0) trading days (a negative number is earlier). The
test never rejects at the headline order ($z$ from #fx("review_split_z_min", d: 2) to #fx("review_split_z_max", d: 2)). At one, two
and seven lagged changes and the #calc.quo(split-moved.len(), 3) other dates, #split-moved.filter(r => r.reject == "true").len() of the #split-moved.len() cells reject.

=== Contract Rolls

The series are unadjusted front-month levels, so each steps on the day a contract rolls. A dummy on a roll day takes that day out of the estimation of the cointegrating vector and out of the regression. The window
before the closure then carries #num("review_roll_a_dummies_pre") dummies and the one after it #num("review_roll_a_dummies_post").

#{
  assert(nums.review_roll_a_z > z05 and nums.review_roll_d_z > z05 and nums.review_roll_b_z > z05 and nums.review_roll_c_z < z05 and nums.review_roll_held_z < z05 and nums.review_roll_gaps_z < z05, message: "the roll checks that reject changed")
  assert(float(roll("every").z_white) > z05 and float(roll("atlantic").z_white) > z05 and float(roll("every-dropped").z_white) < z05, message: "the roll checks with the errors of White changed")
  assert(float(roll("every").se_post) < 0.65 * nums.head_se_post_daily and float(roll("every").se_pre) < 0.65 * nums.head_se_pre_daily, message: "the dummies no longer cut the standard errors by more than a third")
  assert(float(roll("every").lb_p_pre) > 0.05 and float(roll("every").lb_p_post) > 0.05)
  assert(nums.review_roll_none_beta_post < 0 and nums.review_roll_a_beta_post > 0)
}
*Dummies on the roll days.* With a dummy on every roll day of the three markets the test rejects (#box[$z = #fx("review_roll_a_z", d: 2)$]). It also rejects with dummies on the roll days of Brent and WTI alone
(#fx("review_roll_d_z", d: 2)), and with every roll day marked and #longdate("wti_negative_settlement"), left out (#fx("review_roll_b_z", d: 2)). With dummies on Shanghai's roll days alone it does not
(#fx("review_roll_c_z", d: 2)). At the first cutoff none of the six checks on roll days rejected. With the standard errors of White the first two still reject, narrowly, and the third does not.

*Source of the rejections.* The dummies hardly move the coefficient before the closure (#fx("review_roll_none_alpha_pre") without them, #fx("review_roll_a_alpha_pre") with them all). The estimate after it falls from
#fx("review_roll_none_alpha_post") to #fx("review_roll_a_alpha_post"), and its standard error from #fx("head_se_post_daily") to #fixed(roll("every").se_post, d: 3), so the difference is measured more precisely. The residuals then show no serial correlation in either window.
The dummies also change the relation itself. Shanghai's weight in the vector goes from #fx("review_roll_none_beta_pre", d: 2) to #fx("review_roll_a_beta_pre", d: 2) before the closure and from
#fx("review_roll_none_beta_post", d: 2) to #fx("review_roll_a_beta_post", d: 2) after it, where the sign is the opposite of the one expected. When each window keeps its headline vector, the same dummies give
#box[$z = #fx("review_roll_held_z", d: 2)$]. The rejections therefore depend on a relation re-estimated on a short window.

*Dummies on other days.* The same number of dummies was also placed on other days, drawn at random #num("review_placebo_draws", digits: 0) times. The median statistic is then
#fixed(review-row("roll_days", "placebo, dummies on random non-roll days (medians)").z), close to that of the headline, so removing as many ordinary days does not usually produce the rejection. The median adjustment
before the closure is #fx("review_placebo_alpha_pre"), with a 90 percent range of the draws from #fx("review_placebo_alpha_pre_p05") to #fx("review_placebo_alpha_pre_p95"). The low end comes from the
#num("review_placebo_spike_draws", digits: 0) draws that put a dummy on #longdate("wti_negative_settlement").
#assert(calc.abs(float(review-row("roll_days", "placebo, dummies on random non-roll days (medians)").z) - nums.head_z_daily) < 0.1)

*The starting point.* The adjustment before the closure depends on which roll days are marked. It is #fx("review_roll_c_alpha_pre") with dummies on Shanghai's alone, and without the negative day the dummies on every roll day lower it from
#fixed(spec-dropped.at(7), d: 3) to #fx("review_roll_b_alpha_pre"). The roll days of the three markets make up #share-pct("review_share_rows_any") percent of the rows and contribute
#share-pct("review_share_num_any") percent of the sum in the numerator of the coefficient, and Shanghai's alone contribute #share-pct("review_share_num_sc") percent from #share-pct("review_share_rows_sc") percent of the
rows. A cruder check takes the measured gaps out of Shanghai's level, which is then no longer a price. The adjustment before the closure is then not positive (#fx("review_roll_gaps_alpha_pre")), so there is none to lose.

With a dummy on every roll day the adjustment before the closure stays positive, so contract changes do not seem to explain all of it, although the cruder check does not support this. Its size, and the verdict of the test at the final cutoff, do depend on how the
roll days are treated.

=== Pairs of Prices

The strong form of the law of one price says that two prices move one for one, so that their plain difference is stationary. It is tested on each pair, with Shanghai in dollars, as a restriction that gives the third
price no weight.

#let t16 = csv("tables/T16_lop_beta_restriction.csv", row-type: dictionary)
#let t16-usd(pair, window) = t16.filter(r => r.currency == "USD" and r.pair == pair and r.window == window)
// After the closure on daily dollar prices with at least one lagged change: the restriction that leaves Shanghai out.
#let post-daily = t16.filter(r => r.currency == "USD" and r.frequency == "Daily" and r.window == "Post-break" and int(r.k_ar_diff) >= 1)
#let only-atlantic = post-daily.filter(r => r.pair == "Brent and WTI")
#{
  assert(only-atlantic.all(r => r.reject == "false") and post-daily.filter(r => r.pair != "Brent and WTI").all(r => r.reject == "true"), message: "after the closure a relation without Shanghai is now rejected, or a pair with Shanghai is not")
  assert(("daily", "weekly").all(f => nums.at("lop_p_brent_shanghai_pre_" + f) < 0.001 and nums.at("lop_p_shanghai_wti_pre_" + f) < 0.001) and nums.lop_p_brent_shanghai_post_daily < 0.05 and nums.lop_p_shanghai_wti_post_daily < 0.05 and nums.lop_p_brent_shanghai_post_weekly > 0.05 and nums.lop_p_shanghai_wti_post_weekly < 0.05, message: "the verdicts on the pairs with Shanghai changed")
  assert(nums.lop_p_brent_wti_pre_daily < 0.05 and nums.lop_p_brent_wti_post_daily > 0.05 and nums.lop_p_brent_wti_pre_weekly > 0.05 and nums.lop_p_brent_wti_post_weekly < 0.05 and nums.lop_p_brent_wti_pre_cny_daily > 0.05, message: "the verdicts on Brent and WTI changed")
  assert(nums.lop_rejected_shanghai_wti_post == nums.lop_specs_post)
}
*Headline specification.* The pairs with Shanghai are rejected before the closure at both frequencies. After it they are rejected on daily data, at
#box[$p = #fx("lop_p_brent_shanghai_post_daily")$] with Brent and #fx("lop_p_shanghai_wti_post_daily") with
WTI. On weekly data the pair with WTI is rejected only just (#box[$p = #fx("lop_p_shanghai_wti_post_weekly")$]) and the pair with Brent is not (#box[$p = #fx("lop_p_brent_shanghai_post_weekly", d: 2)$]).

For Brent and WTI the two frequencies disagree. Daily data reject the pair before the closure (#box[$p = #num("lop_p_brent_wti_pre_daily", digits: 4)$]) and not after it
(#box[$p = #fx("lop_p_brent_wti_post_daily", d: 2)$]), and weekly data do the reverse (#box[$p = #fx("lop_p_brent_wti_pre_weekly", d: 2)$] before and #box[$p = #fx("lop_p_brent_wti_post_weekly")$] after). The daily rejection before the
closure also depends on the currency, because with Shanghai in yuan the pair is not rejected there (#box[$p = #fx("lop_p_brent_wti_pre_cny_daily", d: 2)$]). In all #only-atlantic.len() daily dollar specifications after the closure with at least one
lagged change, a relation between Brent and WTI alone is not rejected, at one order only narrowly (#box[$p = #fixed(calc.min(..only-atlantic.map(r => float(r.p))), d: 3)$]).

// Dollar levels and logarithms before the closure: how often Brent and Shanghai are rejected with the day of the negative price and without it.
#let brent-sc(transform, kept) = t16-usd("Brent and Shanghai", "Pre-war").filter(r => r.transform == transform and r.has_negative_day == kept)
#let brent-sc-logs = brent-sc("Log levels", "false")
#{
  assert(brent-sc("USD levels", "true").all(r => r.reject == "true") and brent-sc("USD levels", "false").all(r => r.reject == "false"), message: "the verdict on Brent and Shanghai in dollar levels no longer turns on the day of the negative price")
  let all-pre = brent-sc("USD levels", "true") + brent-sc("USD levels", "false") + brent-sc-logs
  assert(all-pre.len() == nums.lop_specs_pre and all-pre.filter(r => r.reject == "true").len() == nums.lop_rejected_brent_shanghai_pre, message: "the counts in levels and in logarithms no longer add up to all the specifications before the closure")
}
*Every specification.* Across both frequencies, in dollars, Brent and WTI are rejected in #num("lop_rejected_brent_wti_pre", digits: 0) of #num("lop_specs_pre", digits: 0) specifications before the closure and
#num("lop_rejected_brent_wti_post", digits: 0) of #num("lop_specs_post", digits: 0) after it. The shorter sample alone would produce fewer rejections, and with Shanghai in yuan the share hardly changes
(#num("lop_rejected_brent_wti_pre_cny", digits: 0) of #num("lop_specs_pre_cny", digits: 0) and #num("lop_rejected_brent_wti_post_cny", digits: 0) of #num("lop_specs_post_cny", digits: 0)), so the change is not read as
a return to the law of one price. #assert(calc.abs(nums.lop_rejected_brent_wti_pre_cny / nums.lop_specs_pre_cny - nums.lop_rejected_brent_wti_post_cny / nums.lop_specs_post_cny) < 0.03)

The pairs with Shanghai are rejected more often after the closure, although the sample is shorter: Brent and Shanghai in
#num("lop_rejected_brent_shanghai_pre", digits: 0) of #num("lop_specs_pre", digits: 0) before it and #num("lop_rejected_brent_shanghai_post", digits: 0) of #num("lop_specs_post", digits: 0) after it, and Shanghai and WTI in
#num("lop_rejected_shanghai_wti_pre", digits: 0) of #num("lop_specs_pre", digits: 0) and all #num("lop_rejected_shanghai_wti_post", digits: 0). This does not show that
Shanghai separated from the other two. A rejection is to be expected when the estimated relation puts most of its weight on the price that the restriction leaves out (@sec-restrictions), and in the headline model the relation
after the closure is mostly between Brent and WTI. The earlier count for Brent and Shanghai is also fragile. In dollar levels the pair is rejected in all
#brent-sc("USD levels", "true").len() specifications that keep #longdate("wti_negative_settlement"), and in none of the #brent-sc("USD levels", "false").len() that drop it.

== Checks on the Break Searches <sec-break-checks>

// A distance in days from the closure, in words.
#let from-closure(d) = if d < 0 { str(-d) + " days before" } else if d == 0 { "on" } else { str(d) + " days after" }
#let whole(s) = str(calc.round(float(s) * 100))
#let headline-cell(r) = r.calendar == "Nulls preserved" and r.currency == "USD"

=== Calibration of the Break Search <sec-break-calibration>

#let cal = csv("tables/T27_closure_calibration.csv").slice(1)
// T27, one row per scenario. Columns: 0 frequency, 3 scenario, 9 share with a break near the closure in the chosen partition, 12 share of
// intervals holding the date, 14 breaks the criterion chose on average, 15 share with one in the best two-break partition.
#let cal-at(freq, scenario, col) = float(cal.find(r => r.at(0) == freq and r.at(3) == scenario).at(col))
#let cal-share(freq, scenario, col: 9) = fixed(cal-at(freq, scenario, col) * 100, d: 1)
#let cal-whole(freq, scenario, col: 9) = str(calc.round(cal-at(freq, scenario, col) * 100))
A break near the closure is evidence only to the extent that the search rarely puts one there by chance, and that rate can be simulated. The simulated series
have the regimes of the pre-closure spread and autoregressive noise fitted to it. The mean after the closure is either left at the last regime's or set to the level the data show.
@tab-break-calibration gives the share of #cnt("cl_reps") such series, in percent, in which the 5 percent search places a break within #num("cl_window_days") days of the closure, for the partition the criterion chose and
for the best partition with two breaks.

#block(breakable: false)[#figure(
  text(size: 8pt, table(
    columns: 5,
    align: (left,) + (center,) * 4,
    table.header(
      repeat: true,
      [Scenario], [Chosen, \ daily], [Chosen, \ weekly], [Two breaks, \ daily], [Two breaks, \ weekly],
    ),
    ..(
      ("No shift", "no shift"),
      ("No shift, louder noise (ratio to the pre-closure residuals)", "no shift, noisier"),
      ("No shift, louder noise (ratio to the whole pre-closure spread)", "no shift, noisier (total)"),
      ("Shift as observed", "shift"),
      ("Shift, louder noise (ratio to the pre-closure residuals)", "shift, noisier"),
      ("Shift, louder noise (ratio to the whole pre-closure spread)", "shift, noisier (total)"),
    ).map(((label, s)) => (
      label, cal-share("Daily", s), cal-share("Weekly", s),
      cal-share("Daily", s, col: 15), cal-share("Weekly", s, col: 15),
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-break-calibration>]

#let weekly-false = calc.round(nums.cl_near_null_weekly * nums.cl_reps)
#assert(cal-at("Daily", "shift, noisier", 12) < 0.85 and cal-at("Weekly", "shift, noisier", 12) > 0.87 and cal-at("Daily", "no shift", 14) > 4.9, message: "the coverage of the break intervals with louder noise, or the number of daily breaks, changed")
*False alarms.* If the noise did not change, a break near the closure in the chosen partition is #num("cl_lr_daily", digits: 0) times as likely with a shift in the mean as without one in the daily series, and
#num("cl_lr_weekly", digits: 0) times in the weekly. The weekly figure is imprecise, because it rests on only #weekly-false false alarms in #cnt("cl_reps") series. With the noise raised by its ratio to the pre-closure residuals, the figures fall to
#num("cl_lr_noisy_daily", digits: 1) and #num("cl_lr_noisy_weekly", digits: 1). Such a break is then not enough on its own to reject
an unchanged mean, and whether the mean moved is judged by the shift test, which needs no search. On daily series the criterion almost always selects all five breaks (#fixed(cal-at("Daily", "no shift", 14), d: 1) on average without a shift, against
#fixed(cal-at("Weekly", "no shift", 14), d: 1) on weekly ones), which makes its daily partition the weaker statistic. On daily series the best partition with two breaks separates the cases better.

*Interval of the break date.* Where the mean moved and the chosen partition has a break within #num("cl_window_days") days of the closure, the 90 percent interval of that break holds the true date in
#cal-whole("Daily", "shift", col: 12) percent of the daily and #cal-whole("Weekly", "shift", col: 12) percent of the weekly series. With the noise raised by its ratio to the pre-closure residuals the shares are
#cal-whole("Daily", "shift, noisier", col: 12) and #cal-whole("Weekly", "shift, noisier", col: 12) percent, so the daily interval is then too narrow. The noise is Gaussian, so
volatility clustering is not reproduced and the false-alarm rates are, if anything, too low.

=== Assumptions Behind the Break Tests <sec-break-premises>

*Stationary spread.* The searches require the spread to be stationary about its means (@sec-breaks). In all #num("cc_eg_cells") cells the pre-closure
spread is stationary by the test of Phillips and Ouliaris, which takes no lag. By the test of Engle and Granger it is stationary in #num("cc_eg_reject") of them when the Schwarz criterion chooses the lag, and in only
#num("cc_eg_reject_aic") when the Akaike criterion does, which picks much longer lags. The unit-root rule calls the same spread ambiguous, because the KPSS test rejects stationarity as well (@sec-band-checks). Neither residual test allows a break, and in this window the
mean of the spread moves several times, which makes a rejection harder to obtain. The rejections therefore support the premise but do not prove it. #assert(nums.cc_po_reject == nums.cc_eg_cells)

// T29, one row per cell and arm; T02 holds the measured gaps of the Shanghai rolls.
#let t29 = csv("tables/T29_closure_roll_adjusted.csv", row-type: dictionary)
#let t29-head(freq, arm) = t29.find(r => headline-cell(r) and r.frequency == freq and r.arm == arm)
#let sc-gaps = csv("tables/T02_roll_dates.csv", row-type: dictionary).filter(r => r.series == "SC" and r.roll_date > nums.break_date).map(r => float(r.roll_gap_pct))
#{
  assert(sc-gaps.len() == nums.cc_rolls_after and sc-gaps.filter(x => x > 0).len() == 7 and sc-gaps.filter(x => x < 0).len() == 2, message: "the signs of the Shanghai roll gaps after the closure changed")
  assert(calc.abs(nums.cc_adj_shift_daily - nums.cc_unadj_shift_daily) < 0.05 and nums.cc_adj_shift_all_daily > nums.cc_unadj_shift_all_daily and nums.cc_adj_shift_weekly > nums.cc_unadj_shift_weekly and nums.cc_adj_shift_all_weekly > nums.cc_unadj_shift_all_weekly, message: "taking out the Shanghai roll gaps no longer raises the shift")
  assert(calc.abs(nums.cc_adj_shift_all_daily - nums.cc_adj_shift_daily) < calc.abs(nums.cc_unadj_shift_all_daily - nums.cc_unadj_shift_daily) and calc.abs(nums.cc_adj_shift_all_weekly - nums.cc_adj_shift_weekly) < calc.abs(nums.cc_unadj_shift_all_weekly - nums.cc_unadj_shift_weekly))
  assert(nums.cc_adj_bp_near_daily == 0 and nums.cc_adj_bp_near_weekly == 2 and nums.cc_unadj_bp_near_daily == nums.cl_cells_daily and nums.cc_unadj_bp_near_weekly == nums.cl_cells_weekly, message: "the cells with a break near the closure changed")
  assert(t29-head("Weekly", "SC roll-adjusted").bp_date == nums.break_date)
}
*Rolls of the Shanghai contract.* The Shanghai contract rolled on the closure date with a gap of #num("cc_gap_closure_pct", digits: 1) percent between the two contracts. Of the
#num("cc_rolls_after") rolls after it, seven raised the level and two lowered it, and together they compound to #num("cc_gap_after_pct", digits: 1)
percent. The unadjusted Shanghai level is therefore inflated after the closure, and the spread lowered. With the gaps of all Shanghai rolls taken out, before and after the closure, and the relation fitted again, the daily shift against all pre-closure
rows is \$#fx("cc_adj_shift_all_daily", d: 2) instead of \$#fx("cc_unadj_shift_all_daily", d: 2), and against the last 250 rows
\$#fx("cc_adj_shift_daily", d: 2) instead of \$#fx("cc_unadj_shift_daily", d: 2). The weekly shift rises from
\$#fx("cc_unadj_shift_all_weekly", d: 2) to \$#fx("cc_adj_shift_all_weekly", d: 2) against all pre-closure rows, and from
\$#fx("cc_unadj_shift_weekly", d: 2) to \$#fx("cc_adj_shift_weekly", d: 2) against the last 50 weeks. The gaps therefore do not produce the rise in the mean, and without them its size depends less on the baseline.

The date of the break is another matter. In the 5 percent search on the unadjusted series, every cell has a break within #num("bc_near_days") days of the closure. Without the gaps none of the #num("cl_cells_daily") daily
cells and #num("cc_adj_bp_near_weekly") of the #num("cl_cells_weekly") weekly cells have one. In the daily headline cell the nearest break moves from #isolong(t29-head("Daily", "unadjusted").bp_date), to
#isolong(t29-head("Daily", "SC roll-adjusted").bp_date), #from-closure(int(t29-head("Daily", "SC roll-adjusted").bp_days)) the closure, and in the weekly one from #isolong(t29-head("Weekly", "unadjusted").bp_date), to the date of the closure. The daily search
thus places a break near the closure only when the roll gaps are left in.

The gap at a roll of Brent or WTI cannot be told from the market's move on the day. Those series are left unadjusted for this reason, and an artifact in either is not excluded.

=== Break Dates and Number of Breaks <sec-break-details>

// T12, one row per break, and the last break of a cell at one trimming.
#let t12 = csv("tables/T12_bai_perron.csv", row-type: dictionary)
#let last-break(freq, trim) = t12.filter(r => headline-cell(r) and r.frequency == freq and r.trim == trim).sorted(key: r => r.break_date).last()
#let days-from-closure(d) = (iso(d) - iso(nums.break_date)).days()
#{
  let cells = t12.map(r => (r.frequency, r.calendar, r.currency)).dedup()
  let lasts(trim) = cells.map(c => t12.filter(r => (r.frequency, r.calendar, r.currency) == c and r.trim == trim).map(r => r.break_date).sorted().last()).map(days-from-closure)
  assert(cells.len() == 8 and lasts("0.05").all(d => d >= nums.bc_bp_after_min and d <= nums.bc_bp_after_max) and nums.bc_bp_after_n == 8, message: "the last breaks at 5 percent trimming moved")
  assert(lasts("0.1").all(d => -d >= nums.bc_bp_before_min and -d <= nums.bc_bp_before_max) and nums.bc_bp_before_n == 8, message: "the last breaks at 10 percent trimming moved")
  assert(lasts("0.15").all(d => d < -nums.bc_near_days))
  assert(nums.bp_min_len_daily_t10 > nums.gh_post_rows_daily and nums.bp_min_len_weekly_t10 > nums.gh_post_rows_weekly and nums.bp_min_len_daily_t05 < nums.gh_post_rows_daily, message: "the trimming no longer keeps the closure out of the wider searches")
  let reach = (("Daily", "0.15"), ("Daily", "0.1"), ("Weekly", "0.15"), ("Weekly", "0.1")).filter(c => last-break(..c).ci_contains_closure == "true")
  assert(reach == (("Weekly", "0.1"),) and last-break("Weekly", "0.1").at_range_edge == "true", message: "the searches whose last interval reaches the closure changed")
  let t02 = csv("tables/T02_roll_dates.csv", row-type: dictionary)
  let first = nums.bp_head_daily_t05_dates.split(",").first()
  assert(("BZ=F", "SC").all(s => t02.any(r => r.series == s and r.roll_date == first)), message: "the first daily break is no longer a roll date of Brent and Shanghai")
  assert(nums.bp_head_weekly_t05_dates.split(",").at(1) == nums.wti_negative_settlement, message: "the second weekly break is no longer the day of the negative price")
  assert(nums.bp_head_daily_t05_supf_rejects == 5 and nums.bp_ar_supf_rejects_daily_t05 == 5 and nums.bp_head_weekly_t05_supf_rejects == 4 and nums.bp_ar_supf_rejects_weekly_t05 == 4 and nums.bp_head_weekly_t15_supf_rejects == 4 and nums.bp_ar_supf_rejects_weekly_t15 == 4 and nums.bp_head_daily_t15_supf_rejects == 5 and nums.bp_ar_supf_rejects_daily_t15 == 5, message: "the sup-F counts changed")
}
#let late-breaks = {
  let cells = t12.map(r => (r.frequency, r.calendar, r.currency)).dedup()
  cells.map(c => t12.filter(r => (r.frequency, r.calendar, r.currency) == c and r.trim == "0.15").map(r => r.break_date).sorted().last()).sorted()
}
#let gh-sum(part) = ("c", "ct", "cs").map(m => nums.at("gh_" + m + "_" + part)).sum()
#assert(gh-sum("reject_zt") == nums.gh_specs_reject_zt and gh-sum("reject_adf") == nums.gh_specs_reject_adf and gh-sum("specs") >= nums.gh_specs_reject_zt, message: "the counts of the Gregory-Hansen test do not add up")
*Result of the Gregory--Hansen test.* The test rejects the absence of a long-run relation in #num("gh_specs_reject_zt") of #gh-sum("specs") specifications with the $Z_t$ statistic and in #num("gh_specs_reject_adf") with the ADF statistic. This supports a relation among the three prices. It does not show that the relation shifted, because the test also rejects when the relation is stable.

*Dates of the Gregory--Hansen search.* The range of dates tried ends on #longdate("gh_range_last_daily"), for daily data and on #longdate("gh_range_last_weekly"),
for weekly, because the search needs enough rows after each date. None of the #num("bc_gh_rows") dates that it picks in its headline cells can therefore lie within #num("bc_near_days") days of an event of 2026.

*Dates of the Bai--Perron search.* The same limit applies to the wider trimmings. At 15 and 10 percent every regime must hold at least #num("bp_min_len_daily_t15") and #num("bp_min_len_daily_t10") daily rows, more than the
#num("gh_post_rows_daily") after the closure, so a break on the closure date itself can be found only at 5 percent. There the last break of all #num("bp_cells_t05") cells falls #num("bc_bp_after_min") to #num("bc_bp_after_max") days after it. At 10 percent
it falls #num("bc_bp_before_min") to #num("bc_bp_before_max") days before the closure, and at 15 percent it lies between #isolong(late-breaks.first()), and #isolong(late-breaks.last()). At these two wider trimmings only the weekly headline search at 10 percent gives a last break whose interval reaches the closure,
and that break is pressed against the edge of the range.

*Number of breaks.* The Schwarz criterion selects five breaks, the largest number allowed, in #num("bp_bic_at_cap") of the #num("bp_cells") cells, so its count is censored there. The sup-F test rejects a constant mean against all five
alternatives in the daily headline cell and against four of the five in the weekly one, with the critical values for white noise and with those for the persistence of the spread. At 5 percent trimming the first break of the daily headline cell,
on #isolong(nums.bp_head_daily_t05_dates.split(",").first()), is a roll date of both the Brent and the Shanghai contracts, and the second break of the weekly one,
on #isolong(nums.bp_head_weekly_t05_dates.split(",").at(1)), is the day of the negative WTI price.

=== The 2022 Validation <sec-validation>

// T13, one row per cell and, for the Gregory--Hansen search, per frequency and statistic.
#let t13 = csv("tables/T13_validation_dates.csv", row-type: dictionary)
#let v22-head(freq, trim) = t13.find(r => r.method == "Bai-Perron" and headline-cell(r) and r.frequency == freq and r.trim == trim)
#{
  assert(("0.15", "0.1").all(t => v22-head("Daily", t).near == "true" and v22-head("Daily", t).holds == "true") and nums.v22_bp_daily_t15_date == nums.v22_bp_daily_t10_date and v22-head("Daily", "0.05").near == "false" and ("0.15", "0.1", "0.05").all(t => v22-head("Weekly", t).near == "false"), message: "the headline cells that date the invasion changed")
  assert(nums.v22_gh_daily_adf_days > nums.bc_near_days and nums.v22_gh_daily_zt_days > nums.bc_near_days and nums.v22_gh_weekly_adf_days > nums.bc_near_days and nums.v22_gh_weekly_zt_days > nums.bc_near_days)
  assert(t13.filter(r => r.method == "Bai-Perron" and r.frequency == "Daily" and r.currency == "CNY").all(r => r.near == "true"))
}

The search is checked on the invasion of Ukraine on #longdate("v22_event_date"), a date known in advance. The question is whether the full-sample searches of @sec-break-dates date the invasion, and whether they do so more
often than chance would.

@tab-validation gives the break of the Bai--Perron search nearest to that date in the headline cell. Its last two columns come from #commas(v22-head("Daily", "0.15").reps) simulated series
and give the share of them, in percent, in which the search places a break within #num("bc_near_days") days of the date: first when nothing moved there, and then
when the series carry the breaks the search found, including one near the date if there is one. The simulated shares have a standard error of at most #num("v22_null_se_max_pct", digits: 1) points in the first column and
#num("v22_found_se_max_pct", digits: 1) in the second.

#block(breakable: false)[#figure(
  text(size: 8pt, table(
    columns: 5,
    align: (left,) + (center,) * 4,
    table.header(
      repeat: true,
      [Search], [Nearest break], [Days from \ the date], [Nothing \ moved (%)], [Breaks as \ found (%)],
    ),
    ..("Daily", "Weekly").map(f => (("0.15", "15"), ("0.1", "10"), ("0.05", "5")).map(((t, label)) => {
      let r = v22-head(f, t)
      (
        box[#f, #label% trimming], isolong(r.nearest_date), r.distance_days.replace("-", "−"),
        fixed(float(r.null_share) * 100, d: 1), fixed(float(r.found_share) * 100, d: 1),
      )
    })).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-validation>]

*Bai--Perron search.* In the daily headline cell the search places a break on #longdate("v22_bp_daily_t15_date"), #num("v22_bp_daily_t15_days") days after the invasion, at 15 and at 10 percent trimming, and the 90
percent interval of both holds the date. A break that close is not rare when nothing moved, and the hit is only about #num("v22_lr_daily_t15", digits: 0) times as likely if a break is there, which is
moderate evidence. At 5 percent trimming, the one that places a break just after the closure of 2026, the nearest break is #num("v22_bp_daily_t05_days") days from the date, and the weekly
headline cell has none within #num("bc_near_days") days at any trimming. Of all #num("v22_bp_cells") cells of frequency, calendar, currency and trimming, #num("v22_bp_near_cells") have a break within #num("bc_near_days")
days, among them every daily cell in yuan, but the cells share one sample and do not count as separate confirmations.

*Gregory--Hansen search.* No specification dates a break within #num("bc_near_days") days of the invasion. Among the #num("v22_gh_specs") specifications of each frequency, the date nearest to the invasion falls #num("v22_gh_daily_adf_days") days after it with the ADF statistic and
#num("v22_gh_daily_zt_days") days with the $Z_t$ statistic on daily data, and #num("v22_gh_weekly_adf_days") and #num("v22_gh_weekly_zt_days") days on weekly data. This is weak evidence against the search, because its dates pile up on a few days.
Only #num("v22_gh_daily_zt_covered_pct", digits: 0) to #num("v22_gh_daily_adf_covered_pct", digits: 0) percent of the dates tried on daily data, and
#num("v22_gh_weekly_zt_covered_pct", digits: 0) to #num("v22_gh_weekly_adf_covered_pct", digits: 0) percent on weekly data, have one of them within #num("bc_near_days") days.

The Bai--Perron search can therefore date the invasion, but not reliably, and it fails in the headline cell at the trimming that places a break just after the closure of 2026. The dates
found at that trimming are not to be read as a response to the closure.

=== Replication of the 2022 Baseline <sec-liao-replication>

// T30, one row per published figure and specification. Columns: 0 table, 1 quantity, 2 series, 4 ours, 5 published, 6 decimals printed,
// 7 reproduced, 8 whether the row belongs to the search over lags.
#let v22-rep = csv("tables/T30_validation_replication.csv").slice(1).filter(r => (
  r.at(8) == "false" and (
    (r.at(0) == "Table 3" and r.at(1) == "trace")
    or (r.at(0) == "Table 4" and not (r.at(1) == "beta" and r.at(2) == "Brent"))
  )
))
#cite(<liao2026smooth>, form: "prose") estimate the long-run relation of Brent, the dollar price of the euro and
gold before the invasion and test whether it changed afterward (@sec-breaks-lit). They take the date as given and do not estimate it, so their results cannot say whether a search finds the event. Their baseline is repeated here as a check on the data and
the tests. It uses Brent spot, the dollar price of the euro and a gold index from FRED, on the days all three are quoted, and this gives their sample exactly: 1,514 rows through the day of the invasion and 939 after it.

*What is reproduced.* At a lag of #num("v22_lags") in the ADF, PP and KPSS tests, #num("v22_rep_t2_ok") of the #num("v22_rep_t2_total") statistics of their unit-root table are reproduced to the
decimals they print. That lag was found by searching for the one that reproduces their level statistics, so the match checks the data and the tests but not the choice of lag. With a constant and
#num("v22_johansen_lags") lagged changes their three trace statistics are reproduced as well. Their critical values are larger than the ones used here, because they are those for series without a linear trend.

*What is not reproduced.* None of the #num("v22_rep_t4_total") free coefficients matches at the lag that reproduces the trace
statistics, and no lag from 0 to #num("v22_baseline_lag_max") reproduces them together, for a reason these results cannot identify. The replication therefore says nothing about the adjustment
estimates of this thesis.

@tab-validation-replication compares the trace statistics and the rank-one estimates for the pre-invasion sample. A figure
counts as reproduced when it rounds to the published one. The cointegrating vector is normalized on Brent, so its first element is 1
by construction and is left out.

#block(breakable: false)[#figure(
  text(size: 8pt, table(
    columns: 5,
    align: (left,) + (center,) * 4,
    table.header(
      repeat: true,
      [Quantity], [Series], [Reproduced here], [Published], [Reproduced],
    ),
    ..v22-rep.map(r => (
      if r.at(1) in ("alpha", "beta") { eval(r.at(1), mode: "math") } else [#upper(r.at(1).slice(0, 1))#r.at(1).slice(1)],
      if r.at(2).starts-with("r ") { eval(r.at(2).replace("r <= 0", "r = 0"), mode: "math") } else { r.at(2) },
      fixed(r.at(4), d: int(r.at(6))),
      fixed(r.at(5), d: int(r.at(6))),
      yes(r.at(7)),
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-validation-replication>]

== Checks on the Threshold Model <sec-band-checks>

The threshold model allows for a band of inaction, in which a spread smaller than the threshold $theta$ would be left alone and a larger one pulled back (@sec-threshold). The estimated threshold shows only where the behavior of the spread changes. Whether it changes in that way is tested separately. The model is estimated on the spread
before the closure and then on the spread after it.

=== The Threshold Before the Closure

// T17, one row per cell and delay, and the daily headline cell.
#let t17 = csv("tables/T17_tar_prewar.csv", row-type: dictionary)
#let t17-daily = t17.filter(r => headline-cell(r) and r.frequency == "Daily")
#let lam-at(m) = float(t17-daily.find(r => r.m == m).lam)
// Half the bid--ask spread of Shanghai crude, 53.71 basis points of the price (Fanelli et al.), at the mean Brent price before the closure.
#let half-spread = 53.71 / 10000 * nums.tar_mean_brent
#{
  assert(("5", "6").all(m => lam-at(m) < half-spread), message: "the thresholds at five and six days are no longer below half the bid-ask spread")
  assert(nums.tar_daily_p_sup_wald_max < 0.05 and nums.tar_weekly_p_sup_wald_max < 0.05 and nums.tar_daily_p_t_in > 0.05 and nums.tar_weekly_p_t_in > 0.05 and nums.tar_daily_p_t_out < 0.05 and nums.tar_weekly_p_t_out < 0.05, message: "a verdict of the threshold model before the closure changed")
  let weekly = t17.filter(r => headline-cell(r) and r.frequency == "Weekly")
  assert(weekly.len() == 4 and weekly.all(r => float(r.rho_out) < -1), message: "a weekly outside slope before the war is no longer below minus one")
  assert(t17.all(r => ("adf_p", "pp_p", "dfgls_p", "kpss_p").all(t => float(r.at(t)) < 0.05)), message: "the four unit-root tests no longer all reject on the spread before the war")
}
*Evidence of a band.* Linearity is rejected at 5 percent at all #num("tar_daily_delays", digits: 0) delays of the daily headline cell and all #num("tar_weekly_delays", digits: 0) of the weekly one. At the headline delay
of one observation the two regimes also differ in the way a band predicts. Inside the band the test does not reject a unit root (bootstrap #box[$p = #fx("tar_daily_p_t_in", d: 2)$] daily and $#fx("tar_weekly_p_t_in", d: 2)$ weekly), and
outside it the test does (#box[$p = #fx("tar_daily_p_t_out")$] and $#fx("tar_weekly_p_t_out")$). This reading depends on the delay, because the outside slope rejects at only #num("tar_daily_t_out_sig", digits: 0) of the
daily delays and #num("tar_weekly_t_out_sig", digits: 0) of the weekly ones. All four weekly slopes are below minus one, so the weekly rejections do not show a gradual return.

*Size of the band.* At the headline delay the threshold is \$#fx("tar_daily_lam", d: 2) a barrel on daily data, which is #num("tar_daily_lam_pct", digits: 1) percent of the mean Brent price in the
window, and \$#fx("tar_weekly_lam", d: 2) on weekly data. The daily 90 percent interval is \$#fx("tar_daily_lo", d: 2) to \$#fx("tar_daily_hi", d: 2) with independent draws and \$#fx("tar_daily_lo_block", d: 2) to
\$#fx("tar_daily_hi_block", d: 2) with blocks. The thresholds are small. #cite(<fattouh2010dynamics>, form: "prose") reports about twelve to fifteen dollars for pairs of light and
heavy crude, although his spreads are between two prices and the one here combines three (@sec-thresholds). At delays of five and six days the threshold is only \$#fixed(lam-at("5")) and \$#fixed(lam-at("6")), when half the
bid--ask spread of Shanghai crude, 53.71 basis points in the estimate of #cite(<fanelli2026hmm>, form: "prose"), is about \$#fixed(half-spread) at the mean Brent price. A threshold no larger than the cost of trading
cannot mark the point at which arbitrage begins to pay.

*Limits of the estimate.* The data do not pin the threshold down. At #num("tar_daily_bound_headline", digits: 0) of the #num("tar_daily_delays", digits: 0) daily delays and #num("tar_weekly_bound_headline", digits: 0) of the
#num("tar_weekly_delays", digits: 0) weekly ones it sits at the trimming bound, the daily headline delay included, so the trimming rule decides it. It also moves with the delay, from \$#fx("tar_daily_lam_min", d: 2)
to \$#fx("tar_daily_lam_max", d: 2) on daily data. At one weekly delay the fitted model is unstable: #num("tar_weekly_dropped_max_pct", digits: 0) percent of the independent draws and
#num("tar_weekly_dropped_block_max_pct", digits: 0) percent of the blocked draws run away and are dropped. At a delay of six days the fitted model magnifies even the rounding error of the computer, so the second decimal of that interval can differ on another machine. The spread itself is ambiguous under the unit-root rule in all #num("tar_ambiguous_cells", digits: 0)
cells, because the three unit-root tests reject a unit root and the KPSS test rejects stationarity as well. #assert(t17-daily.find(r => r.headline_m == "true").at_bound == "true")

@fig-band shows the spread before the closure in the daily and weekly headline cells. The left panels draw the band at every delay, with the headline delay in color, and the right panels plot the threshold
against the delay. A hollow marker is an estimate pinned at the bound that the trimming sets, and an arrow marks a value beyond the axis. The dark
bar is the 90 percent interval from independent draws and the gray bar the interval from blocks. A dotted bar rests on too many dropped draws to be reliable.

#block(breakable: false)[#figure(
  image("figures/F06_threshold_prewar.svg", width: 78%),
  caption: [],
) <fig-band>]

// T17 at the headline delay, by currency and treatment of the day of the negative price.
#let band-cell(currency, kept) = t17.find(r => (
  r.frequency == "Daily" and r.currency == currency and r.headline_m == "true" and (r.calendar == "Nulls preserved") == kept
))
#let span(r, lo, hi) = fixed(r.at(lo)) + " to " + fixed(r.at(hi))
#{
  let head = band-cell("USD", true)
  let outside(r) = float(r.lam_lo) > float(head.lam_hi) or float(r.lam_hi) < float(head.lam_lo)
  assert(outside(band-cell("USD", false)) and outside(band-cell("CNY", true)) and not outside(band-cell("CNY", false)), message: "the cells whose interval lies outside the headline one changed")
  assert(nums.tar_daily_usd_trimmed_p_t_in < 0.05 and nums.tar_daily_cny_p_t_in > 0.05 and nums.tar_daily_cny_trimmed_p_t_in > 0.05)
}
*The four daily cells.* @tab-band-cells gives the threshold at the headline delay with Shanghai crude priced in dollars or yuan, and with #longdate("wti_negative_settlement"), kept or dropped. The threshold is in dollars per barrel of Brent whatever the currency of Shanghai crude,
and the first row is the headline cell.

#block(breakable: false)[#figure(
  text(size: 8pt, table(
    columns: 5,
    align: (left,) + (center,) * 4,
    table.header(
      repeat: true,
      [Shanghai priced in], [#longdate("wti_negative_settlement")], [Threshold (\$/bbl)],
      [Interval, independent draws], [Interval, blocks],
    ),
    ..(("USD", true), ("USD", false), ("CNY", true), ("CNY", false)).map(c => {
      let r = band-cell(..c)
      (
        if c.at(0) == "USD" [Dollars] else [Yuan],
        if c.at(1) [Kept] else [Dropped],
        fixed(r.lam), span(r, "lam_lo", "lam_hi"), span(r, "lam_lo_block", "lam_hi_block"),
      )
    }).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-band-cells>]

With independent draws, the intervals of the dollar cell that drops the day and of the yuan cell that keeps it lie wholly outside the headline interval. An interval therefore measures the uncertainty within one specification and
not how far the threshold moves with the treatment of that day and with the currency. The reading of a random walk inside the band does not survive dropping the day in dollars, where the slope inside the band rejects a unit root
(#box[$p = #fx("tar_daily_usd_trimmed_p_t_in")$]).

=== The Comparison by Delay and Currency

// T33, one row per currency and delay, and the headline arm of T32 after the closure.
#let cmp = csv("tables/T33_tar_comparison.csv", row-type: dictionary)
#let t32 = csv("tables/T32_tar_postbreak.csv", row-type: dictionary).filter(r => r.arm == "Pre-war relation, centred at zero")
#let t32-at(currency, m) = t32.find(r => r.currency == currency and r.m == m)
#let lin-p(r) = float(t32-at(r.currency, r.m).p_sup_wald)
#let usd = band-delays("USD")
#let cny = band-delays("CNY")
#let head-post = t32-at("USD", "1")
#{
  assert(nums.tarpost_higher == nums.tarpost_delays and nums.tarpost_cny_higher == nums.tarpost_cny_delays, message: "the threshold is no longer higher at every delay")
  assert(usd.met.len() == nums.tarpost_claim and usd.met-block.len() == nums.tarpost_claim_block and "1" in usd.met and "1" in usd.met-block, message: "the criterion is no longer met at the headline delay")
  assert(usd.lin-met == usd.lin and usd.lin-met-block == usd.lin, message: "a delay that rejects linearity no longer meets the criterion")
  assert(usd.revert.len() == nums.tarpost_t_out_sig and usd.all == ("8",), message: "the delays that meet every condition changed")
  assert(nums.tarpost_p_t_out > 0.05 and nums.tarpost_p_t_in > 0.05 and float(head-post.p_wald_lags) < 0.05 and float(head-post.p_wald_level) > 0.05 and float(head-post.p_wald_intercept) > 0.05, message: "the headline delay after the closure changed")
  assert(cmp.filter(r => r.currency == "USD" and r.reliable == "false").map(r => r.m) == ("2",) and nums.tarpost_unreliable_delays == 1)
  let sd-ratio = nums.tarpost_spread_sd / nums.tarpost_prewar_spread_sd
  assert(calc.abs(sd-ratio - nums.tarpost_ratio) < 0.25, message: "the threshold no longer rose about as much as the standard deviation of the spread")
  assert(nums.first_band_delays == 5 and nums.first_band_main_delay == 0)
}
The spread after the closure is the deviation of Brent from the relation fitted before it and applied from #longdate("break_date"), onward, so the two thresholds are in the same dollars per barrel. The criterion for a wider band is a higher
threshold with 90 percent intervals that do not overlap, at a delay where both estimates are reliable.

*Dollars.* At a delay of one day the threshold is \$#fx("tarpost_lam_pre", d: 2) before the closure and \$#fx("tarpost_lam", d: 2) after it, a ratio of #fx("tarpost_ratio", d: 2), and it is higher at all
#num("tarpost_higher", digits: 0) delays. The criterion is met at the headline delay on both sets of draws. Over all delays it is met at #num("tarpost_claim", digits: 0) on independent draws and at #num("tarpost_claim_block", digits: 0) on
blocks. The result is recent: at the first cutoff blocks gave #num("first_band_delays", digits: 0) delays, and the headline delay was not among them.

Four facts limit what the higher threshold shows.

- Linearity after the closure is rejected at delays #delay-list(usd.lin) only. At the others the data do not show that there is a band at all.
- The return from outside the band is not established. At the headline delay the slope outside does not reject a unit root (#box[$p = #fx("tarpost_p_t_out", d: 2)$]), and neither does the one inside
  (#box[$p = #fx("tarpost_p_t_in", d: 2)$]). The outside slope rejects at delays #delay-list(usd.revert), and only delay #usd.all.first() meets every condition, with #t32-at("USD", usd.all.first()).n_low observations in its lower outer regime.
- The outer regimes are thin. At the headline delay they hold #num("tarpost_n_low", digits: 0) observations below the band and #num("tarpost_n_high", digits: 0) above it, out of #num("tarpost_nobs", digits: 0). A difference between the regimes
  is detected there in the short-run lags (#box[$p = #fixed(head-post.p_wald_lags, d: 3)$]) but not in the pull toward the band (#box[$p = #fixed(head-post.p_wald_level)$]).
- The spread also became noisier. Its standard deviation rose from \$#fx("tarpost_prewar_spread_sd", d: 2) to \$#fx("tarpost_spread_sd", d: 2), by nearly as large a factor as the threshold, so a wider band is hard to tell from a more volatile spread.

The shift in the mean does not produce the higher threshold, because centering the spread on its own mean after the closure gives \$#fx("tarpost_rc_lam", d: 2). No weekly threshold is reported after the closure: the window has #num("tarpost_weekly_nobs", digits: 0) weeks, and in a trial fit
the smaller outer regime holds #num("tarpost_weekly_outer_min", digits: 0) to #num("tarpost_weekly_outer_max", digits: 0) observations.

#{
  let low(m) = int(t32-at("CNY", m).n_low)
  assert(cny.met-block.len() == nums.tarpost_cny_claim_block and cny.met-block.all(m => low(m) == 0) and "1" in cny.met-block and nums.tarpost_cny_n_low == 0, message: "a yuan delay that meets the criterion on blocks now has observations below the band")
  assert(cny.met.len() == nums.tarpost_cny_claim and cny.lin == cny.met-block and cny.revert == ("8",) and nums.tarpost_cny_t_out_sig == 1, message: "the yuan delays changed")
}
*Yuan.* With Shanghai priced in yuan the threshold at a delay of one day goes from \$#fx("tarpost_cny_lam_pre", d: 2) to \$#fx("tarpost_cny_lam", d: 2), a ratio of #fx("tarpost_cny_ratio", d: 2), and it is again higher at every delay. The criterion is met at
#num("tarpost_cny_claim", digits: 0) delays on independent draws but at only #num("tarpost_cny_claim_block", digits: 0) on blocks, #delay-list(cny.met-block), which are also the only ones at which linearity is rejected. At each of these the
lower outer regime is empty, so the estimate describes one side of the band only and is not counted as evidence of a widening.#assert(("1", "2").all(m => { let r = cmp.find(r => r.currency == "CNY" and r.m == m); r.at_bound_post == "true" and float(r.lam_post) > float(r.hi_post) }), message: "the yuan thresholds at delays of one and two days no longer sit at the bound") The thresholds after the closure at delays of one and two days also sit at the trimming bound, just above their own intervals from independent draws.

#let dash(r, lo, hi) = box(fixed(r.at(lo)) + "–" + fixed(r.at(hi)))
@tab-band-compare sets the daily thresholds side by side, in dollars per barrel of Brent. Each has a 90 percent interval from independent draws and one from blocks.
A row is reliable if no interval loses more than #num("tar_unreliable_pct", digits: 0) percent of its draws. The column on linearity says whether the test after the closure rejects it at 5 percent, and the last two whether
the criterion is met on each set of draws.

#block(breakable: false)[#figure(
  text(size: 8pt, table(
    columns: 12,
    inset: (x: 2.2pt, y: 3pt),
    align: (left,) + (center,) * 11,
    table.header(
      table.cell(rowspan: 2)[SC unit], table.cell(rowspan: 2)[Delay],
      table.cell(colspan: 3)[Before the closure (\$/bbl)], table.cell(colspan: 3)[After the closure (\$/bbl)],
      table.cell(rowspan: 2)[Reli- \ able], table.cell(rowspan: 2)[Linearity \ rejected], table.cell(colspan: 2)[Criterion met],
      ..([Value], [Indep.], [Blocks], [Value], [Indep.], [Blocks], [Indep.], [Blocks]).map(strong),
    ),
    ..cmp.map(r => (
      if r.currency == "USD" [Dollars] else [Yuan],
      r.m,
      fixed(r.lam_pre), dash(r, "lo_pre", "hi_pre"), dash(r, "lo_pre_block", "hi_pre_block"),
      fixed(r.lam_post), dash(r, "lo_post", "hi_post"), dash(r, "lo_post_block", "hi_post_block"),
      yes(r.reliable),
      if lin-p(r) < 0.05 [Yes] else [No],
      yes(r.claim),
      yes(r.claim_block),
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-band-compare>]

#include "appb_signals.typ"

#block(breakable: false)[
== Scope of the Sensitivity Checks <sec-sweeps>

@tab-sweeps lists what was varied, where the results are reported and what stayed fixed. The choices that were changed or added after the first results were known are listed in @sec-posthoc.

#block(breakable: false)[#figure(
  text(size: 8pt, table(
    columns: (auto, 1fr, 4.6cm), align: left,
    table.header([Dimension], [Comparison], [Reported in]),
    [Cutoff], [Moved from #longdate("original_cutoff"), to #longdate("sample_end"), after the first results were known. The main results are given at both dates.], [@tab-cutoffs, @sec-posthoc],
    [Sample start], [Fixed. Rolling and replication windows give shorter comparisons.], [@sec-rolling, @sec-reconciliation],
    [Break date], [Alternative split dates, two searches and validation on the invasion of Ukraine.], [@sec-adjustment-checks, @sec-break-details, @sec-validation],
    [Lag order], [Every order searched is reported, with the planned rule and two lagged changes side by side.], [@tab-lag-orders, @sec-rank, @sec-adjustment-checks],
    [Forward-fill cap], [Fixed at #num("fill_cap") Shanghai trading days. The replication panel has no cap.], [@sec-panel, @sec-reconciliation],
    [Currency], [Shanghai prices in dollars and yuan.], [@sec-integration, @sec-adjustment-checks, @sec-band-checks],
    [Frequency], [Daily and weekly panels.], [@sec-reconciliation, @sec-adjustment-checks, @sec-break-details],
    [Calendar], [Padded weekdays against the Shanghai calendar in the reconciliation. The main comparison uses the second, with and without the negative WTI settlement.], [@sec-reconciliation, @sec-adjustment-checks],
    [Contract rolls], [Dummies on roll days and removal of the measured gaps in the price models. Roll days dropped or kept in the hedge.], [@sec-adjustment-checks, @sec-break-premises, @ch-risk],
    [Observation times], [Blocks, samples, currency and volume in the lag analysis. Volume, news and the rule for counting a setting in the simulations.], [@sec-signal-checks],
    [Hits of the loss limits], [Tests that assume independent hits, and a bootstrap of the share of hits that keeps clusters.], [@sec-var],
    table.hline(),
  )),
  caption: [],
) <tab-sweeps>]
]
