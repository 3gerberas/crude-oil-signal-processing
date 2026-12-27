"""Does the program find a delay that was put there? T44, T45, T46 and F16.

    uv run -m src.run_all --stage controls

- T44: a random signal and its copy two rows later, with independent noise added to the copy. The table gives the
  mean correlation at the true lag beside its known value, its spread, and how often the largest value of the profile
  sits at the true lag. The last noise level drops the copy, so nothing is there to find.
- T45: one price read by two snapshots a fraction `f` of a session apart. The expected correlations are `1 - f` at lag
  zero and `f` at lag one, so the expected contrast is `2 f - 1`, although neither reader reacts late.
- T46: how often the block-bootstrap interval of the contrast holds the true value, on the same two clocks. Added on
  December 27, 2026, after the first results (S-008).

Records are as long as the matched Brent samples before and after the closure (T38).
"""

from __future__ import annotations

import numpy as np
import polars as pl

import config
from core_lib import crosscorr
from src.common import outputs, style
from src.common.parallel import workers_pool
from src.signals.lag_profile import BASE, BLOCKS, LAGS, LEVEL, PERIODS, TAIL

SEED_TAG = 44
REPS = 1000
DELAY = 2
#: The standard deviation of the noise against that of the signal; None is noise alone.
NOISE = (0.0, 1.0, 2.0, 4.0, None)
OFFSETS = (0.0, 0.25, 0.5, 0.75, 1.0)
#: The offset of T46: its expected contrast, 0.5, is the one nearest to the data.
COVER_OFFSET = 0.75
COVER_REPS, COVER_DRAWS = 1000, 500


def recovery(sizes: dict[str, int], reps: int = REPS) -> pl.DataFrame:
    """T44."""
    rows = []
    for i, (period, n) in enumerate(sizes.items()):
        for j, noise in enumerate(NOISE):
            rng = np.random.default_rng([config.SEED, SEED_TAG, i, j])
            at, hits = [], 0
            for _ in range(reps):
                x = rng.standard_normal(n)
                copy = np.concatenate([rng.standard_normal(DELAY), x[:-DELAY]])
                extra = rng.standard_normal(n)
                y = extra if noise is None else copy + noise * extra
                found = crosscorr.profile(x, y, np.ones(n, bool), LAGS)
                at.append(found[LAGS.index(DELAY)]["r"])
                hits += max(found, key=lambda row: row["r"])["lag"] == DELAY
            rows.append(
                {
                    "period": period,
                    "n": n,
                    "noise": noise,
                    "expected": 0.0 if noise is None else 1 / np.hypot(1, noise),
                    "mean": np.mean(at),
                    "sd": np.std(at, ddof=1),
                    "found_share": hits / reps,
                }
            )
    return pl.DataFrame(rows)


def two_clocks(f: float, n: int, reps: int, rng: np.random.Generator) -> np.ndarray:
    """`reps` records of `n` matched triplets of two readers `f` of a session apart."""
    early = rng.standard_normal((reps, n + 1)) * np.sqrt(1 - f)
    late = rng.standard_normal((reps, n + 2)) * np.sqrt(f)
    x, y = early + late[:, 1:], early + late[:, :-1]
    return np.stack([x[:, :-1], x[:, 1:], y[:, 1:]], axis=-1)


def covered(job: tuple) -> int:
    """How many of `reps` intervals hold the true contrast."""
    seed, n, block, reps, draws = job
    rng = np.random.default_rng(seed)
    hits = 0
    for _ in range(reps):
        trio = two_clocks(COVER_OFFSET, n, 1, rng)[0]
        d = crosscorr.block_draws(trio, block, draws, rng)
        low, high = np.quantile(d, TAIL)
        hits += low <= 2 * COVER_OFFSET - 1 <= high
    return int(hits)


