#import "template.typ": ph, phnote, phcite, phref, phfig, phtab, phcode, phs, num, cnt, longdate, nums, band-post, band-delays, delay-list, daily-tests, half-lives

// A number to `d` decimals with the zeros kept, minus sign included (as in ch1.typ and ch7.typ).
#let fixed(v, d: 3) = {
  let x = if type(v) == str { float(v) } else { v }
  let r = calc.round(x, digits: d)
  let parts = str(calc.abs(r)).split(".")
  let frac = if parts.len() > 1 { parts.at(1) } else { "" }
  (if r < 0 { "−" } else { "" }) + parts.at(0) + "." + frac + "0" * (d - frac.len())
}
#let fx(key, d: 3) = fixed(nums.at(key), d: d)

// The returns beyond the 99 percent quantile after the closure, refiner's tail, Brent, unhedged (as in ch7.typ).
#let tail99 = csv("../thesis/tables/T19_var_es.csv", row-type: dictionary).find(r => (
  r.arm == "roll days dropped" and r.hedge == "Brent" and r.sample == "Post-break" and r.side == "price rise"
    and r.position == "unhedged" and r.level == "99"
)).tail

// The summary states these outcomes in words; fail the build if a rerun changes them.
#{
  assert(nums.at("head_p_daily") > 0.05, message: "the headline test now rejects at 5 percent")
  assert(nums.at("tarpost_higher") == nums.at("tarpost_delays"), message: "the threshold is no longer higher at every delay")
  assert(nums.at("tarpost_claim_headline") == 0, message: "the widening claim now stands at the headline delay")
  assert(nums.at("tarpost_widened_headline") == 1 and nums.at("tarpost_widened_headline_block") == 0, message: "the non-overlap at the headline delay moved")
  assert(nums.at("tarpost_p_t_out") > 0.05, message: "a mean-reverting outer regime now appears at the headline delay")
  assert(nums.at("hedge_brent_he_diff_lo") < 0 and nums.at("hedge_brent_he_diff_hi") > 0, message: "the Brent change in effectiveness now excludes zero")
  assert(nums.at("hedge_wti_he_diff_lo") < 0 and nums.at("hedge_wti_he_diff_hi") > 0, message: "the WTI change in effectiveness now excludes zero")
  assert(nums.at("bt_brent_unhedged_99_kupiec_p") > 0.05 and nums.at("bt_brent_unhedged_99_binom_p") > 0.05, message: "the holder's 99 percent Brent cell now rejects")
  assert(nums.at("bt_wti_unhedged_99_binom_p") > 0.05, message: "the holder's 99 percent WTI cell now rejects")
  assert(nums.at("bt_brent_unhedged_95_rise_es_extra_usd_lo") > 0, message: "the refiner's extra ES no longer excludes zero")
  assert(nums.at("split_rank_post_daily") >= 1 and nums.at("split_rank_ra_post_daily") >= 1, message: "the daily rank after the closure is now zero")
  let t15 = csv("../thesis/tables/T15_vecm_pre_post.csv").slice(1).filter(r => (
    r.at(0) == "Daily" and r.at(1) == "USD" and r.at(2) == "Nulls preserved" and r.at(29) == "true"
  ))
  let lr(w, s) = float(t15.find(r => r.at(3) == w and r.at(13) == s).at(19))
  assert(lr("Pre-war", "Brent") < 0.05 and lr("Pre-war", "WTI") < 0.05, message: "Brent or WTI is now weakly exogenous before the closure")
  assert(lr("Post-break", "WTI") < 0.05 and lr("Post-break", "Brent") > 0.05, message: "the pattern of adjustment after the closure changed")
  let t32 = csv("../thesis/tables/T32_tar_postbreak.csv").slice(1).filter(r => r.at(0) == "Pre-war relation, centred at zero" and r.at(3) == "USD")
  let revert = t32.filter(r => float(r.at(43)) < 0.05)
  assert(revert.len() == nums.at("tarpost_t_out_sig") and revert.filter(r => float(r.at(25)) < -1).len() == 1, message: "the reverting dollar delays no longer include exactly one slope below minus one")
}

#heading(numbering: none)[Conclusion] <ch-conclusion>

#heading(level: 2, numbering: none, outlined: false)[General Conclusion] <sec-summary>

#include "answer.typ"

The economic question was whether the closure fragmented the crude oil market. The evidence leaves the question open. In the main daily
dollar model Shanghai's estimated response to the spread, the weighted gap between the three prices, fell from #fx("head_alpha_pre_daily") before the
split on #longdate("break_date"), to #fx("head_alpha_post_daily") after it. The second value says little about Shanghai, however, because the spread of the later period is almost entirely Brent against WTI. Nor does the test detect the decline (#box[$p = #fx("head_p_daily")$]): with
only seven months of prices after the closure it would detect even a complete loss of the response in only about #num("head_power_full_loss_pct_daily", digits: 0) percent of samples.

