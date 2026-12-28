# Crude oil futures as signals recorded on different clocks

Brent, WTI and Shanghai crude oil futures each get one settlement price per day, but not at the same time. The Atlantic
settlement of a date comes more than eleven hours after the Shanghai one. This bachelor's thesis asks what such daily prices can
show about the relation between the three markets before and after the closure of the Strait of Hormuz in 2026, and which
patterns the settlement times create by themselves.

**[Read the thesis (PDF, 162 pages)](reports/thesis/thesis.pdf)**

*Time-Domain Signal Processing and Cross-Correlation Analysis of Brent, WTI and Shanghai Crude Oil Futures: Cointegration,
Hedge Effectiveness and Residual Risk Before and After the 2026 Strait of Hormuz Closure.* Nguyen Dong Truong Duc, School of
Electrical and Electronic Engineering, Hanoi University of Science and Technology. Supervisor: Dr. La Tai Anh.

## What it finds

![Correlation of daily returns at lags of -5 to +5 sessions. For Brent and for WTI, before and after the closure, the largest value is at a lag of one session.](reports/thesis/figures/F13_lag_profile.svg)

A lag of +1 pairs the return of Shanghai with the Atlantic return of the session before. The gray bands hold 95 percent of
the values expected from two unrelated series, the wide one for the short period after the closure. The data are divided at
March 2, 2026.

| Daily data, March 26, 2018, to December 11, 2026 | Before the closure | After it |
|---|:---:|:---:|
| Correlation of Brent and Shanghai returns, same date | 0.16 | 0.21 |
| The same, with Shanghai one session later | 0.60 | 0.63 |
| Share of the variance of Shanghai returns removed by a daily Brent hedge | 2.7% | 4.5% |
| Change of the Shanghai price per dollar of the previous day's price gap | $0.07 | $0.01 |

- **The lag does not show that Shanghai reacts late.** One simulated price, read at the two settlement times under assumed
  trading volumes, also has its largest correlation at one session.
- **The daily hedge looks weak**, because its effect equals the squared correlation on the same date. The settlement times are a
  possible reason for that low correlation.
- **A fall in Shanghai's adjustment is not established** (*p* = 0.16). In simulated prices where Shanghai never adjusts,
  the settlement times alone create up to $0.06 in the settings that resemble the data.
- **The gap between the prices had a higher mean after the closure**, by $3.02 per barrel against the 250 sessions before it. The
  evidence was weaker with data to September 30, and the later data were added after the first results were known.
- **Losses exceeded the limits set before the closure.** A buyer without a hedge passed the 95 percent limit on 30 of 183 days,
  against about 9 expected.

Daily prices do not settle whether the closure fragmented the market. Only prices taken at the same moment could separate a late
reaction from a different clock.

## Run it

You need [uv](https://docs.astral.sh/uv/), which installs Python and the packages. The PDF also needs
[Typst](https://typst.app/) 0.15 and the font Times New Roman.

**Without the data.** The generated tables and figures are in the repository, so the tests and the PDF work on a fresh copy.

```bash
uv sync
uv run pytest -q                  # several minutes
uv run reports/build_thesis.py    # writes reports/thesis/thesis.pdf
```

**With the data.** The vendors do not permit publishing the raw prices. The author gives the archive `raw-2026-12-26.zip` on
request. Its SHA-256 must match the one in [`data/log/MANIFEST.csv`](data/log/MANIFEST.csv).

```bash
shasum -a 256 raw-2026-12-26.zip
unzip raw-2026-12-26.zip -d data/raw
uv run -m src.ingest.download --validation    # three more series, needs the network
uv run -m src.run_all                         # all results, offline, about an hour
```

`uv run -m src.run_all --list` names the 35 stages, and `--stage lag_profile` runs one of them once its inputs exist. The three
series fetched above serve the check on the invasion of Ukraine in 2022.

`uv run -m src.ingest.download --sc-contracts` fetches new data instead of the archive. Vendors revise their prices, so the
results can then differ from the thesis.

## Find your way

| Folder | Holds |
|---|---|
| [`core_lib/`](core_lib) | The methods, usable on any time series: lagged correlation, cointegration, structural breaks, threshold models, hedging |
| [`src/`](src) | The pipeline from the raw files to the tables and figures |
| [`tests/`](tests) | Tests on simulated data with a known answer, and checks that the text agrees with the tables |
| [`reports/thesis/`](reports/thesis) | The text in Typst with its generated tables and figures |
| [`reports/baseline/`](reports/baseline), [`reports/pilot/`](reports/pilot) | Results of the original study and the first draft of the signal analysis, kept for comparison |
| [`docs/`](docs) | Plans and logs |

To go deeper:

- [`ARCHITECTURE.md`](ARCHITECTURE.md) follows a number from the vendor to the thesis and lists every stage.
- [`docs/plan/PROTOCOL.md`](docs/plan/PROTOCOL.md) holds the settings of the signal analysis, written before it was run.
- [`docs/logs/restructure_log.md`](docs/logs/restructure_log.md) records each decision, including those made after results were known.
- The Conclusion of the thesis gives its limitations.

This thesis extends an [earlier study](https://github.com/3gerberas/hormuz-oil-fragmentation) of the same markets, which ends on
September 30, 2026, and has no signal analysis.

The code is under the [MIT license](LICENSE).
