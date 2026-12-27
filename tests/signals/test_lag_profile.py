"""Tests for the lag profile of the market returns (src.signals.lag_profile), on a synthetic panel."""

from __future__ import annotations

import datetime as dt
from itertools import pairwise

import numpy as np
import polars as pl
import pytest

import config
from core_lib import crosscorr
from src.risk.returns import POST, PRE
from src.signals import lag_profile
from src.signals.lag_profile import BASE, FRESH
from tests.simulated import hedged_panel, roll_table, weekdays

DATES = weekdays(config.START, config.CUTOFF)
CARRIED = DATES[90]


@pytest.fixture(scope="module")
def panel() -> pl.DataFrame:
    """Shanghai repeats Brent's return one session later, and one Brent price is carried."""
    frame = hedged_panel(DATES).with_columns(
        (
            60 * (pl.col("brent").log().diff().shift(1).fill_null(0).cum_sum()).exp()
        ).alias("sc_usd")
    )
    return frame.with_columns(
        (pl.col("date") == CARRIED).alias("brent_filled"),
        pl.lit(False).alias("wti_filled"),
    )


@pytest.fixture(scope="module")
def rows(panel) -> pl.DataFrame:
    return lag_profile.signals(panel, roll_table(sc=[DATES[40]]), "Brent")


def test_a_roll_leaves_both_masks_and_a_carried_price_leaves_the_strict_one_twice(rows):
    out = {m: set(rows.filter(~pl.col(m))["date"].to_list()) for m in (BASE, FRESH)}
    assert out[BASE] == {DATES[40]}
    assert out[FRESH] == {DATES[40], CARRIED, DATES[91]}


def test_the_planted_delay_is_found_in_both_periods(rows):
    for period in (PRE, POST):
        data = lag_profile.arrays(rows.filter(pl.col("window") == period), BASE)
        found = {r["lag"]: r["r"] for r in crosscorr.profile(*data, lag_profile.LAGS)}
        assert found[1] == pytest.approx(1) and max(found, key=found.get) == 1


def test_no_pair_crosses_the_closure(rows):
    """The first return after the closure starts on or after it, so no value from before enters a pair."""
    after = rows.filter(pl.col("window") == POST)
    before = rows.filter(pl.col("window") == PRE)
    assert after["previous"].min() >= dt.date.fromisoformat(config.BREAK)
    assert before["date"].max() <= dt.date.fromisoformat(config.PREWAR_END)


def test_the_stretches_are_as_long_as_the_period_after_and_do_not_overlap(rows):
    table = lag_profile.stretches({"Brent": rows})
    sessions = rows.filter(pl.col("window") == POST).height + 1
    index = {day: i for i, day in enumerate(DATES)}
    spans = [(index[r["start"]], index[r["end"]]) for r in table.iter_rows(named=True)]
    assert all(end - start + 1 == sessions for start, end in spans)
    assert all(later[0] == earlier[1] + 1 for later, earlier in pairwise(spans))
    assert table["end"][0] == rows.filter(pl.col("window") == PRE)["date"].max()


def test_the_change_is_the_difference_of_the_two_contrasts(rows, monkeypatch):
    monkeypatch.setattr(config, "N_BOOT", 200)
    monkeypatch.setattr(lag_profile, "HEDGES", {"Brent": ("brent", "BZ=F")})
    cells = {}
    noise = np.random.default_rng(1).normal(0, 0.02, rows.height)
    noisy = rows.with_columns(pl.col("exposure") + pl.Series(noise))
    for period in (PRE, POST):
        for mask in (BASE, FRESH):
            part = noisy.filter(pl.col("window") == period)
            cells["Brent", period, mask] = lag_profile.arrays(part, mask)
    t38, t39 = lag_profile.contrasts(cells)
    for row in t39.iter_rows(named=True):
        part = t38.filter(mask=row["mask"], block=row["block"])
        levels = dict(part.select("period", "delta").iter_rows())
        assert row["change"] == pytest.approx(levels[POST] - levels[PRE])
        assert row["low"] < row["change"] < row["high"]


def test_the_roll_example_loses_the_roll_row_and_the_matched_date_after_it(panel):
    after = [d for d in DATES if d >= dt.date.fromisoformat(config.BREAK)]
    roll = after[10]
    jump = pl.when(pl.col("date") >= roll).then(0.5).otherwise(1.0)
    frame = panel.with_columns(pl.col("brent") * jump)
    rows = lag_profile.signals(frame, roll_table(sc=[roll]), "Brent")
    table = lag_profile.roll_example(frame, rows)
    assert table["date"].to_list() == after[8:13]
    assert table["valid"].to_list() == [True, True, False, True, True]
    assert table["matched"].to_list() == [True, True, False, False, True]
    assert table["hedge"][2] == pytest.approx(np.log(0.5), abs=0.2)
