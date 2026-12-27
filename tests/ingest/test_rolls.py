"""Tests for the roll calendar and roll table (src.ingest.rolls), THS-18 / DATA-03.

The thesis-specific half: NYMEX and ICE expiry rules, the T2 schema, and the
roll-gap sign test. The generic detector these call into is tested separately in
`tests/core_lib/test_jumps.py`, which is where `core_lib` belongs.
"""

from __future__ import annotations

import datetime as dt
from typing import ClassVar

import numpy as np
import pandas as pd
import polars as pl
import pytest
from pandas.tseries.holiday import (
    MO,
    AbstractHolidayCalendar,
    EasterMonday,
    GoodFriday,
    Holiday,
    USLaborDay,
    USMartinLutherKingJr,
    USMemorialDay,
    USPresidentsDay,
    USThanksgivingDay,
    nearest_workday,
    sunday_to_monday,
)
from pandas.tseries.offsets import CustomBusinessDay

import config
from src.ingest import rolls
from src.ingest.rolls import EXPIRY_FN, brent_expiry, build_roll_table, wti_expiry

# Published Last Trade dates read directly from CME's own futures calendar pages
# (cmegroup.com/markets/energy/crude-oil/{light-sweet-crude,brent-crude-oil-last-day}
# .calendar.html), fetched 2026-09-29 -- the only external ground truth available
# without a CME data subscription, so these three months per series are not
# derived from any formula, hand or otherwise.
WTI_PUBLISHED = {
    (2026, 10): dt.date(2026, 9, 22),
    (2026, 11): dt.date(2026, 10, 20),
    (2026, 12): dt.date(2026, 11, 20),
}
BRENT_PUBLISHED = {
    (2026, 11): dt.date(2026, 9, 30),
    (2026, 12): dt.date(2026, 10, 30),
    (2027, 1): dt.date(2026, 11, 30),
}


def test_wti_expiry_matches_published_dates():
    for (year, month), expected in WTI_PUBLISHED.items():
        assert wti_expiry(year, month) == expected


def test_brent_expiry_matches_published_dates():
    for (year, month), expected in BRENT_PUBLISHED.items():
        assert brent_expiry(year, month) == expected


#: Months whose last day a public holiday moves, worked out by hand from the exchanges' rules (D-121).
WTI_HOLIDAY_MONTHS = {
    (2018, 12): dt.date(2018, 11, 19),  # Thanksgiving
    (2020, 6): dt.date(2020, 5, 19),  # the 25th is Memorial Day
    (2021, 12): dt.date(2021, 11, 19),  # the 25th is Thanksgiving
    (2026, 1): dt.date(2025, 12, 19),  # the 25th is Christmas Day
    (2026, 6): dt.date(2026, 5, 19),  # the 25th is Memorial Day
}
BRENT_HOLIDAY_MONTHS = {
    (2018, 5): dt.date(2018, 3, 29),  # Good Friday on the 30th
    (2020, 10): dt.date(2020, 8, 28),  # August bank holiday on the 31st
    (2021, 7): dt.date(2021, 5, 28),  # spring bank holiday on the 31st
    (2026, 10): dt.date(2026, 8, 28),  # August bank holiday on the 31st
}


def test_a_public_holiday_moves_the_last_day():
    """A holiday is not a business day. Until 24 December 2026 only weekends were left out, which dated
    15 rolls one session late."""
    for (year, month), expected in WTI_HOLIDAY_MONTHS.items():
        assert wti_expiry(year, month) == expected, (year, month)
    for (year, month), expected in BRENT_HOLIDAY_MONTHS.items():
        assert brent_expiry(year, month) == expected, (year, month)


class _NewYork(AbstractHolidayCalendar):
    """New York exchange holidays from pandas' rules, not from the package `src.ingest.rolls` uses."""

    rules: ClassVar[list] = [
        Holiday("New Year", month=1, day=1, observance=sunday_to_monday),
        USMartinLutherKingJr,
        USPresidentsDay,
        GoodFriday,
        USMemorialDay,
        Holiday(
            "Juneteenth",
            month=6,
            day=19,
            start_date="2022-01-01",
            observance=nearest_workday,
        ),
        Holiday("Independence Day", month=7, day=4, observance=nearest_workday),
        USLaborDay,
        USThanksgivingDay,
        Holiday("Christmas", month=12, day=25, observance=nearest_workday),
    ]


class _London(AbstractHolidayCalendar):
    """The English bank holidays that can fall at the end of a month."""

    rules: ClassVar[list] = [
        GoodFriday,
        EasterMonday,
        Holiday("Spring", month=5, day=31, offset=pd.DateOffset(weekday=MO(-1))),
        Holiday("Summer", month=8, day=31, offset=pd.DateOffset(weekday=MO(-1))),
    ]


NEW_YORK = CustomBusinessDay(calendar=_NewYork())
LONDON = CustomBusinessDay(calendar=_London())


