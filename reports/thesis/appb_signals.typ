#import "template.typ": num, cnt, nums, commas, in-words, longdate

// Appendix B, checks on the lag analysis and on the settlement-window model.
#let fixed(v, d: 3) = {
  let r = calc.round(float(v), digits: d)
  let parts = str(calc.abs(r)).split(".")
  let frac = if parts.len() > 1 { parts.at(1) } else { "" }
  (if r < 0 { "−" } else { "" }) + parts.at(0) + if d > 0 { "." + frac + "0" * (d - frac.len()) }
}
#let fx(key, d: 3) = fixed(nums.at(key), d: d)
#let rows(file) = csv("tables/" + file + ".csv", row-type: dictionary)
#let period-name(p) = if p == "Pre-war" [Before] else [After]
#let sample-name(m) = if m == "Base" [Base] else [No carried prices]

== Checks on the Signal Analysis <sec-signal-checks>

This section gives the results behind the statements of @sec-verification to @sec-windows: the contrast with other samples and block lengths, the effect of single days, and the settings of the two simulations.

=== Sample and Block Length

#let t38 = rows("T38_matched_contrast")
#let t39 = rows("T39_contrast_change")
#assert(t38.all(r => float(r.low) > 0) and t39.all(r => float(r.low) < 0 and float(r.high) > 0), message: "a version of the contrast gives another answer")
@tab-contrast-change gives the contrast $D$, the correlation at lag one less the one at lag zero, in both periods and its change. The first sample drops rolls only. The second also drops every row with a carried Atlantic price. The interval is computed with blocks of 10, 20 and 30 sessions. The estimate does not depend on the block length.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 6,
    align: (left, left) + (center,) * 4,
    table.header([Channel], [Sample], [Block], [Before (90% interval)], [After (90% interval)], [Change (90% interval)]),
    ..t39.sorted(key: r => (r.channel, r.mask, int(r.block))).map(r => {
      let of(p) = t38.find(x => x.channel == r.channel and x.mask == r.mask and x.block == r.block and x.period == p)
      let cell(v, x) = [#fixed(v) \ (#fixed(x.low) to #fixed(x.high))]
      (r.channel, sample-name(r.mask), r.block, cell(of("Pre-war").delta, of("Pre-war")), cell(of("Post-break").delta, of("Post-break")), cell(r.change, r))
    }).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-contrast-change>]

All versions give the same answer. The contrast is positive in both periods, and the interval of the change includes zero.

=== Currency and Trading Volume

#let t50 = rows("T50_contrast_checks")
#assert(t50.all(r => r.peak_pre == "1" and r.peak_post == "1" and float(r.low_pre) > 0 and float(r.low_post) > 0 and float(r.change_low) < 0 and float(r.change_high) > 0), message: "a check on currency or volume gives another answer")
@tab-contrast-checks repeats the contrast with three changes, one at a time. The first takes the Shanghai return in yuan. The second keeps a pair only if the nearest Shanghai contract was traded on the days that form the return. The third requires at least #cnt("sc_thin_volume_lots") lots on these days, the limit already used to describe thin trading in @sec-front-month. The pairs are the matched dates of each period. These checks were added on December 27, 2026, after the results were known.

