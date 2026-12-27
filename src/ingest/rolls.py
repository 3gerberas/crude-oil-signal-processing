"""Brent and WTI roll tables (THS-18 / DATA-03), and the combined T2 (THS-19).

    uv run -m src.ingest.rolls

For each monthly contract, computes the exchange's own expiry date, the last day the contract
trades, and dates the roll on the first session after it in the continuous `BZ=F` / `CL=F` series:
the front contract trades through its last day, so the step to the next contract is in the return
of the next session. SC's switch is dated the same way, on the first day of the new contract.

`config.ROLL_SEARCH_DAYS` trading days either side of the expiry are also searched for an anomalous
jump (`core_lib.jumps.detect_jump_near`). The largest score and the day of a jump (`jump_date`) are
reported beside the roll and do not date it, because a price cannot tell a switch from a market
move. Until 2026-12-24 a detected jump, and otherwise the expiry itself, was the roll date, which put
190 of 206 rolls on the wrong day (decision log D-121).
Reads only `data/raw/`, so it needs no network access, unlike `src.ingest.download`.

SC's rows are not built here -- its contract-level data supports an exactly
observed switch date rather than a detected one, so that logic lives in
`src.ingest.sc_series` -- but `build_all_roll_tables` concatenates all three into the
one table the thesis ships as T2.

`main()` writes T2 through `src.common.outputs` (THS-19, whose deliverable it is) and
prints a summary. To inspect the table, call `build_all_roll_tables` directly (D-012).

Expiry rules (verified 2026-09-29 against CME's and ICE's own contract-rule and
futures-calendar pages, and cross-checked against three published 2026 expiry
dates per series -- see the THS-18 PR description and decision log D-011):

- **WTI (`CL`).** Trading terminates the 3rd business day before the 25th
  calendar day of the month before the contract month; if the 25th is not a
  business day, the 4th business day before it instead.
- **Brent (`BZ`).** Trading terminates the last business day of the second
  month before the contract month -- which, whenever that second-preceding
  month is December, is BY CONSTRUCTION the business day immediately before
  New Year's Day, and ICE Brent's own rule (in force for contract months from
  March 2016 onward, `ice.com/publicdocs/circulars/13165 Attach 1.pdf`) moves
  that one case back one more business day. This is not new in 2026: NYMEX BZ
  mirrored ICE's termination day by reference before the 2026-09-14 CME rule
  change and restates the same rule directly after it (`chadv26-300.pdf`), so
  the carve-out applies across the whole 2018-2026 window, not only after that
  date. (ICE's rule text also carves out the business day preceding Christmas
  Day; not implemented here, since "last business day of a month" can only
  ever land near a month's own end, and no month ends near 25 December --
  only December's own end, near New Year's Day, does. That clause appears to
  guard a different ICE contract's cessation rule, not this one; implementing
  it here would be untested, unreachable code.)

A public holiday is not a business day: the New York exchange calendar for WTI (it matches the weekdays
without a WTI price; two of its 82 holidays have a price, and neither is near a last day) and the English one for Brent, whose rule counts London business days. Until
2026-12-24 only weekends were left out, which dated 15 rolls one session late (D-121).
"""

from __future__ import annotations

import datetime as dt
from bisect import bisect_right

import holidays
import numpy as np
import polars as pl
from scipy.stats import binomtest

import config
from core_lib.jumps import detect_jump_near
from src.common import outputs
from src.ingest import data, sc_series, snapshot
from src.ingest.sc_series import build_sc_roll_table_from_raw

SERIES = {
    "BZ=F": "brent_futures",
    "CL=F": "wti_futures",
}

#: Weekdays that are not business days: the New York exchange holidays for WTI, the English ones for Brent.
NEW_YORK = holidays.financial_holidays("NYSE")
LONDON = holidays.country_holidays("GB", subdiv="ENG")

# T2's schema minus the SC-only gap column, declared so an EMPTY result still
# carries the right columns. Without it `pl.DataFrame([])` is a 0x0 frame, and
# adding `roll_gap_pct` to a 0x0 frame yields a 1x1 frame -- one phantom row
# with every real column missing. Reachable whenever a ticker's raw file spans
# no contract expiry at all (a truncated download, a shortened config.CUTOFF,
# a short test fixture), which raised ColumnNotFoundError on the concat.
ROLL_TABLE_SCHEMA = {
    k: v for k, v in sc_series.T2_SCHEMA.items() if k != "roll_gap_pct"
}


