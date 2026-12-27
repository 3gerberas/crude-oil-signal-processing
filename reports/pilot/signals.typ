#import "template.typ": phnote, num, longdate, nums, commas, cnt, cont, in-words


= Signals, Filters and Data Sources <ch-background>

#include "principles.typ"

== Data Sources <sec-sources>

The system estimated in this thesis consists of Brent, WTI and SC, the crude oil contract of the INE, observed from #longdate("sample_start"), to
#longdate("sample_end"). Brent and WTI are read from Yahoo Finance, SC from the
INE through a data vendor's feed of the exchange's daily settlements, and the exchange rate and two spot series
from Federal Reserve Economic Data (FRED). @tab-sources lists every series of the main analysis,
with the coverage and the number of observations actually found in the archived files. The three series of the check
on the invasion of Ukraine in 2022 are described together with that check (@sec-validation).

The vendor column names the source from which each file was fetched: yfinance reads Yahoo Finance, and akshare a vendor's feed
of the INE listing. The role is the one planned for the series, although the two spot series were not used in the end.

#figure(
  text(size: 9pt, table(
    columns: 7,
    align: (left, left, left) + (center,) * 4,
    table.header(
      repeat: true,
      [Series], [Role], [Instrument], [Identifier], [Vendor], [Coverage],
      [Observations],
    ),
    ..csv("../thesis/tables/T01_data_sources.csv")
      .slice(1)
      .map(r => (
        r.at(0),
        r.at(1).replace(regex(" \(D-\d+\)"), ""),
        r.at(2),
        raw(r.at(3).replace("SC_ALL", "per contract")),
        r.at(4),
        [#r.at(5) -- #r.at(6)],
        [#commas(r.at(7)) #r.at(8)],
      ))
      .flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-sources>

Coverage and observations count only dates that carry a value, because FRED
pads non-trading days with blanks. SC is counted in contract-days, since its
source is the per-contract listing from which @sec-contract-mechanics builds one
front-month series of #cnt("sc_trading_days") trading days. Only the three system
variables enter the cointegration system. The main-contract series `SC0` is a cross-check
that enters no headline result.
=== Data Access and Archiving

`BZ=F` is Brent Last Day Financial futures, which is a NYMEX contract and is cash-settled against the ICE Brent settlement. Its prices matched the ICE
Brent series used by the study replicated in @app-robustness on the dates checked against that study's chart, so "Brent" throughout this thesis means this NYMEX contract.

Every download is archived under its calendar date with a manifest of source,
identifier, row count and SHA-256 digest. Every table and figure is rebuilt
from the archive without the network, so a result can be reproduced even if a
vendor revises its history. The raw data are not published with the thesis, for licensing
reasons. @app-code says which archive can be requested and gives the procedure.


== Uncertainty in Sampled Data <sec-uncertainty>

A finite record gives a sample correlation. Another record can give a different value even if the sampling mechanism stays fixed. A useful report therefore specifies both the observations retained and the source of uncertainty. The count shrinks when a shift moves a sample beyond the end of the record. A persistent disturbance can affect several neighboring pairs, so counting each pair as independent can exaggerate precision. The comparison in @sec-extract resamples consecutive groups of observations. The original statistical tests and their assumptions are documented in @sec-inference.

=== Serial Correlation and Robust Standard Errors <sec-robust-errors>

Successive observations may share information. If neighboring values tend to move together, a standard error that
assumes independence is too small, and a test based on it rejects a true null too often. Autocorrelation, the
correlation of a series with its own past, measures the linear part of this dependence.

*Ljung--Box test.* The first $m$ autocorrelations of the residuals can be tested together with the statistic @ljung1978measure
$ Q = T (T + 2) sum_(k=1)^m hat(rho)_k^2 / (T - k), $
#cont where $T$ is the number of residuals and $hat(rho)_k$ the correlation between residuals $k$ periods apart.
A rejection suggests that the model has left predictable variation in the residuals.

*ARCH test.* Even when the residuals are uncorrelated, their squares can still be dependent, so that the variance of the errors changes over time. The test for autoregressive conditional heteroskedasticity (ARCH) therefore regresses
squared residuals on a constant and their lags @engle1982autoregressive.
Under the null of no ARCH, the effective sample size times the regression's
$R^2$ is asymptotically chi-squared with one degree of freedom per lag.

*White's standard errors.* Heteroskedasticity means that the error variance varies across observations.
For regressor vectors $x_t$ and residuals $e_t$, White's covariance estimator
@white1980heteroskedasticity is
$ hat(V) = (sum_t x_t x_t^top)^(-1) (sum_t e_t^2 x_t x_t^top) (sum_t x_t x_t^top)^(-1), $
#cont where $x_t$ is a column of numbers and $x_t^top$, its transpose, is the same numbers as a row. The diagonal of $hat(V)$ holds
the squared standard errors of the coefficients.

*Newey--West standard errors.* White's estimator allows unequal variances but does not correct for serial correlation. The long-run variance is used for that. It is defined for a stationary series, one
whose mean, variance and covariances with its own past stay the same over time (@sec-stationarity). With sample autocovariances
$hat(gamma)_j$, the covariances of the series with its own value $j$ periods earlier, the Newey--West estimate @newey1987simple is
$ hat(sigma)_"lr"^2 = hat(gamma)_0 + 2 sum_(j=1)^L (1 - j / (L + 1)) hat(gamma)_j, $
#cont where $hat(gamma)_0$ is the sample variance, the subscript lr stands for long-run, and $L$ is the bandwidth, the longest distance that is
included. The factor in front of each covariance, its Bartlett weight, falls as the distance grows. A wider bandwidth includes more distant covariances at the
cost of noisier estimates. An alternative fits an autoregression, a regression of the series on its own past values, and uses its
coefficients and the variance of its shocks @berk1974consistent @andrews1992improved.

=== Simulation, Placebos and the Bootstrap <sec-bootstrap>

*Monte Carlo simulation.* Many artificial histories are generated from a specified model. If the
null is true in that model, the share of rejections estimates the false rejection rate,
or size. If the model contains a known change, the share estimates how often a procedure
detects it.

*Placebo exercise.* The procedure used on an event can be applied to dates or units where no event occurred
@abadie2015comparative, and a comparable apparent shift at other
dates weakens the case for a unique event.

*Bootstrap.* Artificial histories can also be built from the observed data or from fitted residuals. A test
simulates under its null, or centers the simulated statistics on the estimate, and repeats the estimation, including any search. With
$M$ of $B$ simulated statistics at least as extreme as the observed one, the
finite-simulation correction gives $p = (1 + M)/(B + 1)$ @davison1997bootstrap.

*Stationary bootstrap.* Drawing single observations independently of one another breaks serial dependence. The stationary
bootstrap @politis1994stationary instead resamples blocks, which are runs of consecutive observations. The length of each block is
random and follows a geometric distribution, so only the mean length is chosen. Longer blocks retain more dependence but give fewer
effectively distinct blocks in a short sample.

*Bootstrap intervals.* The estimates from the simulated histories approximate the sampling distribution of the estimator. A percentile interval uses the corresponding quantiles of the draws.
A studentized interval uses quantiles $q^*$ of
$ t^*_b = (hat(theta)^*_b - hat(theta)) / "se"^*_b, $
#cont where $hat(theta)$ is the estimate from the data, and $hat(theta)^*_b$ and $"se"^*_b$ are the estimate and its standard error
in the $b$-th simulated history, so each replication supplies its own standard error. The star marks what is computed from simulated
data. Inverting the quantiles gives
$ [hat(theta) - q^*_(1 - alpha / 2) "se"(hat(theta)), thin hat(theta) - q^*_(alpha / 2) "se"(hat(theta))], $
#cont where $q^*_(alpha / 2)$ and $q^*_(1 - alpha / 2)$ are the quantiles that leave a share $alpha / 2$ of the draws below and above them respectively.
This scaling can help when precision varies with the estimate @davison1997bootstrap.
If many simulated histories diverge, the retained draws describe a selected
distribution and nominal coverage becomes doubtful.


#heading(level: 2, numbering: none, outlined: false)[Chapter Summary]
Sampling, differencing and pairing determine which question a correlation answers. The following chapter fixes those operations and separates the checks on measurement from the original tests of the price relationship.
