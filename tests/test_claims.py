"""Claims the prose makes about the tables.

A number in the text comes from a key or a table cell, so it follows the data. A statement in words does not. Each check
here recomputes such a statement from the committed tables and makes sure that the text still says it. The build of the
document stops on the shorter ones by itself (`#assert` in the chapters), and those are not repeated here.
"""

from __future__ import annotations

import csv
import inspect
import json
import re

import polars as pl
import pytest

import config
from core_lib import jumps
from src.breaks import breaks, validation_2022
from src.cointegration import johansen
from src.risk import var
from src.tar import tar
from tests.test_repo import read


def table_rows(name: str) -> list[dict]:
    """A committed table under `reports/thesis/tables/`, one dict per row."""
    with open(config.TABLES / name, newline="", encoding="utf-8") as f:
        return list(csv.DictReader(f))


def published() -> dict:
    """The scalars `src.common.outputs` has written, which is a committed file."""
    return json.loads(read("reports/thesis/tables/numbers.json"))


def test_the_ambiguous_unit_root_verdicts_are_the_pattern_the_prose_describes():
    """ch6 says that in every ambiguous case ADF and PP fail to reject, KPSS
    rejects and DF-GLS rejects. That is typed prose about generated data, so the
    committed table is checked against it: a new vintage that produces another
    pattern fails here instead of leaving a sentence that is no longer true.
    """
    ambiguous = [
        r
        for r in table_rows("T06_unit_roots.csv")
        if r["form"] == "level"
        and (r["trend"], r["lag_criterion"]) == ("c", "bic")
        and r["sample"] == "Full"
        and r["verdict"] == "ambiguous"
    ]
    assert ambiguous, "no ambiguous baseline row: the prose paragraph is now wrong"
    for r in ambiguous:
        assert float(r["adf_p"]) >= 0.05 and float(r["pp_p"]) >= 0.05, r["series"]
        assert float(r["kpss_p"]) < 0.05 and float(r["dfgls_p"]) < 0.05, r["series"]


def test_the_lag_order_and_rank_claims_in_the_results_prose_hold():
    """ch6 says the criteria agree on the training window and disagree on the
    full one, that no root lies inside the unit circle, that the headline rank is
    one in both windows under every reading of the correction, that the
    estimates sit a little above the published statistics, and that the second
    full-window statistic is just under its critical value. Each is typed prose
    about generated data, so a new vintage that breaks one fails here and not in
    the manuscript.
    """
    n = published()
    # "both select one lagged difference" on the training window, and "disagree"
    # on the full one, where Schwarz selects none and Akaike two.
    assert n["jo_sic_k_train"] == n["jo_aic_k_train"] == 1
    assert (n["jo_sic_k_full"], n["jo_aic_k_full"]) == (0, 2)
    # "its value for one lagged difference is almost the same", full window, dollars.
    sic = {
        int(r["k_ar_diff"]): float(r["sic"])
        for r in table_rows("T07_lag_selection.csv")
        if (r["transform"], r["window"]) == ("USD levels", "Full")
    }
    assert abs(sic[0] - sic[1]) < 0.01
    # "in no model estimated does a characteristic root lie inside the unit
    # circle": every row of T7, not only the headline.
    assert all(int(r["roots_inside"]) == 0 for r in table_rows("T07_lag_selection.csv"))
    assert n["jo_roots_inside_full"] == n["jo_roots_inside_train"] == 0
    # "two lie close to one ... and a third is clearly outside it", headline VAR.
    for tag in ("full", "train"):
        assert 1 < n[f"jo_min_root_{tag}"] <= n[f"jo_second_root_{tag}"] < 1.1
        assert n[f"jo_third_root_{tag}"] - n[f"jo_second_root_{tag}"] > 0.1
    # "the rank is one" in both windows, unchanged by the correction.
    for tag in ("full", "train"):
        assert n[f"jo_rank_{tag}"] == n[f"jo_rank_ra_{tag}"] == 1
        assert n[f"jo_rank_ra_hr_{tag}"] == 1
        assert n[f"jo_trace_ra_r0_{tag}"] < n[f"jo_trace_r0_{tag}"]
        assert n[f"jo_trace_ra_r1_{tag}"] < n[f"jo_trace_r1_{tag}"]
    # "above them by a small margin", on the training window.
    for tag in ("r0", "r1"):
        assert 0 < n[f"jo_trace_{tag}_train"] - n[f"jo_ffr_trace_{tag}"] < 1
    # "falls only just below its critical value", on the full window.
    assert 0 < n["jo_cv5_r1"] - n["jo_trace_r1_full"] < 1


def test_the_rank_grid_is_the_pattern_the_results_prose_describes():
    """ch6 says that with dollar prices rank one occurs on the training window at
    every order tried and on the full window only with two lagged differences;
    that with logarithms it occurs once, on the full window at the long order the
    Akaike criterion selects; and that every other logarithmic cell gives rank
    two, except the training window at its Akaike order, which gives none.
    """
    rows = [r for r in table_rows("T08_johansen.csv") if r["null"] == "r = 0"]
    rank = {
        (r["transform"], r["window"], int(r["k_ar_diff"])): int(r["rank"]) for r in rows
    }
    aic = {
        (r["transform"], r["window"]): int(r["k_ar_diff"])
        for r in table_rows("T07_lag_selection.csv")
        if r["aic_selected"] == "true"
    }
    log_full, log_train = aic[("Log levels", "Full")], aic[("Log levels", "Training")]
    assert min(log_full, log_train) > 2, "the Akaike orders are no longer 'long'"
    ones = {key for key, value in rank.items() if value == 1}
    assert ones == {
        ("USD levels", "Full", 2),
        ("USD levels", "Training", 0),
        ("USD levels", "Training", 1),
        ("USD levels", "Training", 2),
        ("Log levels", "Full", log_full),
    }
    for (transform, window, k), value in rank.items():
        if transform == "Log levels" and (window, k) != ("Full", log_full):
            assert value == (0 if (window, k) == ("Training", log_train) else 2), (
                window,
                k,
            )
    n = published()
    assert (n["jo_levels_specs"], n["jo_levels_rank1"]) == (6, 4)
    assert (n["jo_logs_specs"], n["jo_logs_rank1"]) == (8, 1)


