# crude-oil-signal-processing

Bachelor thesis: **Time-Domain Signal Processing and Cross-Correlation Analysis of Brent, WTI and Shanghai Crude Oil Futures.**
Price cointegration and hedging risk before and after the 2026 Strait of Hormuz closure.

Nguyen Dong Truong Duc, School of Electrical and Electronic Engineering, HUST. Supervisor: Dr. La Tai Anh.

## The question

Shanghai and the Atlantic markets record the same news at different settlement times. What can daily settlements show about
the relation between them, and which patterns can the settlement times create by themselves?

- **E1** How does the alignment of the records change the measured correlation, before and after the closure?
- **E2** How reliable is that measurement on signals whose answer is known?
- **E3** What risk is left on the dates a buyer holds, and how large an adjustment can the clocks create when there is none?

The original hypotheses on cointegration, breaks, thresholds and hedging keep their tests and rules. Daily data do not identify
how much of the measured adjustment comes from the clocks.

## Status

A restructured version of an earlier thesis, with data to December 11, 2026. The text, the tables and
[`reports/thesis/thesis.pdf`](reports/thesis/thesis.pdf) agree with each other. The plan is in
[`docs/plan/RESTRUCTURE.md`](docs/plan/RESTRUCTURE.md), the settings in [`docs/plan/PROTOCOL.md`](docs/plan/PROTOCOL.md) and
the decisions in [`docs/logs/restructure_log.md`](docs/logs/restructure_log.md).

## Run it

Data are not in git. The results need the archive `raw-2026-12-26.zip`, which the author gives on request. Compare its
SHA-256 with `data/log/MANIFEST.csv`, then unpack it into `data/raw/`. The archive of the 2022 validation is not given out, because
FRED marks its gold index as needing approval for redistribution. `uv run -m src.ingest.download --validation` retrieves the three series.

```bash
uv sync
uv run -m src.run_all                      # every stage, offline, about an hour
uv run reports/build_thesis.py             # the PDF, needs Typst 0.15
uv run pytest -q                           # reads no raw data
uv run -m src.run_all --list               # the stages
uv run -m src.run_all --stage lag_profile  # one stage, once the stages it reads have run
```

`src.ingest.download` fetches a new vintage instead. Vendors revise their data, so its results can differ from the thesis.

## Layout

| Folder | Holds |
|---|---|
| `core_lib/` | General methods, each tested on a planted answer |
| `src/` | The pipeline: ingest, description, cointegration, breaks, tar, robustness, risk, signals |
| `tests/` | pytest, one file per module |
| `reports/thesis/` | The Typst manuscript with its generated tables and figures |
| `reports/baseline/` | The tables of the original study, cutoff September 30, 2026 |
| `reports/pilot/` | The first draft of the signal analysis, kept as evidence |
| `docs/` | Plan, protocol and logs |

[`ARCHITECTURE.md`](ARCHITECTURE.md) describes the data flow and every stage.

MIT license, see [`LICENSE`](LICENSE).
