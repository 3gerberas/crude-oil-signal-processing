"""Checks of the signal results that were added after they were known: T50 to T54.

    uv run -m src.run_all --stage signal_checks

Every result of `lag_profile` and `false_gain` was known when these were chosen (December 27, 2026, S-018), so they
qualify those results and replace none of them.

- T50: the matched contrast and its change with Shanghai in yuan, and on sessions with some volume or with at least
  `config.THIN_VOLUME_LOTS` lots. As with the other masks, a return row counts only if both of its sessions qualify.
- T51: how often the interval of the change holds the true value, zero, when both periods have the correlations of
  Brent before the closure. The two clocks of `controls` carry noise that sets those correlations, and the rows that
  the market data leave out are left out here too.
- T52: the range of the false gain under other choices than those of the reading rule: the correlation of price
  changes as the target, other tolerances, and other shares of the night session.
- T53: Spearman's correlation at lags zero and one on the dates of Palao et al. (2020), beside the values they
  publish. They drop no roll days and take a roll return from one contract, so the pairs are not the same (S-025).
- T54: the correlation of each return with the one before it in the same market, beside the range that the
  settlement windows give the Shanghai average. An average carries news into the next change, a reading does not (S-026).
"""

from __future__ import annotations

import datetime as dt

import numpy as np
import polars as pl

import config
from core_lib import crosscorr, sampling
from src.cointegration import prewar
from src.common import outputs
from src.common.parallel import workers_pool
from src.risk import returns
from src.risk.returns import HEDGES, POST, PRE
from src.signals import false_gain, windows
from src.signals.lag_profile import (
    BASE,
    LAGS,
    LEVEL,
    PALAO,
    PERIODS,
    SHORT,
    TAIL,
    arrays,
    compared,
    signals,
)

SEED_TAG = 50
#: Each check: its name in T50, its key, the Shanghai price and the least volume of a session.
CHECKS = (
    ("Shanghai in yuan", "yuan", "sc_cny", 0),
    ("Some volume", "traded", "sc_usd", 1),
    ("At least 100 lots", "liquid", "sc_usd", config.THIN_VOLUME_LOTS),
)
COVER_REPS, PARTS = 1000, 20
TOLERANCES = (0.025, 0.075, 0.10)
NIGHT_SHARES = (0.3, 0.7)


def enough_volume(
    rows: pl.DataFrame, volumes: dict[dt.date, float], least: int
) -> pl.Series:
    """Whether both sessions of each return row reach the volume `least`."""
    return pl.Series(
        [
            min(volumes[a], volumes[b]) >= least
            for a, b in rows.select("previous", "date").iter_rows()
        ]
    )


def checked(
    frame: pl.DataFrame, t2: pl.DataFrame, volumes: dict[dt.date, float]
) -> pl.DataFrame:
    """T50: one row per check and channel."""
    table = []
    for i, channel in enumerate(HEDGES):
        for j, (name, _, price, least) in enumerate(CHECKS):
            priced = frame.with_columns(pl.col(price).alias(returns.EXPOSURE))
            rows = signals(priced, t2, channel)
            rows = rows.with_columns(
                pl.col(BASE) & enough_volume(rows, volumes, least).alias(BASE)
            )
            cells = {
                p: arrays(rows.filter(pl.col("window") == p), BASE) for p in PERIODS
            }
            levels, change = compared(
                cells, config.BLOCK, [config.SEED, SEED_TAG, i, j]
            )
            row = {"channel": channel, "check": name}
            for level in levels:
                word = SHORT[level["period"]]
                profile = crosscorr.profile(*cells[level["period"]], LAGS)
                row |= {
                    f"n_{word}": level["n"],
                    f"peak_{word}": max(profile, key=lambda r: r["r"])["lag"],
                } | {f"{part}_{word}": level[part] for part in ("delta", "low", "high")}
            table.append(
                row
                | {
                    "change": change["change"],
                    "change_low": change["low"],
                    "change_high": change["high"],
                }
            )
    return pl.DataFrame(table)


def noisy_clocks(
    zero: float, one: float, n: int, rng: np.random.Generator
) -> tuple[np.ndarray, np.ndarray]:
    """Two signals of `n` rows whose correlation is `zero` at lag zero and `one` at lag one: two
    clocks that read one price, and noise in the later reading."""
    size = zero + one
    early = rng.standard_normal(n) * np.sqrt(zero / size)
    late = rng.standard_normal(n + 1) * np.sqrt(one / size)
    noise = rng.standard_normal(n) * np.sqrt(1 / size**2 - 1)
    return early + late[1:], early + late[:-1] + noise


def held(job: tuple) -> np.ndarray:
    """How many of `reps` intervals hold the true contrast before, after, and the true change."""
    seed, zero, one, valid, reps, n_draws = job
    rng = np.random.default_rng(seed)
    hits = np.zeros(3, int)
    for _ in range(reps):
        draws = []
        for mask in valid:
            trio = crosscorr.matched(*noisy_clocks(zero, one, len(mask), rng), mask)
            draws.append(crosscorr.block_draws(trio, config.BLOCK, n_draws, rng))
        for i, (d, true) in enumerate(
            ((draws[0], one - zero), (draws[1], one - zero), (draws[1] - draws[0], 0.0))
        ):
            low, high = np.quantile(d, TAIL)
            hits[i] += low <= true <= high
    return hits


