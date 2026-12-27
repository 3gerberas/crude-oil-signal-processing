"""Tests for the lagged correlation (core_lib.crosscorr), on records with a known answer."""

from __future__ import annotations

import numpy as np
import pytest
from scipy.stats import spearmanr

from core_lib import crosscorr, hedging


@pytest.fixture
def record():
    """A signal, a copy two rows later with noise, and a mask with gaps."""
    rng = np.random.default_rng(3)
    x = rng.standard_normal(400)
    y = np.concatenate([[0.0, 0.0], x[:-2]]) + 0.3 * rng.standard_normal(400)
    return x, y, rng.random(400) > 0.1


def test_the_filter_answers_a_constant_an_impulse_a_step_and_an_alternation():
    difference = crosscorr.first_difference
    assert np.allclose(difference(np.full(6, 4.0)), 0)
    assert difference(np.array([0, 0, 1, 0, 0])).tolist() == [0, 1, -1, 0]
    assert difference(np.array([0, 0, 1, 1, 1])).tolist() == [0, 1, 0, 0]
    assert np.abs(difference(np.array([1, -1, 1, -1]))).tolist() == [2, 2, 2]


def test_fewer_than_two_prices_have_no_difference():
    """One price gave [4, -4], the convolution of a filter longer than its input."""
    assert crosscorr.first_difference(np.array([4.0])).tolist() == []
    assert crosscorr.first_difference(np.array([])).tolist() == []
    with pytest.raises(ValueError, match="vector"):
        crosscorr.first_difference(np.ones((3, 2)))


@pytest.mark.parametrize("lag", range(-5, 6))
def test_every_lag_pairs_the_rows_an_explicit_list_gives(record, lag):
    x, y, valid = record
    rows = [n for n in range(400) if 0 <= n + lag < 400 and valid[n] and valid[n + lag]]
    a, b = crosscorr.pairs(x, y, valid, lag)
    assert a.tolist() == [x[n] for n in rows]
    assert b.tolist() == [y[n + lag] for n in rows]
    assert np.isclose(crosscorr.correlation(a, b), np.corrcoef(a, b)[0, 1])


def test_the_profile_finds_a_planted_delay_and_its_reverse(record):
    x, y, valid = record
    lags = range(-5, 6)
    peak = max(crosscorr.profile(x, y, valid, lags), key=lambda row: row["r"])
    back = max(crosscorr.profile(y, x, valid, lags), key=lambda row: row["r"])
    assert (peak["lag"], back["lag"]) == (2, -2)


def test_the_square_at_lag_zero_is_the_hedge_effectiveness(record):
    x, y, valid = record
    a, b = crosscorr.pairs(x, y, valid, 0)
    fit = hedging.hedge_regression(b, a)
    assert np.isclose(crosscorr.correlation(a, b) ** 2, fit["effectiveness"])


def test_the_worked_example_and_what_a_missing_row_does_to_it():
    x, y = np.array([1.0, 0, 0, 0, 0]), np.array([0, 1.0, 0, 0, 0])
    valid = np.ones(5, bool)
    at = {row["lag"]: row["r"] for row in crosscorr.profile(x, y, valid, (0, 1))}
    assert np.isclose(at[0], -0.25) and np.isclose(at[1], 1)
    valid[1] = False
    with pytest.raises(ValueError, match="vary"):
        crosscorr.correlation(*crosscorr.pairs(x, y, valid, 0))


def test_matched_keeps_the_last_date_and_agrees_with_the_profile_at_lag_one(record):
    x, y, valid = record
    valid[-2:] = True
    triplets = crosscorr.matched(x, y, valid)
    assert triplets[-1].tolist() == [x[-2], x[-1], y[-1]]
    one = crosscorr.correlation(*crosscorr.pairs(x, y, valid, 1))
    assert np.isclose(crosscorr.correlation(triplets[:, 0], triplets[:, 2]), one)


def test_block_draws_center_on_the_estimate_and_repeat_with_the_seed(record):
    triplets = crosscorr.matched(*record)
    draws = crosscorr.block_draws(triplets, 10, 500, np.random.default_rng(1))
    again = crosscorr.block_draws(triplets, 10, 500, np.random.default_rng(1))
    assert draws.shape == (500,) and np.array_equal(draws, again)
    assert abs(draws.mean() - crosscorr.contrast(triplets)) < 0.03


def test_one_block_as_long_as_the_record_returns_the_estimate(record):
    triplets = crosscorr.matched(*record)
    draws = crosscorr.block_draws(triplets, len(triplets), 5, np.random.default_rng(1))
    assert np.allclose(draws, crosscorr.contrast(triplets))


def test_deletion_range_contains_the_estimate_and_widens_with_an_outlier(record):
    x, y, valid = record
    low, high = crosscorr.deletion_range(x, y, valid)
    assert low < crosscorr.contrast(crosscorr.matched(x, y, valid)) < high
    x = x.copy()
    x[50], valid[49:52] = 40.0, True
    wide = crosscorr.deletion_range(x, y, valid)
    assert wide[1] - wide[0] > high - low


@pytest.mark.parametrize("value", [0.1, 1.0, 1e9 + 0.1])
def test_a_constant_input_is_refused_whatever_its_rounding(value):
    """The mean of three times 0.1 is not 0.1 in floating point, so a constant used to correlate."""
    flat, moving = np.full(3, value), np.array([1.0, 2.0, 4.0])
    for a, b in ((flat, flat), (flat, moving), (moving, flat)):
        with pytest.raises(ValueError, match="vary"):
            crosscorr.correlation(a, b)
    with pytest.raises(ValueError, match="vary"):
        crosscorr.correlation(np.stack([moving, flat]), np.stack([moving, moving]))


def test_a_missing_value_or_an_unequal_count_is_refused():
    with pytest.raises(ValueError, match="finite"):
        crosscorr.correlation(np.array([1.0, np.nan, 3.0]), np.array([1.0, 2.0, 4.0]))
    with pytest.raises(ValueError, match="same shape"):
        crosscorr.correlation(np.arange(4.0), np.arange(3.0))


def test_matched_refuses_records_of_unequal_length():
    """Three rows against two used to give one triplet without a word."""
    with pytest.raises(ValueError, match="same rows"):
        crosscorr.matched(np.array([1.0, 2, 3]), np.array([1.0, 2]), np.ones(2, bool))


def test_a_short_or_mismatched_input_is_refused():
    with pytest.raises(ValueError, match="three pairs"):
        crosscorr.correlation(np.ones(2), np.ones(2))
    with pytest.raises(ValueError, match="same rows"):
        crosscorr.pairs(np.ones(4), np.ones(5), np.ones(4, bool), 0)


def test_the_rank_correlation_is_spearmans_with_ties_and_over_many_draws():
    rng = np.random.default_rng(3)
    pairs = rng.integers(0, 8, (5, 60, 2)).astype(float)
    pairs[..., 1] += pairs[..., 0]
    expected = [spearmanr(p[:, 0], p[:, 1]).statistic for p in pairs]
    assert crosscorr.rank_correlation(pairs) == pytest.approx(expected)
    assert crosscorr.rank_correlation(pairs[0]) == pytest.approx(expected[0])


def test_block_draws_take_another_statistic():
    pairs = np.random.default_rng(4).standard_normal((300, 2))
    pairs[:, 1] += pairs[:, 0]
    draws = crosscorr.block_draws(
        pairs, 10, 400, np.random.default_rng(1), crosscorr.rank_correlation
    )
    low, high = np.quantile(draws, (0.05, 0.95))
    assert len(draws) == 400 and low < crosscorr.rank_correlation(pairs) < high
