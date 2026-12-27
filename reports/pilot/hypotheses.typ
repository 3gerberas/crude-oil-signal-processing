#import "template.typ": num, cnt, longdate

== Original Risk and Market Questions <sec-hypotheses>

The September 2026 proposal asked whether adjustment weakened, the range of small persistent gaps widened, the number of stable price combinations fell or daily hedges lost effectiveness. The labels Q1 to Q3 and the associated hypotheses below refer to that proposal. The timing experiment was added after its results were known. It changes none of the original decision rules.

The internal proposal of September 25, 2026, specified the hypotheses, the one-sided adjustment test and
its significance level before any post-break estimates were computed. No external registry was used.
The headline comparison keeps the lag order, that is, the number of past changes of each price in the model, of
#cite(<fanelli2026hmm>, form: "prose"), the published study that the thesis replicates. That order, chosen
after a preliminary run on the replication data but before the comparison, departs from the planned
rule, which was to let the Schwarz information criterion choose the order from the data in both windows. The threshold model
also has a delay, the number of sessions back at which the gap is measured, and its headline value was chosen before threshold estimation.
@sec-posthoc records later decisions, including the reliability check on threshold intervals, and @sec-postbreak also gives the result under the planned rule.

#set terms(separator: [. ])

/ Q2, adjustment: Did Shanghai's signed adjustment coefficient, which measures how strongly its price
  responds to the gap, fall after the closure?
  Under the normalization used in the vector error-correction model (VECM),
  $H_2$ predicts $alpha_"SC"^"post" < alpha_"SC"^"pre"$. The accompanying tests
  ask which prices adjust within each period.
/ Q2b, band of inaction: Did the estimated band around the pre-war relation widen?
  Is the pattern consistent with a partial unit root, in which the gap wanders freely
  inside the band and is pulled back toward equilibrium outside it? The band
  is estimated by threshold autoregressive (TAR) models. Hypothesis $H_(2"b")$:
  $theta_"post" > theta_"pre"$, where $theta$ is the threshold in
  dollars per barrel.
/ Q1, rank: In a system of $N$ series, did the cointegrating rank $r$ fall? The number of common
  stochastic trends, the wandering components that the prices share, is #box[$N - r$] and would then have risen.
  Hypothesis $H_1$: $r_"post" < r_"pre"$. The rank is estimated with the Johansen trace test, whose critical values hold for large samples, and the post-break sample is too short for them (@sec-cointegration). The rank after the break is therefore reported descriptively and carries no
  inferential claim.
/ Q3, risk: How did cross-hedge basis risk, the risk left when one crude is hedged with futures on another, change for an Asian refiner
  hedging Gulf-linked exposure with Brent futures? Hypothesis $H_3$ has two
  parts. First, hedge effectiveness (HE), the proportional reduction in the
  variance of the exposure's returns achieved by the minimum-variance hedge
  (@sec-risk-background), fell, so that $"HE"_"post" < "HE"_"pre"$. Second, a
  value-at-risk (VaR) model estimated on the pre-war sample fails the Kupiec
  test of unconditional coverage after the break. VaR is a loss limit that should be exceeded on a
  stated share of days, such as 5 percent, and the test compares that share with the share observed
  (@sec-risk-background).


The direction of the risk comparison is pre-war effectiveness minus post-break effectiveness. A positive value indicates a fall. The full decision rules are in @app-models.
