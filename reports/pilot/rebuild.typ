== Code and Data Availability <app-code>

The earlier market models and their input definitions are available at
https://github.com/3gerberas/hormuz-oil-fragmentation. Release v1.2 documents the earlier analysis. The additional correlation program, tests and revised manuscript are supplied separately with this edition in `reports/et4900`. Earlier releases
precede the corrections of December 2026 (@sec-posthoc), so their results differ slightly.
The raw inputs are kept separately. `data/log/MANIFEST.csv` records their file names and
SHA-256 hashes, and the main archive is available from the author on request.

@lst-rebuild assumes a clean checkout, both verified archives, the required
fonts and a local Typst installation. The initial sync may require network access.
The final command uses pypdf from the development dependencies to add
nonprinting link borders to the PDF. The correlation step reads the completed daily panel and the frozen roll table. The two informal checks described
in #link(<sec-limitations>)[the limitations] fall outside the build.

Each stage selects its most recent complete download date and reports any
newer files it omits. Incomplete downloads can therefore lead to different
dates across stages, although the main inputs for this build share one date. Fresh
downloads via #box[`uv run -m src.ingest.download`] may differ after vendor revisions.
The complete SC listing requires #box[`uv run -m src.ingest.download --sc-contracts`].

The 2022 validation (@sec-validation) uses three FRED series in a separate
archive. FRED flags the gold index as requiring approval for redistribution,
so this archive is not offered. Without it the main build stops at the validation stage.
#box[`uv run -m src.ingest.download --validation`] retrieves the series again, subject
to any intervening revisions.

The numerical completeness check verifies that the manuscript's keys exist, but
it cannot detect every stale value left by a partial run. A full reproduction
therefore requires verified inputs and inspection of the dates each stage reports.

#set par(justify: false, first-line-indent: 0pt)
#figure(
  ```bash
  # Set MAIN_ZIP and VALIDATION_ZIP to the verified archive paths.
  unzip "$MAIN_ZIP" -d data/raw
  unzip "$VALIDATION_ZIP" -d data/raw
  uv sync --frozen --group dev
  uv run --offline --no-sync -m src.run_all
  uv run --offline --no-sync -m reports.et4900.extract
  uv run --offline --no-sync -m pytest reports/et4900
  uv run --offline --no-sync -m reports.et4900.build
  ```,
  caption: [Rebuilding the manuscript with both sets of archived inputs],
  kind: raw,
  supplement: [Listing],
) <lst-rebuild>
