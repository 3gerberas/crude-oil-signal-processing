"""Tests for the gain two settlement clocks create (src.signals.false_gain)."""

from __future__ import annotations

import polars as pl
import pytest

from src.signals import false_gain


@pytest.fixture(scope="module")
def table() -> pl.DataFrame:
    """One setting without a true gain and one with, on short records."""
    settings = [(4, 1.0, 0.0, 3), (4, 1.0, 0.5, 3)]
    return pl.DataFrame(
        [false_gain.cell((i, s, 600, 40, 0.5)) for i, s in enumerate(settings)]
    )


def test_one_clock_returns_the_true_gain(table):
    assert (table["gain_same_clock"] - table["true_gain"]).abs().max() < 0.015


def test_two_clocks_add_a_gain_that_is_not_there(table):
    assert table["true_gain"][0] == 0
    assert all(table[f"gain_{k}"][0] > 0.03 for k in false_gain.ORDERS)
    assert table["gain_0"][0] > table["gain_2"][0]


def test_a_setting_counts_only_near_the_observed_correlation(table):
    at = table["corr_lag1"][0]
    assert false_gain.counted(table, at)["counts"][0]
    far = false_gain.counted(table, at + 2 * false_gain.TOLERANCE + 0.05)
    assert not far["counts"].any()