def coverage(
    sizes: dict[str, int],
    reps: int = COVER_REPS,
    draws: int = COVER_DRAWS,
    workers: int | None = None,
) -> pl.DataFrame:
    """T46."""
    parts = 10
    whole, rest = divmod(reps, parts)
    cells = [(p, n, b) for p, n in sizes.items() for b in BLOCKS]
    jobs = [
        ([config.SEED, SEED_TAG + 2, i, k], n, b, whole + (k < rest), draws)
        for i, (_, n, b) in enumerate(cells)
        for k in range(parts)
    ]
    with workers_pool(workers) as pool:
        hits = np.array(list((pool.map if pool else map)(covered, jobs)))
    share = hits.reshape(len(cells), parts).sum(1) / reps
    return pl.DataFrame(
        [
            {
                "period": p,
                "n": n,
                "block": b,
                "level": LEVEL,
                "reps": reps,
                "covers": c,
                "se": np.sqrt(c * (1 - c) / reps),
            }
            for (p, n, b), c in zip(cells, share, strict=True)
        ]
    )


def clocks(sizes: dict[str, int], reps: int = REPS) -> pl.DataFrame:
    """T45."""
    rows = []
    for i, (period, n) in enumerate(sizes.items()):
        for j, f in enumerate(OFFSETS):
            rng = np.random.default_rng([config.SEED, SEED_TAG + 1, i, j])
            trio = two_clocks(f, n, reps, rng)
            d = crosscorr.contrast(trio)
            low, high = np.quantile(d, TAIL)
            rows.append(
                {
                    "period": period,
                    "n": n,
                    "offset": f,
                    "zero": crosscorr.correlation(trio[..., 1], trio[..., 2]).mean(),
                    "one": crosscorr.correlation(trio[..., 0], trio[..., 2]).mean(),
                    "expected": 2 * f - 1,
                    "mean": d.mean(),
                    "low": low,
                    "high": high,
                }
            )
    return pl.DataFrame(rows)


def scalars(
    t44: pl.DataFrame, t45: pl.DataFrame, t46: pl.DataFrame
) -> dict[str, object]:
    out: dict[str, object] = {"ctl_reps": REPS, "ctl_delay": DELAY}
    for period, word in zip(PERIODS, ("pre", "post"), strict=True):
        part = t44.filter(pl.col("noise").is_not_null(), period=period)
        out[f"ctl_found_min_{word}"] = part["found_share"].min()
        alone = t44.filter(pl.col("noise").is_null(), period=period)
        out[f"ctl_found_alone_{word}"] = alone["found_share"][0]
        held = t46.filter(period=period, block=config.BLOCK)
        out[f"ctl_covers_{word}"] = held["covers"][0]
    out["ctl_clock_error_max"] = (t45["mean"] - t45["expected"]).abs().max()
    return out


def figure(t45: pl.DataFrame):
    """F16: the contrast two clocks create, against the offset between them."""
    import matplotlib.pyplot as plt

    fig, axes = plt.subplots(1, 2, sharey=True, figsize=(6.9, 3.0))
    for ax, period in zip(axes, PERIODS, strict=True):
        part = t45.filter(period=period)
        mean = part["mean"].to_numpy()
        ax.plot(
            part["offset"],
            part["expected"],
            "--",
            color=style.EVENT_COLOUR,
            label="Expected",
        )
        ax.errorbar(
            part["offset"],
            mean,
            yerr=[mean - part["low"].to_numpy(), part["high"].to_numpy() - mean],
            fmt="o",
            color="#0072B2",
            markersize=4,
            capsize=3,
            label="Simulated, central 90 percent",
        )
        ax.axhline(0, color=style.EVENT_COLOUR, linewidth=0.6)
        ax.set_title(f"{part['n'][0]:,} matched dates")
        ax.set_xticks(OFFSETS)
        ax.set_xlabel("Offset between the clocks, in sessions")
    axes[0].set_ylabel("Correlation at lag one less lag zero")
    axes[0].legend(loc="upper left")
    fig.tight_layout()
    return fig


def main() -> None:
    style.apply()
    t38 = pl.read_csv(config.TABLES / "T38_matched_contrast.csv").filter(
        channel="Brent", mask=BASE, block=config.BLOCK
    )
    sizes = dict(t38.select("period", "n").iter_rows())
    t44, t45, t46 = recovery(sizes), clocks(sizes), coverage(sizes)
    outputs.write_table(44, "delay_recovery", t44)
    outputs.write_table(45, "clock_offset", t45)
    outputs.write_table(46, "interval_coverage", t46)
    outputs.update_numbers(scalars(t44, t45, t46))
    outputs.write_figure(16, "clock_offset", figure(t45))


if __name__ == "__main__":
    main()
