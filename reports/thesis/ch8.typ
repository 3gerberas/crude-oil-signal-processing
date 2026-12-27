#import "template.typ": num, cnt, longdate, nums, daily-tests, band-delays

// A number, from a cell or a key, to `d` decimals with the zeros kept and a real minus sign.
#let fixed(v, d: 3) = {
  let r = calc.round(float(v), digits: d)
  let parts = str(calc.abs(r)).split(".")
  let frac = if parts.len() > 1 { parts.at(1) } else { "" }
  (if r < 0 { "−" } else { "" }) + parts.at(0) + if d > 0 { "." + frac + "0" * (d - frac.len()) }
}
#let fx(key, d: 3) = fixed(nums.at(key), d: d)
#let pct(key, d: 1) = fixed(100 * nums.at(key), d: d)

// The Conclusion states these outcomes in words; fail the build if a rerun changes them.
#{
  assert(nums.head_p_daily > 0.05, message: "the headline test now rejects at 5 percent")
  assert(nums.hedge_brent_he_diff_lo < 0 and nums.hedge_brent_he_diff_hi > 0, message: "the Brent change in effectiveness now excludes zero")
  assert(nums.hedge_wti_he_diff_lo < 0 and nums.hedge_wti_he_diff_hi > 0, message: "the WTI change in effectiveness now excludes zero")
  assert(nums.tarpost_claim_headline == 1 and nums.tarpost_claim_headline_block == 1, message: "the rule for a wider band is no longer met at the headline delay")
  assert(nums.first_band_main_delay == 0, message: "the rule for a wider band was met at the earlier cutoff")
  assert(nums.cl_psim_daily < 0.05 and nums.first_shift_p > 0.05, message: "the shift of the mean changed at one of the cutoffs")
  assert(nums.fg_gain2_hi < nums.head_alpha_pre_daily, message: "the false gain now reaches the estimate")
  for key in ("bt_brent_unhedged_95_kupiec_p", "bt_wti_unhedged_95_kupiec_p", "bt_brent_unhedged_95_rise_kupiec_p", "bt_wti_unhedged_95_rise_kupiec_p") {
    assert(nums.at(key) < 0.05, message: "a 95 percent limit no longer fails: " + key)
  }
}

#heading(numbering: none)[Conclusion] <ch-conclusion>

#heading(level: 2, numbering: none, outlined: false)[General Conclusion] <sec-summary>

This thesis asked what the daily settlement prices of Brent, WTI and Shanghai crude can show about the relation between the three markets before and after the closure of the Strait of Hormuz in 2026. It treated the prices as three discrete-time series on the Shanghai sessions, measured the lag between them, tested the measurement on signals with a known answer, and then examined the adjustment of the prices, a hedge and loss limits.

*Alignment.* Among the eleven lags examined, the daily return of Shanghai has its largest correlation with the Brent return of the session before. The correlation is #fx("sig_brent_pre_one", d: 2) at a lag of one session and #fx("sig_brent_pre_zero", d: 2) on the same date before the closure, and #fx("sig_brent_post_one", d: 2) and #fx("sig_brent_post_zero", d: 2) after it. WTI gives the same picture. No change of the contrast between the two lags is detected at the closure, but the interval for Brent, from #fx("sig_brent_change_low", d: 2) to #fx("sig_brent_change_high", d: 2), leaves room for a moderate one.

*Reliability.* The program finds planted delays and reproduces the contrast that two clocks must give. One artificial price, read at the settlement times of the two exchanges, puts the largest correlation at one session when the Shanghai settlement is an average over the day. The lag by itself is therefore no evidence that Shanghai reacts late to the Atlantic markets. The model gives less correlation at two sessions than the data show, so it does not explain the whole profile.

*Exposure.* A hedge with Brent futures, valued at the daily settlements, removed #pct("hedge_brent_pre_he") percent of the variance of Shanghai's return before the closure and #pct("hedge_brent_post_he") percent after it. No fall is detected. The share is small in both periods because it equals the square of the same-date correlation, which is low. The settlement times are a possible reason for that, and daily data do not show whether they are the only one.

