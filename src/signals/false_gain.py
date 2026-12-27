"""How large an adjustment gain the settlement windows create when Shanghai does not adjust: T43 and F15.

    uv run -m src.run_all --stage false_gain

Two prices share their news and differ by a gap that closes. `core_lib.sampling.simulate` fixes which of the two
closes it, the two clocks of `src.signals.windows` read them, and the gain of Shanghai is estimated as in an
error-correction model with known weights. The same prices read by one clock give the true gain, which checks the
estimator. The grid, the number of records and the reading rule are in `docs/plan/PROTOCOL.md`: a setting counts
only if its correlation at lag one is within `TOLERANCE` of Brent's before the closure.

The simulated prices change by additive steps, as the model in dollars does, while the correlation they are matched
to is one of log returns. `signal_checks` repeats the rule with the correlation of price changes (T52).

The published model has three prices and estimates its weights, so this measures the size of the effect and does not
correct the published gain.
"""

from __future__ import annotations

from itertools import product

import numpy as np
import polars as pl

import config
from core_lib import sampling
from src.common import outputs, style
from src.common.parallel import workers_pool
from src.signals.lag_profile import BASE, PRE
from src.signals.windows import ATLANTIC, NEWS_WEIGHTS, STEPS, news, shanghai

SEED_TAG = 43
HALF_LIVES = (4, 8, 20)
GAP_SDS = (0.5, 1.0, 1.25, 1.5)
SHARES = (0.0, 0.5)
ORDERS = (0, 1, 2)
#: The share of the volume in the night session; T42 varies it.
NIGHT_SHARE = 0.5
REPS = 200
TOLERANCE = 0.05


def cell(job: tuple) -> dict:
    """One setting: the mean and spread of the estimated gain over the records."""
    index, (half_life, gap_sd, share, weight), days, reps, night_share = job
    rng = np.random.default_rng([config.SEED, SEED_TAG, index])
    observer = shanghai(night_share)
    found = []
    for _ in range(reps):
        first, second = sampling.simulate(
            days, half_life, gap_sd, share, news(weight), rng
        )
        x = sampling.read(first, ATLANTIC, days, STEPS)
        y = sampling.read(second, observer, days, STEPS)
        same = sampling.read(second, ATLANTIC, days, STEPS)
        r = np.corrcoef(np.diff(x)[:-1], np.diff(y)[1:])[0, 1]
        found.append(
            [r, *(sampling.gain(x, y, k) for k in ORDERS), sampling.gain(x, same, 2)]
        )
    mean, sd = np.mean(found, 0), np.std(found, 0, ddof=1)
    return {
        "half_life": half_life,
        "gap_sd": gap_sd,
        "share": share,
        "news_weight": weight,
        "true_gain": sampling.true_gain(half_life, share),
        "corr_lag1": mean[0],
        **{f"gain_{k}": mean[1 + i] for i, k in enumerate(ORDERS)},
        **{f"sd_{k}": sd[1 + i] for i, k in enumerate(ORDERS)},
        "gain_same_clock": mean[-1],
        "sd_same_clock": sd[-1],
    }


def build(
    days: int,
    reps: int = REPS,
    workers: int | None = None,
    night_share: float = NIGHT_SHARE,
) -> pl.DataFrame:
    """T43 without the reading rule."""
    grid = product(HALF_LIVES, GAP_SDS, SHARES, NEWS_WEIGHTS)
    jobs = [(i, setting, days, reps, night_share) for i, setting in enumerate(grid)]
    with workers_pool(workers) as pool:
        return pl.DataFrame(list((pool.map if pool else map)(cell, jobs)))


def counted(
    table: pl.DataFrame, observed: float, tolerance: float = TOLERANCE
) -> pl.DataFrame:
    """T43 with the column `counts`, the reading rule."""
    near = (pl.col("corr_lag1") - observed).abs() <= tolerance
    return table.with_columns(near.alias("counts"))


def scalars(table: pl.DataFrame, days: int) -> dict[str, object]:
    out: dict[str, object] = {
        "fg_reps": REPS,
        "fg_days": days,
        "fg_settings": table.filter(share=0.0).height,
        "fg_counted": table.filter(pl.col("counts"), share=0.0).height,
    }
    kept = table.filter(pl.col("counts"), share=0.0)
    for k in ORDERS:
        out[f"fg_gain{k}_lo"] = kept[f"gain_{k}"].min()
        out[f"fg_gain{k}_hi"] = kept[f"gain_{k}"].max()
    out["fg_same_clock_max"] = table.filter(share=0.0)["gain_same_clock"].abs().max()
    half = table.filter(pl.col("counts"), share=0.5)
    bias = half["gain_2"] - half["true_gain"]
    out["fg_half_bias_lo"], out["fg_half_bias_hi"] = bias.min(), bias.max()
    return out


def figure(table: pl.DataFrame, published: dict[int, tuple[float, float]]):
    """F15: the false gain at each number of lagged changes beside the published gain and its 95 percent interval."""
    import matplotlib.pyplot as plt

    fig, ax = plt.subplots(figsize=(5.4, 3.0))
    kept = table.filter(pl.col("counts"), share=0.0)
    for i, row in enumerate(kept.iter_rows(named=True)):
        ax.plot(
            ORDERS,
            [row[f"gain_{k}"] for k in ORDERS],
            "o-",
            color=style.BEFORE["color"],
            markersize=3,
            linewidth=0.7,
            label="Simulated, Shanghai never adjusts" if i == 0 else None,
        )
    ax.errorbar(
        list(published),
        [gain for gain, _ in published.values()],
        yerr=[1.96 * se for _, se in published.values()],
        fmt="s",
        color="#111111",
        markersize=5,
        linewidth=1,
        label="Estimated before the closure",
    )
    ax.axhline(0, color=style.EVENT_COLOUR, linewidth=0.6)
    ax.set_xticks(ORDERS)
    ax.set_xlabel("Lagged changes in the model")
    ax.set_ylabel("Adjustment gain of Shanghai")
    ax.legend(loc="upper right")
    fig.tight_layout()
    return fig


def published_gains() -> dict[int, tuple[float, float]]:
    """The daily dollar estimates before the closure in T31 and their standard errors, by the number of lagged changes."""
    t31 = pl.read_csv(config.TABLES / "T31_headline_test.csv", infer_schema_length=None)
    rows = t31.filter(
        frequency="Daily",
        currency="USD",
        pre_calendar="Nulls preserved",
        transform="USD levels",
    ).filter(pl.col("k_ar_diff").is_in(list(ORDERS)))
    return {
        k: (gain, se)
        for k, gain, se in rows.select("k_ar_diff", "alpha_pre", "se_pre").iter_rows()
    }


def main() -> None:
    style.apply()
    t37 = pl.read_csv(config.TABLES / "T37_lag_profile.csv")
    observed = t37.filter(channel="Brent", period=PRE, mask=BASE, lag=1)["r"][0]
    days = pl.read_csv(config.TABLES / "T31_headline_test.csv").filter(
        pl.col("headline")
    )["n_pre"][0]
    table = counted(build(days), observed)
    outputs.write_table(43, "false_gain", table)
    outputs.update_numbers(scalars(table, days))
    outputs.write_figure(15, "false_gain", figure(table, published_gains()))


if __name__ == "__main__":
    main()
