"""The rule that turns simulated statistics into a p-value: one count of the draws for both of its parts."""

import numpy as np
import pytest

from core_lib import draws, mean_shift, threshold

LOST = (np.nan, np.inf, -np.inf)


def test_the_p_value_counts_the_draws_at_least_as_large_and_the_observed_one():
    assert draws.p_value(2.0, [1.0, 2.0, 3.0]) == pytest.approx(3 / 4)
    assert draws.p_value(9.0, [1.0, 2.0, 3.0]) == pytest.approx(1 / 4)
    assert draws.p_value(0.0, [1.0, 2.0, 3.0]) == 1.0


@pytest.mark.parametrize("lost", LOST)
def test_a_lost_draw_leaves_both_counts(lost):
    """An infinite draw used to be counted above and not below the line, an undefined one below and not above."""
    whole = [1.0, 2.0, 3.0, 4.0]
    assert draws.p_value(2.5, [*whole, lost, lost]) == draws.p_value(2.5, whole)


@pytest.mark.parametrize("lost", LOST)
@pytest.mark.parametrize(
    "read", [draws.p_value, threshold.p_value, mean_shift.calibrated_p]
)
def test_no_p_value_comes_from_draws_that_are_all_lost(read, lost):
    with pytest.raises(ValueError, match="0 of 5 draws"):
        read(1.0, np.full(5, lost))


@pytest.mark.parametrize("lost", LOST)
@pytest.mark.parametrize(
    "read", [draws.p_value, threshold.p_value, mean_shift.calibrated_p]
)
def test_an_observed_statistic_that_is_not_a_number_has_no_p_value(read, lost):
    """Compared with an undefined statistic no draw is larger, which used to give the smallest p-value there is."""
    with pytest.raises(ValueError, match="observed statistic"):
        read(lost, np.arange(5.0))


def test_no_draws_give_no_p_value():
    with pytest.raises(ValueError, match="0 of 0 draws"):
        draws.p_value(1.0, [])


def test_half_of_the_draws_is_enough_and_fewer_is_not():
    assert draws.usable([1.0, 2.0, np.nan, np.inf]).tolist() == [
        True,
        True,
        False,
        False,
    ]
    with pytest.raises(ValueError, match="1 of 3 draws"):
        draws.usable([1.0, np.nan, np.inf])


def test_every_p_value_lies_in_the_unit_interval_whatever_is_lost():
    rng = np.random.default_rng(1)
    for _ in range(300):
        sample = rng.standard_normal(20)
        sample[rng.integers(20, size=rng.integers(10))] = rng.choice(LOST)
        n = np.isfinite(sample).sum()
        assert 1 / (n + 1) <= draws.p_value(rng.standard_normal(), sample) <= 1


def test_the_simulated_critical_value_is_read_from_the_usable_draws():
    null = np.random.default_rng(2).standard_normal(100)
    want = mean_shift.critical_value(null)
    for lost in LOST:
        assert mean_shift.critical_value(np.append(null, lost)) == want
        with pytest.raises(ValueError, match="draws"):
            mean_shift.critical_value(np.full(10, lost))
