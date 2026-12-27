#import "template.typ": num, cnt, longdate, commas, nums, band-delays, delay-list, daily-tests, half-lives, or-none, in-words

// Continuation of Chapter 4: hedge, loss limits, discussion and findings.
// A number, from a cell or a key, to `d` decimals with the zeros kept and a real minus sign.
#let fixed(v, d: 3) = {
  let r = calc.round(float(v), digits: d)
  let parts = str(calc.abs(r)).split(".")
  let frac = if parts.len() > 1 { parts.at(1) } else { "" }
  (if r < 0 { "−" } else { "" }) + parts.at(0) + if d > 0 { "." + frac + "0" * (d - frac.len()) }
}
#let fx(key, d: 3) = fixed(nums.at(key), d: d)
#let pct(v, d: 1) = fixed(100 * float(v), d: d)
#let rows(file) = csv("tables/" + file + ".csv", row-type: dictionary)
#let period-name(p) = if p == "Pre-war" [Before] else [After]
#let pval(v) = if float(v) < 0.001 { "<0.001" } else { fixed(v) }

== Hedging Results <ch-risk>

=== Hedge Ratio and Effectiveness <sec-effectiveness>

#let t18-all = rows("T18_hedge_ratios")
#let main-arm = "roll days dropped"
#let arm18(hedge, arm, sample) = t18-all.find(r => r.hedge == hedge and r.arm == arm and r.sample == sample)
#let t18 = t18-all.filter(r => r.arm == main-arm and r.sample in ("Pre-war", "Post-break"))
#let cell18(hedge, sample) = t18.find(r => r.hedge == hedge and r.sample == sample)
#let zero-lag(hedge, sample) = float(rows("T37_lag_profile").find(r => r.mask == "Base" and r.lag == "0" and r.channel == hedge and r.period == sample).r)
#assert(t18.len() == 4 and t18.all(r => calc.abs(calc.pow(zero-lag(r.hedge, r.sample), 2) - float(r.effectiveness)) < 1e-9), message: "the effectiveness no longer equals the squared correlation at lag zero")
#assert(t18.filter(r => r.sample == "Post-break").all(r => float(r.he_diff_lo) < 0 and float(r.he_diff_hi) > 0), message: "an interval of the change in effectiveness excludes zero")
#assert(t18.all(r => float(r.he_hi) < 0.1), message: "an interval of the effectiveness now reaches a tenth")

*Returns used.* A return is left out if Shanghai or the futures contract of the hedge changes its contract on that day. Brent and WTI change on different dates, so the two hedges use slightly different days, and even the unhedged Shanghai returns differ between them. @tab-returns counts the returns that remain and the days that were dropped. A second version, called unadjusted, keeps the days with a change of contract. The
#in-words("hedge_wti_pre_dropped_undefined") undefined WTI returns around the negative price are missing from both versions and are not counted as roll days.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 6,
    align: (left, left) + (center,) * 4,
    table.header(
      table.cell(rowspan: 2)[Hedge], table.cell(rowspan: 2)[Version], table.cell(colspan: 2, align: center)[Before the closure], table.cell(colspan: 2, align: center)[After the closure],
      ..([Returns], [Rolls dropped], [Returns], [Rolls dropped]).map(strong),
    ),
    ..("Brent", "WTI").map(hedge => ((main-arm, [Roll days dropped]), ("unadjusted", [Unadjusted])).map(((arm, label)) => {
      let (pre, post) = ("Pre-war", "Post-break").map(s => arm18(hedge, arm, s))
      (hedge, label, commas(pre.nobs), pre.dropped_rolls, commas(post.nobs), post.dropped_rolls)
    })).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-returns>]

*Ratios.* @tab-ratios gives the hedge ratios and the share of the variance that the hedge removes. $C(0)$ is the correlation on the same dates from @fig-lag-profile. Its square is the hedge effectiveness (HE) of @eq-identity, which links the hedge to the lag analysis.