#block(breakable: false)[#figure(
  text(size: 8.5pt, table(
    columns: (auto, auto, 1.1cm, 1.1cm, 1fr, 1fr, 1.15fr),
    align: (left, left) + (center,) * 5,
    table.header([Channel], [Version], [Pairs before], [Pairs after], [Before (90% interval)], [After (90% interval)], [Change (90% interval)]),
    ..t50.map(r => {
      let cell(v, low, high) = [#fixed(v) \ (#fixed(low) to #fixed(high))]
      (r.channel, r.check, commas(r.n_pre), commas(r.n_post), cell(r.delta_pre, r.low_pre, r.high_pre), cell(r.delta_post, r.low_post, r.high_post), cell(r.change, r.change_low, r.change_high))
    }).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-contrast-checks>]

The largest correlation is at one session in every row and period, and every interval of the change includes zero. The size of the change is not stable. Without the thin sessions the contrast before the closure rises to #fx("chk_brent_liquid_delta_pre") for Brent and to #fx("chk_wti_liquid_delta_pre") for WTI, while the contrast after it hardly moves, so the estimated change is larger. Most thin sessions lie before the closure. The volume limit also changes which days are in the sample, so the difference cannot be read as an effect of trading volume alone.

=== Comparison with Published Values <sec-published-lags>

#let t53 = rows("T53_published_lags")
#assert(nums.chk_rank_inside == nums.chk_rank_rows, message: "a published correlation lies outside the interval of the present data")
#cite(<palao2020leadership>, form: "prose") publish the rank correlation of the daily returns on the same day and with the Atlantic return of the day before. @tab-published-lags repeats it with the data of this thesis on the same dates, from #longdate("sc_first_date"), to #longdate("chk_rank_end"). The interval has a nominal level of 90 percent and uses blocks of #cnt("sig_block") pairs. This check was added on December 27, 2026, after the paper had been read.

#block(breakable: false)[#figure(
  text(size: 9.5pt, table(
    columns: 6,
    align: (left,) + (center,) * 5,
    table.header([Channel], [Lag], [Pairs], [Published], [This thesis], [90% interval]),
    ..t53.map(r => (r.channel, r.lag, commas(r.n), fixed(r.published), fixed(r.here), [#fixed(r.low) to #fixed(r.high)])).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-published-lags>]

All published values lie inside the intervals, and the largest difference is #fx("chk_rank_gap", d: 2). An exact match is not expected. The authors roll five days before delivery and compute the return of a roll day within one contract, while this thesis follows the front-month record and leaves roll days out. Their prices also come from another vendor. The agreement supports the processing of the data in the years before the closure and says nothing about the closure.

=== Coverage of the Interval of the Change

#let t51 = rows("T51_change_coverage")
The control of @sec-verification checks the interval of a single contrast. The question of this thesis concerns the change between the periods, so its interval was simulated as well. Two clocks with noise were set to the correlations of Brent before the closure in both periods, so that the true change is zero. Each simulated record has the length and the valid rows of the real one, and the interval is computed in the same way, with #cnt("sig_draws") draws and blocks of #t51.first().block matched pairs. @tab-change-coverage gives the share of #cnt("chk_cover_reps") records in which the interval holds the true value.

#block(breakable: false)[#figure(
  text(size: 9.5pt, table(
    columns: 5,
    align: (left,) + (center,) * 4,
    table.header([Interval of], [True value], [Nominal level], [Share that holds it], [Standard error]),
    ..t51.map(r => (r.interval, fixed(r.true), [#fixed(100 * float(r.level), d: 0)%], [#fixed(100 * float(r.covers), d: 1)%], [#fixed(100 * float(r.se), d: 1)%])).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-change-coverage>]

The interval of the change falls short of its nominal level by about four points in this model. The short period causes the shortfall. The news of the model is normally distributed and has a constant variance, which is not true of the returns, so the table shows a tendency and gives no correction for the intervals of the real data.

=== Single Days

#let t40 = rows("T40_contrast_deletion")
@tab-deletion shows how far the contrast moves when one row is left out. Each row of the sample is removed in turn, together with every pair that uses it, and the table gives the smallest and the largest contrast that results.

#block(breakable: false)[#figure(
  text(size: 9.5pt, table(
    columns: 6,
    align: (left, left, left) + (center,) * 3,
    table.header([Channel], [Sample], [Period], [Rows left out], [Smallest $D$], [Largest $D$]),
    ..t40.map(r => (r.channel, sample-name(r.mask), period-name(r.period), commas(r.rows), fixed(r.low), fixed(r.high))).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-deletion>]

#assert(t40.all(r => float(r.low) > 0), message: "one row now turns the contrast negative")
The contrast stays positive in every case. The range is wider after the closure, because one row is a larger part of a short sample and the returns of that period are larger.

=== Offset Between Two Clocks

@tab-clock gives the values behind @fig-clock. One random walk is read by two observers whose readings lie a fraction of a session apart. The columns for lag zero and lag one are mean correlations over #cnt("ctl_reps") records, and the range holds the middle 90 percent of the contrasts.

#block(breakable: false)[#figure(
  text(size: 9.5pt, table(
    columns: 8,
    align: (left,) + (center,) * 7,
    table.header([Length], [$n$], [Offset $f$], [Lag 0], [Lag 1], [Expected $D$], [Mean $D$], [Range of $D$]),
    ..rows("T45_clock_offset").map(r => (
      if r.period == "Pre-war" [As before] else [As after], commas(r.n), fixed(r.offset, d: 2), fixed(r.zero), fixed(r.one), fixed(r.expected, d: 2), fixed(r.mean), [#fixed(r.low) to #fixed(r.high)],
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-clock>]

=== Settings of the Settlement Windows

#let t42 = rows("T42_settlement_windows")
#let cases = t42.map(r => (r.shanghai, r.night_share, r.news_weight)).dedup()
@tab-window-settings gives the correlations that the settlement-window model produces under each assumption. The night share is the part of the Shanghai volume that is traded in the night session, and the news weight is the variance of the news in the hours of the American trading day relative to other hours. The model contains no movement that belongs to one market alone. For this reason only the shape of its profile is compared with the data (@sec-windows).

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 8,
    align: (left,) + (center,) * 7,
    table.header([Shanghai price], [Night share], [News weight], [Lag −1], [Lag 0], [Lag 1], [Lag 2], [Lag 0 / lag 1]),
    ..cases.map(c => {
      let r-at(lag) = float(t42.find(r => (r.shanghai, r.night_share, r.news_weight) == c and int(r.lag) == lag).r)
      (c.at(0), if c.at(1) == "" [–] else { fixed(c.at(1), d: 1) }, c.at(2), ..(-1, 0, 1, 2).map(l => fixed(r-at(l))), fixed(r-at(0) / r-at(1), d: 2))
    }).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-window-settings>]

In the three rows marked “Last price of the day” Shanghai is read at the last price, as a control. A return between two last prices holds the news from 15:00 to 15:00 in Beijing. It shares 12.5 hours with the Atlantic return of the same session and 11.5 hours with that of the session before. With an even flow of news the largest correlation is therefore at lag zero. It moves to lag one when the American hours, which belong to the 11.5 hours, carry more news. The averaging of the Shanghai settlement therefore matters for the result, and so does the assumption on the news.

=== Correlation of a Return with the One Before

#let t54 = rows("T54_own_correlations")
A single reading of a price that moves without memory gives returns that are not correlated with their own past, and an average gives neighboring returns that are (@sec-averaging). @tab-own-correlation gives this correlation for the three prices, with the same valid rows, block length and nominal level as for the contrast. Shanghai is read on the rows of its pair with Brent. This check was added on December 27, 2026, after the results were known.

#block(breakable: false)[#figure(
  text(size: 9.5pt, table(
    columns: 5,
    align: (left, left) + (center,) * 3,
    table.header([Price], [Period], [Pairs], [Correlation], [90% interval]),
    ..t54.map(r => (r.series, if r.period == "Pre-war" [Before] else [After], commas(r.n), fixed(r.r), [#fixed(r.low) to #fixed(r.high)])).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-own-correlation>]

In the settlement-window model the correlation of the Shanghai average lies between #fx("chk_own_model_lo") and #fx("chk_own_model_hi"), depending on the volume and the news, and that of its last price is zero. Both intervals of Shanghai contain this range.

=== Settings of the False-Gain Simulation

#let t43 = rows("T43_false_gain").filter(r => float(r.share) == 0)
#assert(t43.len() == nums.fg_settings, message: "the settings without a correction by Shanghai changed in number")
@tab-gain-settings lists the settings in which Shanghai makes no correction, so that its true gain is zero. The gap ratio is the standard deviation of the daily disturbance of the gap relative to that of the common news. Every entry of the gain columns is false. The half-life is in sessions. The three gain columns are for zero, one and two lagged changes in the model, and the column “One clock” gives the gain with two lagged changes when both prices are read at the same time. A setting counts when its correlation at lag one is within 0.05 of the value of the real data. #num("fg_counted") of the #num("fg_settings") settings count.

#figure(
  text(size: 8.5pt, table(
    columns: 9,
    align: center,
    inset: (x: 5pt, y: 3pt),
    table.header(repeat: true, [Half-life], [Gap ratio], [News weight], [Lag 1], [Gain, 0 changes], [Gain, 1 change], [Gain, 2 changes], [One clock], [Counts]),
    ..t43.map(r => (
      r.half_life, fixed(r.gap_sd, d: 2), r.news_weight, fixed(r.corr_lag1), fixed(r.gain_0), fixed(r.gain_1), fixed(r.gain_2), fixed(r.gain_same_clock), if r.counts == "true" [*Yes*] else [No],
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-gain-settings>

The false gain falls when the gap closes more slowly and when the disturbance of the gap is larger, because the clocks then account for a smaller part of the measured gap. With one common clock it is close to zero in every setting.

=== Sensitivity of the False Gain

#let t52 = rows("T52_false_gain_checks")
The range of the false gain depends on the rule by which a setting counts and on the assumed volume. @tab-gain-checks changes one of them at a time. The target is the correlation at lag one that a setting has to match, and the tolerance is the largest accepted difference from it. The rule fixed before the run compares price changes in the simulation with log returns in the data. The second row removes this difference by taking the target from price changes as well. The last two rows move the part of the Shanghai volume in the night session from 50 to 30 and to 70 percent, with new simulations. These checks were added on December 27, 2026, after the results were known.

#block(breakable: false)[#figure(
  text(size: 9.5pt, table(
    columns: 6,
    align: (left,) + (center,) * 5,
    table.header([Version], [Target], [Tolerance], [Settings that count], [Smallest gain], [Largest gain]),
    ..t52.map(r => (if r.check == "As planned" [Rule fixed before the run] else { r.check }, fixed(r.target), fixed(r.tolerance), r.counted, fixed(r.gain_low), fixed(r.gain_high))).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-gain-checks>]

#assert(calc.max(..t52.map(r => float(r.gain_high))) < nums.head_alpha_pre_daily, message: "a version of the simulation now reaches the estimate")
The largest false gain lies between #fixed(calc.min(..t52.map(r => float(r.gain_high))), d: 4) and #fixed(calc.max(..t52.map(r => float(r.gain_high))), d: 4), and the estimate from the data is #fx("head_alpha_pre_daily", d: 4). A positive false gain appears in every version, and none of them reaches the estimate. How close they come depends on the choices, so the simulation cannot state which part of the estimate is false.