def change_coverage(
    zero: float,
    one: float,
    valid: list[np.ndarray],
    reps: int = COVER_REPS,
    n_draws: int = config.N_BOOT,
    workers: int | None = None,
) -> pl.DataFrame:
    """T51: one row for each contrast and one for the change, at the main block length."""
    whole, rest = divmod(reps, PARTS)
    jobs = [
        ([config.SEED, SEED_TAG + 1, k], zero, one, valid, whole + (k < rest), n_draws)
        for k in range(PARTS)
    ]
    with workers_pool(workers) as pool:
        hits = sum((pool.map if pool else map)(held, jobs))
    names = ("Contrast before", "Contrast after", "Change")
    return pl.DataFrame(
        [
            {
                "interval": name,
                "true": true,
                "block": config.BLOCK,
                "level": LEVEL,
                "reps": reps,
                "covers": share,
                "se": np.sqrt(share * (1 - share) / reps),
            }
            for name, true, share in zip(
                names,
                (one - zero, one - zero, 0.0),
                (hits / reps).tolist(),
                strict=True,
            )
        ]
    )


def price_change_correlation(frame: pl.DataFrame, rows: pl.DataFrame) -> float:
    """The correlation at lag one of the changes in dollars, on the rows of the log returns."""
    prices = frame.sort("date")
    changes = rows.with_columns(
        pl.Series("hedge", crosscorr.first_difference(prices["brent"].to_numpy())),
        pl.Series(
            "exposure",
            crosscorr.first_difference(prices[returns.EXPOSURE].to_numpy()),
        ),
    ).filter(pl.col("window") == PRE)
    return crosscorr.profile(*arrays(changes, BASE), (1,))[0]["r"]


def gain_checks(
    t43: pl.DataFrame, observed: float, in_changes: float, days: int
) -> pl.DataFrame:
    """T52: the settings that count and the range of their gains, by choice."""
    cases = [
        ("As planned", t43, observed, false_gain.TOLERANCE),
        ("Target from price changes", t43, in_changes, false_gain.TOLERANCE),
    ]
    cases += [(f"Tolerance {t:.3f}", t43, observed, t) for t in TOLERANCES]
    cases += [
        (
            f"Night share {share:.0%}",
            false_gain.build(days, night_share=share),
            observed,
            false_gain.TOLERANCE,
        )
        for share in NIGHT_SHARES
    ]
    rows = []
    for name, table, target, tolerance in cases:
        kept = false_gain.counted(table, target, tolerance).filter(
            pl.col("counts"), share=0.0
        )
        rows.append(
            {
                "check": name,
                "target": target,
                "tolerance": tolerance,
                "counted": kept.height,
                "gain_low": kept["gain_2"].min(),
                "gain_high": kept["gain_2"].max(),
            }
        )
    return pl.DataFrame(rows)


def published(frame: pl.DataFrame, t2: pl.DataFrame) -> pl.DataFrame:
    """T53: one row per channel and lag, with the published value and ours with its interval."""
    end = dt.date.fromisoformat(config.PALAO_END)
    table = []
    for i, channel in enumerate(HEDGES):
        cell = arrays(signals(frame, t2, channel).filter(pl.col("date") <= end), BASE)
        for lag, value in enumerate(PALAO[channel]):
            pairs = np.column_stack(crosscorr.pairs(*cell, lag))
            draws = crosscorr.block_draws(
                pairs,
                config.BLOCK,
                config.N_BOOT,
                np.random.default_rng([config.SEED, SEED_TAG + 3, i, lag]),
                crosscorr.rank_correlation,
            )
            low, high = np.quantile(draws, TAIL)
            table.append(
                {
                    "channel": channel,
                    "lag": lag,
                    "n": len(pairs),
                    "published": value,
                    "here": float(crosscorr.rank_correlation(pairs)),
                    "low": low,
                    "high": high,
                }
            )
    return pl.DataFrame(table)


def own_correlations(frame: pl.DataFrame, t2: pl.DataFrame) -> pl.DataFrame:
    """T54: the correlation of a return with the one before it, by series and period, with its interval.

    Shanghai is read on the rows of its pair with Brent, and Brent and WTI on those of their own pair."""
    series = (
        ("Shanghai", "Brent", "exposure"),
        *((c, c, "hedge") for c in HEDGES),
    )
    table = []
    for i, (name, channel, column) in enumerate(series):
        rows = signals(frame, t2, channel)
        for j, period in enumerate(PERIODS):
            part = rows.filter(pl.col("window") == period)
            u, valid = part[column].to_numpy(), part[BASE].to_numpy()
            pairs = np.column_stack(crosscorr.pairs(u, u, valid, 1))
            draws = crosscorr.block_draws(
                pairs,
                config.BLOCK,
                config.N_BOOT,
                np.random.default_rng([config.SEED, SEED_TAG + 4, i, j]),
                lambda p: crosscorr.correlation(p[..., 0], p[..., 1]),
            )
            low, high = np.quantile(draws, TAIL)
            table.append(
                {
                    "series": name,
                    "period": period,
                    "n": len(pairs),
                    "r": float(crosscorr.correlation(*pairs.T)),
                    "low": low,
                    "high": high,
                }
            )
    return pl.DataFrame(table)


