#import "template.typ": num, longdate

== Literature Review <ch-literature>

This section reviews what earlier studies found about three topics of this thesis: how the prices of different crude oils move together, how settlement times affect such results, and how well one
crude hedges another. @sec-origins to @sec-baselines describe the studies of the relation between prices in more detail and state which of those could be read only as an abstract, a preprint or a working paper.

=== Earlier Studies

*One market or several.* Adelman described the world oil market as "one great pool" (quoted in @weiner1991pool). #cite(<weiner1991pool>, form: "prose") tested this with correlations of monthly price changes and found that, to a
surprising extent, prices in different regions do not move together. #cite(<rodriguez1993test>, form: "prose") applied cointegration tests to four marker crudes and found a single common trend, which supports one pool. #cite(<weiner1993reply>, form: "prose") replied that unity in the long run says little about the
short run of a supply disruption. The two sides measured different things: the first correlated changes, the second related levels. This thesis keeps the two apart for the same reason.

*Nonlinear adjustment.* Trading has costs, so a small price gap may stay open. #cite(<balke1997threshold>, form: "prose") model this as a gap that returns only when it is large. #cite(<fattouh2010dynamics>, form: "prose") finds such thresholds for pairs of crudes of different quality
and none in the adjustment between WTI and Brent, both of which have a liquid futures contract.

*Shanghai crude oil.* The contract of the Shanghai International Energy Exchange (INE) started trading on #longdate("sc_first_date"). Three studies disagree on whether its price adjusts to Brent and WTI. #cite(<fanelli2026hmm>, form: "prose") estimate a significant
gain for Shanghai on weekly data and none for the other two, and #cite(<yang2020transmission>, form: "prose") find the same pattern on five-minute data, except in the daytime trading of Shanghai. #cite(<di2021shanghai>, form: "prose") find no significant adjustment of Shanghai on daily data. @tab-alpha sets the estimates side by side. The samples, the frequencies and the treatment
of holidays differ, so the source of the disagreement is not clear. @sec-reconciliation examines it.

*Settlement times.* That prices read at different times give misleading correlations has been known for a long time. #cite(<scholes1977estimating>, form: "prose") study the effect on estimated market sensitivities when trades are not synchronous, and #cite(<lo1990econometric>, form: "prose") model
the lead and lag correlations that infrequent trading creates. #cite(<burns1998correlations>, form: "prose") treat markets that close at different hours of the day. For the Shanghai
contract, #cite(<palao2020leadership>, form: "prose") report the lag itself on daily data from March 2018 to June 2020. They use the rank correlation, which compares the order of the returns and not their size. For Shanghai and Brent it is #num("sig_brent_palao_zero", digits: 2) on the same day and #num("sig_brent_palao_one", digits: 2) with the Brent return of the day before, and the authors relate the difference to the trading hours. A regression that allows for these hours names Brent as the only influential market of the three. The lag between the records is therefore a known result. The paper does not study the adjustment coefficient or a hedge, and its data end before the closure. The studies of the adjustment coefficient named above do not measure how much of it the settlement times could create.

*Structural breaks.* #cite(<gregory1996residual>, form: "prose") test for cointegration with one break at an unknown date, and Bai and Perron @bai1998estimating @bai2003computation estimate several breaks in a mean. The design closest to this thesis is that of #cite(<liao2026smooth>, form: "prose"), who take
the invasion of Ukraine in 2022 as a known date and test whether the relation between prices changed after it. Their simulations show low power even with 200 observations after the event.

*Hedging.* #cite(<ederington1979hedging>, form: "prose") evaluates futures hedges by the share of the variance that the best ratio removes. For the Chinese grade Shengli, #cite(<di2021shanghai>, form: "prose") report an effectiveness of #num("hedge_di_he_sc", digits: 2) for Shanghai futures, #num("hedge_di_he_brent", digits: 2) for Brent and
#num("hedge_di_he_wti", digits: 2) for WTI, on data that end in December 2019.

=== The 2026 Closure and the Research Gap <sec-gap>

*Studies of the closure.* Work on the event itself takes the oil price as an input. #cite(<kilian2026iran>, form: "prose") study its effect on inflation in the United States, #cite(<dauphas2026bgvar>, form: "prose") trace a Brent shock through fourteen economies, and
#cite(<mertzanis2026inflation>, form: "prose") relates inflation expectations to news about the war. The U.S. Energy Information Administration (EIA) reports that the gap between Brent and WTI peaked at \$25 a barrel on March 31 @eia2026q1prices, but does not test for a change. The
Oxford Energy Forum discusses the Gulf benchmarks during the crisis @fattouh2026benchmarks @tchilinguirian2026brentdubai, without a statistical analysis.

*Research gap.* Of the studies reviewed here that include Shanghai, the one with the latest sample ends in March 2025 @zanatta2025statarb. The searches conducted through October 2026 found no study that tests for a change between the three benchmarks at the closure, although this finding is limited to the literature located for this review. The reviewed studies of the adjustment coefficient also leave open how large a coefficient the settlement times can create. This thesis addresses both points with the same three records.

*Consequences for the design.* The disagreement about Shanghai makes it necessary to reproduce a published estimate before a change is measured. What the settlement times can create has to be studied on artificial records, because daily data cannot show it directly. And because a long-run
relation can exist beside large daily losses, the hedge is evaluated on the dates on which it is held.
