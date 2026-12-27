"""What a set of simulated statistics supports: which draws count, and the p-value read from them.

A draw can fail to give a statistic, because its regression is singular or its variance is zero. Such a draw is
evidence neither for nor against the null, so it leaves the count of exceedances and the number of draws together. In
a comparison an undefined value is false and an infinite one is true, so a rule that drops it from one of the two
counts only gives a p-value that is too small or above one.

Pure NumPy: arrays in, arrays and floats out, no I/O and no `config`.
"""

from __future__ import annotations

import numpy as np

#: The smallest share of the draws that must give a statistic. With fewer, the rest are a selected part of the
#: distribution and no longer its simulation.
MIN_SHARE = 0.5


def usable(draws: np.ndarray) -> np.ndarray:
    """The mask of the finite draws. Fewer than `MIN_SHARE` of them, or none, is an error."""
    mask = np.isfinite(np.asarray(draws, dtype=float))
    if not mask.any() or mask.mean() < MIN_SHARE:
        raise ValueError(f"only {mask.sum()} of {mask.size} draws give a statistic")
    return mask


def p_value(observed: float, draws: np.ndarray) -> float:
    """The share of the usable draws at least as large as `observed`, counting the observed one among them.

    `(1 + #{T* >= T}) / (n + 1)` over the `n` finite draws (Davison and Hinkley 1997, section 4.4), so it lies in
    `[1 / (n + 1), 1]`. An `observed` that is not a number has no p-value and is an error.
    """
    if not np.isfinite(observed):
        raise ValueError(f"the observed statistic {observed} has no p-value")
    draws = np.asarray(draws, dtype=float)
    kept = draws[usable(draws)]
    return float((1 + np.sum(kept >= observed)) / (1 + len(kept)))
