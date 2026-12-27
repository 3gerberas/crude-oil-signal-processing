"""Tests for the settlement-window model (src.signals.windows)."""

from __future__ import annotations

import numpy as np
import polars as pl
import pytest

from src.signals import windows


def test_the_sessions_and_the_news_have_the_stated_lengths():
    assert len(windows.NIGHT) == 11 and len(windows.DAY) == 8
    for share in windows.NIGHT_SHARES:
        observer = windows.shanghai(share)
        assert sum(observer.values()) == pytest.approx(1)
        assert sum(observer[s] for s in windows.NIGHT) == pytest.approx(share)
    for weight in windows.NEWS_WEIGHTS:
        variance = windows.news(weight)
        assert variance.sum() == pytest.approx(1)
        assert variance[42] / variance[20] == pytest.approx(weight)


def test_only_the_average_reaches_lag_two_and_neither_reaches_backward():
    table = windows.build()
    last = table.filter(shanghai=windows.LAST)
    average = table.filter(shanghai=windows.AVERAGE)
    assert np.allclose(last.filter(pl.col("lag").is_in([-1, 2, 3]))["r"], 0)
    assert average.filter(lag=2)["r"].min() > 0.03
    assert np.allclose(average.filter(pl.col("lag").is_in([-1, 3]))["r"], 0)


def test_the_last_price_splits_the_day_at_the_hours_between_the_two_readings():
    """15:00 to 02:30 is 23 of the 48 half hours, so with even news lag one gets 23/48."""
    even = windows.build().filter(shanghai=windows.LAST, news_weight=1)
    at = dict(even.select("lag", "r").iter_rows())
    assert at[0] == pytest.approx(25 / 48) and at[1] == pytest.approx(23 / 48)


def test_a_ratio_does_not_change_when_every_lag_is_scaled():
    table = windows.build()
    half = table.with_columns(pl.col("r") / 2)
    assert np.allclose(windows.ratios(table, 2), windows.ratios(half, 2))
