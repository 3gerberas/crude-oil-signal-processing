"""Checks for the signal processing supplement. No raw market data needed."""

import numpy as np
import polars as pl
import pytest
from reports.et4900.extract import HERE, LAGS, coefficient, contrast, pair, trial


def test_control():
    t = trial()
    assert t.sort("r")["lag"][-1] == 2
    assert np.isclose(t["r"].max(), 1)


@pytest.mark.parametrize("lag", LAGS)
def test_original_indices_and_reversal(lag):
    x = np.arange(30.0) ** 2
    y = np.sin(x)
    ok = x % 7 != 1
    a, b = pair(x, y, ok, lag)
    j = [i for i in range(len(x)) if 0 <= i + lag < len(x) and ok[i] and ok[i + lag]]
    np.testing.assert_array_equal(a, x[j])
    np.testing.assert_array_equal(b, y[np.array(j) + lag])
    r = coefficient(a, b)
    assert np.isclose(r, np.corrcoef(a, b)[0, 1])
    assert np.isclose(r, coefficient(*pair(y, x, ok, -lag)))
    assert np.isclose(r, coefficient(10 * a + 2, b - 3))


def test_common_dates_include_last_not_first():
    x = np.arange(40.0) ** 2
    y = np.cos(x)
    ok = np.ones(len(x), bool)
    ok[3] = False
    j = [1, 2, *range(5, 40)]
    result = contrast(x, y, ok, 42)
    assert result["n"] == len(j)
    assert np.isclose(result["zero"], np.corrcoef(x[j], y[j])[0, 1])
    assert np.isclose(result["one"], coefficient(*pair(x, y, ok, 1)))


def test_degenerate():
    with pytest.raises(ValueError):
        coefficient(np.ones(8), np.arange(8))
    with pytest.raises(ValueError):
        coefficient(np.ones(2), np.ones(2))


def test_exported_pairs_match_profile():
    t = pl.read_csv(HERE / "tables/T37_lags.csv")
    m = pl.read_csv(HERE / "tables/T38_paired.csv")
    assert t.height == len(LAGS) * 8 and m.height == 8
    for row in m.iter_rows(named=True):
        group = t.filter(**{k: row[k] for k in ("channel", "period", "mode")})
        assert group["lag"].to_list() == list(LAGS)
        r = group.filter(lag=1).row(0, named=True)
        assert r["n"] == row["n"] and np.isclose(r["r"], row["one"])


def test_known_overlap_limits():
    from reports.et4900.validation import synthetic

    for f in (0, 1):
        x, y = synthetic(100, f, np.random.default_rng(55), 4)
        np.testing.assert_allclose(x[:, : 100 - f], y[:, f:])


def test_deletion_matches_explicit_recalculation():
    from reports.et4900.validation import deletion

    rng = np.random.default_rng(88)
    a, b = rng.normal(size=(2, 110))
    valid = rng.random(len(a)) > 0.2
    observed = deletion(a, b, valid, coefficient)

    def diff(ok):
        i = 1 + np.flatnonzero(ok[1:] & ok[:-1])
        return np.corrcoef(a[i - 1], b[i])[0, 1] - np.corrcoef(a[i], b[i])[0, 1]

    values = [diff(valid & (np.arange(len(a)) != j)) for j in range(len(a)) if valid[j]]
    np.testing.assert_allclose(
        [observed["low"], observed["high"], observed["shift"]],
        [min(values), max(values), max(abs(v - diff(valid)) for v in values)],
    )


def test_review_edition_is_private():
    from release.sync_public import kind

    for filename in (
        "main.typ",
        "thesis-et4900.pdf",
        "thesis-et4900-duplex.pdf",
        "tables/T37_lags.csv",
    ):
        assert kind("reports/et4900/" + filename) == "private"


def test_worked_example():
    g = np.log(102 / 100)
    a = np.array([g, 0, 0, 0, 0])
    b = np.array([0, g, 0, 0, 0])
    valid = np.ones(5, dtype=bool)
    assert np.isclose(coefficient(*pair(a, b, valid, 0)), -0.25)
    assert np.isclose(coefficient(*pair(a, b, valid, 1)), 1)
    valid[1] = False
    with pytest.raises(ValueError):
        coefficient(*pair(a, b, valid, 0))
