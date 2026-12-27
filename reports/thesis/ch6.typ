#import "template.typ": num, longdate, cnt, cont, commas, nums, band-delays, delay-list, daily-tests, half-lives, out-of, or-none, in-words

// A number, from a cell or a key, to `d` decimals with the zeros kept and a real minus sign.
#let fixed(v, d: 3) = {
  let r = calc.round(float(v), digits: d)
  let parts = str(calc.abs(r)).split(".")
  let frac = if parts.len() > 1 { parts.at(1) } else { "" }
  (if r < 0 { "−" } else { "" }) + parts.at(0) + if d > 0 { "." + frac + "0" * (d - frac.len()) }
}
#let fx(key, d: 3) = fixed(nums.at(key), d: d)
// A value that only rounds to the level of 0.05 is shown with one more digit.
#let pval(v) = if float(v) < 0.001 { "<0.001" } else if fixed(v) == "0.050" { fixed(v, d: 4) } else { fixed(v) }
#let rows(file) = csv("tables/" + file + ".csv", row-type: dictionary)
#let iso-long(s) = {
  let p = s.split("-").map(int)
  datetime(year: p.at(0), month: p.at(1), day: p.at(2)).display("[month repr:long]\u{00a0}[day padding:none], [year]")
}
#let period-name(p) = if p == "Pre-war" [Before] else [After]

= Results and Evaluation <ch-results>

This chapter gives the results. It first describes the three prices and checks the lag measurement on signals whose answer is known. It then reports the lag profile of the returns before and after the closure and asks which part of it the settlement times can produce. The price models, the
hedge and the loss limits follow. @sec-findings answers each question in one table.

== Descriptive Statistics <sec-descriptives>

*Prices.* @fig-levels shows the three prices in dollars per barrel. The dashed lines mark the negative WTI settlement of #longdate("wti_negative_settlement"), and the closure. The three prices move together over most of the eight years. After the closure all of them rise and fluctuate much more. The highest Brent price after the closure is \$#fx("chron_brent_post_max", d: 2), on #longdate("chron_brent_post_max_date").

#figure(
  image("figures/F01_levels.svg", width: 78%),
  caption: [],
) <fig-levels>

*Differences between the prices.* A first sign of a disturbance is the difference between two prices. @fig-spreads shows Brent minus Shanghai crude and Brent minus WTI over the whole sample. A positive value means that Brent is the more expensive. The spike in Brent minus WTI in 2020 comes from the negative WTI settlement.

#block(breakable: false)[#figure(
  image("figures/F02_spreads.svg", width: 74%),
  caption: [],
) <fig-spreads>]

#assert(
  -nums.desc_spread_brent_sc_post_min > calc.max(nums.desc_spread_brent_sc_post_max, nums.desc_spread_brent_sc_pre_max, -nums.desc_spread_brent_sc_pre_min)
    and nums.review_main_gap_at_low < nums.desc_spread_brent_sc_pre_min,
  message: "the low of Brent minus Shanghai after the closure is no longer the widest gap, or the main contract no longer shares it",
)
Brent minus Shanghai averaged \$#fx("desc_spread_brent_sc_pre", d: 2) before the closure and \$#fx("desc_spread_brent_sc_post", d: 2) after it, and Brent minus WTI \$#fx("desc_spread_brent_wti_pre", d: 2) and \$#fx("desc_spread_brent_wti_post", d: 2). The means hide a wide range. After the closure Brent was \$#fx("desc_spread_brent_sc_post_max", d: 2) above Shanghai on #longdate("desc_spread_brent_sc_post_max_date"), and
\$#fixed(-nums.desc_spread_brent_sc_post_min, d: 2) below it on #longdate("desc_spread_brent_sc_post_min_date"). The second is the widest gap between the two in the whole sample. It does not come from the choice of the nearest contract, since on the same day Brent was \$#fixed(-nums.review_main_gap_at_low, d: 2) below the most active Shanghai contract as well. This thesis does not establish its cause.

#assert(nums.desc_gap_usd_wide_pct_post > nums.desc_gap_usd_wide_pct_worst and nums.desc_gap_pct_wide_pct_post < nums.desc_gap_pct_wide_pct_worst, message: "the share of wide gaps after the closure is no longer the largest in dollars, or no longer below the earlier maximum as a share of the price")
#assert(nums.desc_gap_pct_worst_start.starts-with("2020") and nums.desc_gap_pct_worst_end.starts-with("2020") and nums.desc_gap_usd_worst_end.starts-with("2022"))
*Wide gaps.* The median size of the gap between Brent and Shanghai, whichever was the more expensive, rose from \$#fx("desc_gap_usd_median_pre", d: 2) before the closure to \$#fx("desc_gap_usd_median_post", d: 2) after it. A gap is called wide here if it is larger than on 95 percent of the days before the closure, which is more than \$#fx("desc_gap_usd_wide", d: 2). After the closure #num("desc_gap_usd_wide_days_post") of
#num("desc_n_post") sessions were wide, or #fx("desc_gap_usd_wide_pct_post", d: 0) percent. No earlier stretch of the same length had as many, though the share reached #fx("desc_gap_usd_wide_pct_worst", d: 0) percent from #longdate("desc_gap_usd_worst_start"), to #longdate("desc_gap_usd_worst_end"), around the invasion of Ukraine.

Prices were also higher after the closure. Measured as a share of the Brent price, with the limit set in the same way at #fx("desc_gap_pct_wide", d: 1) percent, wide gaps are less frequent after the closure (#fx("desc_gap_pct_wide_pct_post", d: 0) percent of the sessions) than in a stretch of 2020 (#fx("desc_gap_pct_wide_pct_worst", d: 0) percent). The gap alone therefore does not show that the prices lost their relation. These shares were
computed after the other results were known (@sec-posthoc).

// The last candidate date of the chronology: the memorandum to open the Strait.
#let memorandum = rows("T05_event_chronology").filter(r => r.candidate_break == "yes").last().date
#assert(nums.desc_spread_brent_sc_post_min_date > memorandum, message: "the widest gap no longer follows the memorandum")
*Course after the closure.* @fig-closure-gap plots Brent minus Shanghai in 2026. The dotted lines mark the size beyond which a gap counts as wide, and the dots mark the wide gaps after the closure. The dashed lines are four dates of @tab-chronology: the start of military operations, the closure, the ceasefire and the memorandum to open the Strait.

#block(breakable: false)[#figure(
  image("figures/F12_closure_gap.svg", width: 78%),
  caption: [],
) <fig-closure-gap>]

Shanghai was the more expensive in most of the first weeks, Brent from the middle of April to August, and Shanghai again in September. From October to the cutoff the sign changed several times and few gaps were wide. Of the #num("desc_gap_usd_wide_days_post") wide gaps, #num("chron_gap_wide_days_late") fall in the #num("chron_gap_days_late") sessions that start with the memorandum of #iso-long(memorandum), and the widest of all is among
them. The period after the closure therefore joins months in which the Strait was closed with months in which it was meant to reopen, and every comparison in this chapter averages over both.

*Returns.* @tab-descriptives summarizes the daily log returns in each period. Kurtosis is given in excess of the value of the normal distribution, and JB is the Jarque--Bera statistic of a test for normality. The standard deviation rises in every series.

#let returns-only = rows("T04_descriptives").filter(r => r.values().at(2).contains("eturn"))
#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 8,
    align: (left,) + (center,) * 7,
    table.header([Series], [Period], [$n$], [Mean], [Std. dev.], [Skewness], [Exc. kurtosis], [JB ($p$)]),
    ..returns-only.map(r => {
      let c = r.values()
      (c.at(0), if c.at(1).contains("re-war") [Before] else [After], commas(c.at(3)), fixed(c.at(4), d: 4), fixed(c.at(5), d: 4), fixed(c.at(6), d: 2), fixed(c.at(7), d: 2), [#fixed(c.at(8), d: 0) (#c.at(9).replace("< ", "<"))])
    }).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-descriptives>]

#{
  let ratio(s) = nums.at("desc_vol_post_" + s) / nums.at("desc_vol_pre_" + s)
  assert(("brent", "wti", "sc").all(s => ratio(s) > 1.2) and ("pre", "post").all(w => nums.at("desc_vol_" + w + "_sc") < nums.at("desc_vol_" + w + "_brent") and nums.at("desc_vol_" + w + "_sc") < nums.at("desc_vol_" + w + "_wti")), message: "volatility no longer rose everywhere, or Shanghai is no longer the least volatile")
}
*Volatility.* Scaled to a year of 252 sessions, the standard deviation of the returns went from #fx("desc_vol_pre_brent", d: 1) to #fx("desc_vol_post_brent", d: 1) percent for Brent, from #fx("desc_vol_pre_wti", d: 1) to #fx("desc_vol_post_wti", d: 1) percent for WTI, and from #fx("desc_vol_pre_sc", d: 1) to #fx("desc_vol_post_sc", d: 1) percent for Shanghai. The earlier period includes the spring of 2020. Shanghai is the least volatile in both periods. Part of the
reason may be its settlement, since an average over a day changes less than a reading near the close (@sec-sampling). @fig-volatility follows the volatility through time, over the last #num("desc_vol_window_days") sessions.