#block(breakable: false)[#figure(
  text(size: 9.5pt, table(
    columns: 8,
    align: (left, left) + (center,) * 6,
    table.header([Futures], [Period], [Returns], [Ratio (se)], [90% interval], [$C(0)$], [HE], [90% interval]),
    ..t18.map(r => (
      r.hedge, period-name(r.sample), commas(r.nobs), [#fixed(r.ratio) (#fixed(r.se))], [#fixed(r.ratio_lo) to #fixed(r.ratio_hi)],
      fixed(zero-lag(r.hedge, r.sample)), fixed(r.effectiveness), [#fixed(r.he_lo) to #fixed(r.he_hi)],
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-ratios>]

*Before the closure.* A hedge with Brent futures removes #pct(nums.hedge_brent_pre_he) percent of the variance of Shanghai's daily return, and a hedge with WTI futures #pct(nums.hedge_wti_pre_he) percent. The best ratio for Brent is #fx("hedge_brent_pre_ratio"), so a holder of one dollar of Shanghai crude would sell only about #pct(nums.hedge_brent_pre_ratio, d: 0) cents of Brent futures, and a buyer would buy as much.

*After the closure.* The ratio of Brent is #fx("hedge_brent_post_ratio") and the share removed is #pct(nums.hedge_brent_post_he) percent. For WTI they are #fx("hedge_wti_post_ratio") and #pct(nums.hedge_wti_post_he) percent. Question Q3 expected a fall in effectiveness. The estimates rise a little instead.

=== Change at the Closure <sec-held>

#let var-factor(hedge, col) = float(arm18(hedge, main-arm, "Post-break").at(col)) / float(arm18(hedge, main-arm, "Pre-war").at(col))
#{
  for r in t18-all.filter(r => r.sample == "Post-break") {
    assert(float(r.he_diff_lo) < 0 and float(r.he_diff_hi) > 0 and float(r.he_diff) < 0, message: "an interval of the change in effectiveness excludes zero, or the estimate now falls")
  }
  for hedge in ("Brent", "WTI") {
    let post = arm18(hedge, main-arm, "Post-break")
    assert(float(post.he_prewar_ratio) < float(post.effectiveness), message: "the earlier ratio no longer removes less than the later one")
  }
}
A ratio fitted after the closure shows what a hedge could have done with hindsight. A buyer who had fixed the ratio before the closure carried the earlier one into it. @tab-change therefore gives the HE in both periods and, in the column headed "HE, earlier ratio," the effectiveness after the closure of the ratio from before it. The fall is the value before the closure less the value after it, with its 90 percent interval. The last column, "No fall," is the share of the
bootstrap samples in which that difference is zero or below.

#block(breakable: false)[#figure(
  text(size: 8.5pt, table(
    columns: (auto, auto, auto, auto, 1fr, auto, auto, auto),
    align: (left, left) + (center,) * 6,
    table.header(
      [Hedge], [Version], [HE before], [HE after], [HE, earlier ratio], [Fall], [Interval], [No fall (%)],
    ),
    ..t18-all.filter(r => r.sample == "Post-break").map(r => {
      let pre = arm18(r.hedge, r.arm, "Pre-war")
      (
        r.hedge, if r.arm == "unadjusted" { [Unadjusted] } else { box[Roll days dropped] },
        fixed(pre.effectiveness), fixed(r.effectiveness), fixed(r.he_prewar_ratio), fixed(r.he_diff),
        box(fixed(r.he_diff_lo) + " to " + fixed(r.he_diff_hi)),
        fixed(100 * float(r.he_diff_share_le0), d: 0),
      )
    }).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-change>]

*Change in effectiveness.* The estimates rise in every row, so the fall is negative, but every interval includes zero. No fall is detected, and no rise is established, with the roll days dropped or kept. The Brent ratio from before the closure removes #pct(nums.hedge_brent_post_he_prewar_ratio) percent of the variance after it, and the WTI ratio #pct(nums.hedge_wti_post_he_prewar_ratio) percent, a little less than the ratios fitted there. A ratio that is fitted and judged on the
same returns looks better than it is, especially in a short sample. If this error is larger after the closure, it could hide a small fall.

*Risk that remains.* Effectiveness is a share, and the variance itself grew. The variance of the return hedged with Brent is #fixed(var-factor("Brent", "var_hedged"), d: 1) times as large after the closure as before it, and that of the unhedged return #fixed(var-factor("Brent", "var_unhedged"), d: 1) times. For WTI the factors are #fixed(var-factor("WTI", "var_hedged"), d: 1) and #fixed(var-factor("WTI", "var_unhedged"), d: 1). The hedge leaves almost all of this increase with the buyer. These are point
values without intervals.

=== The Ratio Through Time

// The rolling windows of the headline version: where the extremes of the Brent ratio lie, and how many 52-week windows hold the closure.
#{
  let rolling(hedge, sample) = t18-all.filter(r => r.hedge == hedge and r.arm == main-arm and r.sample == sample)
  let brent = rolling("Brent", "Rolling").sorted(key: r => float(r.ratio))
  assert((brent.first(), brent.last()).all(r => r.straddles_break == "false" and r.after_break == "false") and nums.hedge_brent_post_ratio > nums.hedge_brent_rolling_ratio_min and nums.hedge_brent_post_ratio < nums.hedge_brent_rolling_ratio_max, message: "the extremes of the rolling Brent ratio no longer come from before the closure")
  let year = rolling("Brent", "Rolling 52 weeks")
  assert(year.all(r => r.after_break == "false") and year.filter(r => r.straddles_break == "true").len() == 2 and nums.hedge_year_window > nums.hedge_window, message: "the 52-week windows that hold the closure changed")
}
@fig-ratio shows how far the ratio moves. The upper row is the ratio for Brent and the lower row the ratio for WTI, each plotted at the end of its window. The windows on the left are as long as the period after the closure, and those on the right cover 52 weeks. The solid line drops the roll days and the dashed line keeps them. The band is the #num("hedge_level_pct") percent bootstrap interval of the solid line, from blocks of mean length #num("hedge_block"). A hollow marker is
a window that contains the closure, the square is the window after it, and the dotted line marks the closure.

#block(breakable: false)[#figure(
  image("figures/F07_hedge_ratio_rolling.svg", width: 84%),
  caption: [],
) <fig-ratio>]

In windows of #cnt("hedge_window") sessions the ratio for Brent runs from #fx("hedge_brent_rolling_ratio_min") to #fx("hedge_brent_rolling_ratio_max"). Both ends come from windows wholly before the closure, and the ratio after it, #fx("hedge_brent_post_ratio"), lies between them. The ratio after the closure is therefore not unusual, although this does not show that nothing changed. In windows of 52 weeks the last one gives #fx("hedge_brent_year_last_ratio") for Brent and
#fx("hedge_wti_year_last_ratio") for WTI. None of these long windows lies wholly after the closure. The windows overlap by half, so the figure describes the movement and does not test it.

=== The Hedge and the Settlement Times

*Why the share is small.* Two prices with a close long-run relation could be expected to hedge each other well. On the same rows, however, the effectiveness is the square of the correlation on the same date (@eq-identity), and before the closure this correlation is only #fx("sig_brent_pre_zero"). The correlation with the next Shanghai return is #fx("sig_brent_pre_one"). The two returns are thus more strongly related one session apart, and that relation does not enter the variance of the hedged return. The settlement times can produce such a pattern (@sec-windows), so they are a possible reason for the low effectiveness. Daily data do not show whether they are the only one.

*What cannot be concluded.* The square of the correlation at lag one is #fixed(calc.pow(nums.sig_brent_pre_one, 2), d: 2) before the closure and #fixed(calc.pow(nums.sig_brent_post_one, 2), d: 2) after it. This is not the effectiveness of any hedge described here. When the later Shanghai settlement is recorded, the Brent return it is correlated with lies in the past, and a futures position opened afterward does not earn it. Whether the same position would look better if both markets were read at the same hour can only be checked with prices from within the day.

*Consequence for a buyer.* The daily result describes the change in the value of the whole position from one recorded settlement to the next. The payments differ from it. Futures are settled in cash every day, each exchange in its own currency, while the crude is paid for when it is bought. The result also does not describe a position held for several weeks, over which the difference in settlement hours should matter less.

*Earlier study.* #cite(<di2021shanghai>, form: "prose") report an effectiveness of #fx("hedge_di_he_brent") for Brent and #fx("hedge_di_he_wti") for WTI as hedges of Shengli crude, a Chinese spot price. The shares here are smaller but also low. The exposure differs, so only the order of magnitude can be compared.

== Risk Evaluation <sec-var>

#let t19 = rows("T19_var_es").filter(r => r.arm == "roll days dropped" and r.level == "95")
#let t20-all = rows("T20_backtest")
#let t20 = t20-all.filter(r => r.arm == main-arm)
#let tail20(side, level, arm) = t20-all.filter(r => r.arm == arm and r.side == side and r.level == level)
#let c19(hedge, sample, side, position) = t19.find(r => r.hedge == hedge and r.sample == sample and r.side == side and r.position == position)
#let c20(hedge, side, position, level) = t20.find(r => r.hedge == hedge and r.side == side and r.position == position and r.level == str(level))
#let usd(r, m) = [#fixed(r.at(m + "_usd"), d: 2) (#fixed(r.at(m + "_usd_lo"), d: 2) to #fixed(r.at(m + "_usd_hi"), d: 2))]
#{
  let of(side, level) = t20.filter(r => r.side == side and r.level == str(level))
  assert((of("price rise", 95) + of("price fall", 95) + of("price rise", 99)).all(r => float(r.kupiec_p) < 0.001), message: "a coverage test at 95 percent, or for a price rise at 99 percent, no longer rejects")
  assert(of("price fall", 99).all(r => (float(r.kupiec_p) < 0.05) == (r.hedge == "WTI" and r.position == "hedged")), message: "the coverage tests for a price fall at 99 percent changed")
  for hedge in ("Brent", "WTI") { for side in ("price rise", "price fall") {
    let (a, b) = ("Pre-war", "Post-break").map(s => c19(hedge, s, side, "unhedged"))
    assert(float(a.var_usd_hi) < float(b.var_usd_lo), message: "the 95 percent limits before and after now overlap")
    for level in (95, 99) {
      assert(calc.abs(int(c20(hedge, side, "hedged", level).hits) - int(c20(hedge, side, "unhedged", level).hits)) <= 1, message: "the hedge changes a number of hits by more than one")
    }
  } }
}

=== Loss Limits

@tab-var gives the one-day value at risk (VaR) and the expected shortfall (ES) at 95 percent, in dollars per barrel at the last price before the closure. The return is hedged with the ratio from before the closure. The ranges in parentheses are 90 percent bootstrap intervals.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 7,
    align: (left, left, left) + (center,) * 4,
    table.header([Futures], [Loss when], [Position], [VaR before], [VaR after], [ES before], [ES after]),
    ..("Brent", "WTI").map(hedge => (("price rise", [Price rises]), ("price fall", [Price falls])).map(side => ("unhedged", "hedged").map(position => {
      let (a, b) = ("Pre-war", "Post-break").map(s => c19(hedge, s, side.at(0), position))
      let two(r, m) = [#fixed(r.at(m + "_usd"), d: 2) \ (#fixed(r.at(m + "_usd_lo"), d: 2) to #fixed(r.at(m + "_usd_hi"), d: 2))]
      (hedge, side.at(1), if position == "hedged" [Hedged] else [Unhedged], two(a, "var"), two(b, "var"), two(a, "es"), two(b, "es"))
    }))).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-var>]

#let buyer = ("Pre-war", "Post-break").map(s => c19("Brent", s, "price rise", "unhedged"))
For an unhedged buyer the limit rises from \$#usd(buyer.at(0), "var") per barrel before the closure to \$#usd(buyer.at(1), "var") after it. The mean loss beyond the limit rises from \$#usd(buyer.at(0), "es") to \$#usd(buyer.at(1), "es"). The unhedged limits before and after the closure have separate intervals in both tails. The two contracts are paired with different dates, which is why the unhedged rows for Brent and WTI differ slightly. The
hedge changes the VaR by a few cents only. For the buyer after the closure it lowers the ES by about 30 cents, which is little beside the width of the intervals.

=== Coverage of the Earlier Limits

@tab-backtest applies the limits from before the closure to the returns after it. A hit is a return beyond the limit. The expected number of hits is the number that a correct limit would give on average.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 9,
    align: (left, left, left) + (center,) * 6,
    table.header([Futures], [Loss when], [Position], [Level], [Hits], [Expected], [Coverage $p$], [Exact $p$], [Independence $p$]),
    ..("Brent", "WTI").map(hedge => (("price rise", [Price rises]), ("price fall", [Price falls])).map(side => ("unhedged", "hedged").map(position => (95, 99).map(level => {
      let r = c20(hedge, side.at(0), position, level)
      (hedge, side.at(1), if position == "hedged" [Hedged] else [Unhedged], [#level%], r.hits, fixed(r.expected, d: 2), pval(r.kupiec_p), pval(r.binom_p), pval(r.ind_p))
    })))).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-backtest>]

*Tests.* The coverage test is that of #cite(<kupiec1995techniques>, form: "prose"). At 99 percent only #fixed(c20("Brent", "price fall", "unhedged", 99).expected, d: 1) hits are expected, too few for its large-sample approximation. The exact $p$-value is therefore given as well, which is the binomial probability of at least as many hits. It is exact only if the limit is correct and the hits are independent. The first test is two-sided and the second one-sided. The last column is the test of #cite(<christoffersen1998evaluating>, form: "prose"), which asks whether a
hit is more likely right after another. The rows are not independent of each other, because the positions share their days and the hits at 99 percent are among those at 95 percent.

#let (rise-un, rise-he) = ("unhedged", "hedged").map(p => c20("Brent", "price rise", p, 95))
#let rise-wti = c20("WTI", "price rise", "unhedged", 95)
*Outcome.* At 95 percent the limits fail in both tails and with both contracts. On the #rise-un.nobs_post dates of the Brent sample an unhedged buyer had #rise-un.hits losses beyond the limit where #fixed(rise-un.expected, d: 1) were expected, and a buyer hedged with Brent had #rise-he.hits. The WTI sample leaves out other roll days and holds #rise-wti.nobs_post dates. There the unhedged buyer had #rise-wti.hits. For price falls the number is #c20("Brent", "price fall", "unhedged", 95).hits. At 99 percent the limit fails for the buyer, with #c20("Brent", "price rise", "unhedged", 99).hits hits against
#fixed(c20("Brent", "price rise", "unhedged", 99).expected, d: 1) expected. For price falls at 99 percent both tests reject only for the position hedged with WTI. It has #c20("WTI", "price fall", "hedged", 99).hits hits and the unhedged position #c20("WTI", "price fall", "unhedged", 99).hits, so a single day separates the two outcomes. The buyer's tail was added to the analysis on November 11, 2026, after the other results were known.

@fig-backtest plots the returns after the closure, with Brent as the hedge at the top and WTI at the bottom, unhedged on the left and hedged on the right. The dashed and dotted lines are the limits at 95 and 99 percent, and the colored dots are the hits at 95 percent.

#let clustered = t20.filter(r => float(r.ind_p) < 0.05)
#assert(clustered.all(r => r.side == "price rise") and clustered.len() == 4, message: "the independence tests changed")
*Clusters.* The hits of the buyer tend to follow one another. Independence is rejected in #clustered.len() of the 8 rows for price rises and in none for price falls. Several hits then come from the same few days of high volatility, and the $p$-values of the coverage tests, which assume separate events, can be too small. The test compares neighboring days only and can miss longer clusters, such as those visible in @fig-backtest.

#assert(t20.filter(r => r.level == "95").all(r => float(r.rate_lo) > 0.05), message: "an interval of the share of hits at 95 percent now includes 5 percent")
*Share of hits with clusters.* A bootstrap that draws blocks of neighboring days keeps the clusters together. For the unhedged buyer on the Brent dates, the share of hits is #pct(rise-un.rate) percent, with a 90 percent interval from #pct(rise-un.rate_lo) to #pct(rise-un.rate_hi) percent. In all eight rows at 95 percent the interval lies above 5 percent, so the conclusion at this level does not rest on independent hits. The interval was added after the results were known, and it takes the limit itself as given.

#block(breakable: false)[#figure(
  image("figures/F08_var_backtest.svg", width: 82%),
  caption: [],
) <fig-backtest>]

