#import "template.typ": thesis, main-title, hust-logo, seee-logo, student-id, appendix, num, cnt, longdate, nums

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
#main-title(size: 17pt)[TIME-DOMAIN SIGNAL PROCESSING AND \
  CROSS-CORRELATION ANALYSIS OF BRENT, \
  WTI AND SHANGHAI CRUDE OIL FUTURES]
#v(8pt)
#text(size: 14pt)[Cointegration, Hedge Effectiveness and Residual Risk \
  Before and After the 2026 Strait of Hormuz Closure]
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
  [#if student-id != none [ID: #student-id]],
)
#v(1fr)
#text(weight: "bold")[Hanoi, December 2026]

// --------------------------------------------------------------- front matter
#set align(left)
#set par(justify: true, first-line-indent: (amount: 1cm, all: true))
#heading(outlined: false, numbering: none)[Acknowledgments]

The author thanks Dr. La Tai Anh for supervising this thesis at the School of Electrical
and Electronic Engineering, Hanoi University of Science and Technology.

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
  [EIA], [U.S. Energy Information Administration],
  [ES], [Expected Shortfall: the mean loss on the days on which the loss is at least the value at risk],
  [EUR], [Euro],
  [FIR], [Finite Impulse Response (filter)],
  [FRED], [Federal Reserve Economic Data],
  [GARCH], [Generalized Autoregressive Conditional Heteroskedasticity (model of time-varying variance)],
  [GCC], [Gulf Cooperation Council],
  [HE], [Hedge Effectiveness],
  [ICE], [Intercontinental Exchange],
  [INE], [Shanghai International Energy Exchange],
  [IRGC], [Islamic Revolutionary Guard Corps],
  [JB], [Jarque--Bera (normality test statistic)],
  [KPSS], [Kwiatkowski--Phillips--Schmidt--Shin (stationarity test)],
  [LR], [Likelihood Ratio],
  [MAD], [Median Absolute Deviation],
  [mb/d], [Million Barrels per Day],
  [NYMEX], [New York Mercantile Exchange],
  [OEF], [Oxford Energy Forum],
  [OPEC], [Organization of the Petroleum Exporting Countries],
  [PP], [Phillips--Perron (unit-root test)],
  [SC], [Shanghai Crude: the crude oil futures contract of the INE],
  [SIC], [Schwarz Information Criterion],
  [STEO], [Short-Term Energy Outlook (published by the EIA)],
  [sup-F], [Supremum F: the largest F statistic over candidate break dates],
  [sup-Wald], [Supremum Wald: the largest Wald statistic over candidate values of a parameter that exists only under the alternative],
  [TAR], [Threshold Autoregressive (model)],
  [USD], [United States Dollar],
  [VaR], [Value at Risk],
  [VAR], [Vector Autoregression],
  [VECM], [Vector Error-Correction Model],
  [WTI], [West Texas Intermediate],
  )

