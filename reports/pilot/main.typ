#import "template.typ": thesis, main-title, hust-logo, seee-logo, appendix, phs, num, cnt, longdate, nums, daily-tests

#set document(title: "Time-Domain Signal Processing for Crude Oil Futures — Cross-Correlation and Hedge Risk Across the 2026 Hormuz Closure")
#show: thesis

// ---------------------------------------------------------------- title page
#set align(center)
#set par(justify: false, first-line-indent: 0pt)
#text(size: 15pt, weight: "bold")[
  HANOI UNIVERSITY OF SCIENCE AND TECHNOLOGY \
  SCHOOL OF ELECTRICAL AND ELECTRONIC ENGINEERING
]
#v(1.4cm)
#hust-logo(124pt)
#v(1cm)
#text(size: 24pt, weight: "bold")[BACHELOR’S THESIS]
#v(1.35cm)
#main-title[TIME-DOMAIN SIGNAL PROCESSING \
  FOR CRUDE OIL FUTURES]
#v(8pt)
#text(size: 14pt)[Cross-Correlation and Hedge Risk Across the 2026 Hormuz Closure]
#v(1cm)
*Class* #h(0.4em) ET-E9
#v(1fr)
#grid(
  columns: (auto, 1fr, auto),
  column-gutter: 18pt, row-gutter: 22pt,
  align: (left, left, center),
  [*SUPERVISOR*], [Dr. La Tai Anh],
  [#v(6pt)#line(length: 3.8cm, stroke: 0.5pt)#v(5pt)#text(size: 10pt)[Supervisor's signature]],
  [*CANDIDATE*], [Nguyen Dong Truong Duc],
  [],
)
#v(1fr)
#text(weight: "bold")[Hanoi, December 2026]

// --------------------------------------------------------------- front matter
#set align(left)
#set par(justify: true, first-line-indent: (amount: 1cm, all: true))
#if not public [
  #heading(outlined: false, numbering: none)[Acknowledgments]

  The author thanks Dr. La Tai Anh for supervising this thesis at the School of Electrical
  and Electronic Engineering, Hanoi University of Science and Technology.
]

#outline(title: [Contents], depth: 3, indent: 1.55em)
#pagebreak()
#set page(numbering: "i", footer: context align(center, counter(page).display()))
#counter(page).update(1)
#heading(numbering: none)[List of Abbreviations and Symbols]

// Every abbreviation and symbol used in the written chapters. Alphabetical;
// SC is Shanghai crude and SIC the Schwarz criterion. Re-check against the text
// whenever a chapter is written: a row for something no chapter uses is wrong.
#table(
    columns: (2.9cm, 1fr),
  align: (center, left),
  inset: (x: 5pt, y: 2.6pt),
  table.header([Abbreviation], [Meaning]),
  [ADF], [Augmented Dickey--Fuller (unit-root test)],
  [AIC], [Akaike Information Criterion],
  [ARCH], [Autoregressive Conditional Heteroskedasticity],
  [bbl], [Barrel (of crude oil)],
  [BZ=F], [Yahoo Finance ticker of the NYMEX Brent Last Day Financial front-month futures],
  [CL=F], [Yahoo Finance ticker of the NYMEX front-month WTI futures],
  [CNY], [Chinese Yuan (renminbi)],
  [DF-GLS], [Dickey--Fuller test with Generalized Least Squares detrending (unit-root test)],
  [DSP], [Digital signal processing],
  [EIA], [U.S. Energy Information Administration],
  [ES], [Expected Shortfall: the mean loss on the days on which the loss is at least the value at risk],
  [FIR], [Finite impulse response],
  [FRED], [Federal Reserve Economic Data],
  [GARCH], [Generalized Autoregressive Conditional Heteroskedasticity (model of time-varying variance)],
  [GCC], [Gulf Cooperation Council],
  [HE], [Hedge Effectiveness],
  [ICE], [Intercontinental Exchange],
  [INE], [Shanghai International Energy Exchange],
  [IRGC], [Islamic Revolutionary Guard Corps],
  [JB], [Jarque--Bera (normality test statistic)],
  [KPSS], [Kwiatkowski--Phillips--Schmidt--Shin (stationarity test)],
  [LNG], [Liquefied Natural Gas],
  [LR], [Likelihood Ratio],
  [mb/d], [Million Barrels per Day],
  [NYMEX], [New York Mercantile Exchange],
  [OEF], [Oxford Energy Forum],
  [OPEC], [Organization of the Petroleum Exporting Countries],
  [PP], [Phillips--Perron (unit-root test)],
  [SC], [Shanghai Crude: the crude oil futures contract of the INE],
  [SD], [Standard Deviation],
  [SIC], [Schwarz Information Criterion],
  [STEO], [Short-Term Energy Outlook (published by the EIA)],
  [sup-F], [Supremum F: the largest F statistic over candidate break dates],
  [sup-Wald], [Supremum Wald: the largest Wald statistic over candidate values of a parameter that exists only under the alternative],
  [TAR], [Threshold Autoregressive (model)],
  [UK], [United Kingdom],
  [US], [United States],
  [USD], [United States Dollar],
  [VaR], [Value at Risk],
  [VAR], [Vector Autoregression],
  [VECM], [Vector Error-Correction Model],
  [WTI], [West Texas Intermediate],
  )

