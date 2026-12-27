#import "template.typ": cnt, num, longdate

= The Signal Measurement Problem <ch-intro>

A buyer in Asia records the cost of crude oil each day and compares its changes with the changes in a futures contract traded abroad. If the two columns bear the same dates, pairing their rows seems natural. Yet one exchange may already have settled when news reaches the other. Even if both markets respond immediately, the change can enter one record today and the other tomorrow. A weak correlation between rows can therefore have several explanations. The measurement procedure must distinguish what can be checked with these data from what requires a finer record.

== The Measurement Problem <sec-motivation>

Digital signal processing (DSP) uses numerical operations on sequences of observations to extract a feature of interest. Here the feature is the correlation between price changes as one record is shifted relative to another. The inputs are three sequences of daily futures settlements. Shanghai crude (SC) trades on the Shanghai International Energy Exchange (INE). The other two sequences represent Brent and West Texas Intermediate (WTI). The task is to estimate how strongly their changes move together, how sensitive the estimates are to a shift of one sequence, and whether that sensitivity changes across a documented interruption to oil supply.

A settlement is the value an exchange assigns to a contract for a trading day. Shanghai averages transactions across its trading session. The Brent reference uses a short interval near its close (@sec-contract-terms). The difference affects both the time assigned to a measurement and the fluctuations it retains. No single displacement of a daily series will reproduce the underlying trades.

For example, suppose news arrives after Shanghai has fixed its settlement but before the Atlantic benchmark settles. The new information can affect the Atlantic return bearing today's date. Shanghai can first record it under a later date. Pairing returns by date separates the effects of the same news. Pairing today's Atlantic return with the following Shanghai return can put the two effects together. That pairing also changes the interval of exposure, which matters if the object is to reduce a buyer's loss.

=== Why the Disruption Matters

The U.S. Energy Information Administration dates the effective closure of the Strait of Hormuz to February 28, 2026 @eia2026steo. The last pre-war trading session was #longdate("prewar_end"). The next common date was #longdate("break_date"). That date was fixed before the original comparison. The Shanghai settlement includes trades from the preceding Friday evening, so the boundary in the records is less sharp than the boundary in the calendar (@sec-contract-mechanics).

The first window contains #cnt("desc_n_pre") daily samples and the second #cnt("desc_n_post"). The later record includes several phases of the disruption (@sec-chronology). A large movement in a short record can dominate a correlation estimate. This combination makes the episode a useful test of the measurement procedure and limits how precisely one can estimate a change. There is no unaffected control market here.

== Engineering Objectives <sec-objectives>

The principal output is a curve for each pair and period. Its horizontal coordinate is an integer shift in Shanghai trading sessions. Its vertical coordinate is the correlation of the return pairs that can be formed at that shift. The program reports the number of such pairs with every value. Three questions govern the design.

+ *Alignment.* Which shift gives the largest positive sample correlation for each Atlantic series against SC? How much of the difference between zero and one session remains when both estimates use exactly the same Shanghai dates?
+ *Data quality.* Does the ordering persist if the program excludes returns involving a price carried forward from another day? Can a known delay be recovered without mistaking a missing observation for a shorter interval?
+ *Application.* How much variation remains when an Atlantic position offsets a Shanghai exposure over the same dates? How often do losses exceed limits estimated before the event?

A separate analysis of price levels asks whether the three series correct deviations from a longer-run relation. That question matters because daily timing, persistent separation of prices and risk over one holding period are different properties. A single coefficient cannot measure all three.

== Design and Verification <sec-approach>

The implementation reads the recorded observations, retains their session indices, converts prices to comparable units and marks contract changes. It applies a two-coefficient digital filter to successive log prices. For each lag it aligns the resulting samples, applies a validity rule to both indices and normalizes the sum of their centered products. These operations are simple enough to check by hand on a short record.

The verification uses two independent checks. First, a known shift is introduced into a generated sequence. Recovering the shift tests the sign convention. Second, at zero shift the squared correlation must agree with the share of variance removed by the separately fitted one-instrument hedge on the identical observations. A mismatch would require checking the calendar, sign, units and exclusions before interpreting the result.

=== Relation to Earlier Measurements <sec-research-methods>

#cite(<palao2020>, form: "prose") compared daily changes in these three markets and found that the result depended on whether the Atlantic return preceded Shanghai's by one observation. Their statistic used ranks. The present analysis uses the return values themselves so that the same-day result can be checked against the variance calculation. It further restricts the timing comparison to shared dates and repeats it without carried Atlantic settlements.

This timing experiment was designed after the risk estimates had been seen. It is an exploratory diagnostic. The original price and risk hypotheses retain their original labels and decision rules in @sec-hypotheses. An estimate selected because it was the highest on a plotted curve is treated as a description.

== Scope and Organization <sec-scope>

The daily records allow comparison at integer session shifts. They cannot locate a response within a session, identify which trader acted on news first or establish a causal transmission time. A day without trading may make successive observations several calendar days apart. The risk analysis concerns a futures exposure used as a proxy for a buyer. Actual cargo costs and execution prices are unavailable.

@ch-background explains the measurement chain and documents the sources. @ch-data specifies the settings, the implementation and the tests. @ch-results reports the timing experiment, the behavior of the price levels and the losses on the original dates. @app-roll-dates and @app-robustness give data audits and supplementary results. @app-theory and @app-models contain the economics and the econometric theory and specifications needed to interpret those comparisons.

#heading(level: 2, numbering: none, outlined: false)[Chapter Summary]

The engineering problem is to extract dependence from three differently timed records without erasing their sampling structure. The practical question is how much of that dependence is available over the dates for which a buyer needs protection.