def test_the_dollar_and_training_window_unit_root_claims_in_the_results_prose_hold():
    """ch6 says that on dollar prices every series is I(1) over the whole
    replication window and over the training weeks, and that in logarithms over
    the training weeks one series is ambiguous: Shanghai SC in yuan, where none of
    the four tests rejects, KPSS included. Each is typed prose about generated
    data, so the counts and that one row are pinned to the sentences.
    """
    n = published()
    assert n["ur_rep_lev_i1"] == n["ur_rep_lev_series"] > 0
    assert n["ur_train_lev_i1"] == n["ur_train_lev_series"] > 0
    assert n["ur_train_log_ambiguous"] == 1
    ambiguous = [
        r
        for r in table_rows("T06_unit_roots.csv")
        if (r["sample"], r["transform"], r["form"])
        == ("Replication training", "log", "level")
        and (r["trend"], r["lag_criterion"]) == ("c", "bic")
        and r["verdict"] == "ambiguous"
    ]
    assert [r["series"] for r in ambiguous] == ["Shanghai SC, CNY"]
    row = ambiguous[0]
    assert all(float(row[f"{t}_p"]) >= 0.05 for t in ("adf", "pp", "dfgls", "kpss"))


def test_the_adjustment_claims_in_the_results_prose_hold():
    """ch6 says that in both windows Shanghai adjusts, with weak exogeneity
    rejected, and Brent and WTI do not, with statistics well below the critical
    value; that the two tests give the same verdict in every dollar cell; that it
    holds in each dollar cell, whose trace test finds one relation in some and two
    on the full window with fewer than two lagged differences; that in logarithms
    neither Brent nor WTI adjusts in any cell and Shanghai adjusts only with no
    lagged difference and at the long Akaike order on the full window, the one
    logarithm cell with a single relation; and that the betas sum to close to
    zero. Each is typed prose about generated data, so a new vintage that breaks
    one fails here and not in the manuscript.
    """
    n = published()
    rows = table_rows("T09_vecm_replication.csv")
    shanghai = "Shanghai SC, USD"
    levels = [r for r in rows if r["transform"] == "USD levels"]
    logs = [r for r in rows if r["transform"] == "Log levels"]
    # "Shanghai adjusts ... weak exogeneity is rejected", both windows, with an
    # estimate in the gate band and a significant t-test.
    for tag in ("full", "train"):
        assert n[f"vecm_lr_sc_{tag}"] > n["vecm_lr_cv5"]
        assert (
            n["vecm_gate_alpha_lo"]
            <= n[f"vecm_alpha_sc_{tag}"]
            <= n["vecm_gate_alpha_hi"]
        )
        assert n[f"vecm_alpha_sc_{tag}"] / n[f"vecm_se_sc_{tag}"] > 1.96
        # "well below it", and "small beside their standard errors".
        for short in ("brent", "wti"):
            assert n[f"vecm_lr_{short}_{tag}"] < n["vecm_lr_cv5"] / 3
            assert abs(n[f"vecm_alpha_{short}_{tag}"]) < n[f"vecm_se_{short}_{tag}"]
        # "close to zero in each case".
        assert abs(n[f"vecm_sum_beta_{tag}"]) < 0.05
    assert abs(n["vecm_ffr_sum_beta"]) < 0.05
    # "In every dollar cell the two give the same verdict", and "in each of the
    # dollar cells" the gate counts are the number of cells.
    assert all(
        (float(r["alpha_p"]) < 0.05) == (float(r["lr_p"]) < 0.05) for r in levels
    )
    assert n["vecm_sc_cells"] == n["vecm_others_cells"] == n["vecm_levels_specs"]
    # "one relation in (jo_levels_rank1) of these cells, and two on the full window
    # with fewer than two lagged differences".
    ranks = {
        (r["window"], int(r["k_ar_diff"])): int(r["johansen_rank"]) for r in levels
    }
    assert ranks == {
        ("Full", 0): 2,
        ("Full", 1): 2,
        ("Full", 2): 1,
        ("Training", 0): 1,
        ("Training", 1): 1,
        ("Training", 2): 1,
    }
    assert sum(v == 1 for v in ranks.values()) == n["jo_levels_rank1"]
    # Logarithms: "neither Brent nor WTI adjusts significantly in any" cell; Shanghai
    # significant in exactly the cells with no lagged difference and the long
    # Akaike order on the full window, which is the one cell with a single
    # relation; "not significant at one and two lagged differences, where the
    # trace test finds two relations, nor at the Akaike order on the training
    # window, where it finds none".
    assert n["vecm_logs_others_cells"] == n["vecm_logs_specs"]
    long_full = max(int(r["k_ar_diff"]) for r in logs if r["window"] == "Full")
    long_train = max(int(r["k_ar_diff"]) for r in logs if r["window"] == "Training")
    assert min(long_full, long_train) > 2
    adjusts = {
        (r["window"], int(r["k_ar_diff"]))
        for r in logs
        if r["series"] == shanghai and float(r["alpha_p"]) < 0.05
    }
    assert adjusts == {("Full", 0), ("Training", 0), ("Full", long_full)}
    assert n["vecm_logs_sc_cells"] == len(adjusts)
    log_ranks = {
        (r["window"], int(r["k_ar_diff"])): int(r["johansen_rank"]) for r in logs
    }
    assert log_ranks[("Full", long_full)] == 1
    assert log_ranks[("Training", long_train)] == 0
    assert all(v == 2 for (w, k), v in log_ranks.items() if k in (0, 1, 2))