#block(breakable: false)[#figure(
  image("figures/F03_volatility.svg", width: 74%),
  caption: [],
) <fig-volatility>]

*Consequences for the analysis.* The period after the closure is short and volatile, so estimates from it are imprecise. No return is close to normally distributed, so intervals are taken from resampling wherever possible. The returns used here include the days on which a contract changed. The lag analysis and the hedge leave those days out.

== Timing of the Returns and Baseline Estimates <sec-baseline>

=== Verification on Controlled Signals <sec-verification>

*Invalid rows.* On an artificial record with gaps, the program forms at every lag exactly the pairs that an explicit list of the valid rows gives. No gap therefore joins two distant sessions.

*Two clocks.* @fig-clock shows the contrast $D$ that the program finds when one random walk is read by two observers, against the fraction of a session that lies between their readings. The line is the value required by @eq-clock. The estimates lie on it, with a largest deviation of the mean of #fx("ctl_clock_error_max") over #cnt("ctl_reps") records. A contrast of zero belongs to an offset of half a session. When the offset is larger, the
correlation at lag one is the larger one, although neither observer reacts late.

#block(breakable: false)[#figure(
  image("figures/F16_clock_offset.svg", width: 72%),
  caption: [],
) <fig-clock>]

#let recovery = rows("T44_delay_recovery")
#assert(recovery.filter(r => r.noise != "").all(r => calc.abs(float(r.mean) - float(r.expected)) < 0.01), message: "a mean correlation is no longer close to its expected value")
*Planted delay.* @tab-delay gives the result for a copy that arrives #num("ctl_delay") sessions late. The noise is the ratio of its standard deviation to that of the signal. The mean correlation at the planted lag agrees with the expected one in every case. With records as long as the period before the closure, the largest correlation is always at the planted lag. With the shorter records and the strongest noise it is there in #fixed(100 * nums.ctl_found_min_post, d: 1) percent of the
cases. When only noise is present, the planted lag is picked in #fixed(100 * nums.ctl_found_alone_pre, d: 1) and #fixed(100 * nums.ctl_found_alone_post, d: 1) percent of the cases. One in eleven, or about 9 percent, would be expected if all lags were equally likely.

