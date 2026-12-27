#import "template.typ": num, cnt, longdate, nums

= Introduction <ch-intro>

Three crude oil futures prices are each recorded once per session, but not all at the same time of the day. This thesis studies what such records can show about the relation between the markets. The case is the closure of the Strait of Hormuz in 2026, and the prices are those of Brent, West Texas Intermediate (WTI) and Shanghai crude. This chapter explains why the time at which a price is recorded matters, and states the questions, the scope and the methods.

== Problem Statement <sec-motivation>

=== The Closure of the Strait of Hormuz

Oil loaded inside the Persian Gulf can leave by sea only through the Strait of Hormuz. In the first half of 2025, an average of 20.9 million barrels of oil passed through it each day, equivalent to about 20 percent of world consumption of petroleum liquids. Of the crude oil and condensate, 89 percent went to Asia. The pipelines that avoid the Strait could carry less than a quarter of the flow @eia2026chokepoints.

On February 28, 2026, the United States and Israel began military operations against Iran #cite(<tchilinguirian2026brentdubai>, form: "normal", supplement: [p. 40]). The U.S. Energy Information Administration (EIA) dates the effective closure of the Strait from that day @eia2026steo. On March 2 an adviser to the commander of the Islamic Revolutionary Guard Corps announced that the Strait was closed @aljazeera2026closed. Between
February and March the crude production of the Arab states of the Gulf fell from 19.1 to 11.1 million barrels per day #cite(<fattouh2026shock>, supplement: [p. 16]). A ceasefire on April 8 eased the closure only in part @mertzanis2026inflation @fattouh2026shock. On June 18 the United States and Iran signed a memorandum to end the conflict and open the Strait @eia2026steo. Output in the region fell again in November @eia2026steodec.

=== Three Records of One Market

Crude oil is priced against benchmarks, which are widely traded reference prices. Brent and WTI are the benchmarks of the Atlantic region. Shanghai crude (SC) is the futures contract of the Shanghai International Energy Exchange (INE), and the grades that can be delivered against it include crude from the Gulf #cite(<di2021shanghai>, form: "normal"). If oil can be shipped freely between the regions, a loss of
supply raises all three prices, and trade closes the gaps between them. If shipping is blocked, the gaps can stay open. A market whose prices come apart in this way is called fragmented (@sec-market-fragmentation).

The question matters to a buyer. A refinery in Asia that pays a price linked to the Gulf can protect itself with futures contracts on Brent, which are traded in much larger volume. If the position is valued every day, the protection is only as good as the common movement of the two prices on the same days.

=== One Disturbance on Two Dates

Each of the three prices is known here as one number per day, the settlement price of the exchange or a vendor's daily value that stands for it (@sec-sources). The exchanges do not set this price at the same time. The settlement of a date in Shanghai is complete in the afternoon in Beijing, and the Atlantic settlement of the same date follows more than eleven hours later (@sec-contract-mechanics). News that arrives in between is recorded on two
dates.

@fig-two-dates shows the effect on the daily changes. One piece of news arrives after the Shanghai settlement and before the Atlantic one. The Atlantic record contains it on date $n$, and the Shanghai record contains it on date $n + 1$. Someone who has only the two records could conclude that Shanghai follows the Atlantic markets with a delay of one day, although both markets learned the news at the same moment.

// One piece of news in two daily records. The drawing carries no numbers.
#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    set text(size: 10pt)
    let blue = rgb("#2166ac")
    let red = rgb("#b2182b")
    let w = 380pt
    let x(session) = 95pt + session * 82pt
    box(width: w, height: 172pt, {
      let track(y, name, color, hit, note) = {
        place(dx: 0pt, dy: y - 14pt, box(width: 80pt, text(fill: color, weight: "bold", name)))
        place(line(start: (88pt, y), end: (w, y), stroke: 0.7pt))
        for s in range(4) { place(dx: x(s) - 2pt, dy: y - 2pt, circle(radius: 2pt, fill: if s == hit { color } else { white }, stroke: 0.8pt + color)) }
        place(line(start: (x(hit), y), end: (x(hit), y - 38pt), stroke: 2pt + color))
        place(dx: x(hit) + 6pt, dy: y - 38pt, text(size: 9pt, note))
      }
      place(dx: x(1) - 62pt, dy: 0pt, box(width: 62pt * 2, align(center)[*One piece of news*]))
      place(line(start: (x(1), 14pt), end: (x(1), 24pt), stroke: 1pt))
      track(68pt, [Atlantic record \ of daily changes], red, 1, [recorded on date $n$])
      track(138pt, [Shanghai record \ of daily changes], blue, 2, [recorded on date $n + 1$])
      for (s, label) in ((0, [$n - 1$]), (1, [$n$]), (2, [$n + 1$]), (3, [$n + 2$])) {
        place(dx: x(s) - 20pt, dy: 146pt, box(width: 40pt, align(center, label)))
      }
      place(dx: 88pt, dy: 160pt, box(width: w - 88pt, align(center)[Date in the record]))
    })
  },
  caption: [],
) <fig-two-dates>]