#table(
  columns: (2.9cm, 1fr),
  align: (center, left),
  inset: (x: 5pt, y: 1.65pt),
  table.header([Symbol], [Meaning]),
  [$alpha$], [Adjustment coefficient: how strongly a series responds to a deviation from the long-run relation; in @sec-inference, a significance level],
  [$beta$], [Cointegrating vector: the coefficients of the long-run relation],
  [$Gamma_i$], [Short-run responses to the price changes $i$ periods earlier in the error-correction model],
  [$gamma$], [Coefficient of a lagged change, in the unit-root tests and in the threshold model; in @sec-robust-errors, an autocovariance],
  [$Delta$], [Change from the previous observation: $Delta y_t = y_t - y_(t-1)$],
  [$epsilon$], [Shock: the part of a change that the model does not explain],
  [$lambda$], [Squared canonical correlation of the Johansen procedure, ordered from the largest; in @sec-stationarity and @sec-breaks, a break fraction; in @sec-inference, a parameter that exists only under the alternative],
  [$mu$], [Constant of the error-correction model and of a relation with a regime shift; elsewhere, the mean of a series],
  [$Pi$], [Long-run matrix of the error-correction model, $Pi = alpha beta^top$],
  [$sigma^2$], [Variance; $sigma_"lr"^2$ is the long-run variance, which allows for serial correlation],
  [$tau$], [Day on which two futures contracts are compared; $tau_k$ is the day of the $k$-th roll, on which one is replaced by the next],
  [$theta$], [Threshold of the band of inaction, in dollars per barrel; in @sec-inference, any parameter],
  [$pi$], [Share of days on which a loss limit is exceeded, in @sec-risk-background],
  [$phi$], [Autoregressive coefficient of a series on its own lag; $phi = 1$ is a unit root],
  [$rho$], [Slope of the change of a series on its lagged level, $rho = phi - 1$; in @sec-robust-errors, an autocorrelation],
  [$c$], [A constant: the mean of the weighted sum that centers the spread, and the constants of the regimes of the threshold model; in @sec-risk-background and @sec-var, the confidence level of a value at risk],
  [$d$], [Number of parameters in an information criterion; in @sec-stationarity, the order of integration],
  [$D_t$], [Indicator equal to one after a candidate break date and to zero before it],
  [$h$], [In @sec-stationarity, a number of periods ahead; the half-life of a gap in @sec-cointegration; the hedge ratio in @sec-risk-background],
  [$H_1$, $H_2$, $H_(2"b")$, $H_3$], [The hypotheses on rank, adjustment, band and risk (@sec-hypotheses)],
  [$"FX"_t$], [Exchange rate used to convert Shanghai prices, in yuan per dollar],
  [$k$], [Session shift in the correlation analysis. Number of lagged changes in the error-correction and threshold models; in @sec-inference, a lag or a number of events],
  [$m$], [Delay with which the market responds to the spread in the threshold model, in observations; in @sec-robust-errors, the number of lags tested],
  [$N$], [Record length in the signal analysis. Number of series in the price system elsewhere],
  [$N_k$], [Number of valid pairs at lag $k$],
  [$M[n]$], [Joint validity indicator for session $n$],
  [$x[n]$, $y[n]$], [Atlantic and Shanghai returns on the session grid],
  [$D$], [Lag-one correlation less lag-zero correlation on matched dates],
  [$f$], [Fraction of the unit interval after the earlier sampling time],
  [$n$], [Session index in the signal analysis, otherwise the number of observations],
  [$N - r$], [Number of common stochastic trends],
  [$p$], [$p$-value of a test; the order of an autoregression, or the number of lagged changes in a unit-root test; in @app-theory, the price of a series],
  [$P_"ref"$], [Last Shanghai price before the closure, in dollars per barrel, which turns a return into a loss in dollars],
  [$C_(x y)(k)$], [Pearson correlation at lag $k$ over valid pairs],
  [$Q$], [Statistic of the trace test, $Q(r)$; in @sec-robust-errors, the Ljung--Box statistic; in @sec-risk-background, a quantile],
  [$q$], [Number of breaks in the search for breaks of the mean of the spread; $q^*$ is a quantile of bootstrap draws],
  [Q1, Q2, Q2b, Q3], [Research questions (@sec-hypotheses)],
  [$r$], [Cointegrating rank; in @sec-risk-background, a log return],
  [$s$], [Spread: the weighted gap between the three prices],
  [se], [Standard error],
  [$T$], [Sample size; in @sec-futures, the last day of a futures contract],
  [$y_t$, $bold(y)_t$], [A series in period $t$; the vector of all the series of the system],
  [$z$], [Test statistic of the comparison of adjustment coefficients and of the shift in the mean of the spread; in @app-roll-dates, the modified $z$-score of a return],
  table.hline(),
)