#block(breakable: false)[#figure(
  text(size: 9.5pt, table(
    columns: 7,
    align: (left,) + (center,) * 6,
    table.header([Length], [$n$], [Noise ratio], [Expected], [Mean], [Std. dev.], [Found at the lag (%)]),
    ..recovery.map(r => (
      if r.period == "Pre-war" [As before] else [As after], commas(r.n), if r.noise == "" [Noise only] else [#fixed(r.noise, d: 0)],
      fixed(r.expected), fixed(r.mean), fixed(r.sd), fixed(100 * float(r.found_share), d: 1),
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-delay>]

*Coverage of the interval.* On two simulated clocks with a true contrast of 0.5, an interval with a nominal level of 90 percent holds the true value in #fixed(100 * nums.ctl_covers_pre, d: 1) percent of the simulated records of the longer length and in #fixed(100 * nums.ctl_covers_post, d: 1) percent of the shorter ones. The standard error of these shares is about one point. The interval for the change between the two periods was simulated as well, with the same correlations in both and the valid rows of the real data. It holds the true change of zero in #fixed(100 * nums.chk_covers_change, d: 1) percent of #cnt("chk_cover_reps") records (@tab-change-coverage). The requirement on the intervals is thus met for the long record and missed by several points for the short one. The intervals after the closure are too narrow in this model, and their ends should not be read as exact. The model has normally distributed and unrelated news, so the shares cannot be carried over to the market data as such. The other bootstrap intervals of this thesis are nominal as well, and for the period after the closure they may also be too narrow.

=== Return Cross-Correlation <sec-profile>

#let profile = rows("T37_lag_profile").filter(r => r.mask == "Base")
#let c-at(channel, period, lag) = float(profile.find(r => r.channel == channel and r.period == period and r.lag == str(lag)).r)
#for ch in ("Brent", "WTI") {
  for p in ("Pre-war", "Post-break") {
    let all = profile.filter(r => r.channel == ch and r.period == p)
    assert(all.sorted(key: r => -float(r.r)).first().lag == "1", message: "the largest correlation is no longer at lag one")
    assert(c-at(ch, p, 1) > 2 * c-at(ch, p, 0), message: "lag one is no longer more than twice lag zero")
  }
}
#let others(ch, p) = profile.filter(r => r.channel == ch and r.period == p and int(r.lag) not in (0, 1, 2)).map(r => calc.abs(float(r.r)))

@fig-lag-profile shows the correlation of the Brent and WTI returns with the Shanghai return at eleven lags. At a positive lag the Shanghai return is the later one. The gray bands mark the range that would hold 95 percent of the estimates at any single lag if the two series were unrelated white noise. The wide band belongs to the short period after the closure and the narrow one to the period before it.

#block(breakable: false)[#figure(
  image("figures/F13_lag_profile.svg", width: 95%),
  caption: [],
) <fig-lag-profile>]

*Largest at one session.* Before the closure the correlation of Brent with Shanghai is #fx("sig_brent_pre_zero") on the same date and #fx("sig_brent_pre_one") when Shanghai is taken one session later. After the closure the two values are #fx("sig_brent_post_zero") and #fx("sig_brent_post_one"). For WTI they are #fx("sig_wti_pre_zero") and #fx("sig_wti_pre_one") before, and
#fx("sig_wti_post_zero") and #fx("sig_wti_post_one") after. The largest value is at a lag of one session for both markets and in both periods, and it is more than twice the value at lag zero. #cite(<palao2020leadership>, form: "prose") found the same order on data to June 2020, and the present data give similar values on their dates (@sec-published-lags). #assert(("brent", "wti").all(m => nums.at("sig_" + m + "_palao_one") > 2 * nums.at("sig_" + m + "_palao_zero")))

*Two sessions.* Before the closure the correlation is still #fx("sig_brent_pre_two") for Brent and #fx("sig_wti_pre_two") for WTI at a lag of two sessions. Two observers who take single readings cannot produce this (@eq-clock), but an average over the trading day can (@sec-windows). After the closure the values are #fx("sig_brent_post_two") and #fx("sig_wti_post_two").

*Other lags.* At negative lags, where Shanghai would come first, no value before the closure exceeds #fixed(calc.max(..("Brent", "WTI").map(ch => calc.max(..profile.filter(r => r.channel == ch and r.period == "Pre-war" and int(r.lag) < 0).map(r => calc.abs(float(r.r)))))), d: 2) in size. After the closure single values reach #fixed(calc.max(..others("WTI", "Post-break")), d: 2) at lags without a plausible meaning, such as five sessions. With about #num("sig_wti_post_match_n") pairs an unrelated series gives
values of that size now and then. For this reason no claim is made about a single lag other than zero, one and two.

=== Matched Comparisons <sec-matched>

#let contrast = rows("T38_matched_contrast").filter(r => r.mask == "Base" and r.block == str(nums.sig_block))
#let change(ch) = rows("T39_contrast_change").find(r => r.mask == "Base" and r.block == str(nums.sig_block) and r.channel == ch)
#assert(contrast.all(r => float(r.low) > 0), message: "an interval of the contrast now includes zero")
#assert(("Brent", "WTI").all(ch => float(change(ch).low) < 0 and float(change(ch).high) > 0), message: "the change in the contrast now excludes zero")
#assert(rows("T39_contrast_change").all(r => float(r.low) < 0 and float(r.high) > 0) and rows("T38_matched_contrast").all(r => float(r.low) > 0), message: "a check of the contrast now gives another answer")

@tab-contrast compares the two lags on the same Shanghai dates. The contrast $D$ is the correlation at lag one less the correlation at lag zero (@eq-contrast).

#block(breakable: false)[#figure(
  text(size: 9.5pt, table(
    columns: 7,
    align: (left, left) + (center,) * 5,
    table.header([Channel], [Period], [Dates], [Lag 0], [Lag 1], [$D$], [90% interval]),
    ..("Brent", "WTI").map(ch => (
      ..contrast.filter(r => r.channel == ch).map(r => (ch, period-name(r.period), commas(r.n), fixed(r.zero), fixed(r.one), fixed(r.delta), [#fixed(r.low) to #fixed(r.high)])).flatten(),
      ch, [Change], [–], [–], [–], fixed(change(ch).change), [#fixed(change(ch).low) to #fixed(change(ch).high)],
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-contrast>]

*In each period.* The contrast is positive in all four cases, and no interval includes zero. In both periods the Shanghai return is more strongly correlated with the Atlantic return of the session before than with that of the same session.

*Change at the closure.* The contrast of Brent changed by #fx("sig_brent_change_change"), with an interval from #fx("sig_brent_change_low") to #fx("sig_brent_change_high"). For WTI the change is #fx("sig_wti_change_change"), from #fx("sig_wti_change_low") to #fx("sig_wti_change_high"). No change is detected. The intervals are wide, however. A change of 0.1 in either direction would be compatible with the data of both markets, so the
result does not show that the timing stayed exactly the same.

*Reading in terms of clocks.* With two single readings, a contrast of #fx("sig_brent_pre_match_delta", d: 2) would belong to an offset of about #fixed((1 + nums.sig_brent_pre_match_delta) / 2, d: 2) of a session. This is only an orientation. Independent noise in the two prices lowers both correlations and with them $D$, and the Shanghai price is an average.

=== Stability and Sensitivity <sec-stability>

#let stretches = rows("T41_contrast_stretches")
#let last-stretch(ch) = stretches.filter(r => r.channel == ch).sorted(key: r => r.start).last()
#assert(stretches.all(r => float(r.delta) > 0), message: "a stretch before the closure now has a negative contrast")

*Equal stretches.* @tab-stretches gives the contrast on #in-words("sig_brent_stretches") consecutive stretches before the closure, each as long as the period after it. The contrast is positive in all of them, but it varies a good deal without any closure: from #fx("sig_brent_stretch_low", d: 2) to #fx("sig_brent_stretch_high", d: 2) for Brent and from #fx("sig_wti_stretch_low", d: 2) to
#fx("sig_wti_stretch_high", d: 2) for WTI. The values after the closure, #fx("sig_brent_post_match_delta", d: 2) and #fx("sig_wti_post_match_delta", d: 2), lie inside these ranges. A smaller contrast than after the closure appears in #in-words("sig_brent_stretch_below") stretches of Brent and in #in-words("sig_wti_stretch_below") of WTI.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 9,
    align: (center,) * 9,
    table.header(
      table.cell(rowspan: 2)[Stretch], table.cell(colspan: 4)[Brent], table.cell(colspan: 4)[WTI],
      ..([Dates], [Lag 0], [Lag 1], [$D$], [Dates], [Lag 0], [Lag 1], [$D$]).map(strong),
    ),
    ..stretches.filter(r => r.channel == "Brent").sorted(key: r => r.start).map(b => {
      let w = stretches.find(r => r.channel == "WTI" and r.start == b.start)
      ([#b.start to #b.end], ..(b, w).map(r => (r.n, fixed(r.zero), fixed(r.one), fixed(r.delta))).flatten())
    }).flatten(),
    [*After the closure*], ..("Brent", "WTI").map(ch => {
      let r = contrast.find(r => r.channel == ch and r.period == "Post-break")
      (r.n, fixed(r.zero), fixed(r.one), fixed(r.delta)).map(strong)
    }).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-stretches>]

One comparison deserves care. The last stretch before the closure has contrasts of #fixed(last-stretch("Brent").delta, d: 2) and #fixed(last-stretch("WTI").delta, d: 2), which are higher than the values after it. A comparison of only these two neighbors would suggest a fall. The stretch was not singled out in advance, and earlier stretches moved by similar amounts from one to the next. The comparison with the whole earlier period
is the one that was fixed before this analysis was run.

*Other choices.* With the stricter sample, which also leaves out carried prices, the contrasts after the closure are #fx("sig_brent_post_match_delta_fresh") for Brent and #fx("sig_wti_post_match_delta_fresh") for WTI. Blocks of 10 and 30 sessions give nearly the same intervals. In every one of these versions the interval of the contrast excludes zero in both periods, and the interval of the change includes it. When single returns are left out one at a time, the contrast of Brent after the closure stays between
#fx("sig_brent_post_drop_low") and #fx("sig_brent_post_drop_high"), so no single day produces it.

#assert(nums.chk_change_with_zero == nums.chk_change_intervals and nums.chk_peaks_at_one == nums.chk_change_intervals, message: "a later check of the contrast now gives another answer")
*Volume and currency.* Three versions were added after the results were known: Shanghai in yuan, sessions on which the nearest Shanghai contract traded at all, and sessions with at least #cnt("sc_thin_volume_lots") lots. The largest correlation stays at one session in both periods, and every interval of the change includes zero. The size of the change does depend on the choice. It lies between #fx("chk_changes_low") and #fx("chk_changes_high"), and it is largest when thin sessions are left out, because the contrast before the closure is then higher (#fx("chk_brent_liquid_delta_pre") for Brent). A moderate fall of the contrast can therefore not be excluded. @sec-signal-checks gives these results in full.

=== Settlement Windows and the Adjustment Gain <sec-windows>

*What the clocks predict.* @fig-windows sets the lag profile of the settlement-window model beside the data. In the model both markets read one and the same price, and nobody reacts late. The profile is scaled so that the value at lag one agrees with that of Brent before the closure, because independent noise lowers all lags by one factor.

#block(breakable: false)[#figure(
  image("figures/F14_settlement_windows.svg", width: 92%),
  caption: [],
) <fig-windows>]

#assert(nums.win_average_zero_ratio_lo < nums.win_observed_zero_ratio and nums.win_observed_zero_ratio < nums.win_average_zero_ratio_hi and nums.win_observed_two_ratio > nums.win_average_two_ratio_hi and nums.win_last_two_ratio_hi == 0, message: "the comparison of the window model with the data changed")
#let window-rows = rows("T42_settlement_windows")
#let last-price(news, lag) = float(window-rows.find(r => r.shanghai == "Last price of the day" and r.news_weight == str(news) and r.lag == str(lag)).r)
#let window-peak(shanghai, share, news) = window-rows.filter(r => r.shanghai == shanghai and r.night_share == share and r.news_weight == news).sorted(key: r => -float(r.r)).first().lag
#assert(("0.3", "0.5", "0.7").all(s => ("1", "3", "6").all(w => window-peak("Average of the day", s, w) == "1")) and ("1", "3", "6").map(w => window-peak("Last price of the day", "", w)) == ("0", "1", "1"), message: "the settings of the window model in which the largest correlation is at lag one changed")
#let gain-check(name) = rows("T52_false_gain_checks").find(r => r.check == name)
The blue area spans the nine combinations of volume and news in which the Shanghai settlement is an average, and the orange area the three kinds of news for a Shanghai price read at the end of the day. The lines are the medians. All nine combinations with an average put the largest correlation at lag one. The settlement times alone can therefore make Shanghai appear one session late. If Shanghai is read at the last price of the day instead, the largest correlation is at lag one only when more news arrives in American hours. With news spread evenly over the day it is at lag zero, where the correlation is #fixed(last-price(1, 0), d: 2) against #fixed(last-price(1, 1), d: 2) at lag one (@tab-window-settings). With the average, the correlation at lag zero is between #fx("win_average_zero_ratio_lo", d: 2) and #fx("win_average_zero_ratio_hi", d: 2) of that at lag one, and the data give #fx("win_observed_zero_ratio", d: 2), which is inside the range. At lag two the model
gives between #fx("win_average_two_ratio_lo", d: 2) and #fx("win_average_two_ratio_hi", d: 2), and only because the Shanghai settlement is an average: an observer who reads the last price of the day has no correlation there at all. The data give #fx("win_observed_two_ratio", d: 2), which is more than the model produces with any of the assumed values.

The excess at lag two may come from Shanghai trades that take place late, from thin trading in the nearest contract, or from hours of trading that the assumptions describe badly. Daily prices cannot distinguish between them. Two results stand side by side. The peak at one session needs no delay in the response of Shanghai, and the correlation at two sessions is higher than the settlement times produce under any of these assumptions.

#let own(series, word) = [#fx("chk_own_" + series + "_" + word + "_r", d: 2) (#fx("chk_own_" + series + "_" + word + "_low", d: 2) to #fx("chk_own_" + series + "_" + word + "_high", d: 2))]
#assert(("pre", "post").all(w => nums.at("chk_own_shanghai_" + w + "_low") > 0 and ("brent", "wti").all(s => nums.at("chk_own_" + s + "_" + w + "_low") < 0 and nums.at("chk_own_" + s + "_" + w + "_high") > 0)) and nums.chk_own_shanghai_post_low < nums.chk_own_model_lo and nums.chk_own_shanghai_post_high > nums.chk_own_model_hi and nums.chk_own_shanghai_pre_low < nums.chk_own_model_lo and nums.chk_own_shanghai_pre_high > nums.chk_own_model_hi, message: "the correlation of the returns with their own past changed")
*A second trace of the average.* An average carries news into its own next change, and a single reading does not (@sec-averaging). The daily return of Shanghai should then be correlated with its return of the session before. The correlation is #own("shanghai", "pre") before the closure and #own("shanghai", "post") after it, with 90 percent intervals in parentheses. The settlement windows alone give between #fx("chk_own_model_lo", d: 2) and #fx("chk_own_model_hi", d: 2) for the average, and zero for a last price. Brent and WTI settle within two minutes, and for them every interval includes zero (@tab-own-correlation). The records of Shanghai thus show what an average leaves behind, although a slow reaction or thin trading could leave a similar trace. This check was added on December 27, 2026, after the other results were known.

*A gain without an adjustment.* The same clocks also affect the price model. @fig-false-gain shows the gain that is estimated for Shanghai in simulated prices in which Shanghai never corrects the gap. Of the #num("fg_settings") settings, #num("fg_counted") have a correlation at lag one close to that of the data and count by the rule of @sec-robustness. The points are their gains, and the marks beside them are the gains estimated from the real prices before the closure, with their 95 percent intervals. A gain found in these simulations is called false, because the true one is zero.

#block(breakable: false)[#figure(
  image("figures/F15_false_gain.svg", width: 85%),
  caption: [],
) <fig-false-gain>]

#let gains(k) = rows("T31_headline_test").find(r => r.frequency == "Daily" and r.currency == "USD" and r.transform == "USD levels" and r.pre_calendar == "Nulls preserved" and r.k_ar_diff == str(k))
#let false-rows = rows("T43_false_gain").filter(r => r.counts == "true" and float(r.share) == 0)
#let hl = rows("T15_vecm_pre_post").filter(r => r.frequency == "Daily" and r.currency == "USD" and r.window == "Pre-war" and r.transform == "USD levels" and r.k_ar_diff == "2" and r.series == "Shanghai SC, USD")
#let hl-kept = hl.find(r => r.has_negative_day == "true")
#let hl-dropped = hl.find(r => r.has_negative_day == "false")
#let false-at(half) = calc.max(..false-rows.filter(r => r.half_life == half).map(r => float(r.gain_2)))
#assert(false-rows.len() == nums.fg_counted and float(gains(2).alpha_pre) > nums.fg_gain2_hi and float(gains(2).alpha_pre) - float(gains(2).se_pre) < nums.fg_gain2_hi, message: "the text says that the false gain ends below the estimate but within one standard error of it")
#assert(float(gains(0).alpha_pre) > nums.fg_gain0_hi and float(gains(1).alpha_pre) > nums.fg_gain1_hi)
#assert(float(hl-dropped.alpha) > 2 * false-at("8"), message: "with the day dropped the false gain at a half-life of eight is no longer less than half of the estimate")

With two lagged changes, the false gain is between #fx("fg_gain2_lo") and #fx("fg_gain2_hi"). The estimate from the real prices is #fixed(gains(2).alpha_pre), with a standard error of #fixed(gains(2).se_pre). By the rule fixed beforehand, the text may say that the settlement times alone can produce the estimate only if the range includes it. It does not, but it ends less than one standard error below the estimate. With no lagged change the false gain is much larger, up to #fx("fg_gain0_hi"), and so is the estimate, #fixed(gains(0).alpha_pre). If the same
simulated prices are read by one clock, the gain is #fx("fg_same_clock_max") at most. The false gain therefore comes from the clocks and not from the estimator.

#let half-all = rows("T43_false_gain").filter(r => float(r.share) == 0.5)
#let half-rows = half-all.filter(r => r.counts == "true")
#let half-gains = half-rows.map(r => float(r.gain_2))
#assert(calc.min(..half-gains) < nums.head_alpha_pre_daily and nums.head_alpha_pre_daily < calc.max(..half-gains) and nums.fg_half_bias_lo > 0, message: "the settings with a real correction no longer include the estimate, or the clocks no longer add to it")
*Settings with a real correction.* In #half-all.len() further settings Shanghai makes half of every correction. The rule does not use them, because their gain is partly real. Of these, #half-rows.len() have a correlation at lag one close to that of the data, and their gains lie between #fixed(calc.min(..half-gains)) and #fixed(calc.max(..half-gains)), a range that includes the estimate. The clocks add between #fx("fg_half_bias_lo") and #fx("fg_half_bias_hi") to the true gain there. A real adjustment of Shanghai is therefore compatible with the data as well.

#assert(nums.chk_gain_high < nums.head_alpha_pre_daily and nums.head_alpha_pre_daily - nums.chk_gain_high < 0.001 and nums.chk_target_counted == nums.fg_counted + 1, message: "the checks of the false gain changed")
*Dependence on the rule.* The upper end is not a firm limit. If the night session is given 30 instead of 50 percent of the volume, it is #fixed(gain-check("Night share 30%").gain_high). If the correlation at lag one may differ from that of the data by 0.075 instead of 0.05, it is #fixed(gain-check("Tolerance 0.075").gain_high, d: 4), which is just below the estimate of #fx("head_alpha_pre_daily", d: 4). Matching the correlation of price changes instead of log returns adds one setting and leaves the range as it is (@tab-gain-checks). The simulation gives the order of magnitude of the effect and no bound on it.

*Dependence on the half-life.* The false gain depends on how fast the gap closes. The largest values belong to settings in which half of the gap is gone after 4 sessions, close to the half-life estimated from the real prices (#fixed(hl-kept.half_life, d: 1) sessions). Without the day of the negative WTI price, the estimated half-life is #fixed(hl-dropped.half_life, d: 1) sessions and the gain #fixed(hl-dropped.alpha). Settings
with a half-life of 8 sessions give a false gain of #fixed(false-at("8")) at most, about a third of it.

The settlement times can thus create a positive gain of a similar size where Shanghai never adjusts. This does not measure their share in the estimate, because the volumes, the hours of the news and the noise of the real gap are not known. The estimates of the following sections are therefore called adjustment in the statistical sense: they describe how Shanghai's recorded price changes after a gap. How much of this change is a reaction of the market in Shanghai is not known.

=== Price Estimates Before the Closure <sec-prewar>

*Replication.* The price model is first applied to the period and the weekly data of #cite(<fanelli2026hmm>, form: "prose"). The gain of Shanghai is #fx("vecm_alpha_sc_full") with a standard error of #fx("vecm_se_sc_full"), against the published #num("vecm_ffr_alpha_sc") (#num("vecm_ffr_se_sc")). By the rule of @sec-baseline-method the replication succeeds at two lagged changes, an order that was chosen after a preliminary run (@sec-rank). It supports the published gain. It supports the published rank less well, because one relation is found in only #cnt("jo_levels_rank1") of
#cnt("jo_levels_specs") specifications (@sec-rank, @sec-adjustment). #cite(<di2021shanghai>, form: "prose") had found no adjustment of Shanghai on daily data. @sec-reconciliation varies the frequency, the sample and the calendar, and none of the three explains the difference.

#let t22 = rows("T22_vecm_prewar").filter(r => r.transform == "USD levels")
#let base-rows = t22.filter(r => r.series == "Shanghai SC, USD" and (r.headline == "true" or r.sic_selected == "true"))
#let other-p(r, name) = t22.find(x => x.frequency == r.frequency and x.calendar == r.calendar and x.k_ar_diff == r.k_ar_diff and x.series == name).lr_p
*Whole period before the closure.* @tab-prewar gives the estimates on the thesis's own data, with the negative WTI settlement kept and dropped. The $p$-values belong to likelihood-ratio tests that the price in question does not respond. The rank is what the trace test finds, while the model imposes one relation.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 9,
    align: (left, center, left) + (center,) * 6,
    table.header([Data], [Negative day], [Lagged changes], [$n$], [Rank], [$hat(alpha)_"SC"$ (se)], [$p$, SC], [$p$, Brent], [$p$, WTI]),
    ..base-rows.map(r => (
      r.frequency, if r.has_negative_day == "true" [Kept] else [Dropped],
      [#r.k_ar_diff#if r.headline == "true" [, headline]#if r.sic_selected == "true" [, SIC]],
      commas(r.nobs), r.johansen_rank, [#fixed(r.alpha) (#fixed(r.alpha_se))], pval(r.lr_p), pval(other-p(r, "Brent")), pval(other-p(r, "WTI")),
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-prewar>]

#let daily-base = base-rows.filter(r => r.frequency == "Daily")
#let weekly-kept = base-rows.filter(r => r.frequency == "Weekly" and r.has_negative_day == "true")
#assert(daily-base.all(r => float(r.lr_p) < 0.05) and weekly-kept.all(r => float(r.lr_p) > 0.05) and base-rows.filter(r => r.has_negative_day == "false").all(r => float(r.lr_p) < 0.05), message: "the pattern of the tests before the closure changed")
On daily data a gain of zero is rejected for Shanghai in every row of the table. On weekly data the answer depends on a single day. With the negative settlement dropped it is rejected, and with it kept it is not. In the daily headline model it is rejected for Brent and WTI as well when that day is kept, so a gain of these two after the closure would be nothing new.

*Rank before the closure.* #assert(nums.prewar_rank3_specs == nums.prewar_kept_specs + nums.prewar_dropped_specs, message: "the trace test no longer finds three relations everywhere before the closure")The trace test finds three relations in all #cnt("prewar_rank3_specs") dollar specifications. Three relations among three prices would mean that every price is stationary, which the unit-root tests do not support: they call the daily dollar prices ambiguous (@sec-integration). The single relation of the
model is therefore an assumption that makes the results comparable with the earlier study. It is not a result of the test.

== Rank Before and After the Closure <sec-rank-results>

#let t14 = rows("T14_split_sample_johansen").filter(r => r.currency == "USD" and r.transform == "USD levels" and r.calendar == "Nulls preserved" and r.headline == "true")
#let trace(freq, window, null) = t14.find(r => r.frequency == freq and r.window == window and r.null == null)
#let nt-cv = (31.52, 17.95, 8.18)
#{
  let rank(freq, window, cv, column) = {
    let below = ("r = 0", "r <= 1", "r <= 2").map(n => float(trace(freq, window, n).at(column))).enumerate().filter(((i, v)) => v < cv.at(i))
    if below.len() == 0 { 3 } else { below.first().first() }
  }
  assert(rank("Daily", "Post-break", nt-cv, "trace") == 1 and rank("Weekly", "Post-break", nt-cv, "trace") == 0 and rank("Daily", "Pre-war", nt-cv, "trace") == 2 and rank("Weekly", "Pre-war", nt-cv, "trace") == 2, message: "the ranks at the values for prices without a trend changed")
  assert((nums.split_rank_pre_daily, nums.split_rank_post_daily, nums.split_rank_pre_weekly, nums.split_rank_post_weekly, nums.split_rank_ra_post_daily) == (3, 3, 3, 0, 2), message: "a rank stated in the text changed")
  assert(nums.split_n_post_cny_daily == nums.split_n_post_daily and nums.split_rank_post_cny_daily == 3 and nums.split_rank_post_cny_weekly == 0, message: "the ranks with Shanghai in yuan changed")
  assert(nums.first_rank_daily == 1 and nums.first_rank_weekly == 1)
  let post(freq) = rows("T14_split_sample_johansen").filter(r => r.currency == "USD" and r.frequency == freq and r.window == "Post-break" and r.null == "r = 0" and r.thin == "false")
  let k5 = post("Daily").find(r => r.transform == "USD levels" and r.k_ar_diff == "5")
  assert(k5.rank == "3" and k5.rank_ra == "1", message: "the daily rank at five lagged changes changed")
  assert(post("Weekly").filter(r => int(r.k_ar_diff) < 2).all(r => r.rank == "1"), message: "the weekly rank with fewer lags changed")
}
#let weekly-seven = rows("T14_split_sample_johansen").find(r => r.currency == "USD" and r.transform == "USD levels" and r.frequency == "Weekly" and r.window == "Post-break" and r.null == "r = 0" and r.k_ar_diff == "7")
#assert((weekly-seven.sic_selected, weekly-seven.aic_selected, weekly-seven.rank_ra) == ("true", "true", "0"), message: "the weekly lag order chosen by the criteria, or its corrected rank, changed")
Question Q1 expects fewer relations after the closure. The daily data give no such change, and the weekly data do. On daily data the trace test finds #num("split_rank_pre_daily") relations before the closure and #num("split_rank_post_daily") after it. On weekly data it finds #num("split_rank_pre_weekly") before and none after. @tab-rank-split gives the statistic for each null hypothesis, once as computed and once corrected for the sample size. Each is compared with the critical value at 5 percent. The test starts from no relation, $r = 0$, and the rank is the first $r$ whose statistic lies below the critical value.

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
      let (a, b) = ("Pre-war", "Post-break").map(w => trace(freq, w, null))
      (freq, eval(null, mode: "math"), fixed(a.cv5, d: 2), fixed(a.trace, d: 2), fixed(a.trace_ra, d: 2), fixed(b.trace, d: 2), fixed(b.trace_ra, d: 2))
    })).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-rank-split>]

The ranks after the closure are descriptive, for the following reasons.

- The daily count of three rests on a very small margin. The statistic for the last step is #fixed(trace("Daily", "Post-break", "r <= 2").trace) against a critical value of #fixed(trace("Daily", "Post-break", "r <= 2").cv5). With the correction for sample size the count is #num("split_rank_ra_post_daily").
- With the critical values for prices without a trend, as #cite(<liao2026smooth>, form: "prose") print them, the counts are two before the closure in both frequencies, and one (daily) and none (weekly) after it.
- The data after the closure hold #num("split_n_post_daily") daily and #num("split_n_post_weekly") weekly rows. The trace statistic grows with the number of rows (@eq-trace), so a short sample can miss a relation that is there. The opposite error, one relation too many, is the one that the correction addresses (@sec-vecm-method).
- The count moves with the lag order. With five lagged changes the daily rank is three without the correction and one with it, and with fewer than two the weekly rank is one. With the seven that both criteria select for the weekly prices it is #weekly-seven.rank without the correction and zero with it, from only #weekly-seven.t_eff rows. Eight cannot be estimated there (@tab-lag-orders).

The answer to Q1 thus changes with the frequency, the lag order and the critical values. At the earlier cutoff the same test had given one relation in both frequencies (@tab-cutoffs), so the count also depends on where the sample ends. With Shanghai priced in yuan the uncorrected ranks are the same. The rank is not used as evidence for or against a lost relation.

== Price Adjustment <sec-postbreak>

#let vm = rows("T15_vecm_pre_post").filter(r => r.frequency == "Daily" and r.currency == "USD" and r.calendar == "Nulls preserved" and r.headline == "true")
#let vm-row(window, series) = vm.find(r => r.window == window and r.series == series)
#let with-se(v, se) = [#fixed(v) (#fixed(se))]
*Headline result.* Q2 asks whether Shanghai's gain fell. The estimate goes from #fx("head_alpha_pre_daily") (standard error #fx("head_se_pre_daily")) before the closure to #fx("head_alpha_post_daily") (#fx("head_se_post_daily")) after it. The test statistic is $z = #fx("head_z_daily", d: 2)$ with a one-sided $p$-value of #fx("head_p_daily"), and the bootstrap gives #fx("head_boot_p_daily") with blocks and
#fx("head_boot_p_iid_daily") with single rows. A fall is not established. The gain after the closure does not differ significantly from zero either ($p = #fx("head_alpha_post_lr_p_daily", d: 2)$). With the lag order chosen by the SIC, the rule that the proposal had planned, the result is the same ($z = #fx("head_planned_z_daily", d: 2)$, $p = #fx("head_planned_p_daily", d: 2)$). Neither a fall nor a remaining gain can be shown, because the estimate after the closure is imprecise: the test would find even a complete loss of the gain in only about #fx("head_power_full_loss_pct_daily", d: 0) percent of samples (@sec-weiner).

@tab-postbreak-model shows the two models. The weight is the coefficient of each price in the gap, with that of Brent set to one. The range after a half-life is its 90 percent interval.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: (auto, 1fr, 1.6fr, 1fr, 1fr, 1.6fr, 1fr),
    align: (left,) + (center,) * 6,
    table.header(
      table.cell(rowspan: 2)[Price], table.cell(colspan: 3)[Before the closure], table.cell(colspan: 3)[After the closure],
      ..([Weight], [Gain (se)], [LR $p$], [Weight], [Gain (se)], [LR $p$]).map(strong),
    ),
    ..(("Brent", "Brent"), ("Shanghai", "Shanghai SC, USD"), ("WTI", "WTI")).map(s => (
      s.at(0), ..("Pre-war", "Post-break").map(w => { let r = vm-row(w, s.at(1)); (fixed(r.beta, d: 2), with-se(r.alpha, r.alpha_se), pval(r.lr_p)) }).flatten(),
    )).flatten(),
    ..{
      let pair = ("Pre-war", "Post-break").map(w => vm-row(w, "Shanghai SC, USD"))
      let whole(v) = table.cell(colspan: 3, v)
      (
        [Speed $rho$ (se)], ..pair.map(r => whole(with-se(r.rho, r.rho_se))),
        [Half-life, sessions], ..pair.map(r => whole[#fixed(r.half_life, d: 1) (#fixed(r.half_life_lo, d: 1) to #fixed(r.half_life_hi, d: 1))]),
      )
    },
    table.hline(),
  )),
  caption: [],
) <tab-postbreak-model>]

#assert(calc.abs(float(vm-row("Post-break", "Shanghai SC, USD").beta)) < 0.1 and float(vm-row("Post-break", "WTI").beta) < -0.9, message: "the gap after the closure is no longer mostly Brent against WTI")
#assert(("Brent", "Shanghai SC, USD", "WTI").all(s => float(vm-row("Pre-war", s).lr_p) < 0.05 and float(vm-row("Post-break", s).lr_p) > 0.05), message: "the likelihood-ratio tests of the headline model changed")
#let part-closed(w) = -float(vm-row(w, "Shanghai SC, USD").beta) * float(vm-row(w, "Shanghai SC, USD").alpha)
#assert(part-closed("Pre-war") > 0 and part-closed("Post-break") > 0 and nums.head_common_alpha_post_daily > 0 and nums.head_common_alpha_post_daily < nums.head_common_se_post_daily, message: "the text on the part of the gap that Shanghai closes, or on the gain with the earlier weights, changed")
*Size of the response.* A gain of #fx("head_alpha_pre_daily") means that, with the lagged changes held equal, Shanghai's price is expected to rise by about #fixed(100 * nums.head_alpha_pre_daily, d: 0) cents on the session after the gap was one dollar above its mean. Because Shanghai enters the gap with a weight of #fixed(vm-row("Pre-war", "Shanghai SC, USD").beta, d: 2), this closes #fixed(100 * part-closed("Pre-war"), d: 1) cents of that dollar. All three prices together close #fixed(-100 * float(vm-row("Pre-war", "Shanghai SC, USD").rho), d: 1) cents. After the closure Shanghai's part is #fixed(100 * part-closed("Post-break"), d: 1) cents.

*The two gaps differ.* Before the closure Shanghai has a weight of #fixed(vm-row("Pre-war", "Shanghai SC, USD").beta, d: 2), and after it #fixed(vm-row("Post-break", "Shanghai SC, USD").beta, d: 2). The gap after the closure is thus almost entirely Brent against WTI. A gain of zero with respect to that gap says little about whether Shanghai still returns to its own relation with the other two. The approximate half-lives are similar, #fixed(vm-row("Pre-war", "Shanghai SC, USD").half_life, d: 1) sessions before the closure and #fixed(vm-row("Post-break", "Shanghai SC, USD").half_life, d: 1) after it, but they belong to two different gaps. They do not show that one and the same gap closes as fast as before.

*Earlier relation held fixed.* If the weights from before the closure are used in both periods, the gain after it is #fx("head_common_alpha_post_daily") (#fx("head_common_se_post_daily")), with $z = #fx("head_common_z_daily", d: 2)$ and $p = #fx("head_common_p_daily", d: 2)$. The estimate then keeps the sign of an adjustment and is smaller than before. It is less than one standard error from zero, and the difference between the periods is not significant.

*Other specifications.* @fig-alpha-compare shows the gains for all #cnt("head_specs_daily") daily dollar specifications, with 95 percent intervals. The estimate after the closure is the lower one in every row. The test rejects in #cnt("head_rejected_daily") of them, all with fewer lagged changes than the headline. With the earlier weights held fixed, #daily-tests.held reject.

#{
  let daily = rows("T31_headline_test").filter(r => r.frequency == "Daily" and r.currency == "USD" and r.thin_post == "false")
  assert(daily.all(r => float(r.alpha_post) < float(r.alpha_pre)), message: "an estimate after the closure is no longer the lower one")
  let weekly = rows("T31_headline_test").filter(r => r.frequency == "Weekly" and r.currency == "USD").map(r => float(r.alpha_post) > float(r.alpha_pre))
  assert(weekly.contains(true) and weekly.contains(false), message: "the weekly estimates now all go in one direction")
  assert(nums.head_planned_p_daily > 0.05 and nums.head_planned_p_dropped_daily < 0.05 and nums.review_resid_clean_rejects == 0, message: "the planned rule or the residual check changed")
}
#block(breakable: false)[#figure(
  image("figures/F10_headline_comparison.svg", width: 100%),
  caption: [],
) <fig-alpha-compare>]