*Adjustment.* The model reproduces the gain of Shanghai that an earlier study published for weekly data. In the main model Shanghai's gain, the change of its price in dollars for each dollar of the gap on the day before, is #fx("head_alpha_pre_daily") before the closure and #fx("head_alpha_post_daily") after it. The main test does not establish a fall (#box[$p = #fx("head_p_daily")$]), and it has little power in so short a period. With the lag rule of the proposal the answer is the same (#box[$p = #fx("head_planned_p_daily", d: 2)$]), but without the day of the negative WTI price that rule gives a fall (#box[$p = #fx("head_planned_p_dropped_daily")$]). The gap is estimated again in each period, and after the closure Shanghai has almost no weight in it. With the earlier weights kept, the gain after the closure is #fx("head_common_alpha_post_daily") (#box[$p = #fx("head_common_p_daily", d: 2)$]).

*Settlement times and the gain.* In simulated prices in which Shanghai never adjusts, the settlement times create a gain between #fx("fg_gain2_lo") and #fx("fg_gain2_hi") in the settings that count by the rule fixed before the run. The range does not include the estimate, so by that rule the settlement times alone are not shown to produce it. Under a wider rule the range practically reaches the estimate but stays just below it. Without the day of the negative WTI price the estimate is higher, and the comparable false gain is only about a third of it. The settlement times can thus create a gain of this order by themselves. Daily prices do not identify how much of the estimate comes from them.

#assert((nums.split_rank_pre_daily, nums.split_rank_post_daily, nums.split_rank_pre_weekly, nums.split_rank_post_weekly) == (3, 3, 3, 0), message: "the ranks named in the Conclusion changed")
*Number of relations.* The trace test finds three relations on daily data both before and after the closure. On weekly data it finds three before and none after it. The count changes with the lag order, the critical values and the end of the sample, so there is no clear answer to the first question of the proposal.

*Size of the gaps.* After the closure the gap between Brent and Shanghai, in dollars, was wide on far more days. The mean of the gap between the three prices was \$#fx("cl_shift_daily", d: 2) per barrel higher than in the last 250 sessions before the closure, and the estimated threshold of the band model rose from \$#fx("tarpost_lam_pre", d: 2) to \$#fx("tarpost_lam", d: 2). A search that is not told the event is compatible with a break at the closure but does not date one. With the data to #longdate("original_cutoff"), the higher mean was detected at only one of two bandwidths, and the rule for a wider band was not met at the headline delay. The evidence for both is stronger with the data to #longdate("sample_end"). That extension was decided after the first results were known. It is therefore exploratory, and the evidence is weaker than the $p$-values and intervals suggest.

*Risk.* A loss limit at 95 percent, set before the closure, should have been exceeded by an unhedged buyer on about #fixed(nums.bt_brent_unhedged_95_rise_expected, d: 0) of the #cnt("hedge_brent_post_nobs") days in the Brent sample. It was exceeded on #cnt("bt_brent_unhedged_95_rise_hits"). For a holder, the side that was examined first, it was exceeded on #cnt("bt_brent_unhedged_95_hits"). A rise in volatility of the observed size would by itself give almost as many.

Whether the closure fragmented the market stays open. The gaps became larger in dollars and more volatile. The estimated relation of the returns is close to the earlier one, with a wide interval for the change, and the gap between the three prices is stationary after the closure by the rule used here, which had called it ambiguous before. The general objective was met, with the question of fragmentation left open. The thesis shows what daily settlements can establish about the three prices, and it shows which question they cannot answer.

#heading(level: 2, numbering: none, outlined: false)[Research Contributions] <sec-contribution>

The engineering result is a tested way to measure a lag between two records whose clocks differ. It consists of the program, its checks on signals with a known answer, and the simulations of what the clocks create alone. The findings on the oil prices are what it gives when it is applied to them.