def test_the_reconciliation_claims_in_the_results_prose_hold():
    """ch6 says Shanghai adjusts in all the short-sample cells; that the exceptions
    are the one weekly replication-sample cell that keeps 20 April 2020, at every
    fixed order; that removing the day restores Shanghai and silences WTI, while
    keeping it makes WTI adjust; that changing the frequency, the sample or the
    panel convention alone changes no verdict; that WTI adjusts in the daily cells on
    the short sample and both it and Brent in the daily cell that holds the day; and
    that before the day the third calendar repeats the second. Each is typed prose
    about generated data, so a new vintage that breaks one fails here.
    """
    n = published()
    rows = table_rows("T10_alpha_reconciliation.csv")
    sc = "Shanghai SC, USD"
    fixed = {0, 1, 2}
    day_kept = ("Weekly", "Replication", "Nulls preserved")

    def cell(r):
        return (r["frequency"], r["sample"], r["calendar"])

    shanghai = [r for r in rows if r["series"] == sc and int(r["k_ar_diff"]) in fixed]
    distinct = [
        r
        for r in shanghai
        if not (
            r["sample"] == "Early" and r["calendar"] == "Nulls preserved, day dropped"
        )
    ]
    adjusts = [r for r in distinct if float(r["lr_p"]) < 0.05]
    assert n["reconcile_fixed_cells"] == len(distinct)
    assert n["reconcile_sc_fixed"] == len(adjusts)
    early = [r for r in distinct if r["sample"] == "Early"]
    assert n["reconcile_early_fixed"] == len(early)
    assert (
        n["reconcile_early_sc"]
        == len(early)
        == sum(float(r["lr_p"]) < 0.05 for r in early)
    )
    # "The exceptions are one cell, run at three orders".
    failing = {
        (cell(r), int(r["k_ar_diff"])) for r in distinct if float(r["lr_p"]) >= 0.05
    }
    assert failing == {(day_kept, k) for k in fixed}
    # The day is in the exception, and the only other cell that holds it is the daily
    # one on the same sample and calendar.
    holding = {cell(r) for r in rows if r["has_negative_day"] == "true"}
    assert holding == {day_kept, ("Daily", "Replication", "Nulls preserved")}

    def at_headline(series, **where):
        (row,) = [
            r
            for r in rows
            if r["headline"] == "true"
            and r["series"] == series
            and all(r[k] == v for k, v in where.items())
        ]
        return row

    weekly = {"frequency": "Weekly", "sample": "Replication"}
    kept = {**weekly, "calendar": "Nulls preserved"}
    dropped = {**weekly, "calendar": "Nulls preserved, day dropped"}
    # "WTI ... appears to adjust significantly"; "WTI no longer adjusts".
    assert float(at_headline("WTI", **kept)["lr_p"]) < 0.05
    assert float(at_headline("WTI", **dropped)["lr_p"]) >= 0.05
    assert float(at_headline(sc, **dropped)["lr_p"]) < 0.05
    assert float(at_headline(sc, **kept)["lr_p"]) >= 0.05
    assert n["reconcile_p_sc_wk_kept"] == pytest.approx(
        float(at_headline(sc, **kept)["lr_p"])
    )
    # "changes the verdict in none of N pairs ... for each".
    assert (
        n["reconcile_pairs_frequency"]
        == n["reconcile_pairs_sample"]
        == n["reconcile_pairs_padding"]
    )
    assert (
        n["reconcile_flips_frequency"]
        == n["reconcile_flips_sample"]
        == n["reconcile_flips_padding"]
        == 0
    )
    assert n["reconcile_flips_day"] == len(failing) == 3
    # "WTI adjusts in the two daily cells on the short sample ... and in the two cells on the
    # replication sample that hold the day"; Brent in one short daily cell, and just above the
    # line in the other and in the daily cell that holds the day.
    for calendar in ("Forward-filled", "Nulls preserved"):
        early_daily = {"frequency": "Daily", "sample": "Early", "calendar": calendar}
        assert float(at_headline("WTI", **early_daily)["lr_p"]) < 0.05
    daily_kept = {
        "frequency": "Daily",
        "sample": "Replication",
        "calendar": "Nulls preserved",
    }
    assert 0.05 < float(at_headline("Brent", **daily_kept)["lr_p"]) < 0.06
    assert float(at_headline("WTI", **daily_kept)["lr_p"]) < 0.05
    brent = {
        c: float(
            at_headline("Brent", frequency="Daily", sample="Early", calendar=c)["lr_p"]
        )
        for c in ("Forward-filled", "Nulls preserved")
    }
    assert brent["Nulls preserved"] < 0.05 < brent["Forward-filled"] < 0.06
    # "Neither Brent nor WTI adjusts significantly in N of the M cells".
    headline_cells = {
        cell(r)
        for r in rows
        if r["headline"] == "true"
        and not (
            r["sample"] == "Early" and r["calendar"] == "Nulls preserved, day dropped"
        )
    }
    quiet = sum(
        all(
            float(at_headline(s, frequency=f, sample=sm, calendar=c)["lr_p"]) >= 0.05
            for s in ("Brent", "WTI")
        )
        for f, sm, c in headline_cells
    )
    assert n["reconcile_cells"] == len(headline_cells)
    assert n["reconcile_others_cells"] == quiet
    # "Before 2020 the last two are the same rows".
    for frequency in ("Daily", "Weekly"):
        pair = [
            [
                r["alpha"]
                for r in rows
                if r["frequency"] == frequency
                and r["sample"] == "Early"
                and r["calendar"] == calendar
                and r["headline"] == "true"
            ]
            for calendar in ("Nulls preserved", "Nulls preserved, day dropped")
        ]
        assert pair[0] == pair[1] and pair[0]


def test_the_reconciliation_checks_claims_in_the_results_prose_hold():
    """ch6 says: Shanghai is significant at 5 per cent in every Di-setting test at
    rank two and the other two series in none, on the same number of rows as T10's
    short daily padded cell; that leaving out each week leaves it significant only
    for the negative day's, and that no other week lifts its coefficient above
    the one quoted; that the dummies leave Shanghai significant and the other two
    not; that WTI's coefficient is above one and its weight in the vector more
    negative with the day; and the rank counts, which add up to the distinct runs.
    """
    n = published()
    checks = table_rows("T23_alpha_robustness.csv")
    t10 = table_rows("T10_alpha_reconciliation.csv")
    sc, others = "Shanghai SC, USD", ("Brent", "WTI")

    di = [r for r in checks if r["check"] == "Di setting" and r["rank"] == "2"]
    assert {int(r["k_ar_diff"]) for r in di} == {0, 1, 2, 3}
    assert all(float(r["lr_p"]) < 0.05 for r in di if r["series"] == sc)
    assert all(float(r["lr_p"]) >= 0.05 for r in di if r["series"] in others)
    daily_padded = {
        r["nobs"]
        for r in t10
        if (r["frequency"], r["sample"], r["calendar"])
        == ("Daily", "Early", "Forward-filled")
    }
    assert daily_padded == {str(int(n["reconcile_di_n"]))}

    loo = [r for r in checks if r["check"] == "leave one out"]
    significant = [r for r in loo if float(r["lr_p"]) < 0.05]
    assert [r["dropped_date"] for r in significant] == [n["wti_negative_settlement"]]
    kept_weeks = [
        r
        for r in t10
        if (r["frequency"], r["sample"], r["calendar"])
        == ("Weekly", "Replication", "Nulls preserved")
        and r["headline"] == "true"
        and r["series"] == sc
    ]
    assert len(loo) == int(kept_weeks[0]["nobs"]) == n["reconcile_n_wk_kept"]
    assert (
        max(float(r["alpha"]) for r in loo if r not in significant)
        == n["reconcile_loo_alpha_other_max"]
    )

    dummy = [r for r in checks if r["check"] == "impulse dummy"]
    assert all(float(r["lr_p"]) < 0.05 for r in dummy if r["series"] == sc)
    assert all(float(r["lr_p"]) >= 0.05 for r in dummy if r["series"] in others)

    assert n["reconcile_alpha_wti_wk_kept"] > 1
    assert n["reconcile_beta_wti_wk_kept"] < n["reconcile_beta_wti_wk_dropped"] < 0

    pairs = [n[f"reconcile_rank_{r}_pairs"] for r in (1, 2, 3)]
    assert sum(pairs) == n["reconcile_specs"]
    assert n["reconcile_rank1_fixed_sc"] == n["reconcile_rank1_fixed"]
    assert n["reconcile_cells_sc_all"] == n["reconcile_cells"] - 1
    ranks = {
        (r["frequency"], r["sample"], r["calendar"]): r["johansen_rank"]
        for r in t10
        if r["headline"] == "true" and r["series"] == sc
    }
    early_trimmed = {
        (f, "Early", "Nulls preserved, day dropped") for f in ("Daily", "Weekly")
    }
    shown = [v for k, v in ranks.items() if k not in early_trimmed]
    assert shown.count("1") == n["reconcile_rank1_cells"]