// The roll step of the Shanghai contract on the first day after the closure (T02), and the return across the closure without it.
#let roll-gap = float(rows("T02_roll_dates").find(r => r.series == "SC" and r.roll_date == nums.break_date).roll_gap_pct)
#let closure-net = nums.bt_closure_return - calc.ln(1 + roll-gap / 100)
#{
  let below(rs, col, x) = rs.all(r => float(r.at(col)) < x)
  assert(below(tail20("price fall", "95", "unadjusted") + tail20("price rise", "95", "unadjusted") + tail20("price rise", "99", "unadjusted"), "kupiec_p", 0.001), message: "a coverage failure no longer holds with the roll days kept")
  for arm in (main-arm, "unadjusted") {
    let rejects = tail20("price fall", "99", arm).filter(r => float(r.binom_p) < 0.05)
    assert(rejects.len() == 1 and rejects.first().hedge == "WTI" and rejects.first().position == "hedged", message: "the exact test at 99 percent for a price fall no longer rejects for the WTI hedge alone")
  }
  let kept = t20-all.filter(r => r.arm == "unadjusted" and float(r.ind_p) < 0.05)
  assert(kept.len() == 3 and kept.all(r => r.level == "95" and r.side == "price rise"), message: "the rows that reject independence with every day kept changed")
  assert(nums.bt_closure_rise_beyond == nums.bt_closure_cells and nums.bt_closure_fall_beyond == 0, message: "the return across the closure is no longer beyond the limit in every row for a price rise and in none for a fall")
  for h in ("Brent", "WTI") {
    assert(closure-net > float(c20(h, "price rise", "unhedged", 95).var_pre) and closure-net < float(c20(h, "price rise", "unhedged", 99).var_pre), message: "the closure return without the roll step no longer sits between the limits at 95 and 99 percent")
  }
}
*Day of the closure.* The return from #longdate("prewar_end"), to #longdate("break_date"), crosses the split and is counted in neither period. At #fx("bt_closure_return", d: 4) in logarithms it would be beyond the limit for a price rise in every row and for a fall in none. The Shanghai contract also changed that day, with a gap of #fixed(roll-gap, d: 2) percent between the two contracts. Without that step the return lies above the unhedged buyer's limit at 95 percent and below the one at
99 percent.

