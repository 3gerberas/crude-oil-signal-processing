#import "values.typ": cfg, profiles, contrasts, control, dec, term, pre, post, sample-count
#import "template.typ": commas, cnt, num
== Correlations in the Market Records <sec-lag-results>

=== Matching the Zero-Lag Calculation

At zero lag the calculation on the full set of eligible Brent dates gave #dec(term("Brent","Pre-war",0).r) before the disruption and #dec(term("Brent","Post-break",0).r) afterward. Squaring the unrounded values gives #num("hedge_brent_pre_he") and #num("hedge_brent_post_he"). Both agree with the independently fitted share of variance removed in @tab-ratios. The corresponding checks on WTI also agree. The zero-lag result therefore reproduces the original pairing before any shift is introduced.

=== Shape of the Lag Profile

@fig-lags plots each series against Shanghai. Every curve has its largest positive value one step to the right of zero. The observed ordering is the same on both sides of the disruption. In particular the shift is present in the pre-war record, so its existence alone cannot be attributed to the closure.

#figure(image("figures/F13_lags.svg",width:100%),caption:[]) <fig-lags>

@tab-lags gives the coefficient and count at every shift. The vertical comparison at any one shift uses different numbers of pairs before and after the split. This helps explain why an isolated value in the shorter record deserves caution.

#let groups = (("Brent","Pre-war"),("Brent","Post-break"),("WTI","Pre-war"),("WTI","Post-break"))
#let ticks = range(-cfg.dsp_max_lag,cfg.dsp_max_lag+1)
#block(breakable:false)[#figure(
  text(size:9pt,table(
    columns:(auto,1fr,auto,1fr,auto,1fr,auto,1fr,auto),
    align:right,
    table.header(
      table.cell(rowspan:2,align:center+horizon)[$k$],
      ..groups.map(g=>table.cell(colspan:2, align:center)[#g.first() #lower(g.last())]),
      ..(( [$C$], [$N_k$] )*4)),
    ..ticks.map(k => {
      let cells = (str(k).replace("-", "−"),) + groups.map(g=>{
        let row = term(g.first(),g.last(),k)
        (dec(row.r),sample-count(row))
      }).flatten()
      cells.map(c=>if k==1 {strong(c)} else {c})
    }).flatten(),
    table.hline()
  )),caption:[],
) <tab-lags>]

At the opposite shift, pairing the Atlantic observation with Shanghai one session earlier gives a coefficient close to zero for Brent in both windows. The largest correlation at a positive shift therefore has a direction. It is consistent with differences in the hours covered by settlement prices. The data do not isolate the effect of those hours from a delayed economic response, the use of a daily average in Shanghai or currency conversion.

The direction agrees with the ordering reported by #cite(<palao2020>,form:"prose") for the earlier part of the market's history. They computed rank correlations. Direct numerical comparison would mix the different coefficients, contracts and calendars. Even a perfect match of the estimated peak would leave the timing within a trading session unresolved.

=== Matched Comparisons and Carried Prices

A reader comparing the Brent coefficients at zero and one might subtract the height at zero directly from the height at one. Before the split, however, the zero-lag coefficient uses #sample-count(term("Brent","Pre-war",0)) observations and the one-session coefficient uses #sample-count(pre). @tab-contrast recomputes the zero-lag coefficient using the same Shanghai dates as the one-session coefficient.

#block(breakable:false)[#figure(
  text(size:9pt, table(
    columns:(auto,auto,auto,auto,1fr,1fr,1fr,auto),align:(left,left,left)+(right,)*5,
    table.header([Series],[Period],[Mask],[$N$],[$C_0$],[$C_1$],[$D$],[90% interval]),
    ..contrasts.map(r=>(r.channel,r.period,r.mode,sample-count(r),dec(r.zero),dec(r.one),dec(r.delta),box[#dec(r.low) to #dec(r.high)])).flatten(),
    table.hline(),
  )),caption:[],
) <tab-contrast>]

Here $C_0$ and $C_1$ denote the matched coefficients. $D$ is the second less the first. Base excludes roll intervals and undefined returns. Fresh additionally drops triplets touching a carried Atlantic price. Each interval resamples complete triplets within one row of the table.

The Brent difference was #dec(pre.delta) before the split and #dec(post.delta) afterward. Both WTI comparisons also favor the previous session. Every lower endpoint remains positive under the stricter mask. Atlantic carries alone therefore cannot account for the ordering. Since exclusions themselves change the mix of dates, the results do not establish what the missing quotes would have been.

=== Implications for Measurement

The largest positive lag is a feature of the recorded pairs. The gains on an Atlantic position held from yesterday to today are realized over that interval. Substituting an earlier gain would change the dates for which protection is being measured. The higher shifted correlations cannot be substituted into the hedge results. They instead explain why those results need to be read alongside a check of the observation grid.

A second issue is scale. Correlation divides out both sample amplitudes. Even if the association between two return series stayed constant, an increase in their amplitudes could make an error of the same relative size much more expensive. The following sections examine the recorded levels and the dispersion of the changes, then return to the variance and loss limits on the original dates.