def _month_index(year: int, month: int) -> int:
    """Months since year 0, so month arithmetic is one addition/subtraction
    instead of hand-rolled carrying -- shared by every function below that
    needs to shift a (year, month) pair, rather than each re-deriving it."""
    return year * 12 + (month - 1)


def _month_from_index(index: int) -> tuple[int, int]:
    return index // 12, index % 12 + 1


def _prior_month(year: int, month: int, back: int) -> tuple[int, int]:
    return _month_from_index(_month_index(year, month) - back)


def _business_day(day: dt.date, closed: holidays.HolidayBase) -> dt.date:
    """`day`, or the last weekday before it that is not a holiday in `closed`."""
    while day.weekday() >= 5 or day in closed:
        day -= dt.timedelta(days=1)
    return day


def wti_expiry(contract_year: int, contract_month: int) -> dt.date:
    """Three business days before the 25th of the month before the contract month, or before the last
    business day ahead of the 25th if that day is not one."""
    py, pm = _prior_month(contract_year, contract_month, 1)
    day = _business_day(dt.date(py, pm, 25), NEW_YORK)
    for _ in range(3):
        day = _business_day(day - dt.timedelta(days=1), NEW_YORK)
    return day


def brent_expiry(contract_year: int, contract_month: int) -> dt.date:
    """Last business day of the second month before the contract month, with
    the New Year's Day carve-out (see module docstring).

    The carve-out triggers whenever the second-preceding month IS December --
    not whenever the computed day's calendar number happens to be 31. The last
    business day of December is, by construction, the business day immediately
    before New Year's Day regardless of which day-of-month it falls on (e.g.
    2022's last business day of December is the 30th, Friday, since the 31st
    is a Saturday; that is still the day the carve-out must move back from).
    An earlier version checked `day == 31` instead, which missed this exact
    case -- see decision log D-011 Errata.
    """
    _, pm = _prior_month(contract_year, contract_month, 2)
    ny, nm = _prior_month(contract_year, contract_month, 1)
    day = _business_day(dt.date(ny, nm, 1) - dt.timedelta(days=1), LONDON)
    return _business_day(day - dt.timedelta(days=1), LONDON) if pm == 12 else day


EXPIRY_FN = {"BZ=F": brent_expiry, "CL=F": wti_expiry}


def _contract_months(start: str, end: str) -> list[tuple[int, int]]:
    """Every (year, month) from `start` to `end`, plus a two-month buffer past
    `end` since a contract's expiry falls before its own delivery month."""
    s, e = dt.date.fromisoformat(start), dt.date.fromisoformat(end)
    start_index = _month_index(s.year, s.month)
    end_index = _month_index(e.year, e.month) + 2
    return [_month_from_index(i) for i in range(start_index, end_index + 1)]


def build_roll_table(
    ticker: str, df: pl.DataFrame, search_days: int, z_thresh: float
) -> pl.DataFrame:
    """One row per contract month whose roll falls inside `df`'s date range: a contract whose last day
    is the last day of the data has not rolled yet."""
    dates = df["date"].to_list()
    prices = df["close"].to_numpy()
    # A sign-safe return, not a log return: WTI settled at -$37.63 on
    # 2020-04-20, and log() of a negative price is NaN (see core_lib.jumps
    # docstring). diff(price) / abs(previous price) stays finite through a
    # sign change and still registers it as the very large move it is.
    returns = np.concatenate([[0.0], np.diff(prices) / np.abs(prices[:-1])])
    expiry_fn = EXPIRY_FN[ticker]
    months = _contract_months(dates[0].isoformat(), dates[-1].isoformat())

    rows = []
    for year, month in months:
        expiry = expiry_fn(year, month)
        after = bisect_right(dates, expiry)
        if expiry < dates[0] or after == len(dates):
            continue
        result = detect_jump_near(
            dates, returns, expiry, window=search_days, z_thresh=z_thresh
        )
        if result.get("note"):
            continue
        rows.append(
            {
                "series": ticker,
                "contract_year": year,
                "contract_month": month,
                "computed_expiry": expiry.isoformat(),
                "window_start": result["window_start"].isoformat(),
                "window_end": result["window_end"].isoformat(),
                "roll_date": dates[after].isoformat(),
                "abs_z": round(result["abs_z"], 2),
                "method": "next_session",
                "jump_date": result["flagged_date"].isoformat()
                if result["detected"]
                else None,
            }
        )
    return pl.DataFrame(rows, schema=ROLL_TABLE_SCHEMA)


