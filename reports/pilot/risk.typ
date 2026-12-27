#import "template.typ": ph, phnote, phcite, phref, phfig, phtab, phcode, phs, num, cnt, longdate, commas, nums, band-post, band-delays, delay-list, daily-tests, half-lives, out-of, or-none

// Continuation of Chapter 4. The definitions and sampling rules are in Chapters 2 and 3.
// A number to `d` decimals with the zeros kept, from a number or from a CSV cell, minus sign included.
#let fixed(v, d: 3) = {
  let x = if type(v) == str { float(v) } else { v }
  let r = calc.round(x, digits: d)
  let parts = str(calc.abs(r)).split(".")
  let frac = if parts.len() > 1 { parts.at(1) } else { "" }
  (if r < 0 { "−" } else { "" }) + parts.at(0) + "." + frac + "0" * (d - frac.len())
}
// A key of numbers.json to `d` decimals, and a share in it as a percentage.
#let fx(key, d: 3) = fixed(nums.at(key), d: d)
#let pct(key, d: 0) = str(calc.round(100 * nums.at(key), digits: d))

// Operators of the equations of 7.2.
== Hedging Results <ch-risk>

The preceding tests use gaps in price levels, whereas a buyer who must pay for
a cargo tomorrow needs to know first how much of a daily price increase a
futures position offsets. A long-run tendency for a gap to
close offers little protection if the two prices change on different days.

=== Matched Returns

@tab-returns reports the samples used to compare the Brent and WTI hedges.
A return is excluded if either the exposure or its hedge rolls. The two
Atlantic contracts roll on different dates, so even the unhedged Shanghai
returns can differ between the two samples. The unadjusted comparison
keeps all defined returns (@sec-hedging).

// T18, one row per hedge, arm and sample. Columns: 0 hedge, 1 arm, 2 sample, 6 returns kept, 7 roll rows
// dropped. The pre-war and post-break rows of each hedge and arm sit side by side.
#let t18 = csv("../thesis/tables/T18_hedge_ratios.csv").slice(1)
#let t18-cell(hedge, arm, sample) = t18.find(r => r.at(0) == hedge and r.at(1) == arm and r.at(2) == sample)
// Column 16 of T18 is the variance of the unhedged return and column 17 that of the hedged one. `var-factor` is
// the variance after the closure over the one before the war; it guards the sentence below.
#let var-factor(hedge, col) = float(t18-cell(hedge, "roll days dropped", "Post-break").at(col)) / float(t18-cell(hedge, "roll days dropped", "Pre-war").at(col))

For each hedge instrument and arm the table counts the daily returns that each window keeps and the roll rows dropped from it. These
returns serve both the hedge ratios and the risk measures. The arm that drops roll days is the headline. The
#num("hedge_wti_pre_dropped_undefined") undefined WTI returns around the negative settlement are dropped from both arms and are not
counted as roll rows.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 6,
    align: (left,) + (center,) * 5,
    table.header(
      [Hedge], [Arm], [Pre-war returns], [Rolls dropped], [Post-break returns], [Rolls dropped],
    ),
    ..("Brent", "WTI").map(hedge => (
      ("roll days dropped", [Roll days dropped]), ("unadjusted", [Unadjusted]),
    ).map(arm => {
      let pre = t18-cell(hedge, arm.at(0), "Pre-war")
      let post = t18-cell(hedge, arm.at(0), "Post-break")
      (hedge, arm.at(1), commas(pre.at(6)), pre.at(7), commas(post.at(6)), post.at(7))
    })).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-returns>]

=== Hedge Ratios and Effectiveness <sec-effectiveness>

@tab-ratios compares ratios fitted separately in each window. The
corresponding effectiveness is the in-sample share of variance removed
(@eq-he), so a higher fitted share after the closure does not establish that
a buyer who kept the earlier ratio obtained the same improvement. @tab-change therefore also gives the effectiveness
of the earlier ratio after the closure, and the backtest in @sec-var keeps that ratio.

The table gives the minimum-variance hedge ratio of Shanghai on each hedge instrument and its effectiveness (HE), before the war and
after the closure. Every row on which either leg rolled is dropped. The standard error is the least-squares one, and the intervals are
#num("hedge_level_pct") percent percentile intervals from the stationary bootstrap.

Before the war the hedge removed very little. On #cnt("hedge_brent_pre_nobs") daily returns the ratio of
Shanghai on Brent is #fx("hedge_brent_pre_ratio") (standard error #fx("hedge_brent_pre_se"), interval
#fx("hedge_brent_pre_ratio_lo") to #fx("hedge_brent_pre_ratio_hi")) and its effectiveness is
#fx("hedge_brent_pre_he") (#fx("hedge_brent_pre_he_lo") to #fx("hedge_brent_pre_he_hi")): Brent futures
removed #pct("hedge_brent_pre_he", d: 1) percent of the variance of Shanghai's daily return. WTI
removed about as little, with a ratio of #fx("hedge_wti_pre_ratio") and an effectiveness of
#fx("hedge_wti_pre_he") (#fx("hedge_wti_pre_he_lo") to #fx("hedge_wti_pre_he_hi")) on
#cnt("hedge_wti_pre_nobs") returns (@tab-ratios).

After the closure the ratio of Brent is #fx("hedge_brent_post_ratio") (standard error
#fx("hedge_brent_post_se"), interval #fx("hedge_brent_post_ratio_lo") to
#fx("hedge_brent_post_ratio_hi")) on #cnt("hedge_brent_post_nobs") returns, and its effectiveness is
#fx("hedge_brent_post_he") (#fx("hedge_brent_post_he_lo") to #fx("hedge_brent_post_he_hi")). For WTI
they are #fx("hedge_wti_post_ratio") and #fx("hedge_wti_post_he") (#fx("hedge_wti_post_he_lo") to
#fx("hedge_wti_post_he_hi")) on #cnt("hedge_wti_post_nobs") returns. The ratios are higher than before
the war, but the intervals overlap, and the rise of the ratio has not been tested.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 7,
    align: (left,) + (center,) * 6,
    table.header(
      [Hedge], [Window], [Returns], [Ratio (s.e.)], [Interval], [HE], [Interval],
    ),
    ..t18.filter(r => r.at(1) == "roll days dropped" and (r.at(2) == "Pre-war" or r.at(2) == "Post-break"))
      .map(r => (
        r.at(0), r.at(2), commas(r.at(6)), fixed(r.at(9)) + " (" + fixed(r.at(10)) + ")",
        fixed(r.at(11)) + " to " + fixed(r.at(12)), fixed(r.at(13)),
        fixed(r.at(14)) + " to " + fixed(r.at(15)),
      )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-ratios>]

