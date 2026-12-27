"""Tests for the controls on simulated signals (src.signals.controls)."""

from __future__ import annotations

import polars as pl
import pytest

from src.signals import controls
from src.signals.lag_profile import PERIODS

SIZES = dict(zip(PERIODS, (300, 120), strict=True))


def test_a_clean_copy_is_always_found_and_noise_alone_only_by_chance():
    table = controls.recovery(SIZES, reps=150)
    clean = table.filter(noise=0.0)
    assert clean["found_share"].to_list() == [1, 1]
    assert clean["mean"].to_list() == pytest.approx([1, 1])
    alone = table.filter(pl.col("noise").is_null())
    assert alone["found_share"].max() < 0.25
    assert abs(alone["mean"]).max() < 0.03


def test_the_mean_correlation_follows_the_noise():
    table = controls.recovery(SIZES, reps=150)
    assert (table["mean"] - table["expected"]).abs().max() < 0.03


def test_two_clocks_give_the_expected_contrast():
    table = controls.clocks(SIZES, reps=200)
    assert (table["mean"] - table["expected"]).abs().max() < 0.04
    assert (table["low"] <= table["mean"]).all() and (
        table["mean"] <= table["high"]
    ).all()


def test_the_interval_holds_the_true_value_about_as_often_as_it_says():
    table = controls.coverage({"short": 200}, reps=150, draws=200, workers=1)
    assert table["block"].to_list() == list(controls.BLOCKS)
    assert ((table["covers"] > 0.75) & (table["covers"] < 0.97)).all()


@pytest.mark.parametrize("reps", [1, 9, 11, 40])
def test_the_coverage_runs_and_divides_by_the_records_asked_for(monkeypatch, reps):
    """Ten jobs used to run `reps // 10` records each: 11 ran 10, and nine ran none."""
    ran = []

    def always(job):
        ran.append(job[3])
        return job[3]

    monkeypatch.setattr(controls, "covered", always)
    table = controls.coverage({"short": 50}, reps=reps, draws=5, workers=1)
    assert sum(ran) == reps * len(controls.BLOCKS)
    assert table["covers"].to_list() == [1.0] * len(controls.BLOCKS)
    assert table["reps"].to_list() == [reps] * len(controls.BLOCKS)