*Roll days kept.* If the days with a change of contract are kept, the failures at 95 percent and those of the buyer at 99 percent remain. Independence is then rejected in three rows, all for price rises at 95 percent.

#let share(r) = pct(int(r.hits) / int(cell18("Brent", "Post-break").nobs), d: 0)
#assert(nums.bt_stretched_hits_pct > 0.8 * nums.bt_brent_unhedged_95_hits_pct and nums.bt_stretched_rise_hits_pct > 0.8 * nums.bt_brent_unhedged_95_rise_hits_pct, message: "volatility no longer accounts for most of the hits")
*Role of volatility.* The standard deviation of Shanghai's return is #fx("bt_volatility_ratio", d: 1) times as large after the closure as before it. If the earlier returns are simply multiplied by this factor, #fx("bt_stretched_rise_hits_pct", d: 0) percent of them exceed the limit for a price rise and #fx("bt_stretched_hits_pct", d: 0) percent the limit for a fall. The shares observed after the closure are #share(rise-un) and
#share(c20("Brent", "price fall", "unhedged", 95)) percent. A rise in volatility of this size alone would thus give almost as many hits. The factor is taken from the period after the closure itself, so this describes the failure and does not divide it into causes. The failure is a result about risk. It does not show that the relation between the prices broke. This comparison was added after the other results were known (@sec-posthoc).