#let seven-lags = rows("T35_review_checks").find(r => r.check == "split_date" and r.arm == "shift +0" and r.k_ar_diff == "7")
#assert(seven-lags.reject == "true" and float(seven-lags.lb_p_pre) > 0.05 and float(seven-lags.lb_p_post) > 0.05 and float(rows("T35_review_checks").find(r => r.arm.starts-with("none (he")).lb_p_pre) < 0.05, message: "the residuals or the test at seven lagged changes changed")
These rejections are weak evidence. Without lagged changes, every change of Shanghai that follows from the last session has to appear in the gain, and this is where the clocks create the largest false gain (@fig-false-gain). The residuals of the specifications that reject are serially correlated, but so are those of the headline, so all these standard errors are doubtful. Of the #num("review_resid_specs") specifications #in-words("review_resid_clean") shows no serial correlation in its residuals, and in it the test does not reject. With seven lagged changes, an order that is not among the #num("review_resid_specs"), none is detected either, and the test rejects ($p = #fixed(seven-lags.p)$, @sec-adjustment-checks).

The lag order of the planned rule does not lead to a rejection when every day is kept ($p = #fx("head_planned_p_daily", d: 2)$). Without the day of the negative WTI price it does ($p = #fx("head_planned_p_dropped_daily")$).

#let (rolls, rolls-reject) = ("rolls", "rolls_reject").map(name => rows("T47_cutoffs").find(r => r.result == name))
=== Other Data and Other Models

// T31, T35: the headline rows, the row without the negative WTI price, and one row per check.
#let head31(frequency, currency, calendar: "Nulls preserved") = rows("T31_headline_test").find(r => r.headline == "true" and r.pre_calendar == calendar and r.frequency == frequency and r.currency == currency)
#let dropped31 = rows("T31_headline_test").find(r => r.frequency == "Daily" and r.currency == "USD" and r.pre_calendar == "Nulls preserved, day dropped" and r.transform == "USD levels" and r.k_ar_diff == "2")
#let review(check, arm) = rows("T35_review_checks").find(r => r.check == check and r.arm == arm and r.k_ar_diff == "2")
#let pair-se(v, se) = box(fixed(v) + "\u{a0}(" + fixed(se) + ")")
#let z05 = 1.6448
#let check-rows = {
  let from(name, r, white: false) = {
    let tail = if white { "_white" } else { "" }
    (name, pair-se(r.alpha_pre, r.at("se_pre" + tail)), pair-se(r.alpha_post, r.at("se_post" + tail)), float(r.at("z" + tail)))
  }
  let head = head31("Daily", "USD")
  (
    from([Headline test], head),
    from([#longdate("wti_negative_settlement"), dropped], dropped31),
    ([Earlier relation held fixed], pair-se(head.alpha_pre, head.se_pre), pair-se(head.alpha_post_c, head.se_post_c), float(head.z_c)),
    from([Standard errors of White], review("roll_days", "none (headline)"), white: true),
    from([Most active Shanghai contract], review("main_contract", "main contract SC0")),
    from([Dummies on all roll days], review("roll_days", "A every roll day")),
    from([Dummies on all roll days, negative day dropped], review("roll_days", "B every roll day, negative settlement day left out")),
    from([Dummies on the roll days of Brent and WTI], review("roll_days", "D Brent and WTI rolls only")),
    from([Dummies on Shanghai's roll days], review("roll_days", "C SC rolls only")),
    from([Dummies on all roll days, relations held fixed], review("roll_days", "A, vector held at the headline's")),
    from([Shanghai's measured roll gaps removed], review("roll_days", "SC measured gaps removed from its level")),
    from([Weekly data], head31("Weekly", "USD")),
    from([Shanghai priced in yuan], head31("Daily", "CNY")),
  )
}
// Which of the checks reject, as the text says: three of the six on roll days and no other.
#assert(check-rows.enumerate().filter(((i, r)) => r.at(3) > z05).map(((i, r)) => i) == (5, 6, 7), message: "the checks that reject are no longer the three with dummies on roll days")
#assert(rolls.final.trim(".0") == "6" and rolls-reject.final.trim(".0") == "3" and nums.first_rolls == 6 and nums.first_rolls_reject == 0, message: "the roll checks changed")
@tab-postbreak-checks varies one choice at a time and keeps the two lagged changes. The gains are per session, except in the weekly row, where they are per week, and in the last row, where they are in yuan per dollar of gap. A dummy is a variable with the value one on a single date. It takes that date out of the estimation without breaking the sequence of the others. The test rejects at 5 percent when $z$ exceeds #fixed(z05, d: 2).

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: (auto, 1fr, 1fr, auto, auto),
    align: (left,) + (center,) * 4,
    table.header([Check], [Before: gain (se)], [After: gain (se)], [$z$], [Rejects]),
    ..check-rows.map(r => (r.at(0), r.at(1), r.at(2), fixed(r.at(3), d: 2), if r.at(3) > z05 [Yes] else [No])).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-postbreak-checks>]

*Checks that agree.* Without the day of the negative WTI price the gain before the closure is larger and more precise, and the statistic comes closer to the critical value without passing it. Standard errors that allow for changing volatility lower the statistic. The most active Shanghai contract, weekly data and prices in yuan do not reject either. The weekly and yuan rows carry little weight, because their standard errors are larger than the gains they
measure.
#assert((head31("Weekly", "USD"), head31("Daily", "CNY")).all(r => float(r.se_pre) > calc.abs(float(r.alpha_pre)) and float(r.se_post) > calc.abs(float(r.alpha_post))), message: "a weekly or yuan gain now exceeds its standard error")

*Roll days.* The three rejections come from the treatment of days with a change of contract. A series of front-month prices jumps on such a day because one contract replaces another. With a dummy on every roll day, or on those of Brent and WTI, the test rejects. With dummies on Shanghai's roll days only, it does not. With all roll days marked, the gain before the closure hardly changes, but the estimate after it falls and its standard error is much smaller. When the relation of each period is kept as in the headline, the
same dummies do not lead to a rejection, so the result depends on a relation estimated again on a short sample. At the earlier cutoff none of these six variants rejected. @sec-adjustment-checks gives the details.

=== Rolling Estimates <sec-rolling>

// T34 with the vector held: the windows that end before the closure against the estimate of the whole earlier period.
#let t34-before = rows("T34_alpha_rolling").filter(r => r.after_break == "false" and r.straddles_break == "false")
#let held-windows = {
  let v = t34-before.map(r => float(r.alpha_fixed)).sorted()
  let mid = calc.quo(v.len(), 2)
  assert(v.len() == nums.rolling_prewar_windows and calc.even(v.len()), message: "the windows before the closure changed")
  (n: v.len(), above: v.filter(x => x > nums.head_alpha_pre_daily).len(), median: (v.at(mid - 1) + v.at(mid)) / 2)
}
#let low-fixed = t34-before.filter(r => float(r.alpha_fixed) <= nums.rolling_last_alpha_fixed)
#assert(held-windows.above * 2 > held-windows.n and held-windows.median > 1.5 * nums.head_alpha_pre_daily, message: "most windows before the closure no longer lie above the estimate of the whole period")
#assert(low-fixed.len() == nums.rolling_prewar_below_last_fixed and low-fixed.filter(r => r.negative_day == "true").len() == 2 and low-fixed.len() == 3, message: "the low windows at the held vector no longer include exactly two with the negative day")
#assert(nums.rolling_last_alpha < nums.rolling_prewar_alpha_max and nums.rolling_last_alpha > nums.rolling_prewar_alpha_min and nums.rolling_last_alpha_fixed > nums.rolling_prewar_alpha_min_fixed)
The headline test compares one long window with one short one. As a further check, the same model is estimated on windows as long as the period after the closure, #num("rolling_width", digits: 0) sessions. The windows are laid back from the end of the sample #num("rolling_step", digits: 0) sessions apart, so that neighbors share half their data.

@fig-alpha-rolling shows each estimate at the end of its window. The upper panel estimates the relation again in each window, and the lower one keeps its weights from before the closure. The two vertical scales differ. The shaded band is the #num("rolling_level_pct", digits: 0) percent bootstrap interval from blocks of mean length #num("rolling_block", digits: 0), and the dotted lines are the interval from single draws.

#block(breakable: false)[#figure(
  image("figures/F05_alpha_rolling.svg", width: 82%),
  caption: [],
) <fig-alpha-rolling>]

*Relation estimated again.* The gain runs from #fx("rolling_prewar_alpha_min", d: 2) to #fx("rolling_prewar_alpha_max", d: 2) over the #num("rolling_prewar_windows", digits: 0) windows that end before the closure, and the band from blocks lies wholly above zero in #num("rolling_prewar_positive", digits: 0) of them. The window after the closure gives #fx("rolling_last_alpha"), with a band from #fx("rolling_last_lo") to #fx("rolling_last_hi"). In #num("rolling_prewar_below_last", digits: 0) of the
earlier windows the estimate is as low or lower.

*Relation held fixed.* The gain runs from #fx("rolling_prewar_alpha_min_fixed", d: 2) to #fx("rolling_prewar_alpha_max_fixed", d: 2) before the closure, and the last window gives #fx("rolling_last_alpha_fixed"), with a band from #fx("rolling_last_lo_fixed") to #fx("rolling_last_hi_fixed"). Only #num("rolling_prewar_below_last_fixed", digits: 0) of the earlier windows are as low or lower, and two of them contain the day of the negative WTI price. The estimate for the whole earlier period,
#fx("head_alpha_pre_daily"), is itself low for a window of this length: #held-windows.above of the #held-windows.n earlier windows lie above it, with a median of #fixed(held-windows.median, d: 2). Against windows of its own length the last one therefore looks somewhat lower than the headline comparison suggests.

*What the windows show.* The gain varied widely long before the closure, and the latest estimate lies within that variation. The windows overlap, so the points are not independent and cannot be used to test for a trend. One relation is imposed in every window, although the trace test does not support it (@sec-prewar). In so short a window a real fall cannot be distinguished from the variation that is there without one.

In sum, the gain is smaller after the closure in all #num("head_specs_daily") specifications of @fig-alpha-compare, and the main test does not establish a fall. The weekly estimates go in both directions and are very imprecise. Because the settlement times can create a gain by themselves, a fall would also not show that the market in Shanghai stopped reacting.

== Structural Breaks <sec-break-dates>

#let shift = rows("T26_closure_shift").filter(r => r.calendar == "Nulls preserved" and r.currency == "USD" and r.window == "from closure")
#let shift-near = shift.filter(r => r.baseline.starts-with("last"))
#let shift-all = shift.filter(r => r.baseline.starts-with("all"))
#assert(shift-near.all(r => float(r.p_sim) < 0.05) and shift-all.filter(r => r.frequency == "Weekly").all(r => float(r.p_sim) > 0.05) and shift-all.filter(r => r.frequency == "Daily").map(r => float(r.p_sim) < 0.05) == (false, true), message: "the tests of the shift changed")
#let bp-last = nums.bp_head_daily_t05_dates.split(",").last()
#let days-after = {
  let d(s) = { let p = s.split("-").map(int); datetime(year: p.at(0), month: p.at(1), day: p.at(2)) }
  (d(bp-last) - d(nums.break_date)).days()
}
#{
  let near = rows("T12_bai_perron").filter(r => r.break_date > "2025-12-31")
  assert(near.filter(r => r.trim == "0.05").len() == nums.bp_cells_t05 and near.filter(r => r.trim == "0.05").all(r => r.break_date > nums.break_date), message: "a 5 percent search no longer ends with a break after the closure")
  assert(near.filter(r => r.trim == "0.1").len() == nums.bp_cells_t10 and near.filter(r => r.trim == "0.1").all(r => r.break_date < nums.break_date) and near.filter(r => r.trim == "0.15").len() == 0, message: "a 10 or 15 percent search changed")
}