def test_the_arm_and_inference_claims_in_the_results_prose_hold():
    """ch6 says: in logarithms every run on the short sample and every daily run is
    significant and the exceptions are weekly replication-sample runs; in yuan the
    exceptions are runs of the day-bearing weekly cell and of the weekly short-sample
    cell with our calendar below two lagged differences; at three lagged differences
    the day-bearing cell splits as at the others; the bootstrap with independent
    resampling gives the chi-squared verdict in every cell, with larger p-values in the
    weekly cells, and the block length sets a larger median than independent
    resampling in every cell. Each is typed prose about generated data.
    """
    n = published()
    rows = table_rows("T23_alpha_robustness.csv")
    ours, _, trimmed = (
        "Nulls preserved",
        "Forward-filled",
        "Nulls preserved, day dropped",
    )

    def significant(r):
        return float(r["lr_p"]) < 0.05

    logs = [
        r
        for r in rows
        if r["check"] == "logarithms" and r["series"] == "Shanghai SC, USD"
    ]
    failing = [r for r in logs if not significant(r)]
    assert len(logs) == n["reconcile_logs_runs"]
    assert len(logs) - len(failing) == n["reconcile_logs_sc"]
    assert {(r["frequency"], r["sample"]) for r in failing} == {
        ("Weekly", "Replication")
    }
    assert all(r["sample"] != "Early" and r["frequency"] != "Daily" for r in failing)

    yuan = [
        r for r in rows if r["check"] == "yuan" and r["series"] == "Shanghai SC, CNY"
    ]
    failing = [r for r in yuan if not significant(r)]
    assert len(yuan) == n["reconcile_yuan_runs"]
    assert len(yuan) - len(failing) == n["reconcile_yuan_sc"]
    day_cell = {(r["frequency"], r["sample"], r["calendar"]) for r in failing} >= {
        ("Weekly", "Replication", ours)
    }
    short_cell = [
        r
        for r in failing
        if (r["frequency"], r["sample"], r["calendar"]) == ("Weekly", "Early", ours)
    ]
    assert day_cell and short_cell
    assert all(int(r["k_ar_diff"]) < 2 for r in short_cell)
    assert all(
        (r["frequency"], r["sample"], r["calendar"])
        in {("Weekly", "Replication", ours), ("Weekly", "Early", ours)}
        for r in failing
    )

    k3 = {
        (r["calendar"], r["series"]): float(r["lr_p"])
        for r in rows
        if r["check"] == "order three"
    }
    assert k3[(ours, "Shanghai SC, USD")] >= 0.05 > k3[(trimmed, "Shanghai SC, USD")]
    assert k3[(ours, "WTI")] < 0.05 <= k3[(trimmed, "WTI")]

    boot = [r for r in rows if r["check"] == "bootstrap"]
    assert len(boot) == n["reconcile_boot_cells"]
    assert all(
        (float(r["boot_p_iid"]) < 0.05) == (float(r["lr_p"]) < 0.05) for r in boot
    )
    assert sum(float(r["boot_p"]) < 0.05 for r in boot) == n["reconcile_boot_sig"]
    assert n["reconcile_boot_sig"] < n["reconcile_boot_iid_sig"]
    weekly = [r for r in boot if r["frequency"] == "Weekly" and float(r["lr_p"]) < 0.05]
    assert all(float(r["boot_p_iid"]) > float(r["lr_p"]) for r in weekly)
    assert all(float(r["boot_med"]) > float(r["boot_med_iid"]) for r in boot)
    assert n["reconcile_boot_draws"] == config.N_BOOT
    assert n["reconcile_boot_block"] == config.BLOCK
    weekly_kept = next(
        r
        for r in boot
        if (r["frequency"], r["sample"], r["calendar"])
        == ("Weekly", "Replication", ours)
    )
    assert n["reconcile_boot_iid_p_kept"] == pytest.approx(
        float(weekly_kept["boot_p_iid"])
    )

    res = [r for r in rows if r["check"] == "residuals"]
    assert len(res) == n["reconcile_resid_series"]
    assert sum(float(r["lb_p"]) < 0.05 for r in res) == n["reconcile_resid_lb"]
    assert sum(float(r["arch_p"]) < 0.05 for r in res) == n["reconcile_resid_arch"]


def prose(*names: str) -> str:
    """The source of the chapters on one line, without comments and build checks."""
    kept = [
        line
        for name in names
        for line in read(f"reports/thesis/{name}.typ").splitlines()
        if not line.lstrip().startswith(("//", "assert(", "#assert("))
    ]
    return " ".join(" ".join(kept).split())


def says(text: str, *claims: str) -> None:
    """Fail on the first claim that the text no longer makes."""
    for claim in claims:
        assert claim in text, f"the text no longer says: {claim}"


def test_every_key_the_manuscript_reads_is_published():
    """`src.run_all` resolves the keys of `#num`. The chapters also read `nums` and helpers of their own, so all of these
    forms are resolved here."""
    nums = published()
    form = re.compile(
        r'nums\.(?!at\b|keys\b|pairs\b)(\w+)|(?:nums\.at|num|cnt|fx|longdate|in-words)\("(\w+)"'
    )
    for path in sorted(config.THESIS.glob("*.typ")):
        text = "\n".join(
            line
            for line in path.read_text(encoding="utf-8").splitlines()
            if not line.lstrip().startswith("//")
        )
        keys = {a or b for a, b in form.findall(text)}
        missing = {k for k in keys if k not in nums and not k.endswith("_")}
        assert not missing, f"{path.name} reads keys that do not exist: {missing}"


def test_the_unqualified_claims_in_the_integration_order_prose_hold():
    """Appendix B says "all" of the first differences are stationary, "all" of the replication combinations are I(1), that
    Zivot-Andrews rejects in none, and that one verdict changes with the Akaike criterion."""
    n = published()
    assert n["ur_diff_i0"] == n["ur_diff_total"]
    assert n["ur_rep_spec_i1"] == n["ur_rep_spec_rows"]
    assert n["ur_za_rejects"] == 0
    assert n["ur_own_i1"] == n["ur_changed_under_aic"] == n["ur_own_i1_marginal"] == 1
    assert n["ur_changed_under_trend"] > 0