The first part of $H_3$ asks whether effectiveness fell. The fall is the pre-war value less the
post-break one, so a fall is positive. For Brent it is #fx("hedge_brent_he_diff") (interval
#fx("hedge_brent_he_diff_lo") to #fx("hedge_brent_he_diff_hi")), and #pct("hedge_brent_he_diff_share_le0")
percent of the bootstrap draws show no fall. For WTI it is #fx("hedge_wti_he_diff") (interval
#fx("hedge_wti_he_diff_lo") to #fx("hedge_wti_he_diff_hi")), with #pct("hedge_wti_he_diff_share_le0")
percent of the draws showing no fall. Both intervals hold zero, and so do those with every row kept (@tab-change).
No fall in effectiveness after the closure is therefore detected, and the first part of $H_3$ is not supported.
The higher estimates after the closure do not establish a rise either. Fitting and evaluating a hedge ratio on
the same returns can overstate its effectiveness, especially in a short window (@sec-hedge-ratio).
The Brent window after the closure has only #cnt("hedge_brent_post_nobs") pairs of returns.
The size of the bias here is unknown. If it is larger after the closure, it could mask a small fall.
The upper ends of the intervals therefore do not set firm limits on how much effectiveness could have fallen.

#{
  for r in t18.filter(r => r.at(2) == "Post-break") {
    assert(float(r.at(23)) < 0 and float(r.at(24)) > 0, message: "an interval of the change in effectiveness excludes zero")
  }
  for hedge in ("Brent", "WTI") {
    assert(calc.abs(var-factor(hedge, 16) - var-factor(hedge, 17)) < 0.5 and var-factor(hedge, 17) > 2.5 and var-factor(hedge, 17) < 3.5, message: "the hedged variance no longer rose with the unhedged one")
  }
}

Effectiveness is a share of the variance, so it can stay the same even when the variance itself rises. The variance of the hedged
return, which measures the basis risk that @ch-intro asks about, rose for Shanghai on Brent, with the ratio fitted in each window, from #fixed(t18-cell("Brent", "roll days dropped", "Pre-war").at(17), d: 6) before the war to #fixed(t18-cell("Brent", "roll days dropped", "Post-break").at(17), d: 6) after the closure, about threefold. That of the unhedged return rose by almost the same factor, from #fixed(t18-cell("Brent", "roll days dropped", "Pre-war").at(16), d: 6) to #fixed(t18-cell("Brent", "roll days dropped", "Post-break").at(16), d: 6). For WTI the hedged variance rose from #fixed(t18-cell("WTI", "roll days dropped", "Pre-war").at(17), d: 6) to #fixed(t18-cell("WTI", "roll days dropped", "Post-break").at(17), d: 6), and the unhedged from #fixed(t18-cell("WTI", "roll days dropped", "Pre-war").at(16), d: 6) to #fixed(t18-cell("WTI", "roll days dropped", "Post-break").at(16), d: 6).  These are point values, since the intervals of this section are only for ratios and effectiveness.

@tab-change gives the change in hedge effectiveness (HE) from the pre-war window to the window after the closure. The column
headed "HE, pre-war ratio" is the effectiveness after the closure of the hedge ratio estimated before it. The interval is that of the
fall. The last column, "No fall," is the share of the bootstrap draws in which the pre-war value less the post-break value is zero or below.

#block(breakable: false)[#figure(
  text(size: 8pt, table(
    columns: (auto, auto, auto, auto, 1fr, auto, auto, auto),
    align: (left,) + (center,) * 7,
    table.header(
      [Hedge], [Arm], [HE before], [HE after], [HE, pre-war ratio], [Fall], [Interval], [No fall (%)],
    ),
    ..t18.filter(r => r.at(2) == "Post-break").map(r => {
      let pre = t18-cell(r.at(0), r.at(1), "Pre-war")
      (
        r.at(0), if r.at(1) == "unadjusted" { [Unadjusted] } else { box[Roll days dropped] },
        fixed(pre.at(13)), fixed(r.at(13)), fixed(r.at(21)), fixed(r.at(22)),
        box(fixed(r.at(23)) + " to " + fixed(r.at(24))),
        str(calc.round(100 * float(r.at(25)), digits: 0)),
      )
    }).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-change>]

A refiner fixes its ratio before the war and carries it into the closure. Applied to the returns after
the closure, the pre-war ratio of Brent removes #fx("hedge_brent_post_he_prewar_ratio") of the variance
and that of WTI #fx("hedge_wti_post_he_prewar_ratio"), against #fx("hedge_brent_pre_he") and
#fx("hedge_wti_pre_he") in the window in which they were estimated. Keeping the roll rows does not change this
reading (@tab-change).

@fig-ratio shows how far the ratio moves. The upper row is the rolling hedge ratio of Shanghai on Brent futures and the lower row the ratio on WTI futures, each
plotted against the end of the window. The windows on the left are as long as the sample after the closure, and those on the right cover 52
weeks. The solid line drops the roll days and the dashed line keeps them. The band is the #num("hedge_level_pct") percent
bootstrap interval of the first, in blocks of mean length #num("hedge_block"). A hollow marker is a window that straddles the closure,
the square is the window after it, and the dotted line is the closure.

In windows as long as the sample after the closure
(#cnt("hedge_window") trading days, #cnt("hedge_rolling_windows") windows) the ratio of Brent runs from
#fx("hedge_brent_rolling_ratio_min") to #fx("hedge_brent_rolling_ratio_max"). Both ends
come from windows wholly before the war, and the ratio after the closure, #fx("hedge_brent_post_ratio"), lies between
them, although that does not show that there was no break. In windows of 52 weeks the last gives
#fx("hedge_brent_year_last_ratio") for Brent and #fx("hedge_wti_year_last_ratio") for WTI. A window of
52 weeks is longer than the sample after the closure, so none lies wholly after it and the last two
straddle it. The windows overlap by half and each band is that of its own window, so the figure is only descriptive.

#block(breakable: false)[#figure(
  image("../thesis/figures/F07_hedge_ratio_rolling.svg", width: 84%),
  caption: [],
) <fig-ratio>]