=== Shift at the Closure

// T26, one row per reading. In the headline cell: three baselines at two bandwidths, and the two sub-windows.
#let t26 = rows("T26_closure_shift")
#let shift-rows = t26.filter(r => r.currency == "USD" and r.calendar == "Nulls preserved")
#let shift60 = shift-rows.find(r => r.frequency == "Daily" and r.window == "from closure" and r.baseline == "last 250 rows" and r.lags == "60")
#let shift-window = ("from closure": "Full", "closure to ceasefire": "Early", "after ceasefire": "Late")
#let shift-base(b) = if b.starts-with("last ") { b.split(" ").at(1) } else { "All" }
#{
  assert(nums.cl_sub_psim_early_daily > 0.05 and nums.cl_sub_psim_early_weekly > 0.05 and nums.cl_sub_psim_late_daily < 0.05 and nums.cl_sub_psim_late_weekly < 0.05, message: "the comparisons before and after the ceasefire changed")
  assert(nums.first_shift_p > 0.05 and nums.first_shift_weekly_p > 0.05)
  // The other cells at the longer bandwidth: which of them do not reject.
  let miss(freq, lags, base) = t26.filter(r => r.window == "from closure" and r.frequency == freq and r.lags == lags and r.baseline == base and float(r.p_sim) >= 0.05).map(r => (r.currency, r.calendar))
  assert(miss("Daily", "60", "last 250 rows") == () and miss("Weekly", "12", "last 50 rows") == () and miss("Daily", "60", "all pre-war rows") == (("CNY", "Nulls preserved, day dropped"),) and miss("Weekly", "12", "all pre-war rows") == (("USD", "Nulls preserved"),), message: "the cells in which the shift is not detected changed")
  assert(nums.cl_sig_all_daily == nums.cl_sig_all_weekly and nums.cl_cells_daily == 4 and nums.cl_cells_weekly == 4)
  assert(nums.cl_placebo_max_shift_daily < nums.cl_shift_daily and nums.cl_placebo_max_shift_weekly < nums.cl_shift_weekly and -nums.cl_placebo_min_shift_weekly < nums.cl_shift_weekly, message: "a change at an earlier date is now larger than the closure's")
  assert(-nums.cl_placebo_min_shift_daily < nums.cl_shift_daily and nums.cl_shift_daily + nums.cl_placebo_min_shift_daily < 0.05, message: "the largest daily fall is no longer just below the closure's rise")
  assert(nums.cl_placebo_daily == 0 and nums.cl_placebo_first_weekly.starts-with("2020") and nums.cl_placebo_last_weekly.starts-with("2020"), message: "the earlier dates with a rise as large changed")
}
The mean of the gap between Brent and the other two prices can be compared before and after the known date. The gap is measured with the least-squares relation from before the closure (@sec-break-method), whose weights differ slightly from those of @tab-postbreak-model. The usual normal approximation cannot be trusted here: with a bandwidth of 60 lags it rejects in #fixed(100 * float(shift60.size_normal), d: 0) percent of simulated samples without any shift, where a correct test would reject in 5 percent. The $p$-values are therefore simulated (@sec-break-method).