def test_the_estimates_before_the_closure_are_described_as_the_table_shows_them():
    """Section 4.2.6: Shanghai responds in every daily row and, on weekly data, only without the negative day; Brent and
    WTI respond in the daily headline model that keeps it. The two tests of a coefficient agree everywhere."""
    says(
        prose("ch6"),
        "On daily data a gain of zero is rejected for Shanghai in every row of the table",
        "On weekly data the answer depends on a single day",
        "In the daily headline model it is rejected for Brent and WTI as well when that day is kept",
        "The single relation of the model is therefore an assumption",
    )
    rows = [
        r for r in table_rows("T22_vecm_prewar.csv") if r["headline"].lower() == "true"
    ]
    assert {r["transform"] for r in rows} == {"USD levels"} and len(rows) == 12
    for r in rows:
        assert (float(r["lr_p"]) < 0.05) == (float(r["alpha_p"]) < 0.05)
    responds = {
        (r["frequency"], r["calendar"] == "Nulls preserved", r["series"].split()[0])
        for r in rows
        if float(r["lr_p"]) < 0.05
    }
    assert responds == {
        ("Daily", True, "Brent"),
        ("Daily", True, "Shanghai"),
        ("Daily", True, "WTI"),
        ("Daily", False, "Shanghai"),
        ("Weekly", True, "WTI"),
        ("Weekly", False, "Shanghai"),
    }


def test_the_break_dates_are_described_as_the_tables_show_them():
    """Section 4.5 and Appendix B: which breaks are roll dates, which trimming sees the closure, and how the Shanghai
    rolls after it moved the level."""
    nums = published()
    says(
        prose("ch6", "appb"),
        "is a roll date of both the Brent and the Shanghai contracts",
        "is the day of the negative WTI price",
        "seven raised the level and two lowered it",
        "The rise at the closure is larger than every rise among them",
        "the gap once fell by almost as much as it rose at the closure",
    )
    daily = nums["bp_head_daily_t05_dates"].split(",")
    weekly = nums["bp_head_weekly_t05_dates"].split(",")
    rolls = table_rows("T02_roll_dates.csv")
    for series in ("BZ=F", "SC"):
        assert any(r["series"] == series and r["roll_date"] == daily[0] for r in rolls)
    assert weekly[1] == config.WTI_NEGATIVE_SETTLEMENT
    bp = [
        r for r in table_rows("T25_break_comparison.csv") if r["method"] == "Bai-Perron"
    ]
    last = {}
    for r in bp:
        cell = (r["trim"], r["frequency"], r["calendar"], r["currency"])
        last[cell] = max(last.get(cell, ""), r["break_date"])
    # Only the finest trimming can place a break after the closure, and there every cell does.
    assert len(last) == 24
    assert all((c[0] == "0.05") == (d > config.BREAK) for c, d in last.items())
    gaps = [
        float(r["roll_gap_pct"])
        for r in rolls
        if r["series"] == "SC" and r["roll_date"] > config.BREAK
    ]
    assert len(gaps) == nums["cc_rolls_after"] == 9
    assert (sum(g > 0 for g in gaps), sum(g < 0 for g in gaps)) == (7, 2)
    for tag in ("daily", "weekly"):
        assert nums[f"bp_spread_{tag}_wti"] >= nums[f"bp_spread_{tag}_sc"]


def test_the_2022_validation_is_described_as_the_tables_show_it():
    """Appendix B.6: what the searches find near the invasion of Ukraine, and what of the published baseline is
    reproduced."""
    says(
        prose("appb"),
        "among them every daily cell in yuan",
        "No specification dates a break within",
        "That lag was found by searching for the one that reproduces their level statistics",
        "because they are those for series without a linear trend",
    )
    t13 = table_rows("T13_validation_dates.csv")
    bp = [r for r in t13 if r["method"] == "Bai-Perron"]

    def cell(frequency: str) -> dict:
        return {
            r["trim"]: r
            for r in bp
            if (r["frequency"], r["calendar"], r["currency"])
            == (frequency, "Nulls preserved", "USD")
        }

    daily = cell("Daily")
    for trim in ("0.15", "0.1"):
        assert daily[trim]["holds"] == "true" and daily[trim]["near"] == "true"
    assert daily["0.15"]["distance_days"] == daily["0.1"]["distance_days"]
    assert daily["0.05"]["near"] == "false"
    weekly = cell("Weekly")
    assert len(weekly) == 3 and all(r["near"] == "false" for r in weekly.values())
    yuan = [r for r in bp if r["frequency"] == "Daily" and r["currency"] == "CNY"]
    assert len(yuan) == 6 and all(r["near"] == "true" for r in yuan)
    gh = [r for r in t13 if r["method"] == "Gregory-Hansen"]
    assert len(gh) == 4 and all(float(r["near_share"]) == 0 for r in gh)

    assert (validation_2022.LAGS, validation_2022.JOHANSEN_LAGS) == (7, 2)
    assert validation_2022.PUBLISHED_SAMPLE["before"] == 1514
    assert validation_2022.PUBLISHED_SAMPLE["after"] == 939
    trace = [
        r
        for r in table_rows("T30_validation_replication.csv")
        if r["table"] == "Table 3" and r["grid"] == "false"
    ]
    for quantity, verdict in (("trace", "true"), ("5% critical value", "false")):
        found = {r["reproduced"] for r in trace if r["quantity"] == quantity}
        assert found == {verdict}, quantity


def test_the_comparison_of_the_gains_is_described_as_the_tables_show_it():
    """Section 4.4: what the headline test says, which specifications reject, and what the two gaps have in common."""
    says(
        prose("ch6"),
        "A fall is not established",
        "all with fewer lagged changes than the headline",
        "The gap after the closure is thus almost entirely Brent against WTI",
        "The rank is not used as evidence for or against a lost relation",
        "so a short sample can miss a relation that is there",
        'the gain is smaller after the closure in all #num("head_specs_daily") specifications of @fig-alpha-compare',
    )
    nums = published()
    for key in (
        "head_p_daily",
        "head_boot_p_daily",
        "head_boot_p_iid_daily",
        "head_alpha_post_lr_p_daily",
        "head_common_p_daily",
        "head_p_cny_daily",
    ):
        assert nums[key] > 0.05, key
    for key in (
        "head_rejected_weekly",
        "head_rejected_cny_daily",
        "head_rejected_cny_weekly",
    ):
        assert nums[key] == 0, key
    daily = [
        r
        for r in table_rows("T31_headline_test.csv")
        if r["currency"] == "USD" and r["frequency"] == "Daily"
    ]
    assert len(daily) == nums["head_specs_daily"]
    rejecting = [r for r in daily if r["reject"] == "true"]
    assert len(rejecting) == nums["head_rejected_daily"]
    assert all(int(r["k_ar_diff"]) < 2 for r in rejecting)
    held = [r for r in daily if r["reject_c"] == "true"]
    assert held and all(int(r["k_ar_diff"]) < 2 for r in held)
    assert all(r["pre_calendar"] == "Nulls preserved, day dropped" for r in held)
    head = next(r for r in daily if r["headline"] == "true")
    assert float(head["beta_sc_pre"]) < -0.2 and abs(float(head["beta_sc_post"])) < 0.1
    assert nums["head_half_life_lo_post_daily"] <= nums["head_half_life_hi_pre_daily"]
    assert nums["head_half_life_lo_pre_daily"] <= nums["head_half_life_hi_post_daily"]


