"""Rebuild every current output of the thesis from `data/raw/` with one command.

    uv run -m src.run_all                   # every stage, in the order below
    uv run -m src.run_all --stage currency  # one stage
    uv run -m src.run_all --list            # the registered stages

A full run works offline. `src.ingest.download` needs the network and `src.ingest.freeze` writes an archive,
so neither is a stage. The results at the first cutoff are not rebuilt: `cutoffs` reads them from
`reports/baseline/tables`.

**A single stage needs what it reads.** The stages up to `panels` read `data/raw/`. Every later one reads the panels, and some read
tables of earlier stages, so `--stage` fails on a fresh copy until those have run. `STAGES` is ordered so that each stage follows
the ones it reads, and `tests/test_run_all.py` pins it:

- `rolls` (T2) before every stage that marks roll days: `break_compare`, `closure_checks`, `review`, `hedge`, `var`, `backtest`,
  `lag_profile`, `signal_checks` and `cutoffs`;
- `reconcile` before `alpha_checks`, `breaks` and `chronology` before `break_compare` and `closure`, `breaks` before
  `validation_2022`, `tar` before `post_break`;
- `lag_profile` (T37, T38) before `controls`, `windows` and `false_gain`, `headline` (T31) before `false_gain`, and all of these before
  `signal_checks`;
- `cutoffs` last, because it collects the results of the others.

`validation_2022` also needs three raw files of its own (`src.ingest.download --validation`), and `review` reads the most active Shanghai
contract from `data/raw/`.

**Keys.** `outputs.update_numbers` merges, so a skipped stage leaves its old keys in `numbers.json`. A full run ends by checking that
every key quoted in the text exists.
"""

from __future__ import annotations

import argparse
from collections.abc import Callable

from src.breaks import (
    break_compare,
    breaks,
    closure,
    closure_checks,
    validation_2022,
)
from src.cointegration import (
    alpha_checks,
    headline,
    johansen,
    lop,
    prewar,
    reconcile,
    rolling,
    split_sample,
    vecm,
)
from src.common import outputs
from src.description import chronology, descriptives, unitroot
from src.ingest import currency, data, missing, panels, rolls, sc_series
from src.risk import backtest, hedge, var
from src.robustness import cutoffs, review
from src.signals import controls, false_gain, lag_profile, signal_checks, windows
from src.tar import post_break, tar

# Ordered: a full run executes these top to bottom, and each stage follows the ones it reads.
STAGES: dict[str, Callable[[], None]] = {
    "data": data.main,
    "missing": missing.main,
    "sc_series": sc_series.main,
    "rolls": rolls.main,
    "currency": currency.main,
    "panels": panels.main,
    "descriptives": descriptives.main,
    "chronology": chronology.main,
    "unitroot": unitroot.main,
    "johansen": johansen.main,
    "vecm": vecm.main,
    "reconcile": reconcile.main,
    "alpha_checks": alpha_checks.main,
    "prewar": prewar.main,
    "split_sample": split_sample.main,
    "lop": lop.main,
    "headline": headline.main,
    "rolling": rolling.main,
    "breaks": breaks.main,
    "break_compare": break_compare.main,
    "closure": closure.main,
    "closure_checks": closure_checks.main,
    "validation_2022": validation_2022.main,
    "tar": tar.main,
    "post_break": post_break.main,
    "review": review.main,
    "hedge": hedge.main,
    "var": var.main,
    "backtest": backtest.main,
    "lag_profile": lag_profile.main,
    "controls": controls.main,
    "windows": windows.main,
    "false_gain": false_gain.main,
    "signal_checks": signal_checks.main,
    "cutoffs": cutoffs.main,
}


def run_stage(name: str) -> None:
    """Run one stage, announcing it so a full run's log stays readable."""
    print(f"\n=== {name} ===")
    STAGES[name]()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--stage",
        choices=list(STAGES),
        help="run a single stage instead of all of them",
    )
    parser.add_argument(
        "--list", action="store_true", help="print the registered stages and exit"
    )
    args = parser.parse_args()

    if args.list:
        print("\n".join(STAGES))
        return

    if args.stage:
        run_stage(args.stage)
        # No completeness check after a single stage: the other stages' keys are
        # expected to be whatever the last full run left, so checking here would
        # report the normal case as a failure.
        return

    for name in STAGES:
        run_stage(name)

    missing = outputs.missing_numbers_keys()
    if missing:
        raise SystemExit(
            "\nevery stage ran, but the manuscript asks for "
            f"{len(missing)} number(s) no stage wrote: {', '.join(missing)}. "
            "Either a stage lost a key it used to write, or the prose quotes a "
            "key nothing produces yet -- the thesis would render each as `?key`."
        )
    print(f"\nall {len(STAGES)} stages complete; every #num key resolves")


if __name__ == "__main__":
    main()
