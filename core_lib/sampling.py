"""One price observed by two clocks: what the settlement windows alone do to a daily correlation.

A day is a grid of equal steps, and news arrives in independent increments, one per step, whose variances over a
day are `variance`. An observer reports a weighted mean of the price over some steps. Its daily return is then a
weighted sum of the increments, a finite impulse response filter sampled once a day, and the correlation of two
observers at any lag is the overlap of their weights (the averaging case of Working, 1960, "Note on the
correlation of first differences of averages in a random chain", Econometrica 28(4), 916-918).

A step is counted from the start of the observer's own day; a negative step lies on the day before and a step
beyond the last lies on the day after, so a session that starts the evening before is written as it is.

`simulate` draws two prices with a gap between them that closes at a known rate, read by any two observers, and
`gain` estimates how strongly the second responds to the gap. With one shared clock the estimate is the truth;
with two it is not.

Pure NumPy and SciPy: no I/O and no `config`.
"""

from __future__ import annotations

from collections.abc import Mapping

import numpy as np
from scipy.signal import lfilter

#: Step within or beside the day to its weight in the reported price.
Observer = Mapping[int, float]


def _level(observer: Observer, day: int, steps: int, days: int) -> np.ndarray:
    """The weight of each increment in the price reported on `day`."""
    weights = np.zeros(steps * days)
    for step, weight in observer.items():
        weights[: day * steps + step + 1] += weight
    return weights / sum(observer.values())


def implied_correlation(
    x: Observer, y: Observer, lag: int, variance: np.ndarray
) -> float:
    """The correlation of `x`'s return on a day with `y`'s return `lag` days later, for one shared price."""
    steps, reach = len(variance), abs(lag) + 3
    days = 2 * reach + 2
    spread = np.tile(variance, days)

    def change(observer: Observer, day: int) -> np.ndarray:
        return _level(observer, day, steps, days) - _level(
            observer, day - 1, steps, days
        )

    a, b = change(x, reach), change(y, reach + lag)
    return float(
        (a * b * spread).sum()
        / np.sqrt((a * a * spread).sum() * (b * b * spread).sum())
    )


def read(price: np.ndarray, observer: Observer, days: int, steps: int) -> np.ndarray:
    """What `observer` reports on each of `days` days, the first of them the second day of `price`."""
    start = steps * np.arange(1, days + 1)
    total = sum(weight * price[start + step] for step, weight in observer.items())
    return total / sum(observer.values())


def simulate(
    days: int,
    half_life: float,
    gap_sd: float,
    share: float,
    variance: np.ndarray,
    rng: np.random.Generator,
) -> tuple[np.ndarray, np.ndarray]:
    """Two latent prices on the fine grid, `days + 3` days long, that share one source of news.

    The gap `first - second` halves in `half_life` days and takes shocks of standard deviation `gap_sd` a day,
    against one a day for the shared news. The second price makes the part `share` of each correction, so its true
    gain is `true_gain(half_life, share)`; the shocks to the gap fall on the first price.
    """
    steps = len(variance)
    size = steps * (days + 3)
    news = rng.standard_normal(size) * np.sqrt(np.tile(variance, days + 3))
    decay = 0.5 ** (1 / (half_life * steps))
    gap = lfilter(
        [1.0], [1.0, -decay], rng.standard_normal(size) * gap_sd / np.sqrt(steps)
    )
    correction = share * (1 - decay) * np.concatenate([[0.0], gap[:-1]])
    second = np.cumsum(news + correction)
    return second + gap, second


def true_gain(half_life: float, share: float) -> float:
    """The daily response of the second price to a unit gap when both are read at the same time."""
    return share * (1 - 0.5 ** (1 / half_life))


def gain(x: np.ndarray, y: np.ndarray, lags: int) -> float:
    """The coefficient of `y`'s change on the last gap `x - y`, beside a constant and `lags` lagged changes."""
    dx, dy, gap = np.diff(x), np.diff(y), (x - y)[:-1]
    n = len(dy)
    columns = [np.ones(n - lags), gap[lags:]]
    for j in range(1, lags + 1):
        columns += [dx[lags - j : n - j], dy[lags - j : n - j]]
    return float(np.linalg.lstsq(np.column_stack(columns), dy[lags:], rcond=None)[0][1])