#table(
  columns: (2.9cm, 1fr),
  align: (center, left),
  inset: (x: 5pt, y: 2.6pt),
  table.header([Symbol], [Meaning]),
  [$alpha$], [Adjustment coefficient, also called the gain: how strongly a price responds to the gap of the session before],
  [$beta$], [Weights of the long-run relation; in @app-foundations, the cointegrating vector],
  [$Gamma_i$], [Short-run responses to the price changes $i$ periods earlier in the error-correction model],
  [$gamma(k)$], [Autocovariance at distance $k$; $gamma_(x y)(k)$ is the cross-covariance of two channels. In the unit-root tests and the threshold model, $gamma_j$ is the coefficient of a lagged change],
  [$Delta$], [Change from the previous observation],
  [$delta$], [Share of a gap that is left after half an hour in the false-gain simulation],
  [$epsilon$], [Disturbance: the part of a change that the model does not explain],
  [$theta$], [Threshold of the band model, the size of the gap at which its coefficients change, in dollars per barrel; in general statements, any parameter],
  [$kappa$], [Part of a correction that Shanghai makes in the false-gain simulation; in @app-foundations, the lag count of the corrected trace test],
  [$lambda$], [Squared canonical correlation of the Johansen procedure, ordered from the largest],
  [$mu$], [Mean of a series; in the error-correction model, the constant],
  [$nu$], [Ratio of the standard deviation of the noise to that of the signal],
  [$Pi$], [Long-run matrix of the error-correction model, $Pi = alpha beta^top$],
  [$pi$], [Share of days on which a loss limit is exceeded],
  [$rho$], [Correlation of a series with its own past, $rho(k)$; in the price models, the slope of the change of a series on its last level],
  [$sigma^2$], [Variance; $sigma_"lr"^2$ is the long-run variance, which allows for serial correlation],
  [$phi$], [Autoregressive coefficient of a series on its own last value; $phi = 1$ is a unit root],
  [$omega$], [Frequency in radians per session],
  [$A[n]$, $B[n]$], [News of session $n$ before and after the earlier of two readings],
  [$C(k)$], [Lagged correlation of two channels: the first in session $n$ and the second in session $n + k$],
  [$c$], [A constant; for a loss limit, the confidence level],
  [$D$], [Contrast of two lags, the correlation at lag one less the one at lag zero],
  [E1, E2, E3], [Research questions about the measurement (@sec-hypotheses)],
  [$e$], [News: a random change with mean zero that cannot be predicted],
  [$f$], [Fraction of a session between two readings],
  [$"FX"_t$], [Exchange rate used to convert Shanghai prices, in yuan per dollar],
  [$H(omega)$], [Frequency response of a filter],
  [$H_1$, $H_2$, $H_(2"b")$, $H_3$], [Hypotheses on rank, adjustment, band and risk (@sec-hypotheses)],
  [$h$], [Hedge ratio, with $h^*$ the one that makes the variance smallest; $h[m]$ is the impulse response of a filter, and in @app-foundations $h$ is also the half-life of a gap],
  [$I_k$], [Set of valid pairs at lag $k$],
  [$K$], [Order of a filter: the number of past inputs it needs],
  [$k$], [Lag, in sessions; in the price models, the number of lagged changes],
  [$L$], [Bandwidth of the long-run variance],
  [$M[n]$], [Validity marker, one for a valid row and zero for an excluded one],
  [$m$], [Delay with which the threshold model responds to the gap, in observations; in a test for serial correlation, the number of lags],
  [$N$], [Length of a record; in the price models, the number of series],
  [$n$], [Index of a session; in the tables, the number of observations],
  [$P$, $p$], [Price; $p$ is also the $p$-value of a test and, in a unit-root test, the number of lagged changes],
  [$P_"ref"$], [Last Shanghai price before the closure, in dollars per barrel, which turns a return into a loss in dollars],
  [$Q$], [Ljung--Box statistic; in @app-foundations, also the statistic of the trace test, $Q(r)$],
  [$q$], [Number of breaks in the search for breaks of the mean; $q_i$ is the variance of the news of half hour $i$ in the settlement-window model],
  [Q1, Q2, Q2b, Q3], [Research questions about the prices (@sec-hypotheses)],
  [$r$], [Log return; $r^s$, $r^f$ and $r^h$ are the returns of the asset, the futures and the hedged position. In the price models, the cointegrating rank],
  [$s$], [Gap, also called the spread: the weighted difference between the three prices],
  [se], [Standard error],
  [$T$], [Number of observations in a test],
  [$V$], [Variance of the true gap, relative to the variance of the news of one session],
  [$x$, $y$], [Two channels of a record; in the price models, $y_t$ is a price in period $t$ and $bold(y)_t$ the vector of all prices],
  [$z$], [Statistic of the comparison of two estimates; in @app-roll-dates, the modified $z$-score of a return],
  table.hline(),
)

#heading(numbering: none)[List of Figures]
#outline(title: none, target: figure.where(kind: image))
#heading(numbering: none)[List of Tables]
#outline(title: none, target: figure.where(kind: table))

#heading(numbering: none)[Abstract]

// The abstract states these outcomes in words; fail the build if a rerun changes them.
#{
  assert(nums.head_p_daily > 0.05, message: "the headline test now rejects at 5 percent")
  assert(nums.sig_brent_change_low < 0 and nums.sig_brent_change_high > 0 and nums.sig_wti_change_low < 0 and nums.sig_wti_change_high > 0, message: "the change of the contrast now excludes zero")
  assert(nums.hedge_brent_he_diff_lo < 0 and nums.hedge_brent_he_diff_hi > 0, message: "the Brent change in effectiveness now excludes zero")
  assert(nums.tarpost_claim_headline == 1 and nums.tarpost_claim_headline_block == 1 and nums.first_band_main_delay == 0, message: "the rule for a wider band changed at one of the cutoffs")
  assert(nums.cl_psim_daily < 0.05 and nums.first_shift_p > 0.05, message: "the shift of the mean changed at one of the cutoffs")
  assert(nums.bt_brent_unhedged_95_kupiec_p < 0.05 and nums.bt_wti_unhedged_95_kupiec_p < 0.05 and nums.bt_brent_unhedged_95_rise_kupiec_p < 0.05 and nums.bt_wti_unhedged_95_rise_kupiec_p < 0.05, message: "a 95 percent limit no longer fails")
}
// To two decimals with the zeros kept.
#let two(v) = {
  let s = str(calc.round(float(v), digits: 2))
  s + "0" * (4 - s.len())
}