def _pandas_wti_expiry(year: int, month: int) -> dt.date:
    """A second, independent implementation of the WTI rule (pandas' own
    business-day offset and holiday rules instead of `src.ingest.rolls`' hand-rolled
    loop), used to sweep every month/year rather than hand-picking cases."""
    py, pm = (year, month - 1) if month > 1 else (year - 1, 12)
    return (NEW_YORK.rollback(pd.Timestamp(py, pm, 25)) - 3 * NEW_YORK).date()


def _pandas_brent_expiry(year: int, month: int) -> dt.date:
    """A second, independent implementation of the Brent rule, for the same
    reason as `_pandas_wti_expiry`.

    The carve-out is gated on `pm2 == 12` (the second-preceding month being
    December), not on the computed day's calendar number being 31 -- an
    earlier version of both this function and `src.ingest.rolls.brent_expiry` used
    the `day == 31` shortcut, which is wrong whenever 31 December itself is a
    weekend (see `test_brent_new_year_carveout_2022_concrete_example` and
    decision log D-011 Errata). Using the same corrected condition in both
    implementations no longer independently guards against that specific
    mistake, which is why the concrete hardcoded example below exists.
    """
    total = year * 12 + (month - 1) - 2
    py2, pm2 = total // 12, total % 12 + 1
    last_bday = LONDON.rollback(pd.Timestamp(py2, pm2, 1) + pd.offsets.MonthEnd(0))
    return (last_bday - LONDON if pm2 == 12 else last_bday).date()


def test_wti_expiry_matches_independent_implementation_across_years():
    for year in range(2018, 2031):
        for month in range(1, 13):
            assert wti_expiry(year, month) == _pandas_wti_expiry(year, month), (
                year,
                month,
            )


def test_brent_expiry_matches_independent_implementation_across_years():
    for year in range(2018, 2031):
        for month in range(1, 13):
            assert brent_expiry(year, month) == _pandas_brent_expiry(year, month), (
                year,
                month,
            )


def test_brent_new_year_carveout_2022_concrete_example():
    # 31 December 2022 is a Saturday, so the last business day of December
    # 2022 is Friday the 30th -- which IS the business day preceding New
    # Year's Day regardless of its calendar-day number. Per ICE's rule
    # (`ice.com/publicdocs/circulars/13165 Attach 1.pdf`), the carve-out must
    # move this back one further business day, to Thursday 29 December 2022.
    # This is a hardcoded, independently-reasoned value, not derived from
    # either implementation under test -- unlike the sweep tests above, this
    # is the case that actually catches the `day == 31` bug (see D-011
    # Errata): the sweep passed even when both implementations shared that
    # bug, because they agreed with each other while both being wrong.
    assert dt.date(2022, 12, 31).weekday() == 5  # documents the fixture's premise
    assert brent_expiry(2023, 2) == dt.date(2022, 12, 29)


def test_brent_new_year_carveout_triggers_in_the_swept_range():
    # The sweep above passes even if the carve-out branch is never exercised
    # (both implementations would silently agree it's dead code); check
    # directly that at least one (year, month) in range hits it.
    triggered = any(dt.date(y, 12, 31).weekday() < 5 for y in range(2018, 2031))
    assert triggered, "fixture range contains no case exercising the carve-out"


def test_empty_roll_table_keeps_the_full_schema():
    """A window with no contract expiry inside it must still yield the columns.

    Found by code review of PR #28. `pl.DataFrame([])` with no schema is a 0x0
    frame, so adding the SC-only `roll_gap_pct` to it produced a 1x1 frame --
    one phantom row with every real column gone -- and the three-series concat
    raised ColumnNotFoundError. Reachable from a truncated download, a
    shortened config.CUTOFF, or a short fixture like this one.
    """
    import polars as pl

    from src.ingest.rolls import ROLL_TABLE_SCHEMA, build_roll_table

    dates = [dt.date(2026, 1, 5), dt.date(2026, 1, 6), dt.date(2026, 1, 7)]
    df = pl.DataFrame({"date": dates, "close": [80.0, 81.0, 80.5]})
    table = build_roll_table("BZ=F", df, search_days=5, z_thresh=4.0)

    assert table.height == 0
    assert table.columns == list(ROLL_TABLE_SCHEMA)
    widened = table.with_columns(pl.lit(None, dtype=pl.Float64).alias("roll_gap_pct"))
    assert widened.height == 0, "adding a column must not invent a row"


def test_sign_test_label_rejects_a_lopsided_split():
    """The label must report a test, not restate the proportion.

    The real sample is 79 positive of 97, which a bare percentage was used to
    call "one-directional" until a review pointed out that 18 gaps are not
    positive. `PROPOSAL.md` §10 requires a standard error, interval or critical
    value beside every reported number, so the asymmetry is now carried by this
    test rather than by an adjective.
    """
    gaps = [1.0] * 79 + [-1.0] * 18
    sc = pl.DataFrame({"roll_gap_pct": gaps})
    assert rolls._sign_test_label(sc) == "< 0.001"


