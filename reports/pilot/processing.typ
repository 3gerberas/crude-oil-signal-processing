#import "template.typ": num, cnt, longdate, commas
#import "values.typ": cfg, control

== Correlation Experiment <sec-extract>

The program takes the panel described in @sec-sources and the contract changes listed in @sec-roll-dates. Its outputs are a file of correlations and valid counts, a matched comparison with resampling intervals and a control record with a known delay. It also generates the two plots in @fig-lags. The same implementation processes both Atlantic channels. Each uses its own joint mask with Shanghai.

#figure(
  text(size:10pt,table(
    columns:(1fr,2.35fr),align:left,
    table.header([Setting],[Value and reason]),
    [Session grid],[Shanghai trading dates in ascending order. One step is one row.],
    [Channels],[$x$ is Brent or WTI. $y$ is SC in dollars.],
    [Transformation],[First difference of the natural logarithm. Keep the positions of undefined returns.],
    [Split],[#longdate("break_date"). Exclude the return crossing the boundary.],
    [Lag grid],[$-#cfg.dsp_max_lag$ to $+#cfg.dsp_max_lag$ sessions in unit steps. Positive means SC is later.],
    [Main mask],[Both returns defined and neither series rolling on the interval.],
    [Sensitivity],[Also exclude a return if either endpoint uses a carried quote on the Atlantic channel.],
    [Matched contrast],[Lag one minus lag zero on common Shanghai dates.],
    [Resampling],[#commas(str(cfg.dsp_draws)) circular block draws of length #cfg.dsp_length per block. Report the 5th and 95th percentiles.],
    [Random streams],[Root seed #cfg.dsp_seed. Separate streams for each channel, period and mask.],
    table.hline(),
  )), caption:[],
) <tab-settings>

=== Constructing the Inputs

The data span #longdate("sample_start") to #longdate("sample_end"). Each return stores its starting and ending dates. Before the split the ending date must be no later than #longdate("prewar_end"). After the split the starting date must be on or after #longdate("break_date"). A shift never crosses this boundary. The first post-break settlement enters as the base for the following return.

The existing risk program supplies the two returns and their validity flags. The filter runs before any roll exclusions. If a change of contract falls between the preceding and current dates, including the current date, the new return is marked. A switch during a holiday can therefore invalidate the next available return. The roll of WTI alone has no effect on the Brent pair.

The primary series match those used to estimate the hedge. A short carry can produce a zero followed by a change that spans several sessions. The additional mask excludes both of those returns. It does not exclude a carried exchange rate. This check isolates the handling of Atlantic prices while keeping the same Shanghai dollar series.

=== Computing the Lag Profile

For each requested shift the program first constructs the overlapping index range. A positive shift removes samples from the right end of the reference index range. A negative shift removes them from the left. Only then does it enforce @eq-mask. It stores a separate count and coefficient for every shift, returning an error for fewer than three pairs, nonfinite inputs or a zero centered length.

Five sessions on either side of zero cover a typical trading week in each direction. This range displays adjacent and more distant associations without scanning the entire short record for a maximum. There is a specific reason to examine the positive one-session shift. An Atlantic settlement can contain news arriving after Shanghai has finished trading on that date. Negative shifts give a check in the other direction. The experiment was added after the main results and its range was never a registered test.

For a record of $N$ returns and a maximum absolute shift $K$, each of the $2K+1$ passes uses at most $N$ pairs. The direct implementation therefore takes work proportional to $N(2K+1)$ and temporary storage proportional to $N$ for the profile. A longer record at the same lag range increases the work linearly. Each pair of slices can be checked against an explicit list of dates. There is no need to assume periodic inputs.

#include "implementation.typ"

=== Holding the Shanghai Dates Fixed

A direct comparison of the curve at zero and one mixes two effects. First the reference sample changes. Second the number of eligible dates changes because the earlier observation must exist. A second calculation fixes an anchor date $t$ for Shanghai. For each eligible anchor it stores the triplet

$ z_t = (x[t-1],x[t],y[t]), quad M[t-1] M[t] = 1. $

The paired contrast for this set of dates is

$ D = "corr"(x[t-1],y[t]) - "corr"(x[t],y[t]). $ <eq-contrast>

The first term uses exactly the same observations as the positive one-session point of the profile. The second can differ from the zero-lag point, which needs no earlier valid row. The code checks the first equality. A positive difference says that the earlier Atlantic observation has a higher signed correlation on those dates. The statistic is computed within each period. It does not test whether the difference itself changed at the split.

=== Resampling and Its Limits

The two correlations share their Shanghai values, so the resampling unit is a complete triplet. Triplets are constructed on the original grid before the program resamples them. In each draw the program chooses starting positions uniformly with replacement in the ordered list of eligible triplets, takes #cfg.dsp_length consecutive triplets from each position, wraps at the end and truncates the final block to the original count. The wrapping applies to the resampling list alone. No price at the end of the record is ever differenced against its beginning.

Both coefficients are recomputed on each draw. The interval in @tab-contrast is the middle 90 percent of the resulting differences. The fixed block size matches the nominal length used in the risk analysis, where block length is random. Here length counts eligible triplets. These can span more sessions across exclusions. Only a few full blocks fit after the split, and a change in the dependence structure within the period would weaken the interpretation. These exploratory intervals are pointwise. They provide no simultaneous guarantee for the strongest lag selected from the profile.

=== Verification and Failure Handling

The control uses 256 independent standard normal draws from the seeded generator and a second vector made by delaying the first by two samples. Two initial zeros preserve its length. At the correct shift all paired values must agree. Reversing the channel order must reverse the lag, and an isolated invalid row must not move any later index. Unit tests compare the implementation against explicit indexing at every shift, check invariance to positive changes of scale and translation, and require rejection of constant inputs.

For real data, the program reads the sample counts, fitted slopes and effectiveness values from the existing hedge table. It checks the counts and recovers the signed zero-lag coefficient as the sign of the fitted slope times the square root of effectiveness. The absolute tolerance is $10^(-10)$ to allow for rounding in the saved file. This identity checks implementation consistency on the same observations. It does not validate future hedge performance.

A revised data archive requires rebuilding the panel and roll table first. A duplicate session, a mismatched hedge count or an inconsistent coefficient stops the calculation. The reproducibility instructions in @app-code distinguish the calculation from the document build. Recompiling the document alone does not update the estimates.
