"""Correlation of the Atlantic and Shanghai returns by lag, before and after the closure: T37 to T41, T48 and F13.

    uv run -m src.run_all --stage lag_profile

The settings are those of `docs/plan/PROTOCOL.md`, and every result is exploratory. The returns, the roll rule and
the two periods are `src.risk.returns`', so the correlation at lag zero squares to the effectiveness in T18.

- T37: the correlation and the number of pairs at each lag.
- T38: the correlations at lags zero and one on the same Shanghai dates, and their difference D with its interval.
- T39: D after the closure less D before it, from independent draws of the two periods.
- T40: the range of D when one return row at a time is left out.
- T41: D on stretches before the closure as long as the period after it.
- T48: the rows around the Brent roll with the largest return after the closure, and which of them are used.
"""

from __future__ import annotations

import numpy as np
import polars as pl

import config
from core_lib import crosscorr
from src.cointegration import prewar
from src.common import outputs, style
from src.risk import returns
from src.risk.returns import HEDGES, POST, PRE

SEED_TAG = 39
LAGS = range(-5, 6)
BASE, FRESH = "Base", "Fresh"
MASKS = (BASE, FRESH)
PERIODS = (PRE, POST)
#: Block lengths in matched triplets, the headline first.
BLOCKS = (config.BLOCK, 10, 30)
LEVEL = 0.90
TAIL = ((1 - LEVEL) / 2, (1 + LEVEL) / 2)
SHORT = {PRE: "pre", POST: "post"}
#: Published: Palao et al. (2020), Table 1. Spearman correlation of Shanghai with each market on the same day and with
#: the return of the day before, March 26, 2018 to June 5, 2020.
PALAO = {"Brent": (0.1769, 0.5760), "WTI": (0.2252, 0.5676)}


def signals(frame: pl.DataFrame, t2: pl.DataFrame, channel: str) -> pl.DataFrame:
    """The returns of one Atlantic channel and Shanghai with one validity column per mask."""
    rows = returns.returns(frame, t2, channel)
    filled = frame.sort("date")[f"{HEDGES[channel][0]}_filled"].to_numpy()
    base = pl.col("defined") & ~pl.col("rolled")
    return rows.with_columns(
        pl.Series("carried", filled[1:] | filled[:-1])
    ).with_columns(base.alias(BASE), (base & ~pl.col("carried")).alias(FRESH))


def arrays(rows: pl.DataFrame, mask: str) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """The Atlantic returns, the Shanghai returns and the validity of each row."""
    return tuple(rows[c].to_numpy() for c in ("hedge", "exposure", mask))


def profiles(cells: dict) -> pl.DataFrame:
    """T37."""
    return pl.DataFrame(
        [
            {"channel": c, "period": p, "mask": m, **row}
            for (c, p, m), data in cells.items()
            for row in crosscorr.profile(*data, LAGS)
        ]
    )


def compared(cells: dict, block: int, seed: list[int]) -> tuple[list[dict], dict]:
    """The matched contrast of each period with its interval, and the change between the periods with
    the interval from independent draws of the two. `cells` maps a period to its arrays."""
    draws, levels = {}, []
    for k, period in enumerate(PERIODS):
        trio = crosscorr.matched(*cells[period])
        rng = np.random.default_rng([*seed, k, block])
        draws[period] = crosscorr.block_draws(trio, block, config.N_BOOT, rng)
        low, high = np.quantile(draws[period], TAIL)
        levels.append(
            {
                "period": period,
                "n": len(trio),
                "zero": float(crosscorr.correlation(trio[:, 1], trio[:, 2])),
                "one": float(crosscorr.correlation(trio[:, 0], trio[:, 2])),
                "delta": float(crosscorr.contrast(trio)),
                "low": low,
                "high": high,
            }
        )
    low, high = np.quantile(draws[POST] - draws[PRE], TAIL)
    change = levels[1]["delta"] - levels[0]["delta"]
    return levels, {"change": change, "low": low, "high": high}


def contrasts(cells: dict) -> tuple[pl.DataFrame, pl.DataFrame]:
    """T38 and T39."""
    levels, changes = [], []
    for i, channel in enumerate(HEDGES):
        for j, mask in enumerate(MASKS):
            pair = {period: cells[channel, period, mask] for period in PERIODS}
            for block in BLOCKS:
                each, change = compared(pair, block, [config.SEED, SEED_TAG, i, j])
                key = {"channel": channel, "mask": mask, "block": block}
                levels += [key | row for row in each]
                changes.append(key | change)
    first = ("channel", "period", "mask", "block")
    t38 = pl.DataFrame(levels)
    return t38.select(*first, pl.exclude(first)), pl.DataFrame(changes)


def deletions(cells: dict) -> pl.DataFrame:
    """T40."""
    rows = []
    for (channel, period, mask), data in cells.items():
        low, high = crosscorr.deletion_range(*data)
        rows.append(
            {
                "channel": channel,
                "period": period,
                "mask": mask,
                "rows": int(data[2].sum()),
                "low": low,
                "high": high,
            }
        )
    return pl.DataFrame(rows)


