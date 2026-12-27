#import "template.typ": cnt, num, longdate

== Model Parameters and Risk Evaluation <sec-model-settings>

A one-session shift in a cross-correlation, a lag in a fitted model and a holding period have different meanings. The first shifts one column relative to another. The second specifies how much past information enters an equation. The third sets the dates over which a gain can offset a loss. The following comparisons keep those choices separate.

=== Price Levels and the Weighted Gap

The level analysis estimates a weighted combination of the three prices, called the spread. A combination that fluctuates around a stable level while the component prices wander is evidence of cointegration. The rank counts independent stationary combinations. The test after the split has too few observations for a reliable large-sample decision, so that rank is descriptive.

The primary vector error-correction model (VECM) uses dollar levels, one relation, an unrestricted constant and two lagged changes per price. The coefficient on the previous spread is the adjustment coefficient. The one-sided comparison at 5 percent asks whether Shanghai's coefficient fell. One calculation fits the weights separately and one holds the earlier weights fixed. The latter comparison is essential because the fitted combination can give Shanghai very little weight. The lag choice followed a preliminary replication run. @sec-posthoc records the departure from the original rule.

The break search asks whether a change in the mean of the spread can be located from the observations. It is checked against the documented 2022 invasion date. A separate comparison fixes the date at #longdate("break_date"). The threshold autoregression (TAR) permits different responses inside and outside a fitted band. It searches #cnt("tar_grid") candidates between the 10th and 90th percentiles of the absolute lagged spread. The main delay is one session. Daily checks extend to #cnt("tar_daily_delays") sessions. A higher threshold alone cannot establish a wider band. @sec-threshold gives the rules for usable resampling intervals.

=== Evaluating a Fixed Position

Only contemporaneous returns enter the hedge. The exposure is the Shanghai contract converted to dollars. The reference is Brent, with WTI as a second calculation. The minimum-variance ratio in @eq-projection is fitted in each period, then the pre-war ratio is also carried unchanged into the second period. The first comparison gives a fitted fraction. The second describes a position that could have been chosen without knowing the later returns.

Risk is evaluated from the variance of the residual and the fraction of returns beyond fixed pre-war loss limits. A 95 percent limit allows a 5 percent breach rate on the specified tail. Value at risk (VaR) denotes the loss limit. Expected shortfall (ES) averages the losses in the tail. The two sides represent an existing holder and a future buyer. The hedge intervals use #cnt("hedge_reps") stationary bootstrap draws with a mean block length of #num("hedge_block") paired observations. The exact forecasts, tail rules and coverage tests appear in @sec-hedging.