def test_the_rolling_gains_are_described_as_the_table_shows_them():
    """Section 4.4.2: the last window is the period after the closure, and its estimate lies within the earlier range."""
    says(
        prose("ch6"),
        "the latest estimate lies within that variation",
        "cannot be used to test for a trend",
        "In so short a window a real fall cannot be distinguished from the variation that is there without one",
    )
    nums = published()
    rows = table_rows("T34_alpha_rolling.csv")
    last = rows[-1]
    before = [r for r in rows if r["straddles_break"] == "false" == r["after_break"]]
    assert last["after_break"] == "true"
    assert len(before) == nums["rolling_prewar_windows"]
    for arm in ("own", "fixed"):
        alphas = [float(r[f"alpha_{arm}"]) for r in before]
        assert min(alphas) < float(last[f"alpha_{arm}"]) < max(alphas)
        assert float(last[f"lo_{arm}"]) <= nums["head_alpha_pre_daily"]
        assert nums["head_alpha_pre_daily"] <= float(last[f"hi_{arm}"])
    assert nums["rolling_last_alpha"] == pytest.approx(
        nums["head_alpha_post_daily"], rel=1e-6
    )


def test_the_comparison_method_is_what_the_stages_do():
    """Sections 3.7 to 3.9 describe the comparison: descriptive ranks after the closure, bootstrap checks on the headline
    cells, the earlier weights in every row, and no weekly threshold after the closure."""
    says(
        prose("ch5"),
        "is not described as a fragmentation of the market unless the threshold model also finds",
        "The rule has a blind spot",
        "The comparison is therefore repeated with the weights of the earlier period in both",
        "The model is not estimated on the few weekly rows after the closure",
        "The text says that the band widened only if the intervals of the two periods do not overlap",
    )
    t14 = table_rows("T14_split_sample_johansen.csv")
    assert {r["currency"] for r in t14} == {"USD", "CNY"}
    for r in t14:
        assert (r["descriptive"] == "true") == (r["window"] == "Post-break")
    t31 = table_rows("T31_headline_test.csv")
    headline = [r for r in t31 if r["headline"] == "true"]
    assert {r["k_ar_diff"] for r in headline} == {"2"}
    assert {r["pre_calendar"] for r in headline} == {"Nulls preserved"}
    assert all((r["boot_p"] != "") == (r["headline"] == "true") for r in t31)
    assert all(r["alpha_post_c"] != "" for r in t31)
    assert {r["df"] for r in table_rows("T16_lop_beta_restriction.csv")} == {"2"}
    t32 = table_rows("T32_tar_postbreak.csv")
    assert {r["frequency"] for r in t32} == {"Daily"}
    for r in t32:
        assert (r["lam_lo"] != "") == r["arm"].startswith("Pre-war relation")
    nums = published()
    assert nums["tarpost_weekly_outer_min"] <= 0.15 * nums["tarpost_weekly_nobs"]


def test_the_band_before_the_closure_is_described_as_the_table_shows_it():
    """Appendix B.7.1: a band is found at every delay, the regimes differ at the headline delay, and the estimate is
    pinned at the bound of the search."""
    says(
        prose("appb"),
        "This reading depends on the delay",
        "so the trimming rule decides it",
        "The spread itself is ambiguous under the unit-root rule",
    )
    head = [r for r in table_rows("T17_tar_prewar.csv") if r["headline_cell"] == "true"]
    assert all(float(r["p_sup_wald"]) < 0.05 for r in head)
    nums = published()
    for frequency in ("Daily", "Weekly"):
        first = next(
            r for r in head if r["frequency"] == frequency and r["headline_m"] == "true"
        )
        assert float(first["p_t_in"]) >= 0.05 > float(first["p_t_out"])
        tag = frequency.lower()
        assert nums[f"tar_{tag}_t_out_sig"] < nums[f"tar_{tag}_delays"]
    daily = next(
        r for r in head if r["frequency"] == "Daily" and r["headline_m"] == "true"
    )
    assert daily["at_bound"] == "true"
    assert nums["tar_ambiguous_cells"] == nums["tar_cells"]


def test_the_wider_band_is_described_with_its_limits():
    """Section 4.6 and Appendix B.7.2: the rule is met at the headline delay in dollars, a return from outside is not
    detected there, and in yuan no observation lies below the band where the rule is met on blocks."""
    says(
        prose("ch6"),
        "The rule for a wider band is therefore met at this delay",
        "but it does not differ significantly from zero",
        'A return from outside is detected at #num("tarpost_t_out_sig") delays',
        "it is not a measured cost of trade",
    )
    says(
        prose("appb"),
        "The return from outside the band is not established",
        "At each of these the lower outer regime is empty",
    )
    nums = published()
    assert nums["tarpost_higher"] == nums["tarpost_delays"]
    assert nums["tarpost_cny_higher"] == nums["tarpost_cny_delays"]
    assert nums["tarpost_claim_headline"] == nums["tarpost_claim_headline_block"] == 1
    assert nums["first_band_main_delay"] == 0
    assert nums["tarpost_cny_claim_block"] < nums["tarpost_claim_block"]
    fits = {
        (r["currency"], r["m"]): r
        for r in table_rows("T32_tar_postbreak.csv")
        if r["arm"] == "Pre-war relation, centred at zero"
    }
    rule = {
        (r["currency"], r["m"])
        for r in table_rows("T33_tar_comparison.csv")
        if r["claim_block"] == "true"
    }
    returns = {k for k, r in fits.items() if float(r["p_t_out"]) < 0.05}
    banded = {k for k, r in fits.items() if float(r["p_sup_wald"]) < 0.05}
    assert {m for c, m in returns if c == "USD"} == {"6", "8", "9"}
    assert {k for k in rule & returns & banded if k[0] == "USD"} == {("USD", "8")}
    assert fits["USD", "8"]["n_low"] == "6"
    assert {m for c, m in rule if c == "CNY"} == {"1", "3", "8"}
    assert {fits["CNY", m]["n_low"] for m in ("1", "3", "8")} == {"0"}


