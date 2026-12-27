"""The two threshold figures: F6, the pre-war spread and its band (THS-48), and F11, the threshold before
and after the closure (D-126).

**F6** is the pre-war spread and its band at every delay, and the threshold against the delay.

One row for each frequency, from T17's headline cell. The left panel is the pre-war spread, with the band
`[-lam, +lam]` of every delay drawn as a pair of thin grey lines and the headline delay's in colour, so
that how much the band moves with the delay is the first thing the figure shows; a point of the spread
beyond the axes is marked at its edge. The right panel is the estimated threshold against the delay: a
hollow marker where the estimate is pinned at the trimming bound (the search could not go further), the
independent 90 per cent interval as a bar and the blocked one as a wider, lighter bar, and an interval that
rests on more than 5 per cent dropped draws dotted. Nothing is picked: every delay of the table is drawn.
"""

from __future__ import annotations

import numpy as np
import polars as pl
from matplotlib.lines import Line2D

import config
from src.common import style

#: Neither a series colour nor a cell colour of `style`: the band is a property of the model.
BAND = "#E69F00"
OTHER = "#999999"
#: F11's mark over a delay that meets the criterion, just above the axes, and the level of the test.
STAR = "#D55E00"
STAR_HEIGHT = 1.04
LINEARITY_LEVEL = 0.05
#: How far beyond the largest threshold the axes reach, so the band and the spread are both seen.
ROOM = 1.5
#: How far beyond the range of the spread the axes reach, so that the triangle marking a point beyond it,
#: which sits on the edge of the range, is not cut in half by the edge of the axes.
EDGE = 1.08


def _spread_panel(ax, dates, z: np.ndarray, head: pl.DataFrame) -> None:
    """The spread with the band of every delay; the headline delay in colour."""
    limit = ROOM * max(head["lam"].max(), float(np.quantile(np.abs(z), 0.995)))
    ax.plot(dates, np.clip(z, -limit, limit), color="#222222", linewidth=0.6, zorder=2)
    for sign, marker in ((1, "^"), (-1, "v")):
        beyond = sign * z > limit
        if beyond.any():
            ax.plot(
                np.array(dates)[beyond],
                np.full(beyond.sum(), sign * limit),
                linestyle="none",
                marker=marker,
                markersize=3,
                color="#222222",
            )
    for row in head.iter_rows(named=True):
        colour, width = (BAND, 1.2) if row["headline_m"] else (OTHER, 0.5)
        for sign in (1, -1):
            ax.axhline(
                sign * row["lam"],
                color=colour,
                linewidth=width,
                zorder=3 if row["headline_m"] else 1,
            )
    ax.set_ylim(-limit * EDGE, limit * EDGE)
    style.flush_x(ax)
    ax.set_ylabel("Spread ($/bbl)")


def _threshold_panel(ax, head: pl.DataFrame) -> None:
    """The threshold against the delay, with both intervals."""
    for row in head.iter_rows(named=True):
        dotted = ":" if row["lam_unreliable"] else "-"
        ax.vlines(
            row["m"] - 0.08,
            row["lam_lo"],
            row["lam_hi"],
            color="#222222",
            linewidth=1.6,
            linestyle=dotted,
        )
        ax.vlines(
            row["m"] + 0.08,
            row["lam_lo_block"],
            row["lam_hi_block"],
            color="#999999",
            linewidth=1.6,
            linestyle=dotted,
        )
        hollow = row["at_bound"]
        ax.plot(
            [row["m"]],
            [row["lam"]],
            marker="o",
            markersize=4.5,
            color=BAND if row["headline_m"] else "#222222",
            markerfacecolor="white"
            if hollow
            else (BAND if row["headline_m"] else "#222222"),
            markeredgewidth=1.0,
            linestyle="none",
            zorder=3,
        )
    ax.set_ylabel("Threshold ($/bbl)")
    ax.set_xticks(head["m"].to_list())
    ax.set_ylim(bottom=0)


def legend_key(headline_m: int) -> list:
    """What the marks mean: the headline delay, an estimate pinned at the trimming bound, the two
    intervals and an interval that rests on dropped draws."""

    def mark(**kwargs):
        return Line2D([], [], linestyle="none", **kwargs)

    return [
        mark(marker="o", color=BAND, label=f"headline delay (m = {headline_m})"),
        mark(marker="o", color="#222222", label="estimate"),
        mark(
            marker="o",
            color="#222222",
            markerfacecolor="white",
            label="pinned at the trimming bound",
        ),
        Line2D(
            [],
            [],
            color="#222222",
            linewidth=1.6,
            label="90% interval, independent draws",
        ),
        Line2D(
            [],
            [],
            color=OTHER,
            linewidth=1.6,
            label=f"90% interval, blocks of {config.BLOCK}",
        ),
        Line2D(
            [],
            [],
            color="#222222",
            linewidth=1.6,
            linestyle=":",
            label="more than 5% dropped draws",
        ),
    ]


