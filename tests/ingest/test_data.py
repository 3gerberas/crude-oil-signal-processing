"""Tests for the T1 data sources table (src.ingest.data), THS-22 / WRT-02.

The table's three measured columns are the point of generating it rather than
typing it, so these tests concentrate there: coverage must be counted over
observations that exist, not over rows the vendor padded, and the date column
has to survive the exchange feed's integer dates.
"""

from __future__ import annotations

import inspect

import polars as pl
import pytest

import config
from src.ingest import data, panels, rolls


@pytest.fixture
def raw_at(tmp_path, monkeypatch):
    """Write a raw file into a throwaway vintage and point `config` at it."""

    def _set(stem: str, body: str) -> str:
        vintage = tmp_path / "2026-10-05"
        vintage.mkdir(parents=True, exist_ok=True)
        (vintage / f"{stem}.csv").write_text(body)
        monkeypatch.setattr(config, "DATA_RAW", tmp_path)
        monkeypatch.setattr(config, "raw_dir", lambda d: tmp_path / d)
        return "2026-10-05"

    return _set


FRED = data.Source(
    "CNY per USD",
    "Currency conversion",
    "Exchange rate",
    "DEXCHUS",
    "FRED",
    "cny_usd_fx",
    "observation_date",
    "DEXCHUS",
    "business days",
)


def test_coverage_counts_observations_not_rows(raw_at):
    """A FRED holiday is a padded row, not an observation.

    FRED returns a row for every weekday with the value blank on holidays,
    so counting rows would overstate coverage and, worse, would
    report a `last_obs` on a day that carries no price.
    """
    date = raw_at(
        "cny_usd_fx",
        "observation_date,DEXCHUS\n"
        "2026-09-23,6.7111\n"
        "2026-09-24,6.7128\n"
        "2026-09-25,6.7110\n"
        "2026-09-28,\n"
        "2026-09-29,\n",
    )
    cover = data.coverage(FRED, date)
    assert cover["observations"] == 3
    assert cover["last_obs"] == "2026-09-25"
    assert cover["first_obs"] == "2026-09-23"


def test_integer_dates_from_the_exchange_feed_are_parsed(raw_at):
    # `sc_all_contracts.csv` stores the date as the integer 20260930. Left as
    # i64 the min/max would still be numbers, so `last_obs` would read "20260930"
    # rather than a date -- and any later date arithmetic would raise.
    sc = data.Source(
        "Shanghai SC",
        "System variable",
        "Futures",
        "SC_ALL",
        "akshare",
        "sc_all_contracts",
        "date",
        "settle",
        "contract-days",
    )
    date = raw_at(
        "sc_all_contracts",
        "symbol,date,settle\nSC2610,20260929,700.1\nSC2611,20260930,696.1\n",
    )
    cover = data.coverage(sc, date)
    assert cover["first_obs"] == "2026-09-29"
    assert cover["last_obs"] == "2026-09-30"
    assert cover["observations"] == 2


def test_every_declared_source_has_a_distinct_series_id():
    ids = [s.series_id for s in data.SOURCES]
    assert len(ids) == len(set(ids))


def test_exactly_three_system_variables_are_declared():
    # `PROPOSAL.md` §6.2 fixes the design at N = 3. If a later issue adds a fourth
    # system variable without the author deciding to, this fails rather than
    # quietly widening the system.
    system = [s for s in data.SOURCES if s.role == "System variable"]
    assert [s.series_id for s in system] == ["BZ=F", "CL=F", "SC_ALL"]


def test_spot_series_are_labelled_as_collected_and_not_used():
    # The FRED series are SPOT. They were downloaded for a comparison that was not made, so T1 may not
    # call them a robustness check (S-019).
    for sid in ["DCOILBRENTEU", "DCOILWTICO"]:
        source = next(s for s in data.SOURCES if s.series_id == sid)
        assert source.role == "Collected, not used"
        assert "Spot" in source.instrument


def test_main_contract_series_is_not_a_system_variable():
    # D-009: akshare's SC0 is the MAIN contract, not the nearest, so no reported
    # result may rest on it. T1 has to say so rather than list it beside the
    # series the tests actually run on.
    sc0 = next(s for s in data.SOURCES if s.series_id == "SC0")
    assert sc0.role != "System variable"
    assert "D-009" in sc0.role


def test_build_returns_one_row_per_source_with_the_shared_schema(monkeypatch):
    monkeypatch.setattr(
        data,
        "coverage",
        lambda s, d: {"first_obs": "x", "last_obs": "y", "observations": 1},
    )
    table = data.build(download_date="2026-10-05")
    assert table.height == len(data.SOURCES)
    assert list(table.columns) == list(data.T1_SCHEMA)
    assert table.schema == pl.Schema(data.T1_SCHEMA)


def _futures_file(rows: list[tuple[str, float]]) -> str:
    return "Date,Close,High,Low,Open,Volume\n" + "".join(
        f"{d},{p},{p},{p},{p},100\n" for d, p in rows
    )


def test_the_published_settlements_replace_five_vendor_prices_of_brent(raw_at):
    """The vendor repeats the expired contract on five roll dates (D-122); every other row stays its own."""
    vendor = [(d, 90.0) for d in config.BRENT_SETTLEMENTS] + [("2019-02-04", 62.51)]
    date = raw_at("brent_futures", _futures_file(vendor))
    out = dict(data.futures("brent_futures", date).iter_rows())
    assert {str(d): p for d, p in out.items()} == {
        **config.BRENT_SETTLEMENTS,
        "2019-02-04": 62.51,
    }


def test_the_brent_settlements_never_touch_wti(raw_at):
    vendor = [(d, 60.0) for d in config.BRENT_SETTLEMENTS]
    date = raw_at("wti_futures", _futures_file(vendor))
    assert data.futures("wti_futures", date)["close"].to_list() == [60.0] * len(vendor)


def test_the_panels_are_built_on_the_corrected_prices(raw_at, monkeypatch):
    vendor = [(d, 90.0) for d in config.BRENT_SETTLEMENTS]
    raw_at("wti_futures", _futures_file(vendor))
    date = raw_at("brent_futures", _futures_file(vendor))
    sc = pl.DataFrame({"date": [], "settle_cny": [], "settle_usd": []})
    monkeypatch.setattr(
        panels.currency, "build", lambda d: {"sc_cny": sc, "sc_usd": sc}
    )
    _, atlantic = panels._sources(date)
    assert atlantic["brent"]["brent"].to_list() == list(
        config.BRENT_SETTLEMENTS.values()
    )


@pytest.mark.parametrize("module", [panels, rolls])
def test_no_other_module_opens_the_futures_files(module):
    """A second reader would bring the vendor's five prices back."""
    assert "read_csv" not in inspect.getsource(module)


def test_the_correction_table_shows_vendor_and_settlement_side_by_side(raw_at):
    vendor = [(d, 90.0) for d in config.BRENT_SETTLEMENTS]
    table = data.corrections(raw_at("brent_futures", _futures_file(vendor)))
    assert table["vendor"].to_list() == [90.0] * 5
    assert table["settlement"].to_list() == list(config.BRENT_SETTLEMENTS.values())
    assert table["error"][0] == pytest.approx(90.0 - 73.13)