def test_the_review_of_the_headline_test_is_described_as_the_table_shows_it():
    """Section 4.4.1 and Appendix B.5: which checks reject, what the roll days do, and what the residuals say."""
    nums = published()
    rows = table_rows("T35_review_checks.csv")
    z_crit = 1.6449
    assert nums["review_lb_pre_headline"] < 0.05
    assert nums["review_resid_clean"] == 1 and nums["review_resid_clean_rejects"] == 0
    assert nums["review_main_z"] < z_crit and nums["review_split_z_max"] < z_crit
    split = [r for r in rows if r["check"] == "split_date" and r["reject"] == "true"]
    assert split and all(r["k_ar_diff"] != "2" for r in split)
    rejects = {a for a in "abcd" if nums[f"review_roll_{a}_z"] > z_crit}
    assert rejects == {"a", "b", "d"}
    assert nums["review_roll_held_z"] < z_crit
    pre = {
        a: nums[f"review_roll_{a}_alpha_pre"] for a in ("none", *"abcd", "held", "gaps")
    }
    assert abs(pre["a"] - pre["none"]) < 0.005
    assert pre["c"] < 0.6 * pre["none"] and pre["gaps"] < 0
    assert 0 < nums["review_placebo_spike_draws"] < nums["review_placebo_draws"]
    assert nums["review_share_num_sc"] > 3 * nums["review_share_rows_sc"]
    white = sum(float(r["z_white"]) > z_crit for r in rows if r["check"] == "residuals")
    assert white == nums["review_resid_rejects_white"] < nums["head_rejected_daily"]
    says(
        prose("ch6"),
        "With dummies on Shanghai's roll days only, it does not",
        "At the earlier cutoff none of these six variants rejected",
    )
    says(
        prose("appb"),
        "With dummies on Shanghai's roll days alone it does not",
        "The adjustment before the closure is then not positive",
        "Ljung and Box, ten lags",
    )


def test_the_software_and_the_stated_settings_match_the_repository():
    """The methods and Appendix A type these settings and versions."""
    methods, appendix = prose("ch5"), prose("appa", "appa_code")
    locked = dict(
        re.findall(
            r'name = "([^"]+)"\nversion = "([^"]+)"',
            (config.ROOT / "uv.lock").read_text(),
        )
    )
    packages = "Polars NumPy SciPy statsmodels arch Matplotlib akshare yfinance"
    for name in packages.split():
        assert f"[{name}], [{locked[name.lower()]}]" in appendix, name
    python = (config.ROOT / ".python-version").read_text().strip()
    says(appendix, f"[Python], [{python}]")
    says(
        methods,
        f"one fixed seed, {config.SEED},",
        "is chosen between zero and eight by the SIC",
        "up to five breaks",
        "The share is set to 15, 10 and 5 percent",
        "between the 10th and the 90th percentile",
        "estimated from the empirical returns at 95 and 99 percent",
        "is 4, 8 or 20 sessions",
        "holds 30, 50 or 70 percent of the volume",
        "is one, three or six times that of the other hours",
        "zero, one, two and four times that of the signal",
    )
    assert johansen.MAXLAGS == 8 and breaks.BP_MAX_BREAKS == 5
    assert sorted(breaks.BP_TRIMS) == [0.05, 0.10, 0.15] and tar.TRIM == 0.10
    assert tuple(var.LEVELS) == (0.95, 0.99)
    gain = table_rows("T43_false_gain.csv")
    assert {float(r["half_life"]) for r in gain} == {4, 8, 20}
    windows = table_rows("T42_settlement_windows.csv")
    assert {float(r["news_weight"]) for r in windows} == {1, 3, 6}
    reference = (
        inspect.signature(jumps.detect_jump_near).parameters["reference"].default
    )
    says(
        appendix,
        f"the {reference} trading days before the search window and the {reference} after it",
    )


def test_the_choices_made_after_the_results_are_disclosed():
    """The longer sample, the lag analysis, the count of wide gaps, the comparison with volatility and the buyer's losses
    came after results were known. The abstract, the methods, the results, the Conclusion and Appendix A say so."""
    says(prose("main"), "after the first results were known", "both dates are reported")
    says(
        prose("ch4"),
        "This was decided after the results to",
        "A second look at the same question is weaker evidence than its $p$-values suggest",
        "It is therefore exploratory",
    )
    says(prose("ch6"), "These shares were computed after the other results were known")
    says(
        prose("ch7"),
        "The decision to extend the data was taken after the first column was known",
        "after the other results were known",
        "a second look at the data also gives chance a second opportunity",
    )
    says(prose("ch8"), "*Choices made after results were known.*")
    says(prose("appa"), "*Added after earlier estimates were known.*")


def test_seven_lagged_changes_reject_only_at_the_later_cutoff():
    """The order that is not in the table of specifications: its first p-value stays just above 5 percent."""
    first = pl.read_csv(
        config.ROOT / "reports" / "baseline" / "tables" / "T31_headline_test.csv",
        infer_schema_length=None,
    ).filter(
        frequency="Daily",
        currency="USD",
        transform="USD levels",
        pre_calendar="Nulls preserved",
        k_ar_diff=7,
    )
    final = pl.read_csv(
        config.TABLES / "T35_review_checks.csv", infer_schema_length=None
    ).filter(check="split_date", arm="shift +0", k_ar_diff=7)
    assert first.height == final.height == 1
    assert final["p"][0] < 0.05 < first["p"][0] < 0.051
    says(
        prose("ch7"),
        "the test narrowly failed to reject at the first date and rejects at the second",
    )


def test_the_settlement_times_are_given_their_share_of_the_result():
    """The central qualification: the false gain of the planned rule ends below the estimate, other rules almost reach it,
    and daily prices do not identify the share of the clocks. The guess that it is "possibly most" of the gain was
    withdrawn (S-019) and may not return."""
    nums = published()
    assert 0 < nums["fg_gain2_lo"] < nums["fg_gain2_hi"] < nums["head_alpha_pre_daily"]
    assert (
        nums["head_alpha_pre_daily"] - nums["fg_gain2_hi"] < nums["head_se_pre_daily"]
    )
    assert nums["fg_gain2_hi"] < nums["chk_gain_high"] < nums["head_alpha_pre_daily"]
    says(
        prose("ch6"),
        "only if the range includes it. It does not, but it ends less than one standard error below the estimate",
    )
    says(prose("ch7"), "Daily prices do not identify the share of the settlement times")
    says(prose("ch8"), "Daily prices do not identify how much of the estimate comes")
    for path in sorted(config.THESIS.glob("*.typ")):
        assert "possibly most" not in prose(path.stem), path.name
    assert nums["head_alpha_pre_daily"] - nums["chk_gain_high"] < 0.0005
    says(prose("ch7"), "practically reaches the estimate but stays just below it")
    says(prose("ch8"), "practically reaches the estimate but stays just below it")
    says(prose("appb_signals"), "none of them reaches the estimate")
    says(prose("ch7"), "it does not show that Shanghai follows the other markets")
    says(
        prose("ch8"),
        "The lag by itself is therefore no evidence that Shanghai reacts late",
    )