#cite(<di2021shanghai>, form: "prose") report pre-war effectiveness of #fx("hedge_di_he_brent") for Brent
futures, #fx("hedge_di_he_wti") for WTI futures and #fx("hedge_di_he_sc") for the Shanghai contract as
hedges of Shengli spot. The effectiveness here is lower, #fx("hedge_brent_pre_he") for Brent and #fx("hedge_wti_pre_he") for WTI. The two studies are
comparable only in order of magnitude, because the exposure in that study is Shengli spot instead of the Shanghai futures price,
and its ratio is a dynamic one from a multivariate GARCH model instead of a least-squares one for a window.

Measured on daily returns, the hedge never removed much of the variance of Shanghai's price, before the war or after it. @sec-var measures the risk that is left. The daily measure may understate what the hedge does, because Shanghai and the Atlantic futures close at different times of day and news can reach one a day after the other. How much of the low effectiveness comes from this was not estimated, so the result does not show that a refiner who hedges over a longer period is as poorly protected.

== Risk Evaluation <sec-var>

This section asks how large the losses on Shanghai crude were before and after the closure, and whether limits set before it still
held. The one-day value at risk (VaR) at 95 percent is a loss limit that should be exceeded on
one day in twenty, and the expected shortfall (ES) is the average loss on the days that exceed it (@sec-risk-background).

=== Value at Risk and Expected Shortfall

// T19 and T20 of the headline arm, read by column name. `bt` and `vk` build the key of a number of T20 and
// of T19 from its parts; `side` is "rise" for the refiner's tail and anything else for the holder's.
#let t19 = csv("../thesis/tables/T19_var_es.csv", row-type: dictionary).filter(r => r.arm == "roll days dropped")
#let t20 = csv("../thesis/tables/T20_backtest.csv", row-type: dictionary).filter(r => r.arm == "roll days dropped")
#let c19(hedge, sample, side, position, level) = t19.find(r => (
  r.hedge == hedge and r.sample == sample and r.side == side and r.position == position
    and r.level == str(level)
))
#let rise(side) = if side == "rise" { "_rise" } else { "" }
// The cells of a tail in T20 (the headline arm, as in the table) and those in which the return across the
// closure would be a hit.
#let cells(side) = t20.filter(r => r.side == side).len()
#let beyond(side) = t20.filter(r => r.side == side and lower(r.closure_beyond) == "true").len()
#let bt(h, p, lv, side, what) = "bt_" + h + "_" + p + "_" + str(lv) + rise(side) + "_" + what
#let vk(h, w, p, lv, side, what) = "var_" + h + "_" + w + "_" + p + "_" + str(lv) + rise(side) + "_" + what
// A p-value to three decimals, or "below 0.001".
#let pv(key) = {
  let v = nums.at(key)
  if v < 0.001 { box[$p < 0.001$] } else { box[$p = #fixed(v)$] }
}
// A value and its interval from a key, in dollars per barrel.
#let usd(key) = fx(key, d: 2)
#let usd-ci(key) = [#fx(key, d: 2) (#fx(key + "_lo", d: 2) to #fx(key + "_hi", d: 2))]
// The fewest and the most hits among the four cells of a tail at a level.
#let span(side, lv) = {
  let hs = ("brent", "wti").map(h => ("unhedged", "hedged").map(p => nums.at(bt(h, p, lv, side, "hits")))).flatten()
  (calc.min(..hs), calc.max(..hs))
}

// The roll step of the Shanghai contract on the first day after the closure (T02), and the return across the
// closure of the exposure without it. The step is a price gap of the contract; the removal is approximate.
#let roll-gap = float(csv("../thesis/tables/T02_roll_dates.csv", row-type: dictionary).find(r => r.series == "SC" and r.roll_date == nums.at("break_date")).roll_gap_pct)
#let closure-net = float(t20.find(r => r.hedge == "Brent" and r.side == "price rise" and r.position == "unhedged" and r.level == "95").closure_return) - calc.ln(1 + roll-gap / 100)