This has consequences for the usual questions about the three prices.

- *Correlation.* On the same date the prices seem to have little in common, and one date apart they seem to have much.
- *Adjustment.* Models of the long-run relation measure how strongly a price moves toward the others on the next day. If the next day only records old news, part of this movement is not a reaction (@sec-feedback).
- *Hedging.* A hedge is valued at the daily settlements. A gain on Brent that is recorded one day before the loss in Shanghai does not offset it on either day.

=== Why the Question Is Difficult

*A short record.* The data after the closure cover #num("desc_n_post") sessions. A moderate change can go unnoticed in so few observations, and a result that shows no change does not prove that there was none.

*Several events in one period.* The closure, a ceasefire, a partial reopening and new losses of output all fall into the period studied. An average over it mixes them.

*Daily data.* The settlement times are known, but the trades between them are not observed. A delay in the reaction of a market and a difference between two clocks can leave the same trace.

*A disputed starting point.* Earlier studies do not agree on how Shanghai behaves in normal times. #cite(<fanelli2026hmm>, form: "prose") and #cite(<yang2020transmission>, form: "prose") find that it adjusts to Brent and WTI. #cite(<di2021shanghai>, form: "prose") find no significant adjustment.

=== Limits of Earlier Work

The debate whether the world oil market is one market is older than the Shanghai contract. #cite(<weiner1991pool>, form: "prose") correlated price changes and found surprisingly little common movement. #cite(<rodriguez1993test>, form: "prose") studied price levels and concluded that there is one market. The two approaches measure different things. On daily data both are affected by the time at which each price is read.

That prices recorded at different times give misleading correlations is well known in finance @scholes1977estimating @burns1998correlations. The lag itself is therefore not a new finding. The studies of the adjustment of Shanghai reviewed here do not measure how large an adjustment the settlement times could create (@sec-gap). The first studies of the 2026 disruption ask how the oil price affected inflation or output @kilian2026iran @dauphas2026bgvar. They do not ask whether the relation
between the benchmarks changed.

== Proposed Approach <sec-approach>

The three prices are treated as a discrete-time signal with three channels, one value per channel and Shanghai session. This is a problem of signal processing before it is one of economics: the samples have to be aligned, invalid ones marked, and the delay between two channels measured together with its uncertainty. The approach has four steps.

+ *Build the record.* The settlements are placed on one index. Days on which a contract was replaced by the next one, and days on which a price was carried forward, are marked and kept in place.
+ *Measure the delay.* The daily returns are correlated at several lags, before and after the closure. The correlation one session apart is compared with that of the same session on exactly the same dates.
+ *Test the measurement.* The same program is applied to artificial signals with a known delay, and to one artificial price that is read at the settlement times of the two markets under assumed trading volumes. This shows which patterns the clocks can produce when no market reacts late.
+ *Study the consequences.* The price levels are examined with models of the long-run relation, and the returns are used to evaluate a hedge and loss limits. A simulation shows how large an adjustment the clocks create when there is none.

The division of the sample comes from the chronology of the event. The comparison before and after uses the same calculation in both periods.

== Research Questions and Hypotheses <sec-hypotheses>

=== Questions About the Measurement

#set terms(separator: [. ])

/ E1, alignment: At which lag is the correlation between the daily returns of Shanghai and those of Brent and WTI largest, and did this change after the closure?
/ E2, reliability: Does the method find a delay that is known, how accurate are its intervals for a record as short as the one after the closure, and which pattern do the settlement times produce alone?
/ E3, exposure: What does the alignment mean for a hedge that is valued at daily settlements, and how large an adjustment of Shanghai can the settlement times create when there is none?

These three questions were added on December 26, 2026, after the results of the original study were known. They are exploratory.

=== Questions About the Prices

The hypotheses Q1 to Q3 come from an internal proposal of September 25, 2026. It fixed them and the statistic of the main test before any estimate for the period after the closure was computed. The number of lagged changes in that test was changed later (@sec-posthoc). The numbering of the proposal is kept.