def figure_thresholds(table: pl.DataFrame, series: dict) -> object:
    """F6 for the headline cell of each frequency in `table`; `series` maps a frequency to the dates and
    values of its pre-war spread."""
    import matplotlib.pyplot as plt

    frequencies = [f for f in series if f in table["frequency"].to_list()]
    headline = int(table.filter(pl.col("headline_m"))["m"][0])
    fig, axes = plt.subplots(
        len(frequencies),
        2,
        figsize=(6.9, 2.7 * len(frequencies)),
        width_ratios=(2.2, 1.2),
        squeeze=False,
    )
    for (left, right), frequency in zip(axes, frequencies, strict=True):
        head = table.filter(
            pl.col("headline_cell") & (pl.col("frequency") == frequency)
        ).sort("m")
        dates, z = series[frequency]
        _spread_panel(left, dates, np.asarray(z, dtype=float), head)
        _threshold_panel(right, head)
        left.set_title(frequency)
    axes[-1][1].set_xlabel("Delay m (periods)")
    axes[-1][0].set_xlabel("Date")
    fig.tight_layout()
    fig.legend(
        handles=legend_key(headline),
        loc="lower center",
        ncol=3,
        bbox_to_anchor=(0.5, -0.09),
    )
    return fig


def _comparison_panel(
    ax, rows: list[dict], blocks: str, linearity: dict[int, float]
) -> None:
    """The threshold of both windows at every delay with one kind of interval, `blocks` being the
    suffix of its columns, and a star over the delays that meet the criterion for a wider band."""
    for r in rows:
        for side, look, shift in (
            ("pre", style.BEFORE, -0.16),
            ("post", style.AFTER, 0.16),
        ):
            ax.vlines(
                r["m"] + shift,
                r[f"lo_{side}{blocks}"],
                r[f"hi_{side}{blocks}"],
                color=look["color"],
                linewidth=1.8,
                linestyle=":" if r[f"unreliable_{side}"] else "-",
            )
            ax.plot(
                [r["m"] + shift],
                [r[f"lam_{side}"]],
                linestyle="none",
                markersize=4.5,
                **look,
            )
        if r[f"claim{blocks}"]:
            solid = linearity[r["m"]] < LINEARITY_LEVEL
            ax.plot(
                [r["m"]],
                [STAR_HEIGHT],
                transform=ax.get_xaxis_transform(),
                clip_on=False,
                marker="*",
                markersize=8,
                color=STAR,
                markerfacecolor=STAR if solid else "white",
                linestyle="none",
            )
    ax.set_xticks([r["m"] for r in rows], [str(r["m"]) for r in rows])
    ax.set_xlabel("Delay m (days)")
    ax.grid(axis="x", visible=False)


def figure_comparison(
    compared: pl.DataFrame, linearity: dict[int, float], currency: str = "USD"
):
    """F11: the threshold before and after the closure at every delay, from T33 (D-126).

    Independent intervals on the left and blocked ones on the right, on one scale; an interval that
    rests on too many dropped draws is dotted. A star marks a delay that meets the criterion for a wider
    band, solid where the test after the closure also rejects linearity (`linearity`, its p-value by
    delay, from T32). Every delay is drawn and nothing is estimated here.
    """
    import matplotlib.pyplot as plt

    rows = compared.filter(pl.col("currency") == currency).sort("m").to_dicts()
    fig, axes = plt.subplots(1, 2, figsize=(6.9, 3.1), sharey=True)
    for ax, blocks, title in zip(
        axes, ("", "_block"), ("Independent draws", "Block draws"), strict=True
    ):
        _comparison_panel(ax, rows, blocks, linearity)
        ax.set_title(title, pad=16)
    axes[0].set_ylim(bottom=0)
    axes[0].set_ylabel("Threshold ($/bbl)")
    fig.tight_layout()

    def mark(look: dict, label: str, **more):
        return Line2D([], [], linestyle="none", label=label, **(look | more))

    star = {"color": STAR, "marker": "*", "markersize": 8}
    fig.legend(
        handles=[
            mark(style.BEFORE, "before the closure"),
            mark(style.AFTER, "after the closure"),
            Line2D([], [], color="#111111", linestyle=":", label="not reliable"),
            mark(star, "criterion met, linearity rejected"),
            mark(star, "criterion met only", markerfacecolor="white"),
        ],
        loc="lower center",
        ncol=3,
        bbox_to_anchor=(0.5, -0.12),
    )
    return fig
