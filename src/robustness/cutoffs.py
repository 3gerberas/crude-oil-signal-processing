"""The main results at the two cutoff dates side by side: T47.

    uv run -m src.run_all --stage cutoffs

The sample was extended after the results to `config.ORIGINAL_CUTOFF` were known (S-002), so the thesis gives both. The
earlier values come from the tables kept in `reports/baseline/tables`, the later ones from the tables of this build. The
matched contrast was not part of the original study: its earlier value is computed here from the rows up to that date.
"""

from __future__ import annotations

import json
from datetime import date
from pathlib import Path

import polars as pl

import config
from core_lib import crosscorr
from src.cointegration import prewar
from src.common import outputs
from src.risk import returns
from src.risk.returns import POST
from src.signals.lag_profile import BASE, arrays, signals

BASELINE = config.ROOT / "reports" / "baseline" / "tables"

#: Name in T47 to the key of `numbers.json` at both dates.
KEYS = {
    "sessions": "desc_n_post",
    "alpha": "head_alpha_post_daily",
    "alpha_se": "head_se_post_daily",
    "z": "head_z_daily",
    "p": "head_p_daily",
    "specs_reject": "head_rejected_daily",
    "specs": "head_specs_daily",
    "rank_daily": "split_rank_post_daily",
    "rank_weekly": "split_rank_post_weekly",
    "shift": "cl_shift_daily",
    "shift_p": "cl_psim_daily",
    "shift_weekly": "cl_shift_weekly",
    "shift_weekly_p": "cl_psim_weekly",
    "band": "tarpost_lam",
    "band_p_out": "tarpost_p_t_out",
    "band_delays": "tarpost_claim_block",
    "band_main_delay": "tarpost_claim_headline_block",
    "ratio": "hedge_brent_post_ratio",
    "effectiveness": "hedge_brent_post_he",
    "hits": "bt_brent_hedged_95_rise_hits",
    "expected": "bt_brent_hedged_95_rise_expected",
}


def roll_checks(tables: Path) -> dict[str, int]:
    """How many of the roll-day checks of T35 reject, and how many there are."""
    rows = pl.read_csv(tables / "T35_review_checks.csv", infer_schema_length=None)
    arms = rows.filter(
        (pl.col("check") == "roll_days")
        & ~pl.col("arm").str.starts_with("none")
        & ~pl.col("arm").str.starts_with("placebo")
    )
    return {"rolls_reject": int(arms["reject"].sum()), "rolls": arms.height}


def common_rejections(first: Path, final: Path) -> tuple[int, int, int]:
    """The daily dollar specifications of T31 estimated at both dates: how many there are, and how many
    reject at each. The orders are chosen on the data, so the full lists differ (S-018)."""
    spec = ["pre_calendar", "transform", "k_ar_diff"]
    old, new = (
        pl.read_csv(tables / "T31_headline_test.csv", infer_schema_length=None)
        .filter(
            (pl.col("frequency") == "Daily")
            & (pl.col("currency") == "USD")
            & ~pl.col("thin_post")
        )
        .select(*spec, "reject")
        for tables in (first, final)
    )
    both = old.join(new, on=spec, suffix="_final")
    return both.height, int(both["reject"].sum()), int(both["reject_final"].sum())


def contrast_until(rows: pl.DataFrame, last: date) -> float:
    """The matched contrast of Brent after the closure on the rows up to `last`."""
    part = rows.filter((pl.col("window") == POST) & (pl.col("date") <= last))
    return float(crosscorr.contrast(crosscorr.matched(*arrays(part, BASE))))


def build(contrast: tuple[float, float]) -> pl.DataFrame:
    """T47: one row per result with its value at the first and at the final cutoff."""
    columns = []
    for tables in (BASELINE, config.TABLES):
        numbers = json.loads((tables / "numbers.json").read_text())
        column = {name: numbers[key] for name, key in KEYS.items()}
        columns.append(column | roll_checks(tables))
    first, final = columns
    first["contrast"], final["contrast"] = contrast
    count, *rejected = common_rejections(BASELINE, config.TABLES)
    for column, value in zip((first, final), rejected, strict=True):
        column |= {"common_reject": value, "common": count}
    return pl.DataFrame(
        [
            {"result": name, "first": float(first[name]), "final": float(final[name])}
            for name in final
        ]
    )


def main() -> None:
    frame, t2 = returns.panel_rows(prewar.load_panels()), returns.read_rolls()
    rows = signals(frame, t2, "Brent")
    cutoffs = (date.fromisoformat(d) for d in (config.ORIGINAL_CUTOFF, config.CUTOFF))
    table = build(tuple(contrast_until(rows, last) for last in cutoffs))
    outputs.write_table(47, "cutoffs", table)
    outputs.update_numbers(
        {"original_cutoff": config.ORIGINAL_CUTOFF}
        | {f"first_{name}": value for name, value, _ in table.iter_rows()}
    )


if __name__ == "__main__":
    main()
