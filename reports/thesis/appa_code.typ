#import "template.typ": num, longdate

== Code and Data Availability <app-code>

*Repository.* The code written for this thesis and the sources of the text are public in one repository, https://github.com/3gerberas/crude-oil-signal-processing. The code is under the MIT license. The original study, with data to #longdate("original_cutoff"), is public at https://github.com/3gerberas/hormuz-oil-fragmentation as release v1.2. It holds the earlier form of the price and risk analysis. The lag analysis and the later data are not part of it.

*Data.* The raw files are not in the repository, because the vendors do not permit it. `data/log/MANIFEST.csv` lists the name, the source, the date and the SHA-256 hash of every file. An archive of the files behind the main results is available from the author for checking them. The files of the validation on the invasion of Ukraine (@sec-validation) are not given out, because FRED marks one of its three series, the gold index, as needing approval for redistribution. The command
#box[`uv run -m src.ingest.download --validation`] retrieves the three series again. A reader who uses it leaves out the second `unzip` line of @lst-rebuild.

*Rebuilding.* @lst-rebuild gives the commands. They assume a clean copy of the repository, the two verified archives, the fonts and a local installation of Typst. Only `uv sync` may need the network. The program stops at the end of a full run if the text quotes a number that has no source in the generated tables. The build of the text stops if one of the guarded sentences, which state a result in words, no longer agrees with the tables.

#set par(justify: false, first-line-indent: 0pt)
#figure(
  ```bash
  # Set MAIN_ZIP and VALIDATION_ZIP to the verified archive paths.
  unzip "$MAIN_ZIP" -d data/raw
  unzip "$VALIDATION_ZIP" -d data/raw
  uv sync --frozen --group dev
  uv run --offline --no-sync -m src.run_all
  uv run --offline --no-sync reports/build_thesis.py
  ```,
  caption: [Rebuilding the manuscript with both sets of archived inputs],
  kind: raw,
  supplement: [Listing],
) <lst-rebuild>

#set par(justify: true, first-line-indent: (amount: 1cm, all: true))
*Earlier results.* The values at the first cutoff in @tab-cutoffs come from the tables of the original study, which are kept unchanged in `reports/baseline`. The one exception is the contrast between the two lags. It was not part of that study, so it is computed from the present data, cut off at the earlier date.

*Limits.* Each stage reads the most recent complete download and reports newer files that it leaves out. A new download may differ from the archive, because vendors revise their data. A partial run can leave old values beside new ones, so a full check needs the whole program and the archived files.

=== Software Versions

@tab-software lists the software and the versions used.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: (auto, auto, 1fr), align: (left, center, left),
    table.header([Software], [Version], [Used for]),
    [Python], [3.12], [All calculations],
    [Polars], [1.44.2], [Aligning and joining the price series],
    [NumPy], [2.5.3], [The lag analysis, the simulations and the other methods written for this thesis],
    [SciPy], [1.18.1], [Probability distributions and numerical optimization],
    [statsmodels], [0.15.0], [Lag selection, the error-correction model of the replication and the baseline, critical values of the trace test, residual checks],
    [arch], [8.0.0], [Unit-root tests, residual-based cointegration tests and the stationary bootstrap],
    [Matplotlib], [3.11.2], [Figures],
    [holidays], [0.105], [Holiday calendars for the roll dates and the missing days],
    [akshare], [1.18.97], [Download of the Shanghai contracts],
    [yfinance], [1.7.0], [Download of the Brent and WTI series],
    [Typst], [0.15.1], [Typesetting],
    table.hline(),
  )),
  caption: [],
) <tab-software>]
