# Architecture

How a number gets from a vendor to the thesis. The questions are in [`docs/plan/RESTRUCTURE.md`](docs/plan/RESTRUCTURE.md)
and the settings of the signal analysis in [`docs/plan/PROTOCOL.md`](docs/plan/PROTOCOL.md). The repository was copied from the
original study, whose own description of its design is in [`docs/plan/PROPOSAL.md`](docs/plan/PROPOSAL.md). D-numbers refer to `docs/logs/decision_log.md` and S-numbers to
`docs/logs/restructure_log.md`.

## 1. In one sentence

Vendors are read once into a dated raw folder with a checksum for every file, and one offline command rebuilds every current
table, figure and quoted number from it.

```mermaid
flowchart TD
    V["Vendors: yfinance, akshare, FRED"] --> DL["src.ingest.download<br/>the only command with network"]
    DL --> RAW[("data/raw/date/")]
    DL --> MAN[("data/log/MANIFEST.csv<br/>sha256 of every file")]
    RAW --> FRZ["src.ingest.freeze"] --> ZIP[("data/frozen/raw-date.zip<br/>kept outside git")]
    RAW --> RUN["src.run_all<br/>all stages, offline"]
    MAN --> RUN
    BASE[("reports/baseline/tables<br/>results at September 30, kept")] --> RUN
    RUN --> PROC[("data/processed/<br/>panels")]
    RUN --> OUT["src.common.outputs<br/>the only writer"]
    OUT --> TBL[("reports/thesis/tables and figures<br/>T##, F##, numbers.json")]
    TBL --> PDF["reports/build_thesis.py<br/>thesis.pdf"]
    CORE["core_lib: general methods"] -.-> RUN
    CFG["config.py: every date, seed and path"] -.-> RUN
```

## 2. Entry points

| Command | Network | Writes |
|---|---|---|
| `uv run -m src.ingest.download` | yes | `data/raw/<date>/` and rows of the manifest. `--sc-contracts` adds the listing of all Shanghai contracts, without which the vintage is not used |
| `uv run -m src.run_all` | no | `data/processed/`, `reports/thesis/tables/`, `reports/thesis/figures/` |
| `uv run -m src.ingest.freeze` | no | One archive in `data/frozen/` and one row of the manifest |
| `uv run reports/build_thesis.py` | no | `reports/thesis/thesis.pdf` |

A rebuild must not depend on the day it runs, so downloading and archiving are not stages.

## 3. Layers

- **`core_lib/`** holds methods that would work on any time series. NumPy in, NumPy or plain dictionaries out, no files, no
  `config`. Each function has a test on data with a known answer. A module here never shares its name with one in `src/`.
- **`src/`** holds everything that knows about a contract, a date or a path, in nine packages and `run_all.py`, which dispatches the
  stages. `core_lib` never imports `src` or `config`.
- **`reports/thesis/`** only reads tables, figures and `numbers.json`. Nothing there computes or types a result.

The table lists every module. A package imports from itself, from `core_lib` and from the packages in the last column, and
`tests/test_repo.py` checks the table against the code.

| Package | Modules | May import |
|---|---|---|
| `core_lib` | `jumps` `integration` `cointegration` `gregory_hansen` `bai_perron` `mean_shift` `threshold` `vecm_tests` `hedging` `coverage` `crosscorr` `sampling` `draws` | nothing |
| `common` | `outputs` `style` `provenance` `spread` `parallel` | nothing |
| `ingest` | `download` `freeze` `snapshot` `data` `missing` `sc_series` `rolls` `currency` `panels` | `common` |
| `description` | `descriptives` `chronology` `unitroot` | `common` |
| `cointegration` | `johansen` `vecm` `reconcile` `prewar` `split_sample` `lop` `headline` `rolling` `alpha_rows` `alpha_arms` `alpha_inference` `alpha_checks` | `common` |
| `breaks` | `breaks` `break_compare` `closure` `closure_checks` `validation_2022` | `common` `ingest` `description` `cointegration` |
| `tar` | `tar` `inference` `figure` `post_break` | `common` `cointegration` |
| `risk` | `hedge` `returns` `var` `backtest` | `common` `cointegration` |
| `signals` | `lag_profile` `controls` `windows` `false_gain` `signal_checks` | `common` `cointegration` `risk` |
| `robustness` | `review` `arms` `roll_days` `cutoffs` | `common` `ingest` `cointegration` `breaks` `risk` `signals` |

