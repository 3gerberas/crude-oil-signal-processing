"""Reproduce the exploratory ET4900 time-domain experiment from the frozen daily panel."""

from pathlib import Path

import numpy as np
import polars as pl

import config
from src.common import outputs, style
from src.risk import returns

from . import validation

HERE = Path(__file__).resolve().parent
LAGS = np.arange(-5, 6)
PERIODS = (returns.PRE, returns.POST)


def pair(x, y, valid, lag):
    """Align x[n] with y[n+lag] on the original grid, then apply validity at both indices."""
    x, y = np.asarray(x, float), np.asarray(y, float)
    valid = np.asarray(valid, bool)
    if x.ndim != 1 or x.shape != y.shape or x.shape != valid.shape:
        raise ValueError("Expected two vectors and one mask on the same grid")
    i = np.arange(max(0, -lag), len(x) - max(0, lag))
    i = i[valid[i] & valid[i + lag]]
    return x[i], y[i + lag]


def coefficient(x, y):
    """Pearson coefficient on each row. Reject degenerate data instead of returning zero."""
    if x.shape[-1] < 3:
        raise ValueError("Fewer than three pairs")
    u = x - x.mean(axis=-1, keepdims=True)
    v = y - y.mean(axis=-1, keepdims=True)
    norm = np.sqrt((u * u).sum(axis=-1) * (v * v).sum(axis=-1))
    if np.any(norm == 0) or not np.isfinite(norm).all():
        raise ValueError("Constant or nonfinite input")
    return (u * v).sum(axis=-1) / norm


