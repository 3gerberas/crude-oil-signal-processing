"""What the settlement windows alone do to the lag profile: T42 and F14.

    uv run -m src.run_all --stage windows

One latent price is read by two observers on a grid of half hours in Beijing time (`core_lib.sampling`). The
Atlantic one takes the price at 14:30 in New York, which is 02:30 on the next day in Beijing in summer. The
Shanghai one averages its trading day, which starts at 21:00 the evening before. Nobody in the model reacts late,
so every correlation away from lag zero comes from the clocks.

The volumes within the day and the hours at which news arrives are assumptions, varied over a grid
(`docs/plan/PROTOCOL.md`): daily data cannot check them. Independent noise in either market lowers every lag by one
common factor, so the model is compared with the data by the ratio of two lags and not by their level.
"""

from __future__ import annotations

import numpy as np
import polars as pl

import config
from core_lib import sampling
from src.common import outputs, style
from src.signals.lag_profile import BASE, PRE

STEPS = 48
#: Half hours by the step in which they end, counted from midnight in Beijing.
NIGHT = tuple(range(-6, 5))
DAY = (*range(18, 23), *range(27, 30))
ATLANTIC = {STEPS + 4: 1.0}
#: The half hours from 20:00 to 02:30, the afternoon in London and the trading day in New York.
NEW_YORK_HOURS = (*range(40, 48), *range(5))
NIGHT_SHARES = (0.3, 0.5, 0.7)
NEWS_WEIGHTS = (1, 3, 6)
AVERAGE, LAST = "Average of the day", "Last price of the day"
LAGS = range(-1, 4)


def shanghai(night_share: float) -> dict[int, float]:
    """The average over the trading day with `night_share` of the volume in the night session."""
    return {step: night_share / len(NIGHT) for step in NIGHT} | {
        step: (1 - night_share) / len(DAY) for step in DAY
    }


def news(weight: float) -> np.ndarray:
    """The variance of each half hour of a day, one in total, `weight` times larger in New York hours."""
    variance = np.ones(STEPS)
    variance[list(NEW_YORK_HOURS)] = weight
    return variance / variance.sum()


def build() -> pl.DataFrame:
    """T42: the implied correlation at each lag for every setting."""
    rows = []
    for weight in NEWS_WEIGHTS:
        observers = [(AVERAGE, s, shanghai(s)) for s in NIGHT_SHARES]
        for name, share, observer in [*observers, (LAST, None, {DAY[-1]: 1.0})]:
            for lag in LAGS:
                r = sampling.implied_correlation(ATLANTIC, observer, lag, news(weight))
                rows.append(
                    {
                        "shanghai": name,
                        "night_share": share,
                        "news_weight": weight,
                        "lag": lag,
                        "r": round(r, 12),
                    }
                )
    return pl.DataFrame(rows)


def ratios(table: pl.DataFrame, lag: int) -> np.ndarray:
    """The correlation at `lag` over that at lag one, one value per setting, in the order of the table."""
    at = [table.filter(lag=k)["r"].to_numpy() for k in (lag, 1)]
    return at[0] / at[1]


def scalars(table: pl.DataFrame, observed: pl.DataFrame) -> dict[str, object]:
    out: dict[str, object] = {}
    for name, key in ((AVERAGE, "average"), (LAST, "last")):
        part = table.filter(shanghai=name)
        for lag, word in ((0, "zero"), (2, "two")):
            r = part.filter(lag=lag)["r"]
            out[f"win_{key}_{word}_lo"], out[f"win_{key}_{word}_hi"] = r.min(), r.max()
            q = ratios(part, lag)
            out[f"win_{key}_{word}_ratio_lo"] = float(q.min())
            out[f"win_{key}_{word}_ratio_hi"] = float(q.max())
    for lag, word in ((0, "zero"), (2, "two")):
        out[f"win_observed_{word}_ratio"] = float(ratios(observed, lag)[0])
    return out


def figure(table: pl.DataFrame, observed: pl.DataFrame):
    """F14: the profile before the closure beside the two models, each scaled to the data at lag one."""
    import matplotlib.pyplot as plt

    fig, ax = plt.subplots(figsize=(5.4, 3.0))
    top = observed.filter(lag=1)["r"][0]
    looks = ((AVERAGE, "#0072B2", "-"), (LAST, "#D55E00", "--"))
    for name, colour, line in looks:
        part = table.filter(shanghai=name)
        q = np.array([ratios(part, lag) * top for lag in LAGS])
        ax.fill_between(LAGS, q.min(1), q.max(1), color=colour, alpha=0.2, linewidth=0)
        ax.plot(
            LAGS,
            np.median(q, 1),
            color=colour,
            linestyle=line,
            label=f"Model: {name.lower()}",
        )
    seen = observed.filter(pl.col("lag").is_in(list(LAGS))).sort("lag")
    ax.plot(
        seen["lag"],
        seen["r"],
        "o",
        color="#111111",
        markersize=5,
        label="Brent and Shanghai, data",
    )
    ax.set_xticks(list(LAGS))
    ax.set_xlabel("Lag in Shanghai sessions")
    ax.set_ylabel("Correlation of returns")
    ax.legend(loc="upper right")
    fig.tight_layout()
    return fig


def main() -> None:
    style.apply()
    table = build()
    observed = pl.read_csv(config.TABLES / "T37_lag_profile.csv").filter(
        channel="Brent", period=PRE, mask=BASE
    )
    outputs.write_table(42, "settlement_windows", table)
    outputs.update_numbers(scalars(table, observed))
    outputs.write_figure(14, "settlement_windows", figure(table, observed))


if __name__ == "__main__":
    main()