def own_correlation_of_the_model() -> tuple[float, float, float]:
    """The same correlation in the settlement-window model: the range for the Shanghai average over the
    volumes and the news of `windows`, and the value for its last price of the day."""

    def implied(observer: dict[int, float], weight: float) -> float:
        return sampling.implied_correlation(observer, observer, 1, windows.news(weight))

    averages = [
        implied(windows.shanghai(share), weight)
        for share in windows.NIGHT_SHARES
        for weight in windows.NEWS_WEIGHTS
    ]
    return min(averages), max(averages), implied({windows.DAY[-1]: 1.0}, 1)


def scalars(
    t50: pl.DataFrame,
    t51: pl.DataFrame,
    t52: pl.DataFrame,
    t53: pl.DataFrame,
    t54: pl.DataFrame,
) -> dict[str, object]:
    out: dict[str, object] = {
        "chk_changes_low": t50["change"].min(),
        "chk_changes_high": t50["change"].max(),
        "chk_change_intervals": t50.height,
        "chk_change_with_zero": t50.filter(
            (pl.col("change_low") < 0) & (pl.col("change_high") > 0)
        ).height,
        "chk_peaks_at_one": t50.filter(peak_pre=1, peak_post=1).height,
        "chk_cover_reps": COVER_REPS,
    }
    for name, key, *_ in CHECKS:
        for channel in HEDGES:
            row = t50.filter(channel=channel, check=name).row(0, named=True)
            for part in ("delta_pre", "delta_post", "change"):
                out[f"chk_{channel.lower()}_{key}_{part}"] = row[part]
    out["chk_covers_change"] = t51.filter(interval="Change")["covers"][0]
    out["chk_covers_change_se"] = t51.filter(interval="Change")["se"][0]
    price = t52.filter(check="Target from price changes").row(0, named=True)
    out |= {
        "chk_target_changes": price["target"],
        "chk_target_counted": price["counted"],
        "chk_gain_high": t52["gain_high"].max(),
        "chk_gain_low": t52["gain_low"].min(),
        "chk_rank_gap": (t53["here"] - t53["published"]).abs().max(),
        "chk_rank_inside": t53.filter(
            pl.col("published").is_between(pl.col("low"), pl.col("high"))
        ).height,
        "chk_rank_rows": t53.height,
        "chk_rank_end": config.PALAO_END,
    }
    for row in t54.iter_rows(named=True):
        for part in ("n", "r", "low", "high"):
            key = f"chk_own_{row['series']}_{SHORT[row['period']]}_{part}"
            out[key.lower()] = row[part]
    low, high, last = own_correlation_of_the_model()
    out |= {
        "chk_own_model_lo": low,
        "chk_own_model_hi": high,
        "chk_own_model_last": last,
    }
    return out


def main() -> None:
    frame, t2 = returns.panel_rows(prewar.load_panels()), returns.read_rolls()
    volumes = dict(
        pl.read_parquet(config.DATA_PROCESSED / "sc_usd.parquet")
        .select("date", "volume")
        .iter_rows()
    )
    t50 = checked(frame, t2, volumes)
    brent = signals(frame, t2, "Brent")
    t38 = pl.read_csv(config.TABLES / "T38_matched_contrast.csv")
    base = t38.filter(channel="Brent", period=PRE, mask=BASE, block=config.BLOCK).row(
        0, named=True
    )
    masks = [brent.filter(pl.col("window") == p)[BASE].to_numpy() for p in (PRE, POST)]
    t51 = change_coverage(base["zero"], base["one"], masks)
    t37 = pl.read_csv(config.TABLES / "T37_lag_profile.csv")
    observed = t37.filter(channel="Brent", period=PRE, mask=BASE, lag=1)["r"][0]
    days = pl.read_csv(config.TABLES / "T31_headline_test.csv").filter(
        pl.col("headline")
    )["n_pre"][0]
    t52 = gain_checks(
        pl.read_csv(config.TABLES / "T43_false_gain.csv"),
        observed,
        price_change_correlation(frame, brent),
        days,
    )
    t53 = published(frame, t2)
    t54 = own_correlations(frame, t2)
    for number, name, table in (
        (50, "contrast_checks", t50),
        (51, "change_coverage", t51),
        (52, "false_gain_checks", t52),
        (53, "published_lags", t53),
        (54, "own_correlations", t54),
    ):
        outputs.write_table(number, name, table)
    outputs.update_numbers(scalars(t50, t51, t52, t53, t54))


if __name__ == "__main__":
    main()