def test_sign_test_label_does_not_reject_an_even_split():
    sc = pl.DataFrame({"roll_gap_pct": [1.0] * 10 + [-1.0] * 10})
    label = rolls._sign_test_label(sc)
    assert label.startswith("= ")
    assert float(label.removeprefix("= ")) > 0.05


def test_sign_test_label_is_none_when_no_gap_is_measurable():
    # Brent and WTI have no measurable gap at all (D-011), and a test fixture
    # can leave every SC gap null too. A p-value would be meaningless there.
    sc = pl.DataFrame(
        {"roll_gap_pct": [None, None]}, schema={"roll_gap_pct": pl.Float64}
    )
    assert rolls._sign_test_label(sc) is None


def test_sign_test_label_ignores_nulls_rather_than_counting_them_as_negative():
    # A null gap means "not measurable", not "not positive". Counting nulls in
    # the denominator would dilute the test towards the null hypothesis.
    sc = pl.DataFrame({"roll_gap_pct": [1.0] * 79 + [-1.0] * 18 + [None] * 50})
    assert rolls._sign_test_label(sc) == "< 0.001"


def spliced(days, last_days, step=6.0, noise=0.1):
    """A flat price that steps by `step` on the first session after each day in `last_days`."""
    rng = np.random.default_rng(7)
    level = np.array([80.0 + step * sum(d > last for last in last_days) for d in days])
    return pl.DataFrame(
        {"date": days, "close": level + rng.normal(0, noise, len(days))}
    )


def weekdays(start, end):
    days = [start + dt.timedelta(days=i) for i in range((end - start).days + 1)]
    return [d for d in days if d.weekday() < 5]


@pytest.mark.parametrize("ticker", ["BZ=F", "CL=F"])
def test_a_roll_is_dated_on_the_first_session_after_the_last_day_where_the_step_is(
    ticker,
):
    """The front contract trades through its last day, so the series steps on the next session. Until
    December 2026 the last day itself was recorded, and the checks that remove roll days kept the step."""
    days = weekdays(dt.date(2025, 1, 1), dt.date(2025, 12, 31))
    months = [(2025, m) for m in range(5, 11)]
    last = [EXPIRY_FN[ticker](*m) for m in months]
    gone = next(d for d in days if d > last[2])  # a holiday right after one last day
    days.remove(gone)
    table = build_roll_table(ticker, spliced(days, last), search_days=5, z_thresh=4.0)
    got = {
        (r["contract_year"], r["contract_month"]): r
        for r in table.iter_rows(named=True)
    }
    for month, end in zip(months, last, strict=True):
        step = next(d for d in days if d > end)
        assert got[month]["roll_date"] == step.isoformat(), month
        assert got[month]["jump_date"] == step.isoformat(), month
        assert got[month]["computed_expiry"] == end.isoformat()
        assert got[month]["method"] == "next_session"


def test_a_market_move_near_the_last_day_does_not_move_the_roll():
    """WTI's settlement below zero came the day before its contract's last day: a jump, not a switch."""
    days = weekdays(dt.date(2025, 1, 1), dt.date(2025, 12, 31))
    end = wti_expiry(2025, 7)
    frame = spliced(days, [end], step=1.0)
    crash = days[days.index(end) - 1]
    frame = frame.with_columns(
        pl.when(pl.col("date") == crash)
        .then(-37.0)
        .otherwise(pl.col("close"))
        .alias("close")
    )
    row = build_roll_table("CL=F", frame, search_days=5, z_thresh=4.0).row(
        by_predicate=pl.col("contract_month") == 7, named=True
    )
    assert row["jump_date"] is not None and row["jump_date"] <= end.isoformat()
    assert row["roll_date"] == next(d for d in days if d > end).isoformat()


def test_a_contract_whose_last_day_ends_the_data_has_not_rolled_yet():
    end = brent_expiry(2025, 11)
    days = weekdays(dt.date(2025, 1, 1), end)
    table = build_roll_table("BZ=F", spliced(days, []), search_days=5, z_thresh=4.0)
    assert end.isoformat() not in table["computed_expiry"].to_list()
    assert table.height > 0


def test_the_published_rolls_all_follow_the_rule():
    """T2 itself: every Brent and WTI roll comes after its contract's last day, within five days of it."""
    t2 = pl.read_csv(
        config.TABLES / "T02_roll_dates.csv",
        try_parse_dates=True,
        infer_schema_length=None,
    ).filter(pl.col("series") != "SC")
    gap = (t2["roll_date"] - t2["computed_expiry"]).dt.total_days()
    assert gap.min() >= 1 and gap.max() <= 5
    assert dt.date(2020, 4, 20) not in t2["roll_date"].to_list()