// The sentences below state what the tables show. Each claim that a table could overturn is asserted here,
// so a rebuild on changed results stops and the sentence is rewritten, not left standing.
#{
  let rows(side, lv) = t20.filter(r => r.side == side and r.level == str(lv))
  let below(rs, col, x) = rs.all(r => float(r.at(col)) < x)
  assert(below(rows("price fall", 95), "kupiec_p", 0.001), message: "holder 95: Kupiec no longer rejects everywhere")
  assert(below(rows("price rise", 95) + rows("price rise", 99), "kupiec_p", 0.00001), message: "refiner: a Kupiec p is not below 0.00001")
  assert(below(rows("price rise", 95) + rows("price rise", 99), "binom_p", 0.00001), message: "refiner: an exact p is not below 0.00001")
  assert(rows("price fall", 95).all(r => float(r.ind_p) > 0.05) and rows("price fall", 99).all(r => float(r.ind_p) > 0.05), message: "holder: independence rejects")
  let indep = t20.filter(r => float(r.ind_p) < 0.05)
  assert(indep.len() == 2 and indep.all(r => r.level == "95" and r.side == "price rise" and r.hedge == "WTI"), message: "independence rejection moved")
  for hedge in ("Brent", "WTI") {
    for side in ("price fall", "price rise") {
      for lv in (95, 99) {
        let hs = ("hedged", "unhedged").map(p => int(t20.find(r => r.hedge == hedge and r.side == side and r.position == p and r.level == str(lv)).hits))
        assert(calc.abs(hs.at(0) - hs.at(1)) <= 1, message: "hedging moves a hit count by more than one")
      }
    }
  }
  let holder99(position) = rows("price fall", 99).filter(r => r.position == position)
  assert(holder99("unhedged").all(r => float(r.kupiec_p) / 2 > 0.05 and float(r.binom_p) > 0.05), message: "a test at 99 rejects for the unhedged holder")
  assert(holder99("hedged").all(r => float(r.kupiec_p) > 0.05 and float(r.kupiec_p) / 2 < 0.05 and float(r.hits) > float(r.expected)), message: "Kupiec at 99 for the hedged holder no longer rejects one-sided only")
  assert(holder99("hedged").all(r => (float(r.binom_p) < 0.05) == (r.hedge == "WTI")), message: "the exact test at 99 no longer rejects for the hedged holder on WTI alone")
  assert(cells("price rise") == cells("price fall") and beyond("price rise") == cells("price rise") and beyond("price fall") == 0, message: "the closure return is no longer a hit in every refiner cell and no holder cell")
  assert(span("rise", 99).at(0) > 2 * span("fall", 99).at(1), message: "the two tails are no longer clearly apart at 99")
  assert(span("rise", 95).at(0) > span("fall", 95).at(1), message: "the refiner's 95 percent counts are no longer above the holder's")
  // The arm that keeps every row: the three readings that the text says change with it.
  let binom-kept = bt("wti", "hedged", 99, "fall", "binom_p") + "_unadj"
  for hedge in ("brent", "wti") {
    for position in ("hedged", "unhedged") {
      let ind-key(lv, side) = bt(hedge, position, lv, side, "ind_p") + "_unadj"
      let ind-kept(lv, side) = nums.at(ind-key(lv, side))
      assert(ind-kept(95, "rise") < 0.05, message: "a 95 percent buyer cell with every row kept no longer rejects independence")
      assert(calc.min(ind-kept(99, "rise"), ind-kept(95, "fall"), ind-kept(99, "fall")) > 0.05, message: "independence with every row kept rejects outside the 95 percent buyer cells")
    }
  }
  assert(nums.at(binom-kept) > 0.05, message: "the hedged holder's exact test at 99 on WTI rejects with every row kept")
  assert(span("rise", 95).at(1) < 2 * span("fall", 95).at(0), message: "at 95 the refiner's counts are no longer less than twice the holder's")
  let es-key(w) = vk("brent", w, "unhedged", 95, "rise", "es_usd") + "_unadj"
  let es-kept(w) = nums.at(es-key(w))
  assert(es-kept("pre") / es-kept("post") > 0.55, message: "with every row kept the pre-war buffer no longer covers more than half")
  let hold-lo-kept = bt("brent", "unhedged", 95, "fall", "es_extra_usd_lo") + "_unadj"
  assert(nums.at(hold-lo-kept) > 0.1, message: "with every row kept the holder's extra no longer clearly excludes zero")
  let all19 = csv("../thesis/tables/T19_var_es.csv", row-type: dictionary)
  let es(h, s) = all19.find(r => r.hedge == h and r.arm == "unadjusted" and r.sample == s and r.side == "price rise" and r.position == "unhedged" and r.level == "95")
  assert(("Brent", "WTI").all(h => float(es(h, "Pre-war").es_usd_hi) >= float(es(h, "Post-break").es_usd_lo)), message: "the refiner's ES intervals no longer overlap with every row kept")
  for h in ("Brent", "WTI") {
    let r95 = t20.find(r => r.hedge == h and r.side == "price rise" and r.position == "unhedged" and r.level == "95")
    let r99 = t20.find(r => r.hedge == h and r.side == "price rise" and r.position == "unhedged" and r.level == "99")
    assert(closure-net > float(r95.var_pre) and closure-net < float(r99.var_pre), message: "the closure return without the roll step no longer sits between the 95 and 99 VaR")
  }
  for r in t19.filter(r => r.sample == "Post-break" and r.level == "95") {
    let pre = c19(r.hedge, "Pre-war", r.side, r.position, 95)
    assert((float(pre.es_usd_hi) < float(r.es_usd_lo)) == (r.side == "price rise"), message: "the ES intervals no longer separate only for the refiner")
  }
  for r in t19.filter(r => r.position == "unhedged") {
    let h = t19.find(x => x.hedge == r.hedge and x.sample == r.sample and x.side == r.side and x.level == r.level and x.position == "hedged")
    for m in ("var_usd", "es_usd") {
      assert(float(r.at(m + "_lo")) <= float(h.at(m + "_hi")) and float(h.at(m + "_lo")) <= float(r.at(m + "_hi")), message: "a hedged interval no longer overlaps the unhedged one")
    }
  }
  for hedge in ("Brent", "WTI") {
    for side in ("price fall", "price rise") {
      let pre = c19(hedge, "Pre-war", side, "unhedged", 95)
      let post = c19(hedge, "Post-break", side, "unhedged", 95)
      assert(float(pre.var_usd_hi) < float(post.var_usd_lo), message: "the 95 VaR intervals before and after overlap")
    }
  }
}

The comparison uses one dollar scale for both windows. Multiplying return
losses by the last pre-war Shanghai price of
\$#num("var_ref_price", digits: 2) per barrel (@eq-dollar-loss) gives an approximate dollar
loss at that price. This conversion understates the dollar cost of a given
proportional rise when the purchase price exceeds the reference price.
It also approximates a proportional return by a log return, which matters
most on days with large price changes.

The risk of the exposure rose. For a refiner the unhedged 95 percent VaR on the Brent sample is
#usd-ci(vk("brent", "pre", "unhedged", 95, "rise", "var_usd")) dollars per barrel before the war, on
#cnt("hedge_brent_pre_nobs") returns, and #usd-ci(vk("brent", "post", "unhedged", 95, "rise", "var_usd"))
after the closure, on #cnt("hedge_brent_post_nobs"). For a holder it is
#usd-ci(vk("brent", "pre", "unhedged", 95, "fall", "var_usd")) before and
#usd-ci(vk("brent", "post", "unhedged", 95, "fall", "var_usd")) after. For both instruments and on both
tails the interval after the closure lies wholly above the one before it (@tab-var). The expected
shortfall rises as well, but its two intervals separate only for the refiner, and only with the roll rows dropped. At 99 percent the window
after the closure holds #c19("Brent", "Post-break", "price rise", "unhedged", 99).tail returns beyond its quantile, so the 99 percent figures are imprecise. The hedged and unhedged intervals overlap in every cell of @tab-var
and also at 99 percent, but these comparisons do not directly test the effect of hedging on tail losses.

@tab-var gives the 95 percent VaR and ES of Shanghai crude, in dollars per barrel, before the war and after the closure, with the
#num("var_level_pct") percent bootstrap interval beneath each. The tail is the one in which a loss occurs: a price rise for a refiner,
a price fall for a holder. The hedged position carries the pre-war ratio. Every row on which either leg rolled is dropped.

