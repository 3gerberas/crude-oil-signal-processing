"""Tests for the checks added on December 27, 2026 (src.signals.signal_checks)."""

from __future__ import annotations

import datetime as dt

import numpy as np
import polars as pl
import pytest

import config
from core_lib import crosscorr
from src.risk.returns import PRE
from src.signals import false_gain, signal_checks
from src.signals.lag_profile import BASE, signals
from tests.simulated import hedged_panel, roll_table, weekdays

DATES = weekdays(config.START, config.CUTOFF)
THIN = DATES[100]
BREAK = dt.date.fromisoformat(config.BREAK)


@pytest.fixture(scope="module")
def panel() -> pl.DataFrame:
    return hedged_panel(DATES).with_columns(
        pl.lit(False).alias("brent_filled"),
        pl.lit(False).alias("wti_filled"),
        (pl.col("sc_usd") * 7).alias("sc_cny"),
    )


def test_a_thin_session_removes_the_two_returns_that_touch_it(panel):
    rows = signals(panel, roll_table(sc=[DATES[40]]), "Brent")
    volumes = dict.fromkeys(DATES, 500.0) | {THIN: 99.0}
    kept = signal_checks.enough_volume(rows, volumes, 100)
    assert rows.filter(~kept)["date"].to_list() == [THIN, DATES[101]]
    assert signal_checks.enough_volume(rows, volumes, 99).all()


def test_a_fixed_rate_leaves_the_yuan_contrast_at_the_dollar_one(panel):
    """With one constant exchange rate the returns in both currencies are the same, and with ample
    volume every check rests on the same rows."""
    t2 = roll_table(sc=[DATES[40]])
    table = signal_checks.checked(panel, t2, dict.fromkeys(DATES, 500.0))
    assert table.height == 2 * len(signal_checks.CHECKS)
    for channel in ("Brent", "WTI"):
        part = table.filter(channel=channel)
        assert part["n_pre"].n_unique() == part["n_post"].n_unique() == 1
        assert part["change"].to_list() == pytest.approx([part["change"][0]] * 3)
    assert (
        table["change"] - (table["delta_post"] - table["delta_pre"])
    ).abs().max() < 1e-12


def test_the_noisy_clocks_have_the_correlations_asked_for():
    x, y = signal_checks.noisy_clocks(0.16, 0.6, 200_000, np.random.default_rng(1))
    found = crosscorr.profile(x, y, np.ones(len(x), bool), (-1, 0, 1, 2))
    assert [r["r"] for r in found] == pytest.approx([0, 0.16, 0.6, 0], abs=0.01)


def test_the_interval_of_a_change_that_is_zero_holds_zero_about_as_often_as_it_says():
    masks = [np.ones(400, bool), np.ones(200, bool)]
    masks[1][::25] = False
    table = signal_checks.change_coverage(0.2, 0.6, masks, 200, 200, workers=1)
    assert table["interval"].to_list()[-1] == "Change" and table["true"][-1] == 0
    assert ((table["covers"] > 0.78) & (table["covers"] < 0.97)).all()


def test_the_target_from_price_changes_uses_the_rows_of_the_log_returns(panel):
    rows = signals(panel, roll_table(sc=[DATES[40]]), "Brent")
    got = signal_checks.price_change_correlation(panel, rows)
    before = rows.filter(pl.col("date") <= dt.date.fromisoformat(config.PREWAR_END))
    x, y = (
        panel[c].diff()[1 : before.height + 1].to_numpy() for c in ("brent", "sc_usd")
    )
    valid = before[BASE].to_numpy()
    keep = valid[:-1] & valid[1:]
    assert got == pytest.approx(np.corrcoef(x[:-1][keep], y[1:][keep])[0, 1])


def test_the_first_gain_check_is_the_planned_rule(monkeypatch):
    table = pl.DataFrame(
        {
            "share": [0.0, 0.0, 0.0, 0.5],
            "corr_lag1": [0.60, 0.64, 0.68, 0.60],
            "gain_2": [0.02, 0.05, 0.09, 0.50],
        }
    )
    monkeypatch.setattr(false_gain, "build", lambda days, night_share: table)
    got = signal_checks.gain_checks(table, 0.60, 0.64, 100)
    rows = {
        r["check"]: (r["counted"], r["gain_low"], r["gain_high"])
        for r in got.to_dicts()
    }
    assert rows["As planned"] == (2, 0.02, 0.05) == rows["Night share 30%"]
    assert rows["Target from price changes"] == (3, 0.02, 0.09)
    assert rows["Tolerance 0.025"] == (1, 0.02, 0.02)


def test_the_published_comparison_finds_a_planted_delay_and_stops_at_the_papers_date(
    monkeypatch,
):
    """Shanghai repeats the Atlantic return one session later up to the last day of the paper and is
    unrelated to it afterwards, so any later row would lower the correlation."""
    monkeypatch.setattr(config, "N_BOOT", 50)
    frame = hedged_panel(DATES)
    rng = np.random.default_rng(2)
    early = (pl.col("date") <= dt.date.fromisoformat(config.PALAO_END)).alias("early")
    frame = frame.with_columns(
        pl.lit(False).alias("brent_filled"), pl.lit(False).alias("wti_filled"), early
    )
    copied = frame["brent"].log().diff().shift(1).fill_null(0).to_numpy()
    other = rng.normal(0, 0.02, frame.height)
    path = np.where(frame["early"].to_numpy(), copied, other)
    frame = frame.with_columns(pl.Series("sc_usd", 60 * np.exp(np.cumsum(path))))
    table = signal_checks.published(frame, roll_table(sc=[DATES[40]]))
    assert table["lag"].to_list() == [0, 1, 0, 1]
    one = table.filter(channel="Brent", lag=1).row(0, named=True)
    assert one["here"] == pytest.approx(1) and one["published"] == 0.576
    assert one["n"] < frame["early"].sum()


def test_the_own_correlation_finds_a_planted_dependence_and_leaves_out_the_masked_rows(
    monkeypatch,
):
    """Each Shanghai return is the mean of two neighboring news items, so its correlation with the return
    before is one half, and Brent and WTI are independent over time. A wild return on a roll day would
    destroy the figure if its row were used."""
    monkeypatch.setattr(config, "N_BOOT", 50)
    roll = DATES[40]
    news = np.random.default_rng(4).normal(0, 0.02, len(DATES) + 1)
    path = (news[1:] + news[:-1]) / 2
    path[40] = 3.0
    frame = hedged_panel(DATES).with_columns(
        pl.lit(False).alias("brent_filled"),
        pl.lit(False).alias("wti_filled"),
        pl.Series("sc_usd", 60 * np.exp(np.cumsum(path))),
    )
    table = signal_checks.own_correlations(frame, roll_table(sc=[roll]))
    assert (
        table["series"].to_list()
        == ["Shanghai", "Shanghai", "Brent", "Brent"] + ["WTI"] * 2
    )
    before = table.filter(period=PRE)
    found = dict(before.select("series", "r").iter_rows())
    assert found["Shanghai"] == pytest.approx(0.5, abs=0.05)
    assert abs(found["Brent"]) < 0.08 and abs(found["WTI"]) < 0.08
    rows = dict(before.select("series", "n").iter_rows())
    assert rows["Shanghai"] == (np.array(DATES) < BREAK).sum() - 1 - 3


def test_the_model_gives_an_average_a_correlation_with_its_own_past_and_a_reading_none():
    low, high, last = signal_checks.own_correlation_of_the_model()
    assert 0 < low < high < 0.5
    assert last == pytest.approx(0)