Each row of @tab-shift is one comparison, with the shift in dollars per barrel. In the period column, Full is the whole time after the closure, and Early and Late are the times before and after the ceasefire. The base is the number of earlier rows, counted back from the closure, with which that period is compared, or all of them. The lags are the bandwidth of the standard error. The critical value of $|z|$ and the first $p$-value come from simulations, and the second $p$-value from
the normal approximation. The last column gives the share of earlier dates with a statistic at least as large in either direction.

#block(breakable: false)[#figure(
  text(size: 8pt, table(
    columns: 10,
    align: (left,) + (center,) * 9,
    table.header(
      repeat: true,
      [Freq.], [Period], [Base], [Lags], [Shift (\$/bbl)], [$z$], [Crit.],
      [Sim. $p$], [Norm. $p$], [Earlier dates (%)],
    ),
    ..shift-rows.map(r => (
      r.frequency, shift-window.at(r.window), shift-base(r.baseline), r.lags, fixed(r.shift, d: 2), fixed(r.z, d: 1), fixed(r.crit_05, d: 1),
      fixed(r.p_sim), pval(r.p_normal),
      if r.placebo_share_abs_z != "" { fixed(float(r.placebo_share_abs_z) * 100, d: 1) } else { "–" },
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-shift>]

*Size of the shift.* The gap is \$#fx("cl_shift_daily", d: 2) higher after #longdate("break_date"), than in the last 250 sessions before, and \$#fx("cl_shift_weekly", d: 2) higher than in the last 50 weeks. Every comparison of the whole later period with a recent base rejects at both bandwidths. Against all earlier rows the rise is smaller, \$#fx("cl_shift_all_daily", d: 2) and \$#fx("cl_shift_all_weekly", d: 2). It is then detected on daily data only at the longer bandwidth, and on weekly data at neither. The
gap had been lower in the last two years before the closure than in 2018 and 2019, and this makes the recent comparison the larger one.

*Before and after the ceasefire.* The early period has only #num("cl_sub_n_early_daily", digits: 0) sessions or #num("cl_sub_n_early_weekly", digits: 0) weeks and gives no precise estimate. After the ceasefire the shift is detected at both frequencies.

*Effect of the longer sample.* At the first cutoff the comparison with the last 250 sessions or 50 weeks rejected only at the shorter bandwidth. At the longer one the $p$-value was #fx("first_shift_p") on daily and #fx("first_shift_weekly_p") on weekly data. That the shift is now detected at both rests on the sessions added since.

*Other currencies and calendars.* With the longer bandwidth, 60 sessions or 12 weeks, the shift against the recent base is detected in all #num("cl_sig_recent_daily") daily and all #num("cl_sig_recent_weekly") weekly versions that vary the currency and the treatment of the negative WTI price. Against all earlier rows it is detected in #num("cl_sig_all_daily") of each four.

*Comparison with earlier dates.* The same comparison was made at #cnt("cl_placebo_n_daily") daily and #cnt("cl_placebo_n_weekly") weekly dates before the closure. The rise at the closure is larger than every rise among them, of which the largest are \$#fx("cl_placebo_max_shift_daily", d: 2) on daily and \$#fx("cl_placebo_max_shift_weekly", d: 2) on weekly data. On daily data the gap once fell by almost as much as it rose at the closure, \$#fixed(-nums.cl_placebo_min_shift_daily, d: 2). Relative to its standard error, a change as
large in either direction occurs at #fixed(100 * float(shift60.placebo_share_abs_z), d: 1) percent of the daily and #fixed(100 * nums.cl_placebo_abs_weekly, d: 1) percent of the weekly dates. The weekly rises of that size all lie between #longdate("cl_placebo_first_weekly"), and #longdate("cl_placebo_last_weekly"). Shifts like this one are rare but not unique to the closure.

*Meaning of the shift.* The gap is Brent less a weighted sum of the other two prices, with weights of #fx("bp_spread_daily_wti", d: 2) for WTI and #fx("bp_spread_daily_sc", d: 2) for Shanghai on daily data. A higher mean says that Brent rose against the two together, and it is not a statement about Shanghai alone. The gap also became noisier. Its standard deviation is #fx("cl_ratio_total_daily", d: 1) times that of the whole earlier period, and #fx("cl_ratio_daily", d: 1) times that of the earlier gap around the means of its regimes (90 percent interval
#fx("cl_ratio_lo_daily", d: 1) to #fx("cl_ratio_hi_daily", d: 1)).

=== Search for the Date

@fig-break-dates shows the gap with the dates that the search finds when it is not told the event. The green vertical lines are the breaks with a minimum regime of 5 percent of the sample, with their 90 percent intervals, and the horizontal lines are the regime means. The dashed lines are the candidate dates of @tab-chronology, and the markers at the top are the breaks with a minimum of 10 and 15 percent. The lower panel enlarges the months around and after the closure. The last break is on #iso-long(bp-last), #days-after days after the closure. All #num("bp_cells_t05") versions of the search with this minimum put the last break #num("bc_bp_after_min") to #num("bc_bp_after_max") days after the closure. With a minimum of 10 or 15 percent the period after the closure is too short to be found. At 10 percent all #num("bp_cells_t10") versions put the last break #num("bc_bp_before_min") to #num("bc_bp_before_max") days before the closure, near the latest date that this search allows, so it says little against a break at the closure. Simulated gaps without any shift also give a break near the closure in many cases once the noise rises as much as it did (@sec-break-calibration). The search is therefore compatible with a break at the closure but does not date one (@sec-break-details).

#block(breakable: false)[#figure(
  image("figures/F04_spread_breaks.svg", width: 82%),
  caption: [],
) <fig-break-dates>]

== The Band of Inaction <sec-band>

#let usd = band-delays("USD")
#let t33 = rows("T33_tar_comparison").filter(r => r.currency == "USD")
#let t32 = rows("T32_tar_postbreak").filter(r => r.currency == "USD" and r.arm == "Pre-war relation, centred at zero")
#let head33 = t33.find(r => r.headline_m == "true")
#let head32 = t32.find(r => r.headline_m == "true")
#assert(nums.tarpost_claim_headline == 1 and nums.tarpost_claim_headline_block == 1 and nums.tarpost_higher == nums.tarpost_delays and nums.tarpost_p_t_out > 0.05, message: "the outcome at the headline delay changed")
#assert(float(head32.p_wald_lags) < 0.05 and float(head32.p_wald_level) > 0.05 and float(head32.p_wald_intercept) > 0.05 and t32.all(r => r.ur_verdict == "I(0)"), message: "the component tests or the class of the gap changed")

*Threshold.* Q2b asks whether the band widened. At a delay of one session, the threshold is \$#fx("tarpost_lam_pre", d: 2) per barrel before the closure and \$#fx("tarpost_lam", d: 2) after it. The 90 percent intervals do not overlap, whether the residuals are drawn singly (\$#fx("tar_daily_lo", d: 2) to \$#fx("tar_daily_hi", d: 2) and \$#fx("tarpost_lo", d: 2) to \$#fx("tarpost_hi", d: 2)) or in blocks (\$#fx("tar_daily_lo_block", d: 2) to
\$#fx("tar_daily_hi_block", d: 2) and \$#fx("tarpost_lo_block", d: 2) to \$#fx("tarpost_hi_block", d: 2)). Fewer than #num("tar_unreliable_pct", digits: 0) percent of the draws had to be discarded in each case, so the intervals count as reliable. The rule for a wider band is therefore met at this delay, both in the part fixed in advance and in the condition added later. With the data to #longdate("original_cutoff"), it was not met there (@tab-cutoffs).

@fig-threshold-compare shows the thresholds at every delay, with single draws on the left and blocks on the right. A star marks a delay at which the rule is met, and a dotted bar an interval that is not reliable. The threshold after the closure is higher at all #num("tarpost_delays") delays, and the rule is met at #num("tarpost_claim") with single draws and at #num("tarpost_claim_block") with blocks.

#block(breakable: false)[#figure(
  image("figures/F11_threshold_comparison.svg", width: 95%),
  caption: [],
) <fig-threshold-compare>]