/ Q1, rank: Are there fewer long-run relations between the three prices after the closure? Hypothesis $H_1$ is $r_"post" < r_"pre"$, where $r$ is the number of relations. The period after the closure is too short for the critical values of the test, so this result is only described.
/ Q2, adjustment: Does Shanghai respond less to a gap between the prices? Hypothesis $H_2$ is $alpha_"SC"^"post" < alpha_"SC"^"pre"$, where $alpha_"SC"$ is the change of Shanghai's price, in dollars, that follows each dollar of the gap on the next day. This is the main test.
/ Q2b, band of inaction: Does the gap have to be larger after the closure before its behavior changes? Hypothesis $H_(2"b")$ is $theta_"post" > theta_"pre"$, where $theta$ is the estimated size of the gap beyond which it behaves differently. A higher threshold is called a wider band. It does not by itself show that smaller gaps are left uncorrected.
/ Q3, risk: Did a Brent hedge remove less of the risk of a buyer in Asia? Hypothesis $H_3$ has two parts. It predicts that the hedge removes a smaller share of the variance after the closure, and that loss limits estimated before the closure are exceeded too often after it.

=== Rules for the Interpretation

- If a test does not reject, the change is called not detected. It is not called absent.
- The band is called wider only if the intervals of the two thresholds do not overlap. A later addition also asks that the intervals be reliable (@sec-threshold).
- The word fragmentation is used only if no long-run relation is found after the closure and large gaps do not return either.
- All specifications that were tried are reported, and one that cannot be estimated is named.

== Objectives and Research Tasks <sec-objectives>

The general objective is to determine what daily settlement prices can show about the relation between Brent, WTI and Shanghai crude before and after the closure. The specific objectives are to measure the lag between the records, to show what the settlement times can create without any reaction of the market, and to measure the daily risk that remains after a hedge. The work is divided into five
tasks.

*Task 1. Data.* Collect the settlement prices, construct a continuous record for each contract, place the three records on one index, and mark invalid returns (@sec-sources to @sec-sample).

*Task 2. Lag analysis.* Write and test programs for the lagged correlation and its interval, and apply them in both periods (@sec-profile to @sec-stability).

*Task 3. Controls.* Simulate known delays, two clocks, the settlement windows and the adjustment they create (@sec-verification, @sec-windows).

*Task 4. Price models.* Reproduce a published estimate, compare the adjustment in the two periods, and examine breaks and a possible band of inaction (@sec-prewar to @sec-band).

*Task 5. Risk.* Estimate the hedge and test the loss limits (@ch-risk, @sec-var).

== Object and Scope <sec-scope>

*Object.* The object of the study is the relation between three records of daily prices taken at or for the settlement: the Brent contract of the New York Mercantile Exchange (NYMEX) that settles against the Brent price of the Intercontinental Exchange (ICE), the WTI contract of NYMEX, and the SC contract of the INE. Futures prices stand in for the prices of physical cargoes. Freight, insurance and the contracts of individual refineries are not observed.

*Period.* The data run from #longdate("sample_start"), the first trading day of the Shanghai contract, to #longdate("sample_end"). They are divided at #longdate("break_date"). The data of the original study ended on #longdate("original_cutoff"). The extension was decided after its results were known, and the main results are given at both dates (@tab-cutoffs).

*Exclusions.* No prices from within the day are used, so the delay is measured in sessions and not in hours. The thesis does not forecast prices and does not test a trading strategy. It does not estimate the cost of the closure for the economy. With one event and no market that was left unaffected, it cannot separate the closure from other changes that happened at the same time.

== Research Methods <sec-research-methods>

*Theory.* The methods come from two fields. Sampling, filtering, autocorrelation and cross-correlation are taken from digital signal processing. Cointegration, structural breaks and threshold models are taken from econometrics. @ch-background shows how they fit together: a return is the output of a filter, a daily settlement is a sampler, and the adjustment to a long-run relation is a feedback loop.

*Measurement.* The main measurement is the correlation of returns at a chosen lag, with intervals from a block bootstrap. The price levels are examined with an error-correction model in each period, a search for breaks and a threshold model. The hedge is evaluated by the variance it removes, and the loss limits by the number of days on which they are exceeded.

*Verification.* Every estimator written for this thesis is tested on data with a known answer. The settlement times are studied by simulation, because daily data do not contain the information to separate them from a real delay.

== Structure of the Thesis <sec-structure>

*Chapter 2* covers the theory of sampled signals, the measurement of a lag, feedback between prices and hedging, and ends with the literature.

*Chapter 3* describes the data, the construction of the record, the models and the controls.

*Chapter 4* gives the results: the lag before and after the closure, the effect of the settlement times, the price models, the hedge and the loss limits.

*The Conclusion* answers the questions and states the contributions and limits. @app-roll-dates documents the data and the program. @app-robustness holds further results. @app-foundations explains the economic and econometric background.

#block(breakable: false)[
#heading(level: 2, numbering: none, outlined: false)[Chapter Summary]

The closure of the Strait of Hormuz raises the question whether oil prices in different regions still move as one market. Daily prices answer it only indirectly, because the exchanges record them at different times. This thesis therefore first measures and tests the alignment of the records, and then studies adjustment, hedging and risk. The next chapter gives the theory.
]