Other readings of the same days do not settle the matter. Of the #cnt("head_specs_daily") daily dollar models tried, #cnt("head_rejected_daily") do detect a fall, or #cnt("review_resid_rejects_white") with standard errors that allow for changing volatility. The lag rule of the proposal detects one only if the day on which WTI settled below zero is left out. With the pre-war relation used in both periods, so that both measure the same spread, only #daily-tests.held do, and Shanghai's estimated response after the closure is then positive in every model. With a relation of its own in each period, the spread closed faster after the closure in #half-lives.faster of the models, but that spread is mostly Brent against WTI, and a relation fitted to so few days tends to look stable (@sec-postbreak).

#let as-word(n) = ("no", "one", "two", "three").at(n)
#assert(nums.split_rank_pre_daily == 3 and nums.split_rank_post_daily == 1, message: "the trace ranks before and after the closure changed")
On the daily data the trace test selects #as-word(nums.split_rank_pre_daily) long-run relations between the three prices before the closure and #as-word(nums.split_rank_post_daily) after it. A lower number is what
the first hypothesis predicts, but a shorter sample tends to give a lower number even if nothing changed, and the first number is two with critical values for
prices without a trend (@sec-rank-results).

The gap between Brent and Shanghai crude was wide far more often after the closure. It was larger than \$#fx("desc_gap_usd_wide", d: 2) on #calc.round(nums.desc_gap_usd_wide_pct_post) percent of the days, against 5 percent of the days before, a count added after the other results were known. A stretch of 2022 came close to this share, however, and as a share of the oil price wide gaps were more frequent in 2020 than after the closure. They also continued after the memorandum to open the Strait. In any case a wide gap does not show that gaps stopped closing. The thesis speaks of fragmentation only if the tests
find no long-run relation after the closure and no return of the spread even outside the band of inaction. Only the strictest reading gives both, and the spread of the pre-war relation still tests as one that returns. This rule cannot tell, however, whether Shanghai alone drifted away while Brent and WTI stayed tied, and some of the results
would fit that (@sec-fragmentation-evidence).

The tests for a shift in the spread and for a wider band do not settle the question either. The average daily spread was higher
after the closure than in the last 250 sessions before it, but in dollars not detectably higher than over the whole pre-war period
(@sec-break-dates). The estimated threshold rose at all #cnt("tarpost_delays") delays, from
\$#fx("tarpost_lam_pre", d: 2) to \$#fx("tarpost_lam", d: 2) per barrel at the headline delay. The criterion for a wider band is met at #cnt("tarpost_claim") of these delays or at #cnt("tarpost_claim_block"), depending on how the residuals are
resampled, but not at the headline delay. At several of these delays, moreover, the data after the closure do not show that there is a band at all, and at the two where the case holds up best, #delay-list(band-delays.kept-block) days, no return from outside the band is detected. A higher threshold therefore does not establish a wider band (@sec-band).

The clearest result concerns daily losses. A 95 percent loss limit should be exceeded on about one day in twenty. The limits
estimated before the war were exceeded too often after the closure, for buyers and holders alike, mostly because volatility rose, so the result concerns risk and not
the link between the prices (@sec-var). A Brent hedge removed only a small
share of the daily variance in either period, perhaps partly because Shanghai and Brent settle at different hours, and the variance it left, which measures the basis risk,
roughly tripled, as the unhedged variance did (@sec-effectiveness). One episode cannot show whether this
failure is specific to the closure or common to fixed limits under stress.

#heading(level: 2, numbering: none, outlined: false)[Research Contributions] <sec-contribution>

The work contributes a measurement procedure and a set of comparisons against which to interpret it.

+ *A timing check.* The program compares the same Shanghai return with two observations of an Atlantic channel on matched dates. It checks the sign of a planted delay and reconciles the unshifted calculation with the hedge regression. This supplies a testable explanation for part of the low daily association, while the economic mechanism remains open.

+ *A reproducible baseline.* Earlier studies disagree on whether Shanghai crude adjusts. Because this
  thesis runs the same model over several calendars, frequencies and sample windows, it can show which
  features of that adjustment survive a change in the data or the inference. The weekly
  dollar replication recovers it, for example, but whether it is significant depends on
  how serial dependence is handled (@sec-reconciliation).
+ *A comparison on two definitions of the spread.* The comparison across the closure is made twice, once with a
  relation estimated in each period and once with the pre-war relation held fixed. This helps to tell a change in the response from one in the spread: #cnt("head_rejected_daily") of the #cnt("head_specs_daily") daily dollar models detect a fall in the first form and #daily-tests.held in the second.
+ *An assessment of daily exposure.* The hedge and the loss limits are compared across the same split date,
  which connects the price relation to a buyer's exposure. The change in the share of variance that the hedge
  removes is statistically inconclusive. In an exploratory analysis, the pre-war loss limits were exceeded too often for that buyer.
+ *Tested programs.* The trace and likelihood-ratio tests, the two searches for breaks, the threshold model and the coverage tests were written for this thesis. Each was
  checked on data with a known answer, such as a simulated series with a break planted at a chosen date (@sec-software), and can be applied to other sampled signals.

#heading(level: 2, numbering: none, outlined: false)[Limitations] <sec-limitations>