def test_the_abstract_separates_the_two_kinds_of_correlation():
    """The correlations of the profile use all valid pairs of their lag, and the contrast the dates that both lags
    share. The two differences are not the same number, so the abstract gives each with its sample (S-028)."""
    nums = published()
    says(
        prose("main"),
        "first-difference filter applied to the logarithmic prices",
        "Over all valid pairs, its correlation with Brent is",
        "When both lags use the same Shanghai dates, the difference between the correlations is "
        "#two(nums.sig_brent_pre_match_delta) before and #two(nums.sig_brent_post_match_delta) after",
    )
    for period in ("pre", "post"):
        full = nums[f"sig_brent_{period}_one"] - nums[f"sig_brent_{period}_zero"]
        assert abs(full - nums[f"sig_brent_{period}_match_delta"]) > 0.005


def test_a_threshold_is_not_read_as_a_range_of_neglected_gaps():
    """After the closure neither the slope inside the band nor the one outside differs from zero, and the two do not
    differ from each other. The estimate marks a change of coefficients and no gap that is left alone (S-028)."""
    head = next(
        r
        for r in table_rows("T32_tar_postbreak.csv")
        if r["currency"] == "USD"
        and r["headline_m"] == "true"
        and r["arm"].startswith("Pre-war relation")
    )
    for p in ("p_t_in", "p_t_out", "p_wald_level"):
        assert float(head[p]) > 0.05, p
    says(
        prose("ch1"),
        "It does not by itself show that smaller gaps are left uncorrected",
    )
    says(
        prose("ch6"),
        "It does not establish that smaller gaps are left uncorrected or that larger ones return",
    )
    for path in sorted(config.THESIS.glob("*.typ")):
        text = prose(path.stem)
        assert "gaps are left open" not in text and "is left alone" not in text, path


def test_the_undercoverage_of_the_intervals_is_stated_wherever_they_are_judged():
    """The nominal level of 90 percent, the coverage found on records as short as the later period, and the warning for
    the other bootstrap intervals."""
    nums = published()
    assert nums["ctl_covers_post"] < 0.9 - 2 * 0.01 and nums["chk_covers_change"] < 0.9
    assert abs(nums["ctl_covers_pre"] - 0.9) < 2 * 0.01
    says(prose("ch4"), "Its level of 90 percent is nominal")
    says(
        prose("ch6"), "The other bootstrap intervals of this thesis are nominal as well"
    )
    says(
        prose("ch7"), "nominal 90 percent intervals of the contrast hold the true value"
    )
    says(prose("ch8"), "so the intervals for this period are probably too narrow")


def test_fragmentation_is_neither_claimed_nor_ruled_out():
    """The discussion sets the two conditions of the rule side by side, gives the signs on both sides, and claims neither."""
    says(
        prose("ch7"),
        "Neither condition gets a clear answer",
        "*Signs of a weaker link.*",
        "*Signs that the link remained.*",
        "They do not show that it stayed whole either",
    )
    says(prose("ch8"), "Whether the closure fragmented the market stays open")
    says(prose("main"), "Daily prices cannot settle whether the market was fragmented")
    nums = published()
    assert nums["desc_gap_usd_wide_pct_post"] > nums["desc_gap_usd_wide_pct_worst"]
    assert nums["desc_gap_pct_wide_pct_post"] < nums["desc_gap_pct_wide_pct_worst"]
    observed = nums["bt_brent_unhedged_95_rise_hits_pct"]
    assert (nums["bt_stretched_rise_hits_pct"] - 5) / (observed - 5) > 0.5
    assert nums["head_power_full_loss_pct_daily"] < 50
    assert nums["head_min_fall_daily"] > nums["head_alpha_pre_daily"]


def test_the_concepts_of_the_theory_do_not_touch_crude_oil():
    """A concept is explained for any price or series. Oil facts have sections of their own."""
    oil = re.compile(
        r"\b(crudes?|oil|refiners?|barrels?|Brent|WTI|SC|INE|Shanghai|Dubai|yuan|Hormuz|closure)\b"
    )
    chapter = prose("ch2")
    concepts = chapter[chapter.index("== Discrete-Time Signals") :]
    concepts = concepts[: concepts.index('#include "ch3.typ"')]
    assert oil.findall(concepts) == []
    appendix = prose("appc")
    concepts = appendix[appendix.index("== Stationarity and Unit Roots") :]
    concepts = concepts[: concepts.index("== Earlier Studies in Detail")]
    assert oil.findall(concepts) == []


def test_the_brent_shanghai_restriction_turns_on_the_negative_day_in_levels_only():
    """The pair is rejected in every dollar-level specification that keeps April 20, 2020, and in none that drops it. In
    logarithms, which all drop the day, 6 of 10 reject."""
    rows = [
        r
        for r in table_rows("T16_lop_beta_restriction.csv")
        if (r["currency"], r["window"], r["pair"])
        == ("USD", "Pre-war", "Brent and Shanghai")
    ]

    def count(transform: str, kept: str) -> tuple[int, int]:
        chosen = [
            r
            for r in rows
            if r["transform"] == transform and r["has_negative_day"] == kept
        ]
        return sum(r["reject"] == "true" for r in chosen), len(chosen)

    assert count("USD levels", "true") == (9, 9)
    assert count("USD levels", "false") == (0, 8)
    assert count("Log levels", "false") == (6, 10)
    says(prose("appb"), "In dollar levels the pair is rejected in all")


def test_the_manuscript_does_not_state_a_failure_to_reject_as_a_fact():
    """A diagnostic that does not reject has not shown that the residuals are clean, and a rejection that is to be
    expected is not a certainty."""
    banned = re.compile(
        r"free of serial correlation|residuals (are|look) clean|as a matter of course"
        r"|rejects? by construction|residuals pass (it|the)|(?<!not )proves? that|is proof (of|that)"
    )
    for path in sorted(config.THESIS.glob("*.typ")):
        found = banned.search(prose(path.stem))
        assert found is None, f"{path.name}: {found[0]}"


def test_the_choice_of_one_relation_is_qualified_wherever_it_is_used():
    """The model imposes one relation although the trace test finds three before the closure. Methods, results,
    limitations and the record say so."""
    nums = published()
    assert nums["split_rank_pre_daily"] == nums["split_rank_post_daily"] == 3
    says(prose("ch5"), "The adjustment is estimated with one relation, as in the study")
    says(prose("ch6"), "One relation is imposed in every window, although")
    says(prose("ch8"), "The price model assumes one relation between the prices")
    record = " ".join(read("docs/logs/limitations.md").split())
    says(record, "was not repeated at rank two (D-134)")
