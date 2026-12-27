"""Tests for the settlement-window model (core_lib.sampling), against values that can be worked out by hand."""

from __future__ import annotations

import numpy as np
import pytest

from core_lib import sampling

FLAT = np.full(8, 1 / 8)
CLOSE = {7: 1.0}


@pytest.mark.parametrize("late", [0, 2, 4, 6, 8])
def test_two_snapshots_a_fraction_apart_give_one_minus_f_and_f(late):
    """The later clock closes `late` eighths of a day after the other: 1 - f at lag 0, f at lag 1, 0 beyond."""
    at = [
        sampling.implied_correlation({7 + late: 1.0}, CLOSE, k, FLAT)
        for k in range(-1, 4)
    ]
    assert np.allclose(at, [0, 1 - late / 8, late / 8, 0, 0])


def test_an_average_correlates_with_its_own_past_as_working_showed():
    """The changes of daily averages of a random walk have a first autocorrelation near one quarter."""
    steps = 200
    mean = {step: 1.0 for step in range(steps)}
    got = sampling.implied_correlation(mean, mean, 1, np.full(steps, 1 / steps))
    assert np.isclose(got, 0.25, atol=0.001)


def test_an_average_reaches_lag_two_with_the_values_worked_out_by_hand():
    """Two steps a day with increments e. The late clock reads step 2, so its return on day t is e[2t+1] + e[2t+2].
    The average of steps -1, 0 and 1 changes by (e[2t+1] + 2e[2t] + 2e[2t-1] + e[2t-2]) / 3. The products of the
    weights at lags 0, 1 and 2 are 1/3, 4/3 and 1/3, and the lengths are the roots of 2 and 10/9."""
    half = np.full(2, 0.5)
    average = {-1: 1.0, 0: 1.0, 1: 1.0}
    at = [
        sampling.implied_correlation({2: 1.0}, average, k, half) for k in range(-1, 4)
    ]
    assert np.allclose(at, np.array([0, 1, 4, 1, 0]) / np.sqrt(20))


def test_simulated_returns_have_the_implied_correlations():
    rng = np.random.default_rng(5)
    late, average = {12: 1.0}, {step: 1.0 for step in range(-3, 8)}
    _, price = sampling.simulate(20000, 10, 0.0, 0.0, FLAT, rng)
    x = np.diff(sampling.read(price, late, 20000, 8))
    y = np.diff(sampling.read(price, average, 20000, 8))
    for lag in (0, 1, 2):
        got = np.corrcoef(x[: len(x) - lag], y[lag:])[0, 1]
        want = sampling.implied_correlation(late, average, lag, FLAT)
        assert abs(got - want) < 0.03


@pytest.mark.parametrize("share", [0.0, 0.5, 1.0])
def test_one_clock_recovers_the_true_gain(share):
    rng = np.random.default_rng(6)
    found = []
    for _ in range(40):
        a, b = sampling.simulate(1500, 6, 1.0, share, FLAT, rng)
        found.append(
            sampling.gain(*(sampling.read(p, CLOSE, 1500, 8) for p in (a, b)), lags=2)
        )
    assert abs(np.mean(found) - sampling.true_gain(6, share)) < 0.01


def test_a_later_clock_creates_a_gain_where_there_is_none():
    rng = np.random.default_rng(7)
    found = []
    for _ in range(40):
        a, b = sampling.simulate(1500, 6, 1.0, 0.0, FLAT, rng)
        x, y = sampling.read(a, {11: 1.0}, 1500, 8), sampling.read(b, CLOSE, 1500, 8)
        found.append(sampling.gain(x, y, 2))
    assert np.mean(found) > 0.02