*Measurement resolution.* The correlation experiment was added after the November 8 analysis deadline and after the primary results were known (@sec-posthoc). Its lags, masks and interval estimates are exploratory. Intraday timestamps and trading costs would be required to test whether any earlier movement could have been acted on.

*Sample length and timing.* The sample after the closure is short, with #num("split_n_post_daily", digits: 0) daily and
#num("split_n_post_weekly", digits: 0) weekly observations, and the standard error of Shanghai's coefficient rises from
#fx("head_se_pre_daily") to #fx("head_se_post_daily"), which is why the main test has so little power (@sec-weiner). The window pools the closure, the partial reopening and the memorandum, whose effects may have
differed, but the period before the ceasefire is too short for a precise estimate on its own, and the
weekly data after the closure cannot support the threshold model.  The break searches are imprecise even for the documented invasion of Ukraine (@sec-validation).

*Model choice.* The headline comparison imposes one relation in each period, as the replication does, although the pre-war
trace test finds #as-word(nums.split_rank_pre_daily) on daily data, or two with critical values for prices without a trend. If there is more than one, Shanghai's coefficient covers only its response to the imposed spread, and the comparison was not repeated with two. The weights, estimated separately in each period, move with the lag order after the closure and, before it, with the day of the negative WTI price. The shorter lag orders
that detect a fall leave serial correlation in the pre-war Shanghai residuals, but the headline model
fails the same diagnostic (#box[$p = #num("review_lb_pre_headline", digits: 4)$]). With #num("review_highest_order", digits: 0) lags the diagnostic does not detect serial correlation, and the test then lies at the
5 percent line, on one side with the day of the negative WTI price and on the other without it. The pre-war threshold often lies at the trimming bound and moves with the delay, the currency and the treatment of that day.

*Measurement.* The exchange listing shows the #cnt("roll_switches_sc") Shanghai contract switches directly, whereas
the Brent and WTI roll dates have to be computed from the exchanges' rules (@app-roll-dates). Shanghai's estimated pre-war adjustment is #fx("review_roll_none_alpha_pre") on traded prices,
#fx("review_roll_a_alpha_pre") with indicators for all three markets and
#fx("review_roll_c_alpha_pre") with indicators for Shanghai roll days alone, and it is no longer positive (#fx("review_roll_gaps_alpha_pre")) once the measured price gaps at contract changes are taken out. The threshold analysis retains the price gaps at contract rolls. Thin trading, different settlement times and conversion at a New York exchange rate
complicate the daily comparison. In yuan there is no clear baseline from which to measure a
fall, because the pre-war adjustment is not distinguishable from zero
(#fx("head_alpha_pre_cny_daily"), standard error #fx("head_se_pre_cny_daily"), in yuan units).

*Exposure and forecasts.* The risk results use Shanghai futures as a proxy for a buyer's physical cost and convert losses to
dollars at one pre-war price of \$#fx("var_ref_price", d: 2) per barrel. The Shengli spot series used
by #cite(<di2021shanghai>, form: "prose") was unavailable. The unhedged buyer's 99 percent shortfall on the post-closure Brent
sample averages just #tail99 returns, and at any level a resampled loss cannot exceed the worst one observed. The backtest evaluates fixed limits, and its independence test compares
adjacent retained observations even across a roll date.

*Decisions made during analysis.* The internal proposal fixed the split and the
one-sided test. The headline comparison keeps the replication's lag order, which was chosen after a
preliminary run on the replication panel, and the interval reliability check was added later
(@sec-posthoc). The count of wide gaps between Brent and Shanghai crude and the comparison of the breaches with the rise in volatility were added after the original results were known. The analysis of a buyer's losses was added on November 11, 2026, although no new analysis was to be run after November 8, so it broke
the thesis's own rule. Two informal checks are outside the reproducible analysis and are not used as evidence. The first suggests that Shanghai and Brent move together
more closely over a week than over a day, so the daily results may understate a longer hedge. The second found that fixed limits also failed in
two stress periods before the war.

#heading(level: 2, numbering: none, outlined: false)[Future Work] <sec-future>

*Simultaneous sampling.* Recompute returns from intraday quotes over identical clock intervals. Compare the resulting shift profile with the settlement profile under the same roll mask. A smaller peak at one session would support an explanation based on observation times.

*A direct test of Shanghai.* A test of whether the gap between Brent and Shanghai alone returns to its level, before and after the closure, would address the separation of Shanghai, which the three-price models leave open.

*A longer sample.* With more data the phases of the disruption could be estimated separately and the stability of
the parameters tested directly, for example with the test of #cite(<seo1998tests>, form: "prose").
The phases and the lag rule should be specified before estimation. Extending the endpoint alone would
give more weight to conditions after the memorandum.

*Costs and benchmarks.* Freight and war-risk insurance costs for the
same dates could show whether the estimated threshold reflects arbitrage costs. A Gulf benchmark with stable
delivery rules could test Shanghai as a proxy for a
buyer's cost.

*Updated loss limits.* A reproducible backtest could compare fixed and updated limits over several stress periods. Daily and weekly
hedges on matched calendars would separate the effect of settlement timing from that of the hedge.
