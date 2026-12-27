#import "values.typ": dec, pre, post
#import "template.typ": commas

== Sensitivity of the Timing Result <sec-influence>

#let cases = csv("tables/T41_influence.csv",row-type:dictionary)
#let pick(s,p) = cases.find(r=>r.channel==s and r.period==p and r.mode=="Base")
#let before = pick("Brent","Pre-war")
#let after = pick("Brent","Post-break")
#let second = pick("WTI","Post-break")
#assert(cases.all(r=>float(r.low)>0))
An extreme price move may affect both correlations used to compute $D$. @tab-delete asks how far the result moves when the program removes one return index at a time. For Brent after the closure, the matched difference was #dec(post.delta). Its smallest value under deletion was #dec(after.low) and its largest was #dec(after.high).

#block(breakable:false)[#figure(
  text(size:9.5pt,table(columns:(auto,auto,auto,1fr,1fr,1fr,1fr),align:(left,left,left)+(right,)*4,
    table.header([Channel],[Period],[Mask],[Indices],[Min. $D$],[Max. $D$],[Max. shift]),
    ..cases.map(r=>(r.channel,r.period,r.mode,commas(r.checked),dec(r.low),dec(r.high),dec(r.shift))).flatten(),
    table.hline(),
  )),caption:[],
) <tab-delete>]

The index count can exceed the number of matched triplets. A pair of adjacent valid rows contributes one triplet but two possible deletions. An isolated valid row contributes neither. The last column gives the largest absolute change from the full matched estimate, with no conversion to a percentage.

The largest change for Brent rose from #dec(before.shift) before the split to #dec(after.shift) afterward. For WTI after the split it reached #dec(second.shift). The short window gives a single return more scope to move the estimate. Even so, every minimum in the table is positive. No one participating return index accounts for the ordering in either window. A sustained period of unusual trading could affect many triplets at once and remains outside this check.

=== A Quantitative Limit of the Sampling Example

The controlled example imposes a restriction that the two correlations sum to one. Using the matched Brent observations, the sum is #dec(float(pre.one)+float(pre.zero)) before the split and #dec(float(post.one)+float(post.zero)) after it. A calibration that attributed the entire effect to the offset would give different answers depending on whether it used lag zero or lag one.

The two implied values after the split would be #dec(1-float(post.zero)) from the same-session coefficient and #dec(post.one) from the shifted coefficient. These are incompatible point estimates under the idealized formula. Sampling error, contract-specific price changes and the averaging used for Shanghai can all affect the comparison. No hypothesis test of that formula on market data is implied here.

The experiment thus supports two conclusions of different scope. The observation window alone can generate a positive peak in a controlled signal. In the market records the positive peak survives two changes to the set of observations. The first is an existence result for a mechanism. The second is an empirical result about the measurements. Neither identifies the actual division of news between the two trading sessions.

=== Consequence for the Rest of the Analysis

For the analysis of levels, the dates remain those of the recorded contracts. Moving Shanghai back one session would pair a price with a different set of intervening news and could move it across a roll or the event boundary. For risk, the loss and offset remain attached to their realized holding interval. These choices preserve the question each calculation was designed to answer.

The remainder of the chapter uses four labels from the original analysis. Q1 concerns the number of stable price combinations. Q2 concerns the response of Shanghai to a weighted gap. Q2b asks whether the range of small gaps widened. Q3 concerns the hedge and the coverage of fixed loss limits. @sec-hypotheses gives their formal statements. None depends on selecting the peak of the correlation curve.