=== Losses Beyond the Limit

#{
  assert(t20.filter(r => r.level == "95").all(r => float(r.es_extra_usd_lo) > 0) and t20.filter(r => r.level == "99").all(r => float(r.es_extra_usd_lo) < 0 and float(r.es_extra_usd_hi) > 0), message: "an interval of the change in expected shortfall crossed zero")
  assert(("Brent", "WTI").all(h => ("unhedged", "hedged").all(p => float(c20(h, "price rise", p, 95).es_extra_usd) > float(c20(h, "price fall", p, 95).es_extra_usd))), message: "the buyer's extra shortfall is no longer the larger")
  assert(("Brent", "WTI").all(h => float(c20(h, "price rise", "hedged", 95).es_extra_usd) < float(c20(h, "price rise", "unhedged", 95).es_extra_usd)))
}
The number of hits does not say how large the losses are. The ES is the mean loss on the days beyond the VaR. @tab-extra gives its increase after the closure for every position, in dollars per barrel, with 90 percent bootstrap intervals. The hedged positions keep the ratio from before the closure.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 5,
    align: (left, left, left) + (center,) * 2,
    table.header(
      [Futures], [Loss when], [Position], [Increase at 95% (\$/bbl)], [Increase at 99% (\$/bbl)],
    ),
    ..("Brent", "WTI").map(hedge => (("price rise", [Price rises]), ("price fall", [Price falls])).map(((side, label)) => ("unhedged", "hedged").map(position => {
      let cell(level) = {
        let r = c20(hedge, side, position, level)
        [#fixed(r.es_extra_usd, d: 2) (#fixed(r.es_extra_usd_lo, d: 2) to #fixed(r.es_extra_usd_hi, d: 2))]
      }
      (hedge, label, if position == "hedged" [Hedged] else [Unhedged], cell(95), cell(99))
    }))).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-extra>]