def contrast(x, y, valid, seed):
    """Compare +1 to 0 on common anchor dates and resample intact triplets in blocks."""
    i = 1 + np.flatnonzero(valid[1:] & valid[:-1])
    a, b, c = x[i - 1], x[i], y[i]
    zero, one = coefficient(b, c), coefficient(a, c)
    rng = np.random.default_rng(seed)
    n = len(i)
    length = config.BLOCK
    offsets = np.arange(length)
    draws = []
    for j in range(0, config.N_BOOT, 100):
        size = min(100, config.N_BOOT - j)
        starts = rng.integers(n, size=(size, (n + length - 1) // length, 1))
        rows = ((starts + offsets) % n).reshape(size, -1)[:, :n]
        draws.extend(coefficient(a[rows], c[rows]) - coefficient(b[rows], c[rows]))
    lo, hi = np.quantile(draws, [0.05, 0.95])
    return {
        "n": n,
        "zero": zero,
        "one": one,
        "delta": one - zero,
        "low": lo,
        "high": hi,
    }


def trial():
    """Delayed copy of a known finite sequence with no wraparound."""
    rng = np.random.default_rng(config.SEED)
    x = rng.standard_normal(256)
    y = np.r_[np.zeros(2), x[:-2]]
    mask = np.ones(len(x), bool)
    return pl.DataFrame(
        [{"lag": int(k), "r": coefficient(*pair(x, y, mask, k))} for k in LAGS]
    )


def analyze(frame, rolls):
    profiles, comparisons, influences = [], [], []
    for name, (column, _) in returns.HEDGES.items():
        rows = returns.returns(frame, rolls, name)
        fill = frame[column + "_filled"].to_numpy()
        fresh = ~(fill[1:] | fill[:-1])
        for j, period in enumerate(PERIODS):
            where = (rows["window"] == period).fill_null(False).to_numpy()
            group = rows.filter(pl.Series(where))
            x, y = (group[c].to_numpy() for c in ("hedge", "exposure"))
            base = (group["defined"] & ~group["rolled"]).to_numpy()
            for h, (mode, mask) in enumerate(
                (("Base", base), ("Fresh", base & fresh[where]))
            ):
                key = {"channel": name, "period": period, "mode": mode}
                for k in LAGS:
                    a, b = pair(x, y, mask, k)
                    profiles.append(
                        dict(**key, lag=int(k), n=len(a), r=coefficient(a, b))
                    )
                seed = [config.SEED, 37, list(returns.HEDGES).index(name), j, h]
                comparisons.append(dict(**key, **contrast(x, y, mask, seed)))
                influences.append(
                    dict(**key, **validation.deletion(x, y, mask, coefficient))
                )
    return pl.DataFrame(profiles), pl.DataFrame(comparisons), pl.DataFrame(influences)


def plot(table):
    import matplotlib.pyplot as plt

    fig, axes = plt.subplots(1, 2, figsize=(6.7, 2.9), sharey=True)
    for ax, name in zip(axes, returns.HEDGES, strict=True):
        for period, color, marker, line in zip(
            PERIODS, ("#125a83", "#aa4116"), ("o", "s"), ("-", "--"), strict=True
        ):
            sub = table.filter(channel=name, period=period, mode="Base")
            ax.plot(
                sub["lag"],
                sub["r"],
                color=color,
                marker=marker,
                ms=4,
                ls=line,
                label=period,
            )
        ax.set_xticks(LAGS)
        ax.set_title(name + " and Shanghai")
        ax.axhline(0, color="0.25", lw=0.7)
        ax.set_xlabel("Lag k (Shanghai sessions)")
        ax.set_ylim(-0.5, 1)
    axes[0].set_ylabel("Return correlation")
    axes[1].legend(frameon=False, loc="upper left")
    fig.tight_layout()
    return fig


def main():
    style.apply()
    frame = (
        pl.read_parquet(config.DATA_PROCESSED / "panel_daily.parquet")
        .filter(pl.col("complete"))
        .sort("date")
    )
    assert frame["date"].n_unique() == frame.height
    table, comparisons, influences = analyze(frame, returns.read_rolls())
    sizes = (
        comparisons.filter(channel="Brent", mode="Base").select("period", "n").rows()
    )
    for row in comparisons.iter_rows(named=True):
        peak = table.filter(lag=1, **{k: row[k] for k in ("channel", "period", "mode")})
        assert peak.height == 1 and row["n"] == peak["n"][0]
        np.testing.assert_allclose(row["one"], peak["r"][0], atol=1e-12, rtol=0)
    checks = validation.simulate(sizes, coefficient)
    check = trial()
    assert check.sort("r").tail(1)["lag"][0] == 2
    # Reconcile the *signed* zero-lag coefficient with the independent hedge regression.
    t18 = pl.read_csv(config.TABLES / "T18_hedge_ratios.csv", infer_schema_length=None)
    for row in table.filter(mode="Base", lag=0).iter_rows(named=True):
        ref = t18.filter(
            hedge=row["channel"], arm=returns.DROPPED, sample=row["period"]
        )
        assert ref.height == 1 and ref["nobs"][0] == row["n"]
        assert np.isclose(
            row["r"],
            np.sign(ref["ratio"][0]) * np.sqrt(ref["effectiveness"][0]),
            atol=1e-10,
            rtol=0,
        )
    params = {
        "dsp_max_lag": int(LAGS.max()),
        "dsp_draws": config.N_BOOT,
        "dsp_length": config.BLOCK,
        "dsp_seed": config.SEED,
        "dsp_trials": validation.REPS,
    }
    # Keep this edition's outputs separate from the frozen thesis pipeline.
    original = config.TABLES, config.FIGURES
    try:
        config.TABLES, config.FIGURES = HERE / "tables", HERE / "figures"
        outputs.write_table(37, "lags", table)
        outputs.write_table(38, "paired", comparisons)
        outputs.write_table(39, "control", check)
        outputs.write_table(40, "sampling", checks)
        outputs.write_table(41, "influence", influences)
        outputs.write_figure(14, "sampling", validation.calibration_plot(checks))
        outputs.update_numbers(params)
        outputs.write_figure(13, "lags", plot(table))
    finally:
        config.TABLES, config.FIGURES = original


if __name__ == "__main__":
    main()
