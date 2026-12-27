"""The committed tables hold no undefined value beside a result that was read from it."""

import csv
import json
import math
import re

import pytest

import config

TABLES = sorted(config.TABLES.glob("T*.csv"))


def undefined(value: str) -> bool:
    try:
        return not math.isfinite(float(value))
    except ValueError:
        return False


@pytest.mark.parametrize("path", TABLES, ids=lambda p: p.stem)
def test_no_table_holds_an_undefined_number(path):
    """T14, T15 and T16 once held NaN and infinite statistics with a rank or a `false` beside them: the
    weekly window after the closure cannot carry eight lagged changes (S-016). A value that does not
    exist is an empty cell."""
    with path.open(newline="", encoding="utf-8") as f:
        bad = [
            (i, name, value)
            for i, row in enumerate(csv.DictReader(f), 2)
            for name, value in row.items()
            if undefined(value)
        ]
    assert not bad


def is_p_value(name: str) -> bool:
    """Whether a column or key holds a p-value: `p`, `p_...` or `..._p`, with or without a tag after it."""
    return bool(re.search(r"(^|_)p(sim)?(_|$)", name)) and not name.endswith("_pct")


def test_every_published_p_value_lies_in_the_unit_interval():
    """A simulated p-value of 6 was once possible, when infinite draws were counted above the line only (S-028)."""
    checked = 0
    for path in TABLES:
        with path.open(newline="", encoding="utf-8") as f:
            for row in csv.DictReader(f):
                for name, value in row.items():
                    if is_p_value(name) and re.match(r"-?[\d.]", value):
                        p = float(value.removesuffix(" *"))
                        assert 0 <= p <= 1, (path.stem, name, value)
                        checked += 1
    numbers = json.loads((config.TABLES / "numbers.json").read_text())
    quoted = {
        k: v for k, v in numbers.items() if is_p_value(k) and not isinstance(v, str)
    }
    assert all(0 <= v <= 1 for v in quoted.values())
    assert checked > 3000 and len(quoted) > 100


def test_no_published_bootstrap_lost_a_draw():
    """The p-values and intervals of the headline test and of the rolling estimate rest on every draw asked for."""
    for name in ("T31_headline_test", "T34_alpha_rolling"):
        with (config.TABLES / f"{name}.csv").open(newline="", encoding="utf-8") as f:
            counts = {
                int(value)
                for row in csv.DictReader(f)
                for column, value in row.items()
                if "valid" in column and value
            }
        assert counts == {config.N_BOOT}


def test_no_quoted_number_is_undefined():
    numbers = json.loads((config.TABLES / "numbers.json").read_text())
    assert not [
        k for k, v in numbers.items() if isinstance(v, float) and not math.isfinite(v)
    ]


def test_no_decision_stands_beside_a_missing_statistic():
    """An empty statistic must not come with a decision in the same row."""
    for name, statistic, decision in (
        ("T14_split_sample_johansen", "trace", "reject"),
        ("T16_lop_beta_restriction", "lr", "reject"),
    ):
        with (config.TABLES / f"{name}.csv").open(newline="", encoding="utf-8") as f:
            rows = list(csv.DictReader(f))
        assert rows and all(r[statistic] for r in rows if r[decision])