#let tail19(level) = rows("T19_var_es").find(r => r.arm == main-arm and r.hedge == "Brent" and r.sample == "Post-break" and r.side == "price rise" and r.position == "unhedged" and r.level == level).tail
At 95 percent every interval lies above zero, and the increase is larger for the buyer than for the holder. The estimates after the closure rest on few days: #tail19("95") returns lie beyond the unhedged buyer's new limit at 95 percent and #tail19("99") beyond the one at 99 percent. At 99 percent every interval includes zero. For the buyer the increase is a little smaller with the hedge than without it, but each interval describes one position over time, and the difference between positions has not
been tested.

== Discussion <sec-results-synthesis>

=== What the Lag Shows

*Finding.* On daily settlements the return of Shanghai has its largest correlation with the Atlantic return of the session before, in both periods and with both contracts. The controls found no error in the program, and a correlation of this size is far outside what chance gives. The settlement-window model puts the peak at the same lag without any late reaction, but it gives too little correlation at two sessions. The lag is a property of the records. By itself it does not show that Shanghai follows the other markets, and it does not exclude it.

*Closure.* No change of the contrast between the two lags is detected. This agrees with an explanation by settlement times, because no change of the settlement rules at the closure is known to this study. It does not prove the explanation. The interval for the change of Brent runs from #fx("sig_brent_change_low", d: 2) to #fx("sig_brent_change_high", d: 2), and a change in how the markets react that is shorter than one session could remain hidden in daily data.

*Relation to earlier results.* The studies that find an adjustment of Shanghai use daily or weekly settlements as well, or prices within the day @yang2020transmission. The simulation of @sec-windows shows that with settlements a positive gain can arise from the hours of the readings alone. It applies to the estimates of this thesis in the first place. For the weekly gain of #cite(<fanelli2026hmm>, form: "prose") it was not
computed, and the difference of a few hours should matter less over a week.

=== Evidence on Fragmentation <sec-fragmentation-evidence>

#let usd-band = band-delays("USD")
#assert(rows("T32_tar_postbreak").all(r => r.ur_verdict == "I(0)") and nums.split_rank_post_daily >= 1 and nums.split_rank_post_weekly == 0 and nums.tarpost_p_t_out > 0.05, message: "the evidence for and against fragmentation changed")
*The rule.* The word fragmentation was reserved for the case that no long-run relation is found after the closure and that large gaps do not return either (@sec-rules). Neither condition gets a clear answer.

- On weekly data no relation is found with the two lagged changes of the headline, but the count changes with the lag order (@sec-rank-results), and the sample has only #num("split_n_post_weekly") rows. On daily data between one and three relations are found, depending on the critical values.
- At the headline delay, a return from outside the band is not detected, with only #num("tarpost_n_out") observations there. It is detected at #num("tarpost_t_out_sig") other delays, and the gap as a whole is stationary.