def build_all_roll_tables() -> pl.DataFrame:
    """All three series' roll tables, concatenated -- the function a notebook
    calls directly to inspect or plot the result (D-012), and the single source
    `src.common.outputs` writes T2 from; `main()` below is a thin CLI wrapper that just
    prints a summary of the same thing.

    SC's rows come from `src.ingest.sc_series`, built from the per-contract listing
    rather than from a continuous series, so its switch dates are observed
    rather than computed and it is the one series whose roll-GAP size is
    measurable (D-011 left that unmeasurable for Brent and WTI, whose
    `roll_gap_pct` is therefore null). SC's archived listing is a prerequisite:
    without it `src.ingest.sc_series` raises with the command that produces it, rather
    than this function quietly shipping a two-series T2.
    """
    # One date for all three series, not one per series: see src.ingest.snapshot for
    # why resolving them independently let T2 mix vintages by default.
    resolution = snapshot.resolve([*SERIES, sc_series.SC_ALL_SERIES_ID])
    print(snapshot.describe(resolution))
    download_date = resolution["date"]

    tables = []
    for ticker, name in SERIES.items():
        df = data.futures(name, download_date)
        table = build_roll_table(
            ticker, df, config.ROLL_SEARCH_DAYS, config.ROLL_JUMP_Z
        )
        tables.append(
            table.with_columns(
                pl.lit(None, dtype=pl.Float64).alias("roll_gap_pct"),
                pl.lit(None, dtype=pl.Float64).alias("spliced_return_pct"),
            )
        )
    tables.append(build_sc_roll_table_from_raw(download_date))
    return pl.concat([t.select(sc_series.T2_SCHEMA.keys()) for t in tables])


def _sign_test_label(sc: pl.DataFrame) -> str | None:
    """Two-sided binomial sign test on the SC roll gaps, as a reportable label.

    Tests the null that a roll gap is equally likely to be positive as
    negative. Returned as `"< 0.001"` or a rounded value rather than a raw
    float, because `template.typ`'s `#num` rounds to three decimals and would
    print a genuinely tiny p-value as `0`, which reads as a missing number
    rather than as a decisive rejection.
    """
    gaps = sc["roll_gap_pct"].drop_nulls()
    if not gaps.len():
        return None
    p = binomtest(int((gaps > 0).sum()), gaps.len(), 0.5).pvalue
    return "< 0.001" if p < 0.001 else f"= {p:.3f}"


def main() -> None:
    combined = build_all_roll_tables()
    for ticker in SERIES:
        table = combined.filter(pl.col("series") == ticker)
        print(
            f"{ticker}: {table.height} contract months, "
            f"{table['jump_date'].count()} with a jump near the last day"
        )
    sc = combined.filter(pl.col("series") == sc_series.SERIES_NAME)
    if sc.height:
        print(
            f"SC: {sc.height} observed switches, "
            f"median |roll gap| {sc['roll_gap_pct'].abs().median():.2f}%, "
            f"{int((sc['roll_gap_pct'] > 0).sum())} positive, "
            f"median |spliced return| {sc['spliced_return_pct'].abs().median():.2f}%"
        )
    outputs.write_table(2, "roll_dates", combined)
    outputs.update_numbers(
        {
            "roll_contract_months_brent_wti": int(
                combined.filter(pl.col("series") != sc_series.SERIES_NAME).height
            ),
            "roll_jumps_detected_brent_wti": int(combined["jump_date"].count()),
            "roll_jumps_on_roll_brent_wti": int(
                (combined["jump_date"] == combined["roll_date"]).sum()
            ),
            "roll_switches_sc": int(sc.height),
            "roll_search_days": config.ROLL_SEARCH_DAYS,
            "roll_jump_z": config.ROLL_JUMP_Z,
            "roll_gap_abs_median_pct_sc": round(
                float(sc["roll_gap_pct"].abs().median()), 3
            )
            if sc.height
            else None,
            "roll_gap_positive_sc": int((sc["roll_gap_pct"] > 0).sum())
            if sc.height
            else None,
            # A bare proportion is not evidence of asymmetry, and §7 requires a
            # standard error, interval or critical value beside every reported
            # number. This is the two-sided binomial sign test of the null that
            # a gap is equally likely to be positive or negative, published as a
            # label rather than a float because the manuscript's `#num` rounds
            # floats to three decimals and would render a small p-value as 0.
            "roll_gap_sign_test_p": _sign_test_label(sc),
            "spliced_return_abs_median_pct_sc": round(
                float(sc["spliced_return_pct"].abs().median()), 3
            )
            if sc.height
            else None,
        }
    )


if __name__ == "__main__":
    main()