#block(breakable: false)[#figure(
  text(size: 8.5pt, table(
    columns: 7,
    align: (left,) + (center,) * 6,
    table.header(
      [Hedge], [Tail], [Position], [VaR before (\$/bbl)], [VaR after (\$/bbl)], [ES before (\$/bbl)], [ES after (\$/bbl)],
    ),
    ..("Brent", "WTI").map(hedge => (
      ("price rise", [Price rise]), ("price fall", [Price fall]),
    ).map(side => ("unhedged", "hedged").map(position => {
      let pre = c19(hedge, "Pre-war", side.at(0), position, 95)
      let post = c19(hedge, "Post-break", side.at(0), position, 95)
      let cell(r, m) = [#fixed(r.at(m + "_usd"), d: 2) \ (#fixed(r.at(m + "_usd_lo"), d: 2) to #fixed(r.at(m + "_usd_hi"), d: 2))]
      (
        hedge, side.at(1), if position == "hedged" [Hedged] else [Unhedged],
        cell(pre, "var"), cell(post, "var"), cell(pre, "es"), cell(post, "es"),
      )
    }))).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-var>]

=== Coverage of Pre-War Limits

The backtest holds each pre-war VaR fixed. A hit occurs when the return exceeds
the buyer's upper limit or falls below the holder's lower limit, depending on the
tail under study. The return from #longdate("prewar_end"), to #longdate("break_date"),
crosses the split and is scored in neither window.

The unconditional coverage test of #cite(<kupiec1995techniques>, form: "prose")
asks whether the hit rate equals $1-c$. This is the test specified in $H_3$.
The independence test of #cite(<christoffersen1998evaluating>, form: "prose")
asks whether the chance of a hit differs according to whether the preceding
retained observation was a hit. The joint test assesses conditional coverage.
The reported reference probabilities treat the estimated pre-war limit as given
and do not propagate the sampling uncertainty of that quantile. Clustering
also weakens the independent-trials assumption of the binomial comparison.

The post-closure windows contain #cnt("hedge_brent_post_nobs") returns for Brent and
#cnt("hedge_wti_post_nobs") for WTI. At 99 percent only #num(bt("brent", "unhedged", 99, "fall", "expected"))
hits are then expected, too few for the chi-squared approximation behind Kupiec's statistic to be trusted. The exact binomial probability of at least as many hits is therefore reported beside it. Kupiec's test is two-sided, since it rejects too few hits as well as too many, while the exact probability is one-sided. The rejection threshold is 5 percent. Neither confidence level had priority in the
proposal, and the discussion starts at 95 percent because the expected count of
#num(bt("brent", "unhedged", 95, "fall", "expected")) hits in the Brent sample
makes the comparison more informative. The cells are not independent replications: the two positions share their days, and the hits at 99 percent are among those at 95 percent.

For the unhedged holder, the 95 percent VaR was exceeded
#cnt(bt("brent", "unhedged", 95, "fall", "hits")) times on the Brent sample
and #cnt(bt("wti", "unhedged", 95, "fall", "hits")) times on the WTI sample,
against expected counts of #num(bt("brent", "unhedged", 95, "fall", "expected"))
and #num(bt("wti", "unhedged", 95, "fall", "expected")). At this level
Kupiec's test rejects coverage for both instruments and both positions
(#box[$p < 0.001$], @tab-backtest). The independence test finds no evidence of
clustering for the holder at either level, although few hits limit its power.

At 99 percent, neither test rejects for the unhedged holder. The
#cnt(bt("brent", "unhedged", 99, "fall", "hits")) hits on the Brent sample give
#pv(bt("brent", "unhedged", 99, "fall", "kupiec_p")) on the two-sided Kupiec test
and #pv(bt("brent", "unhedged", 99, "fall", "binom_p")) on the one-sided exact test, and those on the WTI
sample give similar values. The hedged position has #cnt(bt("brent", "hedged", 99, "fall", "hits")) hits on each sample, one more. The exact test then rejects at 5 percent for WTI
(#pv(bt("wti", "hedged", 99, "fall", "binom_p"))) and just fails to for Brent
(#pv(bt("brent", "hedged", 99, "fall", "binom_p"))), while Kupiec's test rejects for neither, although a one-sided
version of it would for both. A single day thus separates the readings, and the evidence for the holder at this level is
inconclusive.

For the buyer, hits range from #span("rise", 95).at(0) to #span("rise", 95).at(1)
at 95 percent and from #span("rise", 99).at(0) to #span("rise", 99).at(1) at
99 percent. Both coverage tests reject throughout. These counts exceed the
holder's, but the difference between tails has not been tested. The
independence test, read at the same 5 percent threshold, rejects only for the buyer's
95 percent VaR on the WTI sample, hedged and unhedged. The test considers adjacent retained
returns and can miss longer clusters such as those visible in @fig-backtest.
Neither coverage test measures the size of losses beyond the limit.

Whether the excluded return across the closure exceeds the unhedged buyer's
99 percent limit depends on how the roll of the Shanghai contract is treated.
The return in dollars, #num("bt_closure_return", digits: 4) in logarithms, would put the buyer
above the limit in #if beyond("price rise") == cells("price rise") [all #cells("price rise")] else [#beyond("price rise") of the #cells("price rise")] comparisons, hedged and unhedged with either instrument at both levels, and the holder in #or-none(beyond("price fall")). Shanghai rolled
on #longdate("break_date"). Subtracting the log of one plus the proportional
roll gap (#fixed(roll-gap, d: 2) percent) leaves the unhedged buyer above the
95 percent limit but below the 99 percent limit on both samples.

Retaining roll dates leaves the coverage failures at 95 percent and the
buyer's failure at 99 percent intact. For the hedged holder on the WTI
sample, the exact test no longer rejects at 99 percent (#pv(bt("wti", "hedged", 99, "fall", "binom_p") + "_unadj")). For the buyer
at 95 percent, independence is then rejected in all four cells, the two on the Brent sample included
(#pv(bt("brent", "unhedged", 95, "rise", "ind_p") + "_unadj") unhedged and #pv(bt("brent", "hedged", 95, "rise", "ind_p") + "_unadj") hedged).
The separate pre-war and post-closure intervals for the buyer's unhedged
expected shortfall now overlap.

@tab-backtest gives the backtests of the fixed pre-war VaR after the closure, without roll dates and with the hedge ratio at its
pre-war value. The $p$-values in the last four columns are those of Kupiec's test, the one-sided binomial test, the test of independence
and the joint test of conditional coverage.

#block(breakable: false)[#figure(
  text(size: 8.5pt, table(
    columns: 10,
    align: (left,) + (center,) * 9,
    table.header(
      [Hedge], [Tail], [Position], [Level], [Hits], [Expected], [Kupiec $p$], [Exact $p$], [Indep. $p$],
      [Joint $p$],
    ),
    ..("Brent", "WTI").map(hedge => (
      ("price rise", [Price rise]), ("price fall", [Price fall]),
    ).map(side => ("unhedged", "hedged").map(position => ("95", "99").map(level => {
      let r = t20.find(x => x.hedge == hedge and x.side == side.at(0) and x.position == position and x.level == level)
      let p(col) = if float(r.at(col)) < 0.001 { "<0.001" } else { fixed(r.at(col)) }
      (
        hedge, side.at(1), if position == "hedged" [Hedged] else [Unhedged], level + "%", r.hits,
        fixed(r.expected, d: 2), p("kupiec_p"), p("binom_p"), p("ind_p"), p("cc_p"),
      )
    })))).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-backtest>]

@fig-backtest plots the Shanghai returns behind these tests, with Brent as the hedge at the top and WTI at the bottom, unhedged on the
left and hedged on the right. The dashed and dotted lines mark the pre-war 95 and 99 percent limits. The dots mark breaches of the 95
percent limit, in blue for buyers and in red for holders.

#block(breakable: false)[#figure(
  image("../thesis/figures/F08_var_backtest.svg", width: 83%),
  caption: [],
) <fig-backtest>]

The rise in volatility accounts for most of these breaches. On the days of the Brent sample the standard deviation of Shanghai's daily return was #fixed(nums.bt_volatility_ratio, d: 1) times as large after the closure as before it. If every pre-war return is multiplied by
that ratio and nothing else changes, the pre-war 95 percent limits are exceeded on #num("bt_stretched_hits_pct", digits: 0) percent of the days by falls and on #num("bt_stretched_rise_hits_pct", digits: 0) percent by rises. The
observed shares are #num("bt_brent_unhedged_95_hits_pct", digits: 0) and #num("bt_brent_unhedged_95_rise_hits_pct", digits: 0) percent. Prices can become more volatile while they stay linked, so the failure of the limits is a result about risk and says little about fragmentation.
This comparison describes the counts and is not a test, and it was added after the analysis was complete (@sec-posthoc).

The Brent backtest also covers a single period of #cnt("hedge_brent_post_nobs")
returns, so a failure of coverage in it cannot distinguish an effect
specific to the closure from a general weakness of fixed limits under stress.

=== Expected Shortfall for a Buyer <sec-held>

// As in 7.3, each claim a table could overturn is asserted, so a rebuild on changed results stops.
#{
  let rows(side, lv) = t20.filter(r => r.side == side and r.level == str(lv))
  assert((rows("price fall", 95) + rows("price rise", 95)).all(r => float(r.es_extra_usd_lo) > 0), message: "extra ES at 95 includes zero")
  assert((rows("price fall", 99) + rows("price rise", 99)).all(r => float(r.es_extra_usd_lo) < 0 and float(r.es_extra_usd_hi) > 0), message: "extra ES at 99 excludes zero")
  let cover = nums.at(vk("brent", "pre", "unhedged", 95, "rise", "es_usd")) / nums.at(vk("brent", "post", "unhedged", 95, "rise", "es_usd"))
  assert(cover > 0.45 and cover < 0.55, message: "the pre-war buffer is no longer about half of the post-closure shortfall")
  let un = nums.at(bt("brent", "unhedged", 95, "rise", "es_extra_usd"))
  let hd = nums.at(bt("brent", "hedged", 95, "rise", "es_extra_usd"))
  assert(nums.at(bt("brent", "unhedged", 95, "rise", "es_extra_usd_lo")) <= hd and hd <= nums.at(bt("brent", "unhedged", 95, "rise", "es_extra_usd_hi")), message: "the hedged extra ES leaves the unhedged interval")
  assert(un > hd and nums.at("hedge_brent_post_he") < 0.1, message: "hedging no longer helps only a little")
  assert(nums.at(bt("brent", "unhedged", 95, "fall", "es_extra_usd")) < un, message: "the holder's extra is no longer smaller")
}

On the days when an unhedged buyer lost more than the 95 percent VaR, the mean loss, or expected
shortfall, was #usd-ci(vk("brent", "pre", "unhedged", 95, "rise", "es_usd"))
dollars per barrel before the war. After the closure it was
#usd-ci(vk("brent", "post", "unhedged", 95, "rise", "es_usd")), the mean of the
#c19("Brent", "Post-break", "price rise", "unhedged", 95).tail observations
beyond the new quantile. Both use the dates retained for the Brent hedge.
By comparison, #cnt(bt("brent", "unhedged", 95, "rise", "hits")) observations
exceeded the fixed pre-war limit used in the coverage test. The two calculations
therefore use different sets of days.

The estimated increase in expected shortfall across the two windows is
#usd-ci(bt("brent", "unhedged", 95, "rise", "es_extra_usd")) dollars per barrel for the unhedged
buyer, and its interval excludes zero. For a holder the increase is smaller,
#usd-ci(bt("brent", "unhedged", 95, "fall", "es_extra_usd")), and its interval
also excludes zero.

@tab-extra gives the change in expected shortfall after the closure for every position, in dollars per barrel, with 90 percent bootstrap
intervals. Hedged positions use the pre-war ratio. Hedged and unhedged positions both exclude returns that span a roll in either leg.

In that table every 95 percent shortfall increase has an interval above zero.
At 99 percent all intervals include zero, and only
#c19("Brent", "Post-break", "price rise", "unhedged", 99).tail observations
determine the post-closure estimate for the unhedged buyer on the Brent sample.

#block(breakable: false)[#figure(
  text(size: 8.5pt, table(
    columns: 5,
    align: (left,) + (center,) * 4,
    table.header(
      [Hedge], [Tail], [Position], [Extra ES at 95% (\$/bbl)], [Extra ES at 99% (\$/bbl)],
    ),
    ..("Brent", "WTI").map(hedge => (
      ("price rise", [Price rise]), ("price fall", [Price fall]),
    ).map(side => ("unhedged", "hedged").map(position => {
      let cell(level) = {
        let r = t20.find(x => x.hedge == hedge and x.side == side.at(0) and x.position == position and x.level == level)
        [#fixed(r.es_extra_usd, d: 2) \ (#fixed(r.es_extra_usd_lo, d: 2) to #fixed(r.es_extra_usd_hi, d: 2))]
      }
      (hedge, side.at(1), if position == "hedged" [Hedged] else [Unhedged], cell("95"), cell("99"))
    }))).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-extra>]

With the pre-war Brent ratio of #fx("hedge_brent_pre_ratio") (interval #fx("hedge_brent_pre_ratio_lo")
to #fx("hedge_brent_pre_ratio_hi")), the buyer's post-closure expected shortfall is
#usd-ci(vk("brent", "post", "hedged", 95, "rise", "es_usd")) dollars per barrel. The increase
relative to the hedged pre-war position is #usd-ci(bt("brent", "hedged", 95, "rise", "es_extra_usd"))
dollars per barrel. At the point estimates this increase is smaller than for the unhedged position. Each
interval, however, measures a change over time for one position, with the hedge ratio held fixed for
the hedged position,  and neither measures the difference between those changes.

=== Risk After Hedging <sec-risk-interpretation>

The two parts of $H_3$ come out differently. The first, a fall in hedge effectiveness, is not supported (@sec-effectiveness). The hedge removed little
of the variance in either period, and what it left roughly tripled because the variance itself grew. The second, that a loss limit estimated
before the war fails the coverage test after the closure, is supported at the 95 percent level, on both tails and for both instruments (@tab-backtest).
At 99 percent it holds for the buyer, whose tail was added to the design later (@sec-posthoc). For the holder only the position hedged with WTI fails there, and only by the one-sided test. 
#assert(("brent", "wti").all(i => ("unhedged", "hedged").all(p => nums.at(bt(i, p, 99, "rise", "kupiec_p")) < 0.05 and nums.at(bt(i, p, 99, "fall", "kupiec_p")) > 0.05 and (nums.at(bt(i, p, 99, "fall", "binom_p")) < 0.05) == (i == "wti" and p == "hedged"))), message: "the 99 percent verdicts of the backtest changed")

These comparisons describe a buyer exposed to Shanghai futures in dollars.
Forward purchases, freight costs and the ability to pass costs on to customers
would change a refiner's exposure. 


== Discussion <sec-results-synthesis>

#include "discussion.typ"

=== Evidence on Fragmentation <sec-fragmentation-evidence>

The most visible sign that something changed is the gap between Brent and Shanghai crude. Its median size rose from \$#fixed(nums.desc_gap_usd_median_pre, d: 2) per barrel before the closure to
\$#fixed(nums.desc_gap_usd_median_post, d: 2) after it, and it was wide, by the measure of @sec-descriptives, on #calc.round(nums.desc_gap_usd_wide_pct_post) percent of the days after the closure against 5 percent before it, a count added after the results were known (@sec-posthoc). The gap also changed direction: Brent stood \$#fixed(nums.desc_spread_brent_sc_post_max, d: 2) above Shanghai on
#longdate("desc_spread_brent_sc_post_max_date"), and Shanghai \$#fixed(-nums.desc_spread_brent_sc_post_min, d: 2) above Brent on #longdate("desc_spread_brent_sc_post_min_date"), so a single shift in the mean does not describe what happened. Such gaps are not unique to the closure, however. In 2022, around the invasion of Ukraine, they were almost as frequent, and measured against the price of oil
they were more frequent in a stretch of 2020 (#calc.round(nums.desc_gap_pct_wide_pct_worst) percent of the days, against #calc.round(nums.desc_gap_pct_wide_pct_post) percent after the closure). Nor did they end with the memorandum to open the Strait: #num("chron_gap_wide_days_late") of the #num("desc_gap_usd_wide_days_post") fall on or after the day it was signed (@fig-closure-gap).
A wide gap could reflect a change in the relative cost of obtaining oil, slower correction of the gap or both. Larger daily price moves also widen it, because the two markets settle at different hours, and so does a steeper forward curve, because the two contracts are for different delivery months (@sec-panel). The size alone does not say which.

The rule fixed in advance speaks of fragmentation only if two findings come together: no long-run relation after the closure, and no return of the spread even outside the band (@sec-weiner). Read at its strictest, the evidence gives both. The
trace statistic corrected for sample size, set against the critical values for prices without a trend, leaves no relation (@sec-rank-results), and at the headline delay the threshold model detects no return outside the band
(@sec-band). The thesis does not draw that conclusion, for three reasons:

- the trace test at the critical values chosen in advance finds one relation after the closure;
- the spread measured by the pre-war relation, of which Shanghai is a part, is classed as stationary after the closure, in dollars and in yuan, whereas a broken link would leave it without a level to return to; and
- the return outside the band is detected at #num("tarpost_t_out_sig", digits: 0) of the #num("tarpost_delays", digits: 0) delays, and at the headline delay the two regimes outside the band hold only
  #num("tarpost_n_out", digits: 0) of the #num("tarpost_nobs", digits: 0) days, too few for a failure to detect it to carry weight.
#{
  let post = csv("../thesis/tables/T32_tar_postbreak.csv", row-type: dictionary)
  assert(post.all(r => r.ur_verdict == "I(0)") and nums.split_rank_post_daily == 1 and nums.tarpost_p_t_out > 0.05, message: "the three reasons against reading fragmentation no longer hold")
}

The second reason carries the most weight, because the relation that the trace test finds may not include Shanghai. It is not decisive, however. Shanghai has only about one third of Brent's weight in that spread, so a move of Shanghai alone shows in it only in part.
#assert(calc.abs(float(csv("../thesis/tables/T31_headline_test.csv", row-type: dictionary).find(r => r.headline == "true" and r.frequency == "Daily" and r.currency == "USD").beta_sc_pre) + 1 / 3) < 0.04, message: "Shanghai's weight before the closure is no longer about one third")

The opposite reading, that the three prices stayed one market, is not established either. A third possibility is that Shanghai alone drifted away while Brent and WTI stayed tied, which the rule cannot detect (@sec-weiner). Three
results fit it. The relation estimated after the closure gives Shanghai hardly any weight, Shanghai's response to the spread cannot be told from zero, and a relation between Brent and WTI alone is not rejected in any daily dollar specification with at least one lagged difference
(@sec-postbreak). Three others count against it. With no lagged differences that relation is rejected, the spread that contains Shanghai is classed as stationary, and Shanghai's estimated weight moves with the lag order. The separation of Shanghai is therefore a possibility that the data leave open and not a finding. The most direct test of it, whether the gap between Brent and Shanghai alone still returns, was not part of the design.
#{
  let zero = csv("../thesis/tables/T16_lop_beta_restriction.csv", row-type: dictionary).filter(r => (
    r.currency == "USD" and r.frequency == "Daily" and r.window == "Post-break" and r.k_ar_diff == "0" and r.pair == "Brent and WTI"
  ))
  assert(zero.len() > 0 and zero.all(r => r.reject == "true"), message: "a relation of Brent and WTI alone is no longer rejected at zero lags after the closure")
}

The adjustment comparison asks whether Shanghai responds less to the spread. Its coefficient does fall, but the spread itself is measured differently in the two periods. With the pre-war
weights in both, only #daily-tests.held of the #cnt("head_specs_daily") daily dollar specifications detect a decline, and Shanghai's estimated response stays positive in all of them (@sec-postbreak). Nor does the spread return more slowly when each period has its own relation, but after the closure that spread is mostly Brent against WTI. The rolling estimates point both ways. A short window can give a small response even before the war, yet with the pre-war relation held only one ordinary window was as low as the last (@sec-rolling).

The searches for a break and the threshold model do not decide between the readings either. The mean of the spread is higher than in the last pre-war observations but not clearly higher than in the full history
(@sec-break-dates), and an estimated break close to a known disruption is weak evidence for its cause (@sec-validation). A wider band of inaction could also make gaps persist. The
estimated threshold is higher after the closure, but at the headline delay the evidence
of nonlinear dynamics is strongest for past changes in the spread, and a more dispersed spread can also raise a fitted threshold. Nor does a higher threshold show that larger gaps were closed again: at the two delays where the case for a wider band holds up best, #delay-list(band-delays.kept-block) days, no return from outside the band is detected (@sec-band).

=== Implications for a Buyer <sec-implications>

A refiner with a Brent hedge has to choose both the hedge ratio and a cash
reserve. The ratio depends on how closely daily returns move together, while
the reserve needed for a price rise depends on the size of losses that remain.
The backtest gives a reason to reassess a reserve based on pre-war prices even
if the hedge ratio stays unchanged.

== Summary of Findings <sec-findings>

The alignment experiment answers the measurement question in @sec-objectives. Both markets give the same peak location before and after the disruption. @tab-findings separates that observation from the economic hypotheses in @sec-hypotheses. All estimates use Shanghai prices in dollars.

// The chapter states these outcomes in words; fail the build if a rerun changes them.
#{
  assert(nums.at("head_p_daily") > 0.05, message: "the headline test now rejects at 5 percent")
  assert(nums.at("tarpost_claim_headline") == 0 and nums.at("tarpost_claim_headline_block") == 0, message: "the widening claim now stands at the headline delay")
  assert(nums.at("hedge_brent_post_he") > nums.at("hedge_brent_pre_he"), message: "Brent hedge effectiveness now falls")
}

#block(breakable: false)[
#figure(
  table(
    columns: (21%, 37%, 42%), align: left,
    table.header([Question], [Finding], [Limit on interpretation]),
    [Timing], [*Descriptive.* The strongest positive correlation pairs each Atlantic return with Shanghai one session later.], [The peak can arise from the observation windows alone. A shifted return measures a different holding period.],
    [Adjustment ($H_2$)], [*Not established.* The daily estimate falls from #fx("head_alpha_pre_daily") to
      #fx("head_alpha_post_daily") (one-sided #box[$p = #fx("head_p_daily")$]).],
      [In the headline model the spread after the closure is almost entirely Brent against WTI, and the test has little power. The earlier estimate is itself smaller once Shanghai's contract changes are marked. #cnt("head_rejected_daily") of #cnt("head_specs_daily") daily specifications reject, but only #daily-tests.held with the
      pre-war relation in both windows.],
    [Threshold ($H_(2"b")$)], [*Not established.* The estimate rises at #out-of("tarpost_higher", "tarpost_delays") delays.],
      [At the headline delay the block intervals overlap and the comparison fails the reliability check. The criterion for a
      wider band is met at #cnt("tarpost_claim") delays on independent draws and #cnt("tarpost_claim_block") on blocks,
      with linearity also rejected at #band-post.at("USD-claim") and #band-post.at("USD-claim-block"). Meeting it does not show that larger gaps closed again.],
    [Rank ($H_1$)], [*Described, not tested.* The daily trace procedure selects rank #num("split_rank_pre_daily", digits: 0) before and #num("split_rank_post_daily", digits: 0) after the split.],
      [A shorter window tends to give a lower rank even without a change. The first count is two with critical values for prices without a trend.],
    [Break timing], [*Unclear.* The mean of the daily spread is \$#fx("cl_shift_daily", d: 2) higher after the split than in the last 250 sessions before it.],
      [The simulated test rejects at only one of two bandwidths. No shift is detected against the whole pre-war period,
      and the searches do not date it reliably.],
    [Hedge ($H_3$)], [*Not supported.* The Brent hedge removes a share of #fx("hedge_brent_pre_he") of the daily variance before the split and
      #fx("hedge_brent_post_he") after it, so no
      fall is detected.],
      [The interval for the change includes zero. Both shares may be low partly because the markets settle at different hours.],
    [Coverage ($H_3$)], [*Supported.* Losses exceed the pre-war 95 percent limit too often on both tails.],
      [The rise in volatility accounts for most of the breaches. The buyer’s tail was added later.],
    table.hline(),
  ),
  caption: [],
) <tab-findings>
]

#block(breakable: false)[
#heading(level: 2, numbering: none, outlined: false)[Chapter Summary]

Both Atlantic series align most strongly with the following Shanghai session. The result survives the checks for carried prices and individual observations. The sampling experiment shows why this finding cannot identify a market response time.

The models leave the extent of market fragmentation unresolved.
The main test does not detect a weaker response of Shanghai, but it had little chance of doing so, and the spread it uses after the closure is mostly Brent against WTI.
The estimated threshold is higher, but the comparison fails the reliability
check at the headline delay. The evidence on the loss limits is stronger:
the pre-war 95 percent limits are exceeded too often for both price rises
and falls, on both the Brent and the WTI sample. That result reflects higher volatility, however, and does not bear on whether the prices stayed linked. The Conclusion discusses what these results can show, given that there is only one disruption.
]