+ *A tested measurement of the lag.* The lagged correlation is computed on valid rows only, the two lags are compared on the same dates, and the program is checked on planted delays, on two clocks and on the coverage of its intervals. The check on coverage found that intervals from records as short as the one after the closure are too narrow, and the text says so.
+ *A simulation of what the clocks can create.* A model of the settlement windows reproduces the peak of the lag profile without any late reaction, though not its value at two sessions. A second simulation shows that the same clocks create an adjustment gain where there is none. The studies of the adjustment of Shanghai reviewed here do not report such a check. The lag itself is not a new finding, because #cite(<palao2020leadership>, form: "prose") had reported it for the years 2018 to 2020.
+ *A link between lag and hedge.* On the same rows the effectiveness of the fitted daily hedge equals the squared correlation at lag zero. This is a known identity, and it is used here to connect the timing of the records with the result of a Brent hedge of Shanghai crude.
+ *A reproducible comparison across the closure.* The original hypotheses are examined by the rules fixed in advance, and every later change to these rules is listed (@sec-posthoc). All specifications are reported, and the main results are given at two cutoff dates. The current results are rebuilt from the archived data by one program. The results at the earlier date are the ones computed then and kept, except the contrast between the lags, which is computed from the present record cut off at that date.

#heading(level: 2, numbering: none, outlined: false)[Limitations] <sec-limitations>

*Daily data.* No prices from within the day were available. The lag is measured in sessions, and a late reaction of a few hours cannot be separated from the difference between the settlement times. The volume within the Shanghai session and the timing of the news are assumed in the simulation.

*Short period.* There are #cnt("desc_n_post") sessions after the closure and #cnt("desc_n_post_weekly") weekly observations. The main test would detect a complete loss of the gain in only about #num("head_power_full_loss_pct_daily", digits: 0) percent of samples. The check on simulated records of this length found that nominal 90 percent intervals of the contrast hold the true value in only #fixed(100 * nums.ctl_covers_post, d: 0) percent of the cases, so the intervals for this period are probably too narrow. The period also mixes the closure, a ceasefire, a partial reopening and new losses of output.

*Choices made after results were known.* The analysis of the lag, the later cutoff date, the test of a higher mean, the condition on the reliability of the band, the count of wide gaps, the comparison with higher volatility and the losses of a buyer were all added after the planned analysis or after its results were known. @sec-posthoc gives the full list.

#let (roll-variants, roll-rejects) = ("rolls", "rolls_reject").map(name => fixed(csv("tables/T47_cutoffs.csv", row-type: dictionary).find(r => r.result == name).final, d: 0))
*Model.* The price model assumes one relation between the prices, although the test before the closure finds three on daily and on weekly data. The result depends on the number of lagged changes: #cnt("head_rejected_daily") of #cnt("head_specs_daily") daily dollar specifications reject, and #daily-tests.held do so when the earlier relation is used in both periods. It also depends on the roll days: #roll-rejects of #roll-variants ways of treating them lead to a rejection.

*Measurement.* The roll dates of Brent and WTI are computed from the rules of the exchanges and not observed. Shanghai prices are converted at a rate quoted in New York. A futures price stands in for the cost of a cargo, and freight and insurance are not measured.

*One event.* There is one closure and no market that was left unaffected. The results describe what changed at that time and do not show that the closure was the cause.

#heading(level: 2, numbering: none, outlined: false)[Future Work] <sec-future>

*Prices within the day.* Brent and Shanghai prices read at the same moment would address the question this thesis leaves open. They would show whether the lag of one session disappears when the clocks agree, and whether a delay of minutes or hours remains.

*A synchronous hedge.* With the same data the hedge could be valued at one common time. A comparison with the daily result would show how much of the remaining variance depends on the times at which the position is valued. Both values matter to a buyer, because the futures are settled at the times of their own exchange.

*A longer record.* More data after the closure would allow the ceasefire, the reopening and the later losses of output to be studied separately. The end of the sample and the rules should be fixed before the prices are seen.

*Costs of trade.* Freight and insurance rates for the same dates could show whether the estimated band follows the cost of moving oil.

*Loss limits that adapt.* Limits that are updated every day could be compared with the fixed ones over several periods of stress.