*Signs of a weaker link.* The gap between Brent and Shanghai was wide on more days than in any earlier period of the same length, in dollars. The mean of the weighted gap rose, and so did the estimated threshold. The gain of Shanghai is smaller after the closure in all #num("head_specs_daily") specifications of @fig-alpha-compare. In the model after the closure, Shanghai has almost no weight in the common relation.

*Signs that the link remained.* The estimated correlations of the returns are close to the earlier ones at lags zero and one. The gap that includes Shanghai is stationary after the closure by the rule of @sec-rules, and in relation to the price of oil the gaps were not wider than in 2020. No fall in the effectiveness of the hedge is detected: for Brent the interval of the fall runs from #pct(nums.hedge_brent_he_diff_lo) to #pct(nums.hedge_brent_he_diff_hi) percentage points. The main test does not establish a fall of the gain. None of these results shows that nothing changed.

#let beta-at(k) = fixed(rows("T31_headline_test").find(r => r.frequency == "Daily" and r.currency == "USD" and r.transform == "USD levels" and r.pre_calendar == "Nulls preserved" and r.k_ar_diff == k).beta_sc_post, d: 2)
*Alternative.* Shanghai may have separated in part while Brent and WTI stayed together. The small weight of Shanghai in the later relation is compatible with this. The estimate depends on the lag order, however. It is #beta-at("0") without lagged changes, #beta-at("1") with one and #beta-at("2") with the two of the headline, so it cannot carry such a conclusion.

The data thus show larger and more volatile gaps, and they do not show that the market came apart. They do not show that it stayed whole either.

=== Two Cutoff Dates <sec-cutoffs>

@tab-cutoffs sets the main results at #longdate("original_cutoff"), beside those at #longdate("sample_end"). The decision to extend the data was taken after the first column was known. The values of the first column are those computed at that date and kept since. The one exception is the contrast, which was not part of the original study. Its earlier value is computed from the present record, cut off at the earlier date.