*What the wider band does not show.* The threshold marks the size of the gap at which the coefficients of the model change. It does not establish that smaller gaps are left uncorrected or that larger ones return. Four points limit the reading.

- The gap is more dispersed after the closure, with a standard deviation of \$#fx("tarpost_spread_sd", d: 2) against \$#fx("tarpost_prewar_spread_sd", d: 2) before it. The candidate thresholds are percentiles of the gap, so greater dispersion alone gives a higher threshold. The shift in the mean is not the reason, because the threshold is still \$#fx("tarpost_rc_lam", d: 2) when the new mean is subtracted.
- Only #num("tarpost_n_out") of the #num("tarpost_nobs") observations lie outside the band. There the slope is negative, as a return requires, but it does not differ significantly from zero ($p = #fx("tarpost_p_t_out", d: 2)$). A return from outside is detected at #num("tarpost_t_out_sig") delays, those of #delay-list(usd.revert) sessions.
- A model without a band is rejected at the headline delay ($p = #fx("tarpost_p_sup_wald")$). The difference between the regimes lies in the response to recent changes ($p = #fixed(head32.p_wald_lags)$) and not in the slope on the gap ($p = #fixed(head32.p_wald_level, d: 2)$), which is the part that a trading cost would affect.
- The threshold in yuan is higher as well, but it is not counted as evidence. At the delays that meet the rule on both sets of draws, no observation lies below the band (@sec-band-checks).

*Does the gap still return?* Taken as a whole, the gap after the closure is stationary by the rule of @sec-rules, in dollars and in yuan. In dollars the $p$-values are #pval(head32.adf_p) in the ADF, #pval(head32.pp_p) in the PP and #pval(head32.dfgls_p) in the DF-GLS test, and #fixed(head32.kpss_p, d: 2) in the KPSS test. The same rule calls the gap before the closure ambiguous (@sec-band-checks). The large gaps of the period did not last to its end. The threshold describes how the gap behaved in each period, and it is not a measured cost of trade.