Daily settlement prices of crude oil are recorded at different hours on different exchanges. This thesis treats Brent, West Texas Intermediate (WTI) and Shanghai crude oil futures as three discrete-time series on the Shanghai trading sessions, and studies how these recording times affect what the prices show before and after the closure of the Strait of Hormuz in 2026. The data run from #longdate("sample_start"), to #longdate("sample_end"), and are divided at #longdate("break_date").

The returns are the output of a first-difference filter applied to the logarithmic prices. Days on which a contract changes are left out, and the returns are correlated at several lags. Among these, the daily return of Shanghai has its largest correlation with the Brent and WTI returns of the session before. Over all valid pairs, its correlation with Brent is #two(nums.sig_brent_pre_one) at a lag of one session and #two(nums.sig_brent_pre_zero) on the same date before the closure, and #two(nums.sig_brent_post_one) and #two(nums.sig_brent_post_zero) after it. When both lags use the same Shanghai dates, the difference between the correlations is #two(nums.sig_brent_pre_match_delta) before and #two(nums.sig_brent_post_match_delta) after the closure, and no change is detected. Tests on artificial signals show that the program finds known delays. In a simulation, one price read at the two settlement times also has its largest correlation at one session, although neither market reacts late.

The recording times can affect the financial results. A daily hedge with Brent futures removes only #calc.round(100 * nums.hedge_brent_pre_he, digits: 1) percent of the variance of Shanghai returns before the closure and #calc.round(100 * nums.hedge_brent_post_he, digits: 1) percent after it, because the correlation on the same date is low, possibly due to the settlement times. In an error-correction model, the Shanghai price changes by an estimated \$#two(nums.head_alpha_pre_daily) for each dollar of the previous day's price gap before the closure and by \$#two(nums.head_alpha_post_daily) after it. The main test does not establish a fall ($p = #num("head_p_daily", digits: 2)$). In simulated prices in which Shanghai never adjusts, the settlement times alone create coefficients of up to \$#two(nums.fg_gain2_hi) in the settings that resemble the data.

After the closure the gap between the prices had a higher mean, and the estimated size at which it changes its behavior was larger. The evidence for both was weaker with the data to #longdate("original_cutoff"). The later data were added after the first results were known, so this extension is exploratory, and both dates are reported. At the main setting no return from beyond this threshold was detected. A loss limit at 95 percent, set before the closure, was exceeded by an unhedged buyer on #cnt("bt_brent_unhedged_95_rise_hits") of #cnt("hedge_brent_post_nobs") days and by a holder on #cnt("bt_brent_unhedged_95_hits"), against about #calc.round(nums.bt_brent_unhedged_95_rise_expected, digits: 0) expected. Daily prices cannot settle whether the market was fragmented. Only prices from the same moment could separate late reactions from different clocks.

#v(0.5em)
_Keywords_: time-domain signal processing, cross-correlation, asynchronous sampling, crude oil futures, cointegration, hedging, Strait of Hormuz

#pagebreak()
// With the cover included, put Chapter 1 on a recto and leave any verso blank.
#if sys.inputs.at("duplex", default: "false") == "true" {
  set page(footer: none)
  pagebreak(weak: true, to: "odd")
}
#set page(numbering: "1")
#counter(page).update(1)

// -------------------------------------------------------------------- chapters
// Source modules follow the research tasks. Their numbers predate the chapter mergers.
#include "ch1.typ"
#include "ch2.typ" // Includes the literature review in ch3.typ.
#include "ch4.typ" // Data and the lag measurement.
#include "ch5.typ" // Price models, risk and controls continue Chapter 3.
#include "ch6.typ"
#include "ch7.typ" // Hedge, loss limits and discussion continue Chapter 4.
#include "ch8.typ" // Unnumbered conclusion.

// ---------------------------------------------------------------- bibliography
#bibliography("refs.bib", title: [References], style: "ieee")

// ------------------------------------------------------------------ appendices
#show: appendix

#include "appa.typ"
#include "appb.typ"
#include "appc.typ"
