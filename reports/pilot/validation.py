"""Controlled tests of asynchronous sampling and finite-record influence."""

import numpy as np
import polars as pl

import config

REPS = 1000
OFFSETS = (0.0, 0.25, 0.5, 0.75, 1.0)


def synthetic(n, fraction, rng, reps):
    """Two observers of the same increments close their windows at different times."""
    a = rng.standard_normal((reps, n)) * np.sqrt(1 - fraction)
    b = rng.standard_normal((reps, n + 1)) * np.sqrt(fraction)
    return a + b[:, 1:], a + b[:, :-1]


def simulate(sizes, coefficient):
    """Use the actual Brent triplet counts as record lengths, with no market values."""
    result = []
    for i, (period, size) in enumerate(sizes):
        for j, offset in enumerate(OFFSETS):
            rng = np.random.default_rng([config.SEED, 40, i, j])
            x, y = synthetic(size + 1, offset, rng, REPS)
            if offset == 0:
                np.testing.assert_array_equal(x, y)
            elif offset == 1:
                np.testing.assert_array_equal(x[:, :-1], y[:, 1:])
            r0 = coefficient(x[:, 1:], y[:, 1:])
            r1 = coefficient(x[:, :-1], y[:, 1:])
            delta = r1 - r0
            lo, hi = np.quantile(delta, [0.05, 0.95])
            result.append(
                {
                    "period": period,
                    "n": size,
                    "offset": offset,
                    "zero": r0.mean(),
                    "one": r1.mean(),
                    "mean": delta.mean(),
                    "truth": 2 * offset - 1,
                    "low": lo,
                    "high": hi,
                    "positive": (delta > 0).mean(),
                }
            )
    return pl.DataFrame(result)


def deletion(x, y, mask, coefficient):
    """Remove one raw return index and all triplets that touch it, then recompute."""
    i = 1 + np.flatnonzero(mask[1:] & mask[:-1])
    a, b, c = x[i - 1], x[i], y[i]

    # Compute centered sums once. For each excluded row the number removed is 1 or 2.
    def without(u, v):
        u, v = u - u.mean(), v - v.mean()

        def sums(z):
            return (
                z.sum()
                - np.bincount(i - 1, weights=z, minlength=len(mask))
                - np.bincount(i, weights=z, minlength=len(mask))
            )

        n = sums(np.ones(len(i)))
        su, sv = sums(u), sums(v)
        return (sums(u * v) - su * sv / n) / np.sqrt(
            (sums(u * u) - su * su / n) * (sums(v * v) - sv * sv / n)
        )

    diff = (without(a, c) - without(b, c))[np.union1d(i - 1, i)]
    d = coefficient(a, c) - coefficient(b, c)
    return {
        "checked": len(diff),
        "low": diff.min(),
        "high": diff.max(),
        "shift": np.abs(diff - d).max(),
    }


def calibration_plot(checks):
    import matplotlib.pyplot as plt

    fig, axes = plt.subplots(1, 2, figsize=(6.6, 3.1), sharey=True)
    for ax, group in zip(
        axes, checks.partition_by("period", maintain_order=True), strict=True
    ):
        x = group["offset"].to_numpy()
        avg = group["mean"].to_numpy()
        ax.plot(
            x, group["truth"], color="#333333", ls="--", label="Population difference"
        )
        ax.errorbar(
            x,
            avg,
            yerr=[avg - group["low"].to_numpy(), group["high"].to_numpy() - avg],
            fmt="o",
            color="#125a83",
            capsize=4,
            markersize=4,
            label="Mean and central 90%",
        )
        ax.set_xticks(x, ["0", "¼", "½", "¾", "1"])
        ax.set_title(f"{group['n'][0]:,} matched observations")
        ax.axhline(0, c="#555555", linewidth=0.6)
        ax.set_xlabel("Fraction of a session offset")
    axes[0].set_ylabel("Lag-one minus lag-zero correlation")
    axes[1].legend(loc="lower right", fontsize=7)
    fig.tight_layout()
    return fig