A module of `src/` is one of three kinds: a stage (section 4), a command that a rebuild must not repeat (`download`, `freeze`), or a
shared module that owns no output. A module sits where its imports say it belongs, not where its topic does. Older log entries cite
flat paths such as `src/breaks.py`, which were right when they were written.

Raw data are read by the stages up to `panels`. `validation_2022` and `review` also read raw files of their own. All other stages read the
panels or the tables of earlier stages.

## 4. The stages

The order below is the order of a full run. A single stage needs the outputs of the stages it reads, so on a fresh copy run
everything once before using `--stage`.

| Stage | Reads | Writes |
|---|---|---|
| `data` | all 7 raw series | **T1** data sources · **T36** the five Brent prices replaced by published settlements (D-122) |
| `missing` | `SC_ALL`, `BZ=F`, `CL=F` + `holidays` | **T3** missing data |
| `sc_series` | `SC_ALL` | no table of its own |
| `rolls` | `BZ=F`, `CL=F`, `SC_ALL` | **T2** roll dates |
| `currency` | `SC_ALL`, `DEXCHUS` | `sc_cny.parquet`, `sc_usd.parquet` |
| `panels` | `SC_ALL`, `DEXCHUS`, `BZ=F`, `CL=F` | 4 panel parquets |
| `descriptives` | `panel_daily`, `panel_weekly` | **T4** descriptives · **F1** levels · **F2** spreads · **F3** volatility · the size of the gap between Brent and Shanghai and how often it was wide (D-126) |
| `chronology` | curated events + `panel_daily` | **T5** event chronology · **F12** the gap between Brent and Shanghai in 2026 with the four candidate dates, and how many wide gaps fall on or after the memorandum (D-127) |
| `unitroot` | `panel_daily`, `panel_weekly`, `panel_ffr_weekly` | **T6** unit roots |
| `johansen` | `panel_ffr_weekly` | **T7** lag selection · **T8** Johansen trace |
| `vecm` | `panel_ffr_weekly` | **T9** VECM replication |
| `reconcile` | `panel_daily`, `panel_weekly`, `panel_ffr_daily`, `panel_ffr_weekly` | **T10** alpha reconciliation |
| `alpha_checks` | the four panels and T10 | **T23** (rank two, leave one out, dummy, logs, yuan, order three, residuals, bootstrap) · **F9** forest plot |
| `prewar` | `panel_daily`, `panel_weekly` | **T22** (the pre-war window) |
| `split_sample` | `panel_daily`, `panel_weekly` | **T14** the Johansen test before and after the closure, estimated apart, in dollars and in yuan · **T49** the lag orders searched, the longest one the rows can carry, and the choices of SIC and AIC (S-016) |
| `lop` | `panel_daily`, `panel_weekly` | **T16** (the law-of-one-price test, beta = (1, -1), on each pair, in USD; Brent and WTI also with Shanghai crude in CNY, D-125) |
| `headline` | `panel_daily`, `panel_weekly` | **T15** (the error-correction model before and after the closure, with half-lives) · **T31** (the headline test of Shanghai's adjustment, the common-beta arm and the bootstrap checks), each in USD and in CNY · **F10** the coefficient before and after the closure in every daily dollar specification |
| `rolling` | `panel_daily`, `panel_weekly` | **T34** the adjustment of Shanghai crude through time: the headline model on a window as long as the sample after the closure, laid back from the last day at half a window, with the vector re-estimated and held at its pre-war value, and the studentised 90 per cent bootstrap bands from blocks and independent draws · **F5** the rolling estimate with both arms and both bands |
| `breaks` | `panel_daily`, `panel_weekly` | **T11** Gregory-Hansen on the full sample · **T12** Bai-Perron breaks with 90 per cent intervals · **T24** their BIC and sup-F sequence, with critical values that allow for a persistent spread in the headline cells |
| `break_compare` | `panel_daily`, `panel_weekly`, T2, T11 and T12, and the candidate dates of T5 | **T25** each detected break against the chronology and the roll table · **F4** the spread with the breaks |
| `closure` | `panel_daily`, `panel_weekly`, T12 and the candidate dates of T5 | **T26** the shift in the spread at 2 March 2026 tested at its known date · **T27** how often the break search puts a break near it by chance (for both, a reference simulated for each reading and a placebo; the variance ratio with its interval) |
| `closure_checks` | `panel_daily`, `panel_weekly` and T2 | **T28** whether the pre-war spread is stationary (Engle-Granger, Phillips-Ouliaris) · **T29** the shift and the nearest break with the SC roll gaps taken out |
| `validation_2022` | `panel_daily`, `panel_weekly`, T11 and T12, and three validation files of `data/raw` | **T13** where the break searches put a break relative to 24 February 2022, and how often they do when nothing moved there · **T30** Liao and Wang's pre-invasion baseline reproduced on FRED, with every specification tried |
| `tar` | `panel_daily`, `panel_weekly` | **T17** the pre-war band threshold model: every cell and every delay, and on the headline cells and the three daily sensitivity cells (the day dropped, and Shanghai in yuan) the Caner-Hansen bootstrap and the interval for the threshold · **F6** the spread with the band at every delay, and the threshold against the delay (headline cells only) |
| `post_break` | `panel_daily`, `panel_weekly` and T17 | **T32** the band threshold model of the post-break daily spread, in dollars and in yuan, the pre-war relation out of sample, centred at zero and re-centred on its mean, with the bootstrap and the interval on the headline arm · **T33** the thresholds before and after the closure at every delay and in each currency, their intervals, whether they overlap and whether the band widened · **F11** the thresholds of the two windows by delay with both intervals |
| `review` | `panel_daily`, `panel_weekly`, T2 and `sc_main.csv` of `data/raw` | **T35** the five checks of the adversarial review of the headline test: residual tests by order, roll-day dummies with a placebo, the main contract in place of the nearest, displaced splits, White errors |
| `hedge` | `panel_daily` and T2 | **T18** the minimum-variance hedge ratio of Shanghai in dollars on Brent and on WTI futures and the hedge effectiveness, before and after the closure, with roll days of either leg dropped and unadjusted, the effectiveness after the closure of the pre-war ratio and the fall in effectiveness, each with a stationary-bootstrap interval, and the rolling ratio over a window as long as the sample after the closure and over 52 weeks · **F7** the rolling ratio of each kind with its band |
| `var` | `panel_daily` and T2 | **T19** the value at risk and expected shortfall of Shanghai crude in dollars, unhedged and hedged with Brent or with WTI futures at the pre-war ratio, at 95 and 99 per cent, before and after the closure, on both tails (the loss of a holder of barrels, a price fall, and of a refiner, a price rise; D-078), in returns and in dollars per barrel, with roll days of either leg dropped and unadjusted, each with a stationary-bootstrap standard error and interval |
| `backtest` | `panel_daily` and T2 | **T20** the pre-war value at risk of each position as the forecast of the post-break returns: the hits against it, Kupiec's, Christoffersen's and the conditional-coverage tests, the exact one-sided binomial test, and the extra expected shortfall after the closure in dollars per barrel with a stationary-bootstrap interval, the share of hits with a block-bootstrap interval that allows for clusters (S-018), at 95 and 99 per cent, on both tails (D-078), roll days dropped and unadjusted · **F8** the post-break returns against the pre-war VaR of each tail · the hits that the pre-war returns would give if they were only as volatile as those after the closure (D-127) |
| `lag_profile` | `panel_daily` and T2 | **T48** the rows around one roll and which of them are used · **T37** the correlation of Brent's or WTI's return with Shanghai's at lags -5 to +5, with counts · **T38** the matched contrast between lags one and zero, with block-bootstrap intervals · **T39** its change after the closure · **T40** the contrast with one return removed at a time · **T41** the contrast on equal stretches before the closure · **F13** the profiles |
| `controls` | T38, for the sample sizes | **T44** how often a planted delay of two rows is found at each noise level · **T45** the contrast two clocks create, with its known value · **T46** how often the block interval holds a known contrast at the two sample sizes · **F16** the same against the offset |
| `windows` | T37 | **T42** the correlations two settlement clocks give when they read one price, with Shanghai as an average or as a last price · **F14** the same beside the data |
| `false_gain` | T37 and T31 | **T43** the adjustment gain estimated in simulated prices when Shanghai never adjusts, and when it makes half of the correction · **F15** the settings that match the data beside the published gains |
| `signal_checks` | `panel_daily`, `sc_usd.parquet`, T2, T31, T37, T38, T43 | **T50** the contrast with Shanghai in yuan and without sessions of little trade · **T51** how often the interval of the change of the contrast holds a true change of zero · **T52** the range of the false gain under other rules and volumes · **T53** the rank correlations beside those of Palao et al. (2020) · **T54** the correlation of each return with the one before it, beside the settlement-window model. All added on December 27, 2026, after the results were known (S-018, S-025, S-026) |
| `cutoffs` | `panel_daily`, T2, T35, `numbers.json` and the kept tables in `reports/baseline/tables` | **T47** the main results at the first and at the final cutoff |

`panels` calls `currency.build` itself, so the two Shanghai price files are written twice in a full run. The stage `currency` stays because it
alone publishes the coverage of the exchange rate.

**The Shanghai record.** The vendor's continuous series `SC0` follows the most active contract. The price models need the nearest one, so
`sc_series` builds it from the full listing: on each session, the contract with the earliest delivery month after the current
month.

**The four panels.** `panel_daily` and `panel_weekly` are on the Shanghai calendar, with gaps kept and an Atlantic price carried for at most
`FILL_CAP` sessions and flagged. `panel_ffr_daily` and `panel_ffr_weekly` follow the calendar of the replicated study, which fills every weekday.
Only the replication and the reconciliation use them.

## 5. Vintages

A vintage is one folder `data/raw/<date>/`. `src.ingest.snapshot` takes the newest one that holds every series a stage needs, so
one table never mixes two downloads. It trusts the manifest and does not check that the files exist: a folder must not be deleted
without its rows. `download` names a vintage by the UTC date and skips a series that is already present for it. Without
`--sc-contracts` a new vintage lacks the listing of the Shanghai contracts, and the older complete vintage is used instead.

The three series of the 2022 validation stay outside the vintage. `download --validation` fetches them and `freeze --validation`
writes their own archive (D-059).

## 6. Outputs

- `src.common.outputs` is the only writer of `T##_*.csv`, `F##_*.svg` and `numbers.json`. New tables and figures take the next free number.
  T21 of the original plan was not built (D-080).
- `update_numbers` merges, so one stage can be rerun. A key that a stage stops writing stays until `numbers.json` is deleted and
  everything is run again.
- A full run ends by checking that every key quoted in the text exists, and `#assert` lines in the chapters stop the build when a sentence that
  states a result in words no longer agrees with the tables. `tests/test_claims.py` checks further sentences.
- Statistics that cannot be computed are left out with a note or raise an error. `core_lib/draws.py` holds the one rule for a
  simulated p-value: lost draws leave both counts, and fewer than half of the draws give no result. `tests/test_tables.py` scans the committed tables for
  undefined values (S-016).
- `SOURCE_DATE_EPOCH` is fixed in `reports/build_thesis.py`, because Typst writes a creation time into the file. Equal sources therefore
  give equal bytes, and `tests/test_thesis_pdf.py` fails when the committed PDF is older than its sources.
- The SVG files hold a space at the end of each line of a path. Matplotlib writes paths in this way. The spaces have no effect on the figure and
  stay, because generated files are not edited, so `git diff --check` lists them.
- Two other versions of the manuscript use the same sources: `typst compile --input duplex=true` starts Chapter 1 on a right-hand
  page, and `reports/build_thesis.py --student-id <ID>` writes `thesis-submission.pdf` with the student ID on the title page. Git ignores both.

## 7. Invariants

Breaking one of these gives a wrong number that looks right.

1. `config.py` holds every date, seed and path.
2. The three series are futures. The two spot series are in the archive but enter no result.
3. The index is the Shanghai session. Gaps stay, and a carried price is flagged.
4. Price models use unadjusted levels of the nearest contract. Correlation, hedging and loss limits use returns without roll days.
5. `data/raw/` is never edited. The five wrong Brent prices of the vendor are replaced when the file is read (`config.BRENT_SETTLEMENTS`, D-122).
6. No result is typed into a `.typ` file. Published values carry their citation.
7. Masks apply after two rows are paired, so an excluded row never shortens a lag.
8. `reports/baseline/` is never regenerated.
9. Linear algebra runs on one thread (`src/__init__.py`), because the thread count changes last digits and one bootstrap amplifies them (S-023).

## 8. Tests

- `tests/` mirrors the code: `src/breaks/closure.py` is tested by `tests/breaks/test_closure.py`. Files at the top belong to no package.
- Tests of `core_lib` use simulated data with a planted answer. Tests of `src` hold a decision or a defect that was found once.
- No test reads `data/raw/`, so the suite runs on a fresh copy. The generators that several files share are in `tests/simulated.py`.
- `tests/test_claims.py` computes statements of the text again from the tables. No test reads English, so a sentence can still be wrong
  beside a right number.

## 9. Plans and logs

| File | Holds |
|---|---|
| `docs/plan/RESTRUCTURE.md` | What this thesis is, its contents and its dates |
| `docs/plan/PROTOCOL.md` | The settings of the signal analysis, written before it was run. A later check is added below them with its date |
| `docs/plan/Time-Domain-Thesis-Plan.pdf` | Revision 2 of the plan, replaced by `RESTRUCTURE.md` where they differ |
| `docs/plan/PROPOSAL.md`, `docs/plan/main_result.md` | The design and the main result of the original study |
| `docs/logs/restructure_log.md` | The decisions of this thesis, S-numbers |
| `docs/logs/decision_log.md` | The decisions of the original study, D-numbers |
| `docs/logs/errata.md` | What was written down and found wrong, and what was left open |
| `docs/logs/limitations.md` | What stays imperfect |

The original study was done in a separate repository, `hormuz-crude-cointegration`. Its logs and its proposal also cite files that stayed there: its
rules (the rulebook), its schedule (`PLAN.md`), its retrospectives, its research reports (`docs/research/`), its study notes (the knowledge base, KB),
its notebooks, its slides (`reports/deck/`) and its Jira issues (THS-numbers). None of them is needed to run the code or to check a result. The paper
summaries are kept on the author's computer only.

## 10. What is in git

Code, tests, generated tables and figures, the PDF, plans and logs are. Data, archives, papers with their summaries and textbooks
are not, and `.gitignore` keeps them out. If one of those folders moves, `.gitignore` changes in the same commit. A pattern that
names an old path stops matching without a warning.
