#import "values.typ": cfg, post, pre, sample-count, dec, control
#import "template.typ": commas
#let sim = csv("tables/T40_sampling.csv",row-type:dictionary)
#let pick(p,f) = sim.find(r=>r.period==p and float(r.offset)==f)
#let long = pick("Pre-war",0.5)
#let short = pick("Post-break",0.5)
#let pc(v) = str(calc.round(100*float(v),digits:1))
#let offset(v) = ("0","¼","½","¾","1").at(int(float(v)*4))

== Sampling Windows and Delay Recovery <sec-control-results>

The controlled input of @sec-overlap has no propagation delay. Its two observers share exactly the same changes. Yet when three quarters of the interval lie after the earlier observation, the program consistently finds a larger coefficient at lag one. The size of this effect can be compared directly with the known population calculation.

#figure(image("figures/F14_sampling.svg",width:100%),caption:[]) <fig-calibration>

@fig-calibration plots the difference between the two coefficients against the offset. The line gives the population value $2f-1$. Each marker averages #commas(str(cfg.dsp_trials)) independently generated records. Its vertical bar spans the middle 90 percent of the differences in those records. Both panels have the same vertical scale. Only the number of observations per record changes.

At zero offset the two records coincide sample for sample. At a full interval the lagged columns coincide. The other correlation at each endpoint fluctuates around zero, so an individual *difference* can exceed one in magnitude even though neither correlation does. Treating this as a normalization error would confuse a difference of coefficients with a single coefficient.

=== Comparison Against the Known Answer

@tab-calibration separates the two mean coefficients. The last column counts the fraction of runs in which the lag-one estimate exceeds the zero-lag estimate. The rows labeled one half are the most informative about the risk of assigning a direction where the population gives no preference.

#block(breakable:false)[#figure(
  text(size:9pt,table(
    columns:(auto,auto,1fr,1fr,1fr,1fr,auto,auto),align:right,
    table.header([$N$],[$f$],[Mean $C_0$],[Mean $C_1$],[True $D$],[Mean $D$],[Central 90%],[$D>0$ (%) ]),
    ..sim.map(r=>(sample-count(r),offset(r.offset),dec(r.zero),dec(r.one),dec(r.truth),dec(r.mean),box[#dec(r.low) to #dec(r.high)],pc(r.positive))).flatten(),
    table.hline(),
  )),caption:[],
) <tab-calibration>]

At equal overlap, the larger sample gives an average difference of #dec(long.mean) and the smaller one #dec(short.mean). Lag one wins in #pc(long.positive) percent and #pc(short.positive) percent of runs. An algorithm forced to pick a single winning lag would give a direction for nearly every record even though neither lag is preferable in the population.

The middle 90 percent range at equal overlap extends from #dec(long.low) to #dec(long.high) with #sample-count(long) matched observations and from #dec(short.low) to #dec(short.high) with #sample-count(short). The wider range in the smaller sample illustrates a precision cost of the short record. Since both calculations use independent normal increments, none of that difference in the design depends on a change in market conditions.

=== A Clock Effect and a True Delay

The second control shifts the entire input sequence by two positions. @tab-delay shows the coefficients for both signs of the lag. The perfect match occurs at one positive shift only. In the overlap experiment an interior offset divides common variation between neighboring shifts. Both experiments can give a positive peak, although only one delays the input itself.

#block(breakable:false)[#figure(
  text(size:9pt,table(
    columns:(auto,)+(1fr,)*6,align:center,
    table.header([Absolute lag],..range(0,cfg.dsp_max_lag+1).map(str)),
    ..(1,-1).map(sign=>(if sign==1 {[$C(+k)$]} else {[$C(-k)$]},..range(0,cfg.dsp_max_lag+1).map(k=>dec(control.find(r=>int(r.lag)==k*sign).r)))).flatten(),
    table.hline(),
  )),caption:[],
) <tab-delay>]

The experiment verifies the sign convention and identifies a limitation of the instrument. A daily lag profile reveals the alignment of *recorded* changes. Establishing a response time for the physical market would require additional observations. In particular, the model parameter $f$ is never estimated from the reported settlement correlations.