#heading(numbering: none)[List of Figures]
#outline(title: none, target: figure.where(kind: image))
#heading(numbering: none)[List of Tables]
#outline(title: none, target: figure.where(kind: table))

#heading(numbering: none)[Abstract]

// Shanghai's weight in the headline relation after the closure (T31, column beta_sc_post).
#let spec-weight-after = float(csv("../thesis/tables/T31_headline_test.csv", row-type: dictionary).find(r => r.headline == "true" and r.currency == "USD" and r.frequency == "Daily").beta_sc_post)
// The abstract states these outcomes in words; fail the build if a rerun changes them.
#{
  assert(nums.at("head_p_daily") > 0.05, message: "the headline test now rejects at 5 percent")
  assert(nums.at("tarpost_higher") == nums.at("tarpost_delays"), message: "the threshold is no longer higher at every delay")
  assert(nums.at("tarpost_claim_headline") == 0 and nums.at("tarpost_claim_headline_block") == 0, message: "the widening claim now stands at the headline delay")
  assert(nums.at("hedge_brent_he_diff_lo") < 0 and nums.at("hedge_brent_he_diff_hi") > 0, message: "the Brent change in effectiveness now excludes zero")
  assert(nums.at("split_rank_post_daily") < nums.at("split_rank_pre_daily"), message: "the rank after the closure is no longer lower")
  assert(nums.at("bt_brent_unhedged_95_kupiec_p") < 0.05 and nums.at("bt_wti_unhedged_95_kupiec_p") < 0.05 and nums.at("bt_brent_unhedged_95_rise_kupiec_p") < 0.05 and nums.at("bt_wti_unhedged_95_rise_kupiec_p") < 0.05, message: "Kupiec no longer rejects at 95 percent on both tails and both instruments")
  assert(nums.at("bt_brent_unhedged_99_rise_kupiec_p") < 0.05 and nums.at("bt_wti_unhedged_99_rise_kupiec_p") < 0.05, message: "Kupiec no longer rejects at 99 percent for the refiner")
}

#include "abstract.typ"

#pagebreak()
// With the cover included, put Chapter 1 on a recto and leave any verso blank.
#if sys.inputs.at("duplex", default: "false") == "true" {
  set page(footer: none)
  pagebreak(weak: true, to: "odd")
}
#set page(numbering: "1")
#counter(page).update(1)

// -------------------------------------------------------------------- chapters
#include "problem.typ"
#include "signals.typ"
#include "experiment.typ"
#include "results.typ"
#include "risk.typ"
#include "conclusion.typ"

#bibliography(("../thesis/refs.bib", "signal.bib"), title: [References], style: "ieee")
#show: appendix
#include "data-appendix.typ"
#include "../thesis/appb.typ"
#include "economics.typ"
#include "specifications.typ"