def stretches(series: dict[str, pl.DataFrame]) -> pl.DataFrame:
    """T41. A stretch of as many sessions as the period after the closure holds one return fewer."""
    rows = []
    for channel, table in series.items():
        size = table.filter(pl.col("window") == POST).height
        before = table.filter(pl.col("window") == PRE)
        for back in range((before.height + 1) // (size + 1)):
            last = before.height - back * (size + 1)
            part = before[last - size : last]
            trio = crosscorr.matched(*arrays(part, BASE))
            rows.append(
                {
                    "channel": channel,
                    "start": part["previous"][0],
                    "end": part["date"][-1],
                    "n": len(trio),
                    "zero": float(crosscorr.correlation(trio[:, 1], trio[:, 2])),
                    "one": float(crosscorr.correlation(trio[:, 0], trio[:, 2])),
                    "delta": float(crosscorr.contrast(trio)),
                }
            )
    return pl.DataFrame(rows)


def roll_example(frame: pl.DataFrame, rows: pl.DataFrame, around: int = 2):
    """T48: prices, returns and validity of the rows beside one roll of the Brent series."""
    table = (
        rows.join(frame.select("date", "brent", "sc_usd"), on="date")
        .sort("date")
        .with_columns((pl.col(BASE) & pl.col(BASE).shift(1)).alias("matched"))
    )
    rolls = table.with_row_index("row").filter(
        pl.col("rolled") & (pl.col("window") == POST)
    )
    row = rolls.sort(pl.col("hedge").abs())["row"][-1]
    return table[row - around : row + around + 1].select(
        "date",
        "brent",
        "sc_usd",
        "hedge",
        "exposure",
        "rolled",
        "carried",
        pl.col(BASE).alias("valid"),
        "matched",
    )


def scalars(t37, t38, t39, t40, t41) -> dict[str, object]:
    """The numbers the text quotes, all from the base mask unless the key says fresh."""
    out: dict[str, object] = {
        "sig_max_lag": max(LAGS),
        "sig_block": config.BLOCK,
        "sig_draws": config.N_BOOT,
    }
    for channel in HEDGES:
        for period in PERIODS:
            key = f"sig_{channel.lower()}_{SHORT[period]}"
            cell = {"channel": channel, "period": period}
            lags = t37.filter(mask=BASE, **cell)
            for name, lag in (("zero", 0), ("one", 1), ("two", 2)):
                out[f"{key}_{name}"] = lags.filter(lag=lag)["r"][0]
            out[f"{key}_peak"] = lags.sort("r")["lag"][-1]
            for mask, suffix in ((BASE, ""), (FRESH, "_fresh")):
                row = t38.filter(mask=mask, block=config.BLOCK, **cell).row(
                    0, named=True
                )
                for name in ("n", "delta", "low", "high"):
                    out[f"{key}_match_{name}{suffix}"] = row[name]
            row = t40.filter(mask=BASE, **cell).row(0, named=True)
            out[f"{key}_drop_low"], out[f"{key}_drop_high"] = row["low"], row["high"]
        key = f"sig_{channel.lower()}"
        out[f"{key}_palao_zero"], out[f"{key}_palao_one"] = PALAO[channel]
        row = t39.filter(channel=channel, mask=BASE, block=config.BLOCK).row(
            0, named=True
        )
        for name in ("change", "low", "high"):
            out[f"{key}_change_{name}"] = row[name]
        part = t41.filter(channel=channel)["delta"]
        out[f"{key}_stretches"] = len(part)
        out[f"{key}_stretch_low"], out[f"{key}_stretch_high"] = part.min(), part.max()
        out[f"{key}_stretch_below"] = int((part < out[f"{key}_post_match_delta"]).sum())
    return out


def figure(t37: pl.DataFrame):
    """F13: the profile of each channel in both periods. The bands are 1.96 / sqrt(n) for unrelated white noise, the
    wide one after the closure and the narrow one before it."""
    import matplotlib.pyplot as plt

    fig, axes = plt.subplots(1, 2, sharey=True, figsize=(6.9, 3.0))
    for ax, channel in zip(axes, HEDGES, strict=True):
        for period, look in ((PRE, style.BEFORE), (POST, style.AFTER)):
            part = t37.filter(channel=channel, period=period, mask=BASE)
            label = "Before the closure" if period == PRE else "After the closure"
            ax.plot(part["lag"], part["r"], markersize=4, label=label, **look)
            limit = 1.96 / part["n"].to_numpy() ** 0.5
            ax.fill_between(
                part["lag"], -limit, limit, color="#999999", alpha=0.18, linewidth=0
            )
        ax.axhline(0, color=style.EVENT_COLOUR, linewidth=0.6)
        ax.set_title(f"{channel} and Shanghai")
        ax.set_xticks(list(LAGS))
        ax.set_xlabel("Lag in Shanghai sessions")
    axes[0].set_ylabel("Correlation of returns")
    axes[0].legend(loc="upper left")
    fig.tight_layout()
    return fig


def main() -> None:
    style.apply()
    frame, t2 = returns.panel_rows(prewar.load_panels()), returns.read_rolls()
    series = {channel: signals(frame, t2, channel) for channel in HEDGES}
    cells = {
        (channel, period, mask): arrays(table.filter(pl.col("window") == period), mask)
        for channel, table in series.items()
        for period in PERIODS
        for mask in MASKS
    }
    t37, (t38, t39) = profiles(cells), contrasts(cells)
    t40, t41 = deletions(cells), stretches(series)
    for number, name, table in (
        (37, "lag_profile", t37),
        (38, "matched_contrast", t38),
        (39, "contrast_change", t39),
        (40, "contrast_deletion", t40),
        (41, "contrast_stretches", t41),
        (48, "roll_example", roll_example(frame, series["Brent"])),
    ):
        outputs.write_table(number, name, table)
    outputs.update_numbers(scalars(t37, t38, t39, t40, t41))
    outputs.write_figure(13, "lag_profile", figure(t37))


if __name__ == "__main__":
    main()
