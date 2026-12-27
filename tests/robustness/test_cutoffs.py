"""T47: the earlier column comes from the kept tables, the later one from this build."""

import json
from datetime import date, timedelta

import numpy as np
import polars as pl

import config
from core_lib import crosscorr
from src.risk.returns import POST, PRE
from src.robustness import cutoffs
from src.signals.lag_profile import BASE


def test_the_contrast_stops_at_the_date_given():
    rng = np.random.default_rng(1)
    x, y = rng.standard_normal((2, 60))
    y[1:] += np.r_[2 * x[:29], np.zeros(30)]
    days = [date(2026, 1, 1) + timedelta(days=i) for i in range(60)]
    rows = pl.DataFrame({"date": days, "hedge": x, "exposure": y}).with_columns(
        pl.lit(True).alias(BASE),
        pl.Series("window", [PRE] * 10 + [POST] * 50),
    )
    ones = np.ones(20, bool)
    wanted = crosscorr.contrast(crosscorr.matched(x[10:30], y[10:30], ones))
    assert cutoffs.contrast_until(rows, days[29]) == float(wanted)
    assert cutoffs.contrast_until(rows, days[-1]) != float(wanted)


def test_each_column_is_read_from_its_own_tables():
    table = cutoffs.build((0.1, 0.2)).rows_by_key("result", named=True, unique=True)
    old = json.loads((cutoffs.BASELINE / "numbers.json").read_text())
    new = json.loads((config.TABLES / "numbers.json").read_text())
    for name, key in cutoffs.KEYS.items():
        assert table[name]["first"] == old[key]
        assert table[name]["final"] == new[key]
    assert (table["contrast"]["first"], table["contrast"]["final"]) == (0.1, 0.2)


def test_the_common_specifications_are_those_of_both_lists(tmp_path):
    def write(name, rows):
        (tmp_path / name).mkdir()
        cells = {"frequency": "Daily", "currency": "USD", "transform": "USD levels"}
        pl.DataFrame(
            [
                cells
                | {"pre_calendar": "kept", "k_ar_diff": k, "reject": r, "thin_post": t}
                for k, r, t in rows
            ]
        ).write_csv(tmp_path / name / "T31_headline_test.csv")
        return tmp_path / name

    first = write("first", [(0, True, False), (1, True, False), (5, True, False)])
    final = write("final", [(0, True, False), (1, False, False), (5, True, True)])
    assert cutoffs.common_rejections(first, final) == (2, 2, 1)


def test_the_roll_day_checks_leave_out_the_headline_and_the_placebo():
    for tables in (cutoffs.BASELINE, config.TABLES):
        assert cutoffs.roll_checks(tables)["rolls"] == 6
