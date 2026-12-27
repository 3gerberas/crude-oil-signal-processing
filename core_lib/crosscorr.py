"""Lagged correlation of two sampled signals whose records have gaps.

Both signals sit on one grid of rows. A pair at lag `k` takes `x` on row `n` and `y` on row `n + k`, so at a
positive lag `y` is the later of the two. The mask is applied after the rows are paired: a missing row removes
the pairs that touch it and never shortens the distance between the others (Box, Jenkins, Reinsel and Ljung,
2015, *Time Series Analysis*, for the estimator on a complete record).

The coefficient is centered and scaled on the pairs of its own lag, so at lag zero its square is the share of
variance the least-squares fit of `y` on `x` removes on the same rows (`core_lib.hedging`).

`matched` keeps the three values `x[t - 1]`, `x[t]` and `y[t]` of one date together, so the correlations at lags
one and zero are compared on the same dates of `y`. The intervals resample whole triplets in circular blocks
(Politis and Romano, 1992, "A circular block-resampling procedure for stationary data").

`rank_correlation` is Spearman's coefficient, for comparison with studies that report it.

NumPy, and SciPy for the ranks: arrays in, arrays and floats out, no I/O and no `config`.
"""

from __future__ import annotations

import numpy as np
from scipy.stats import rankdata

#: Draws computed at once, which bounds the memory of `block_draws`.
BATCH = 100


def first_difference(u: np.ndarray) -> np.ndarray:
    """The output of the filter with weights 1 and -1, `u[n] - u[n - 1]`, one value shorter than the
    vector `u` and empty when `u` has fewer than two values."""
    u = np.asarray(u, float)
    if u.ndim != 1:
        raise ValueError("the filter takes a vector")
    return np.diff(u)


def _record(x, y, valid) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """The two signals and their mask as vectors on one grid of rows."""
    x, y, valid = np.asarray(x, float), np.asarray(y, float), np.asarray(valid, bool)
    if x.ndim != 1 or not x.shape == y.shape == valid.shape:
        raise ValueError("x, y and valid must be vectors on the same rows")
    return x, y, valid


def pairs(
    x: np.ndarray, y: np.ndarray, valid: np.ndarray, lag: int
) -> tuple[np.ndarray, np.ndarray]:
    """`x[n]` and `y[n + lag]` for every row `n` with both rows inside the record and valid."""
    x, y, valid = _record(x, y, valid)
    n = np.arange(max(0, -lag), len(x) - max(0, lag))
    n = n[valid[n] & valid[n + lag]]
    return x[n], y[n + lag]


def correlation(x: np.ndarray, y: np.ndarray) -> np.ndarray:
    """The Pearson correlation along the last axis. A constant or very short input is an error, not a zero.

    Whether an input varies is read from its values and not from its centered sum of squares: the
    mean of equal numbers can differ from them by a rounding error, which is not a variance."""
    if x.shape != y.shape:
        raise ValueError("a correlation needs two inputs of the same shape")
    if x.shape[-1] < 3:
        raise ValueError("a correlation needs at least three pairs")
    for values in (x, y):
        if not np.all(np.isfinite(values)):
            raise ValueError("a correlation needs finite values")
        if not np.all(np.ptp(values, axis=-1) > 0):
            raise ValueError("a correlation needs values that vary")
    a, b = x - x.mean(-1, keepdims=True), y - y.mean(-1, keepdims=True)
    return (a * b).sum(-1) / np.sqrt((a * a).sum(-1) * (b * b).sum(-1))


def profile(x: np.ndarray, y: np.ndarray, valid: np.ndarray, lags) -> list[dict]:
    """The number of pairs and the correlation at each lag."""
    rows = []
    for lag in lags:
        a, b = pairs(x, y, valid, lag)
        rows.append({"lag": int(lag), "n": len(a), "r": float(correlation(a, b))})
    return rows


def matched(x: np.ndarray, y: np.ndarray, valid: np.ndarray) -> np.ndarray:
    """The triplets `(x[t - 1], x[t], y[t])` of every row `t` that is valid and follows a valid row."""
    x, y, valid = _record(x, y, valid)
    t = 1 + np.flatnonzero(valid[1:] & valid[:-1])
    return np.column_stack([x[t - 1], x[t], y[t]])


def contrast(triplets: np.ndarray) -> np.ndarray:
    """The correlation at lag one less that at lag zero, over the second-to-last axis of `triplets`."""
    before, same, y = (triplets[..., i] for i in range(3))
    return correlation(before, y) - correlation(same, y)


def rank_correlation(pairs: np.ndarray) -> np.ndarray:
    """Spearman's correlation of the two columns of `pairs`, over its second-to-last axis. Ties share a rank."""
    ranks = rankdata(pairs, axis=-2)
    return correlation(ranks[..., 0], ranks[..., 1])


def block_draws(
    rows: np.ndarray,
    block: int,
    draws: int,
    rng: np.random.Generator,
    statistic=contrast,
) -> np.ndarray:
    """`draws` values of `statistic` on circular blocks of `block` consecutive rows, triplets for `contrast`."""
    n = len(rows)
    out = []
    for start in range(0, draws, BATCH):
        size = min(BATCH, draws - start)
        first = rng.integers(n, size=(size, -(-n // block), 1))
        drawn = ((first + np.arange(block)) % n).reshape(size, -1)[:, :n]
        out.append(statistic(rows[drawn]))
    return np.concatenate(out)


def deletion_range(
    x: np.ndarray, y: np.ndarray, valid: np.ndarray
) -> tuple[float, float]:
    """The smallest and largest contrast when one valid row at a time is marked invalid."""
    valid = np.asarray(valid, bool)
    values = []
    for row in np.flatnonzero(valid):
        kept = valid.copy()
        kept[row] = False
        values.append(float(contrast(matched(x, y, kept))))
    return min(values), max(values)