#let t47 = rows("T47_cutoffs")
#let at47(name) = t47.find(r => r.result == name)
#let line47(label, name, d) = (label, fixed(at47(name).first, d: d), fixed(at47(name).final, d: d))
#let pair47(label, a, b, d) = (label, ..("first", "final").map(c => [#fixed(at47(a).at(c), d: d) (#fixed(at47(b).at(c)))]))
#let count47(label, a, b) = (label, ..("first", "final").map(c => [#fixed(at47(a).at(c), d: 0) of #fixed(at47(b).at(c), d: 0)]))
#block(breakable: false)[#figure(
  text(size: 9.5pt, table(
    columns: (1fr, auto, auto),
    align: (left, center, center),
    table.header([Result], [To #longdate("original_cutoff")], [To #longdate("sample_end")]),
    ..line47([Sessions after the closure], "sessions", 0),
    ..line47([Contrast $D$ of Brent after the closure], "contrast", 3),
    ..pair47([Gain of Shanghai after the closure (se)], "alpha", "alpha_se", 3),
    ..pair47([Test of a fall in the gain, $z$ ($p$)], "z", "p", 2),
    ..count47([Daily dollar specifications that reject], "specs_reject", "specs"),
    ..count47([Roll-day variants that reject], "rolls_reject", "rolls"),
    [Rank after the closure, daily and weekly], ..("first", "final").map(c => [#fixed(at47("rank_daily").at(c), d: 0) and #fixed(at47("rank_weekly").at(c), d: 0)]),
    ..pair47([Shift of the mean, daily, \$ per barrel ($p$ at the longer bandwidth)], "shift", "shift_p", 2),
    ..pair47([Shift of the mean, weekly, \$ per barrel ($p$ at the longer bandwidth)], "shift_weekly", "shift_weekly_p", 2),
    ..line47([Threshold after the closure, \$ per barrel], "band", 2),
    ..("first", "final").fold(([Rule for a wider band met at the headline delay],), (acc, c) => acc + (if float(at47("band_main_delay").at(c)) == 1 [Yes] else [No],)),
    [Delays at which the rule is met, blocks], ..("first", "final").map(c => [#fixed(at47("band_delays").at(c), d: 0) of #num("tarpost_delays")]),
    ..line47([Hedge ratio of Brent after the closure], "ratio", 3),
    ..line47([Hedge effectiveness of Brent after the closure], "effectiveness", 3),
    [Hits of a buyer hedged with Brent, 95% (expected)], ..("first", "final").map(c => [#fixed(at47("hits").at(c), d: 0) (#fixed(at47("expected").at(c), d: 1))]),
    table.hline(),
  )),
  caption: [],
) <tab-cutoffs>]

#assert(float(at47("shift_p").first) > 0.05 and float(at47("shift_p").final) < 0.05 and at47("band_main_delay").first != at47("band_main_delay").final and float(at47("p").first) > 0.05 and float(at47("p").final) > 0.05, message: "the comparison of the two cutoffs changed")
*Results that hold at both dates.* The contrast is positive, the headline test does not reject, the hedge removes little of the variance, and the 95 percent limits fail.

*Results that changed.* The shift of the mean became significant at the longer bandwidth as well, and the rule for a wider band is met at the headline delay only with the longer data. The number of relations changed in both frequencies. Of the adjustment tests #fixed(at47("specs_reject").first, d: 0) of #fixed(at47("specs").first, d: 0) specifications rejected at the first date and #fixed(at47("specs_reject").final, d: 0) of #fixed(at47("specs").final, d: 0) at the second. The numbers of specifications differ because the lag orders are chosen again on the longer data. Among the #fixed(at47("common").final, d: 0) with zero to two lagged changes, which were estimated at both dates, #fixed(at47("common_reject").first, d: 0) rejected at the first and #fixed(at47("common_reject").final, d: 0) at the second. With seven lagged changes and every day kept, the test narrowly failed to reject at the first date and rejects at the second (@sec-adjustment-checks). More of the roll-day variants reject at the second date. These results should be read as weaker than a single test at 5 percent. A longer sample gives a test more power, but a second look
at the data also gives chance a second opportunity.

== Summary of Findings <sec-findings>

@tab-findings answers the questions of @sec-hypotheses.

#block(breakable: false)[#figure(
  table(
    columns: (21%, 40%, 39%), align: left,
    table.header([Question], [Finding], [Limit]),
    [E1. Alignment], [*Largest correlation at one session in both periods.* The contrast of Brent is #fx("sig_brent_pre_match_delta", d: 2) before and #fx("sig_brent_post_match_delta", d: 2) after the closure. No change is detected.],
      [Changes of 0.1 are within the intervals. The size of the change depends on how thin sessions are treated. The analysis is exploratory.],
    [E2. Reliability], [*The program recovers known delays and offsets.* The assumed settlement windows alone can put the largest correlation at one session.],
      [On simulated short records, nominal 90 percent intervals of the contrast hold the true value in #fixed(100 * nums.ctl_covers_post, d: 0) percent of the cases. The volume within the day is assumed.],
    [E3. Exposure], [*A same-date hedge removes little.* For Brent it is #pct(nums.hedge_brent_post_he) percent of the variance after the closure. In simulations in which Shanghai never adjusts, the clocks create a gain of up to #fx("fg_gain2_hi") by the rule fixed before the run. The estimate is #fx("head_alpha_pre_daily"), above this range.],
      [Under a wider rule the simulated gain practically reaches the estimate but stays just below it. Daily prices do not identify the share of the settlement times in the gain or in the low effectiveness.],
    [Q2. Adjustment], [*Fall not established.* The gain is #fx("head_alpha_pre_daily") before and #fx("head_alpha_post_daily") after ($p = #fx("head_p_daily", d: 2)$).],
      [Little power. $p = #fx("head_planned_p_daily", d: 2)$ with the lag order that the proposal had planned, and $p = #fx("head_planned_p_dropped_daily")$ without #longdate("wti_negative_settlement"). #cnt("head_rejected_daily") of #cnt("head_specs_daily") specifications reject, #daily-tests.held with the earlier weights held fixed.],
    [Q2b. Band], [*Estimated band wider.* The threshold is \$#fx("tarpost_lam_pre", d: 2) before and \$#fx("tarpost_lam", d: 2) after, with separate intervals.],
      [The gap is also more dispersed. The rule was not met at the earlier cutoff. A return from outside the band is not detected at the headline delay, and neither is a difference in the speed of closing.],
    [Q1. Rank], [*Described, not tested.* #num("split_rank_pre_daily") and #num("split_rank_post_daily") relations on daily data, #num("split_rank_pre_weekly") and #num("split_rank_post_weekly") on weekly data.],
      [Depends on the frequency, the lag order, the critical values and the end of the sample.],
    [Break timing], [*Higher mean after the closure* by \$#fx("cl_shift_daily", d: 2) against the last 250 sessions ($p = #fx("cl_psim_daily")$).],
      [Smaller against the whole earlier period. The search does not date it reliably.],
    [Q3. Risk], [*No fall in effectiveness detected. The earlier 95 percent limits fail* in both tails.],
      [The rise in volatility alone would give almost as many hits. The buyer's tail was added later.],
    table.hline(),
  ),
  caption: [],
) <tab-findings>]

#block(breakable: false)[
#heading(level: 2, numbering: none, outlined: false)[Chapter Summary]

The daily returns of Shanghai have their largest correlation with the Atlantic returns of the session before, and no change of this pattern is detected at the closure. In a model without any late reaction, the settlement times put the peak at the same lag and create a positive adjustment gain.

After the closure prices and gaps were more volatile. With the extended data, the mean of the gap was higher and the estimated band wider. The main test does not establish a weaker adjustment of Shanghai. A Brent hedge removed little of the daily risk in either period, and loss limits set before the closure were exceeded far too often after it.
]
