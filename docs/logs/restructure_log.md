# Decision log of the restructured thesis

Append only. S-numbers belong here. D-numbers are in [`decision_log.md`](decision_log.md), the log of the original study.

## S-001 · December 26, 2026 · A separate repository

Copied from `hormuz-crude-cointegration` at commit `e10a57f`: code, tests, manuscript, data and logs, and the uncommitted pilot. Left behind: study material, Jira files, notebooks, the release script, the deck, the supervision packs and the research reports. The original stays unchanged and is the fallback.

Links in the old logs that pointed at files left behind are now plain text. Their wording is unchanged.

## S-002 · December 26, 2026 · The cutoff moves to December 11, 2026

The aim was data to December 15 that end with a full week. December 15 is a Tuesday, so the last full week ends on Friday, December 11. This adds 47 Shanghai sessions after the closure and changes nothing before it.

The extension was chosen **after** the results to September 30 were known. It is a second look at the same question. The tables at the first cutoff stay in `reports/baseline/tables`, and the thesis gives both.

Checks: no vendor revised a price on a shared date. The three new Brent rolls do not repeat an expired price. Brent's 117.64 on October 30 is the December contract on its last day; January settled at 113.43 ([report](https://oilauthority.com/news/brent-december-expiry-117-64-premium-over-january-113-43-wti-104-12-hormuz)). The fall to 104.77 on November 2 is therefore partly a roll, and that return is excluded.

## S-003 · December 26, 2026 · Settings before results

`docs/plan/PROTOCOL.md` was written before any stage of `src/signals/` ran at the new cutoff. It says what had been seen by then. All signal results are exploratory.

## S-004 · December 26, 2026 · No new candidate break dates

T5 gains two rows for October and November from the EIA's December outlook. Neither is a candidate break. Choosing test dates after seeing the prices would favor finding a break.

## S-005 · December 26, 2026 · What the false-gain experiment shows

The planned grid has 36 settings in which Shanghai never adjusts. Thirteen match the correlation in the data. They give a gain of 0.010 to 0.063 with two lagged changes. The published gain is 0.072 with a standard error of 0.018, so it lies outside the range. By the reading rule, the text may not say that settlement times alone can produce it.

**Added after seeing this.** The largest value sits at the shortest half-life of the grid, 4 sessions. The published half-life is 4.0 with an interval from 3.4 to 4.9. At 3.4 the range reaches 0.074, at 3.0 it reaches 0.082. The answer therefore turns on a half-life that the data do not fix. In the other direction, with the day of negative WTI prices dropped, the half-life is 8.8 and the gain 0.097, while the range at a half-life of 8 ends at 0.032.

The sentence for the thesis: *settlement times can explain part of the measured adjustment, possibly most of it, and daily prices cannot settle how much.*

## S-006 · December 26, 2026 · Checks of old sentences are off

33 checks moved to `tests/test_claims.py` and are skipped until their chapters are rewritten. Checks of files left behind were deleted.

## S-007 · December 26, 2026 · What the settlement-window model shows

Scaled to Brent's correlation at lag +1 before the closure, a Shanghai clock that averages the day gives 0.04 to 0.24 at lag 0 and 0.03 to 0.15 at lag +2. The data give 0.16 and 0.20. A clock that reads the last price gives 0 at lag +2. The average is the better description and still falls short at lag +2. Real late adjustment and thin trading are both possible reasons, and daily prices cannot separate them. After the closure the value at lag +2 is 0.06, inside the range.

## S-008 · December 27, 2026 · Intervals on the short sample are too narrow

Added after the first results. On two simulated clocks with a true contrast of 0.5, the 90 percent block interval holds the true value in 89 percent of records as long as the period before the closure and in 84 percent of records as long as the period after it (block 20, 1,000 records, T46). Blocks of 10 and 30 give 86 and 83 percent on the short sample. A simpler check on hedge ratios with 194 rows gave 82 percent.

The thesis states this beside every interval after the closure. The intervals are not widened, because the method was fixed before.

## S-009 · December 27, 2026 · Tests that assumed the old cutoff

Moving the cutoff broke eight tests. In each the code was right and the test assumed the old date or one lucky draw. Synthetic series now end relative to `config.CUTOFF`, and one test of equality between one and two processes allows rounding in the last digit.

Three of the eight needed a new design. The placebo tests in `test_closure.py` now use a second, weaker planted shift, because with the longer sample no placebo date matches the strong one. The backtest test compares one-sided p-values. With the longer synthetic series the fixture for clipped intervals in `test_breaks.py` no longer had one, so that test now checks the flag against the ends of the sample and marks a row itself.

## S-010 · December 27, 2026 · A private GitHub repository

`3gerberas/crude-oil-signal-processing`, private. It holds no raw data, no licensed file and no textbook or paper. It stays private until the author decides otherwise.

## S-011 · December 27, 2026 · Results that change with the cutoff

| Result | September 30 | December 11 |
|---|---|---|
| Shift of the spread at the closure, daily, last 250 rows, 60 lags | $2.47, simulated p = 0.061 | $3.02, simulated p = 0.004 |
| The same, weekly | $3.22, p = 0.066 | $3.38, p = 0.010 |
| Rank after the closure, dollars, two lags, daily | 1 | 3 |
| The same, weekly | 1 | 0 |

| Band, delay 1, dollars, from $2.87 before the closure | $5.63, unreliable at this delay, so no claim | $5.91, meets the rule with both resampling methods |
| Band, delays in dollars that meet the rule on blocks | 5 of 10 | 8 of 10 |
| Headline test, two lags | z = 1.00, p = 0.159 | z = 1.00, p = 0.160 |
| Headline test with controls for roll days | rejects in 0 of 6 | rejects in 3 of 6 (z = 2.11, 2.20 and 1.74) |

**The longer sample was chosen after the first results were known (S-002).** A second look is weaker evidence than its p-values say. The thesis gives both dates side by side and says this.

*Shift.* It crosses the 5 percent line. With the roll gaps removed from Shanghai's level the shift is $3.04, and 9 percent of the placebo dates before the closure give a z as large.

*Band.* The original rule for "the band widened" is now met at the main delay, in dollars and in yuan. The result is not only the shift in the average: centered on the new average the threshold is $5.82. It is not only the price level: as a share of Brent's mean price it goes from 4.0 to 6.2 percent. Three limits stay. The threshold before the closure sits at the edge of its search range, and so does the one after it in yuan. Outside the band no reliable return is found after the closure (p = 0.34), so the fragmentation rule of the original study still has to be applied with care. Only 28 days lie outside the band.

*Headline.* The verdict stands, but it now depends on how roll days are treated. The Brent roll of November 2 carried a very large gap. The text must report the roll-day checks beside the headline test and not in an appendix alone.

The ranks after the closure stay descriptive. That they move by two with nine more weeks shows how little the short sample fixes.

## S-012 · December 27, 2026 · Three answers of the author

The questions of the plan's section 6 were answered as follows.

1. *Is the title registered, and can it change?* It was not registered on December 27. The author intended to register it on December 28. The registration is not confirmed here. The manuscript uses the title of the plan. It is one entry in `main.typ`.
2. *Did the supervisor set the page count and accept analysis after November 8?* Confirmed: the supervisor wants 70 to 80 pages for the body. **Not confirmed:** agreement to analysis after November 8. The answer was given for the two parts together and spoke only of the pages. The analysis after that date is marked as exploratory in the thesis and rests on the author's decision.
3. *Is a third appendix allowed?* The author thinks so, and the school has not confirmed it. Appendix C is therefore written. If the school allows two, it can follow Appendix B as one more section.

The author then asked for the whole text at once, so the rule of one approved outline per section was not followed for this rewrite.

*Wording of the three answers corrected on December 28 (S-029).* The first version read the second answer as agreement to both parts.

## S-013 · December 27, 2026 · The rewritten manuscript

149 pages. Chapters 1 to 4 are pages 1 to 71, the Conclusion ends on page 74. Every chapter, the appendices, the abstract and the lists were rewritten from the plan with the numbers at the new cutoff.

*More exhibits stay in Chapter 4 than planned.* The first version of the chapter was shorter than the page range, so exhibits moved back from Appendix B: the spreads, the gap in 2026, volatility, the ranks of both periods, the checks on the adjustment test, the rolling estimates, the shift, the change of the hedge, the rolling ratio, the breaches and the expected shortfall. Appendix B keeps the diagnostics.

*Appendix files.* `appc.typ` is now Appendix C. The code and data statement it held before is `appa_code.typ`, which Appendix A includes. The signal tables of Appendix B are in `appb_signals.typ`. The contents list sections of an appendix but not their subsections.

*New references.* Oppenheim and Schafer, Box et al., Åström and Murray, Working, Scholes and Williams, Politis and Romano, Palao et al., and the CME page on the WTI settlement. The page of the CME was read. The books were not opened, and the paper by Palao et al. was read as an abstract only. The pages of Politis and Romano are not confirmed and have to be checked.

## S-014 · December 27, 2026 · Two tables and two figures changed for the text

- `cutoffs` (new stage, T47) puts the main results at the first and at the final cutoff in one table. It reads the kept tables of `reports/baseline/tables`.
- `lag_profile` also writes T48, the rows around one roll with a mark on those that are used.
- F13 has a gray band for the settings that were planned as checks, and F15 has bars for the spread of the simulations. No number changed.

## S-015 · December 27, 2026 · Checks of the text are back on

This closes S-006. `tests/test_claims.py` was rewritten for the new text. Each check recomputes a statement from the tables and looks for the sentence. Checks of sentences that no longer exist were deleted, and shorter ones are now `#assert` lines in the chapters, which stop the build. The check that pinned `docs/plan/main_result.md` was deleted, because that file records the original study at its own cutoff. `tests/test_thesis_pdf.py` again compares the committed PDF with its sources.

*Overclaims found while rewriting.* The text now says that the gain is smaller after the closure in every **daily dollar** specification, not in every one: the weekly estimates go in both directions. The three roll-day checks that reject all put dummies on the roll days of Brent and WTI. Dummies on Shanghai's roll days alone do not reject. A return from outside the wider band is detected at 3 of 10 delays in dollars, and not at the headline delay.

## S-016 · December 27, 2026 · Lag orders that the weekly sample after the closure cannot carry

A later check of the whole work found undefined statistics in T14, T15 and T16. The reason is arithmetic. With eight lagged changes each equation of the weekly model after the closure has 29 rows and 25 terms before the gap enters, so the residuals have four free dimensions. Two sets of three prices need six. With four, at least two linear combinations fit exactly, two squared canonical correlations are exactly one, and the statistic contains the logarithm of zero.

*What was wrong in the code.* The lag order was chosen among orders that could not be estimated, NumPy's warnings were switched off, and `rank_from_trace` read a comparison with an undefined number as "not below the critical value", so the table printed rank three.

*What was changed.* `core_lib.cointegration.is_estimable` states the condition: rows minus one, minus three terms for each lagged change, at least six for three series. `select_lag` compares only orders that meet it, on one common sample, and returns the ones that do not. T49 lists them. The estimators raise an error on a squared correlation of one or more and on a statistic that is not finite. Nothing is clipped and no warning is hidden.

*Effect.* Only the weekly rows after the closure change. Both criteria chose order 8 there and now choose 7 for prices in levels. T14 and T15 change in 12 rows each and T16 in 8. For weekly dollar levels the trace rank goes from 3 to 2, and the corrected rank from 2 to 0. No number quoted in the thesis changed, and the headline test, the counts of specifications and all daily results are the same. These rows keep their flag `thin`, because order 7 leaves 30 rows for 25 coefficients in each equation of the full model.

## S-017 · December 27, 2026 · Edge cases of the signal code

Found by the same check and confirmed: a series of one price gave two "changes", two constant series gave a correlation of one from rounding, a mask and two series of different lengths were cut to the shortest, and a simulation asked for 11 repetitions ran 10 and divided by 11. All now give the right answer or an error, each with a test. The published results used none of these cases and did not change.

## S-018 · December 27, 2026 · Checks added after the results were known

Checks listed in `PROTOCOL.md` as later additions. None replaces a planned result.

| Check | Result |
|---|---|
| Contrast with Shanghai in yuan (T50) | Peak stays at +1. Change for Brent -0.038 [-0.193, 0.107], for WTI -0.069 [-0.242, 0.103] |
| Contrast without sessions of little trade (T50) | At 100 lots or more: Brent -0.098 [-0.238, 0.040], WTI -0.115 [-0.288, 0.054]. The estimate depends on the limit. Every interval includes zero |
| Interval of the change of the contrast (T51) | A nominal 90 percent interval holds a true change of zero in 85.7 percent of 1,000 simulated pairs |
| False gain under other settings (T52) | 5 to 26 settings accepted, largest gain 0.055 to 0.072. With a tolerance of 0.075 or more it is practically the estimate (0.0722 against 0.0723) |
| Rejections of the adjustment test on the specifications that exist at both cutoffs (T47) | 6 of 9 at the first, 4 of 9 at the second |
| Share of hits of the loss limits with clusters (T20) | All eight 90 percent intervals at the 95 percent level lie above 5 percent. The buyer without a hedge: 16.4 percent [10.4, 22.4] |

## S-019 · December 27, 2026 · What the results may be said to show

This corrects the reading in S-005 and S-007 and the text of the thesis. The numbers are unchanged.

- **Settlement times and the gain.** S-005 says that the times can explain part of the measured gain, "possibly most of it". Withdrawn. The simulation shows that a positive gain can appear when Shanghai does not adjust at all. The estimate of 0.072 lies above the range of 0.010 to 0.063 that the planned rule gives. Daily settlements do not identify any share.
- **The coefficient is not a share of the gap.** Alpha is the change of Shanghai's price in dollars for each dollar of the gap, where Brent has weight one. The change of the gap is that number times Shanghai's weight in the relation, plus the responses of Brent and WTI. The two are now stated apart, and the half-life is called approximate because it leaves out the lagged changes.
- **The peak at +1** is what the settlement windows predict. A delayed response would look the same. The thesis says "consistent with".
- **Not found is not absent.** Statements that something "did not fall" or "stayed the same" became statements about an estimate and its interval.
- **Averaging and last price.** All nine settings with an averaged settlement peak at +1. The control that reads the last price at 15:00 peaks at 0 when news is spread evenly. The text said that every setting peaks at +1.
- **The threshold** is an estimate of where the behavior changes. The thesis does not call it a measured transaction cost.
- **Hits of the loss limits.** The binomial calculation assumes independent days. It is now labelled as such, and the interval of S-018 stands beside it.
- **Planned and later work** are marked in the abstract, in Chapter 3 and in Appendix A.
- **The 1.25 setting** of the simulation was printed as 1.3 in Appendix B.

Two points go further. What dependence does to the binomial p-value was not known without a calculation, so the calculation was made. Rejection counts can be compared only between the same specifications at both cutoffs, and T47 now counts those.

## S-020 · December 27, 2026 · Sources

- The settlement rules of WTI were read on the page of the CME: 14:28 to 14:30 New York time for the active month, 14:00 to 14:30 on the last day. The same page says that the daily settlement of the Brent contract BZ equals that of ICE Brent. The ICE page gives two minutes from 19:28 London time. The site of the INE asks for a CAPTCHA and was not opened again. Its rule is cited from the manual read earlier.
- **Palao, Pardo and Roig (2020) could not be read in full.** The archive of the University of Valencia answered 403, and another copy was not opened because access to it was refused. The thesis cites the abstract only, says so, and does not claim to be the first to observe a lag between the records. Table 1 of the paper is said to cover exactly this lag. That was not confirmed, so the thesis does not repeat it.
- The two spot series are "collected, not used" in Table 3.2. They were called a robustness check, and no such check exists.
- The pages of Politis and Romano (1992) are still to be confirmed.

## S-021 · December 27, 2026 · Documents of the repository

`ARCHITECTURE.md` was rewritten, because it described the old study at its old cutoff. `README.md` and the docstring of `src/run_all.py` now give the present stages, the archives a new copy needs and the order of dependencies. `reports/pilot/` is marked as historical. `tests/test_tables.py` fails if a committed table holds an undefined value.

## S-022 · December 27, 2026 · Verification after the check

- **Tests.** 1,119 passed and 1 skipped, with no warning. The skipped test covers notebooks, and this repository has none. The first full version had 1,039 passed and 11 warnings. The suite also passes in a copy without the data folder. Lint and format checks pass.
- **Tests that were changed.** Five checks in `tests/test_claims.py` failed at the end. Four held sentences that S-019 had corrected, among them "possibly most of it". They now hold the new sentences, their comparisons with the tables are unchanged, and the withdrawn words are banned. The fifth found the phrase "proves that" in the text, and the text was changed.
- **Baseline.** All 2,306 keys of `numbers.json` have their old values, and 96 keys are new. Tables T14, T15 and T16 changed as S-016 says. T20, T31, T46 and T47 gained columns or rows, T1 and T5 changed in wording. T49 to T52 are new. No table holds an undefined value.
- **Rebuild.** The final code ran all 35 stages with the documented command in a copy that held only the raw data. It gave the same 2,402 keys, the same 16 figures and the same 51 tables. Forty-eight tables have the same bytes and T10, T15 and T23 differ by less than 1e-11. There was no warning.
- **Manuscript.** 156 pages. The four chapters take pages 1 to 75, the Conclusion 76 to 79, the references 80 to 88, Appendix A 89 to 101, B 102 to 128 and C 129 to 144.

## S-023 · December 27, 2026 · One thread for the linear algebra

The check did not find this one. The rebuild in a clean copy gave every number of T17 again except the intervals of the daily dollar cell at a delay of six sessions: the block interval ended at 0.349 and the thesis prints 0.340.

*Cause.* A least-squares fit has other last digits with one thread than with several. The stored table was made with one thread and the documented command used the default. At this delay the fitted band model is unstable inside the band and magnifies the difference: disturbing the spread by 1e-14 moved 1,844 of 2,000 draws, whose paths part after 500 to 1,600 rows. At delays of 1, 2 and 5 sessions the paths stay together. Both results are valid draws of one distribution, so this is simulation error and not a wrong estimate.

*Change.* `src/__init__.py` sets one thread before NumPy loads, so the documented command gives the stored tables. No printed number changed. On another machine the last digits may still differ, and Appendix B says so for this delay. The rule for a wider band does not depend on it: at six sessions the interval after the closure starts above 1.

## S-024 · December 27, 2026 · The two missing sources were read

Both files were saved from a browser. They are in the ignored folder `docs/papers/precedented_papers/`. This entry replaces the open points of S-020.

- **Palao, Pardo and Roig (2020)** was read in full. The Spearman correlation of Shanghai with Brent is 0.1769 on the same day and 0.5760 with the day before, and 0.2252 and 0.5676 for WTI, from March 26, 2018 to June 5, 2020. The authors relate this to the trading hours. The lag is therefore a published result, and Section 2.9, Section 4.2 and the Conclusion now say so. The four published values are new keys in `numbers.json`, and no existing key changed. The sentence that only the abstract could be read is gone. The paper has no adjustment coefficient, no hedge and no data after June 2020.
- **Politis and Romano** was read as Technical Report 370 of Stanford (March 1991). It defines the circular blocks as Chapter 2 does. Politis's own list of publications gives the title, the book and pages 263 to 270.
- **The settlement rule of the INE** was confirmed on the site of the Shanghai Futures Exchange. Article 34 of the Clearing Rules sets the volume-weighted average of the trades of the day, and Article 83 of the General Exchange Rules lets a trading day begin with the continuous trading of the business day before.

## S-025 · December 27, 2026 · Comparison with Palao et al. and the rules of the INE

The author approved both additions after the two sources had been read.

- **T53** gives Spearman's correlation of Shanghai with Brent and WTI at lags zero and one on the dates of Palao et al. (2020), March 26, 2018 to June 5, 2020, beside the values in their Table 1. The four published values lie inside the 90 percent intervals of the present data, and the largest difference is 0.04. Their handling of rolls and their vendor differ, so an exact match was not expected. The values were seen in a trial run before the table was built. The check is marked as added later and changes no result.
- **`core_lib/crosscorr.py`** gained `rank_correlation`, and `block_draws` takes the statistic as an argument. The draws for the contrast are the same as before: T38 and T50 to T52 have the same bytes.
- **Settlement rules.** Chapter 3 and Appendix C now cite Article 34 of the Clearing Rules and Article 83 of the General Exchange Rules, both in the version of June 2026. The Chinese text of 2021 words the settlement price in the same way. The manual of 2024 is still cited for the contract size.
- **Verification.** 1,123 tests passed and 1 was skipped, with no warning. `controls`, `lag_profile` and `signal_checks` were run again and changed no earlier table or key. The manuscript has 157 pages. The four chapters still end on page 75, and the added page is in Appendix B.

## S-026 · December 27, 2026 · Proofreading of the whole text

The whole PDF was read in seven parts, and every reported error was compared with the tables, the code or the source before anything was changed. The author approved the corrections and three decisions. No result was wrong, and no earlier table or key changed.

- **Figure 4.11.** Its lower panel should show the months around the closure and began on March 16, 2026, two weeks after it. `break_compare` counted 270 days back from the last date, so the panel moved when the data were extended. It now begins 60 days before `config.BREAK`, and a test checks that the closure and every labelled date are inside.
- **T54, a new check.** Chapter 2 derives that an average gives neighboring returns a correlation of 1/4, and the thesis never looked for it. The correlation of Shanghai's return with the one before it is 0.19 before the closure and 0.25 after it. The settlement-window model gives 0.14 to 0.21 for the average and zero for a last price. For Brent and WTI every interval includes zero. A slow reaction or thin trading could leave a similar trace, and the text says so. The check is marked as added after the results were known.
- **"Planned".** The word stood for two rules. "The planned rule" now means the lag rule of the proposal only (p = 0.22, and p = 0.047 without April 20, 2020). It is given beside the main test in Table 4.17 and in the Conclusion. The rule of the false-gain simulation is "the rule fixed before the run".
- **Statements made narrower or completed.** The model with seven lagged changes rejects and has clean residuals. A search with a minimum regime of 10 percent cannot find the closure. The hedge lowers the expected shortfall of a buyer by about 30 cents. The Gregory-Hansen test rejects in 120 of 120 specifications with one statistic and 119 with the other, which shows a relation and not a shift. The Conclusion now answers the question on the number of relations.
- **Decision on the 2022 archive.** It is not given out, because FRED marks its gold index as needing approval. `README.md` had said the opposite and now agrees with Appendix A.
- **Decision on the general objective.** It is called met, with the question of fragmentation left open, and no longer "met in part".
- **Left as they are.** Sixty-seven optional points of style.
- **Verification.** 1,128 tests passed and 1 was skipped. All earlier keys of `numbers.json` have their old values, and 27 are new. T54 is new and the other tables have the same bytes. Two checks in `tests/test_claims.py` held sentences corrected here and now hold the new ones, with their comparisons unchanged. The manuscript has 162 pages, and the four chapters end on page 78.

## S-027 · December 27, 2026 · Guides and working notes taken out

The rulebook, the guides of the folders, the schedule and the retrospectives of the original study, and the notes of the check behind S-016 to S-022 are no longer in this repository. They dealt with how the work was organized.

- **What a reader needs from them** is now in `ARCHITECTURE.md`: the modules and the allowed imports of each package, the notes on vintages, on the build of the PDF and on the tests, and a list of the plans and logs. `tests/test_repo.py` compares these tables with the code. The list of modules must now match in both directions, and the column of imports is checked as well.
- **Wording of the logs.** Passages that described how a check was carried out were made shorter, and the marks given in readings of the text were taken out. The decisions, their reasons, the numbers and the limits are the same.
- **Paper summaries.** `docs/papers/paper_summaries/` is ignored by git and stays on the author's computer. They are reading notes, and nothing in the code or the thesis loads them.
- **Unchanged.** No setting, table, figure, key or sentence of the thesis changed, and the rebuilt PDF has the same bytes.

## S-028 · December 27, 2026 · Invalid values in simulated tests, and three readings made exact

A further check looked at what the code does with values that are not finite, at the abstract, and at comparisons that rounding makes stronger than they are.

- **Simulated p-values.** `rank_from_trace` returned a rank for a critical value that was not finite. `bootstrap_lr_weak_exogeneity` returned p = 1 when every draw had failed and p = 6 when five draws were infinite, because the numerator and the denominator did not count the same draws. `core_lib/draws.py` now holds one rule for all simulated p-values: only finite draws count, in both places, and there is no p-value if the observed statistic is not finite or if fewer than half of the draws are. The share of one half is a choice. The tables that record the number of usable draws show all 2,000 of them, so the limit was never close.
- **The same fault elsewhere.** The p-value of the band test, the calibrated p-values of the mean shift, the unit-root rule, the break search, the count of losses beyond a limit, the jump search and two half-lives also returned an ordinary value for an undefined input. Each now stops with an error, and every case has a test.
- **Effect on the results.** None. The checks reject inputs that never occurred in the analysis.
- **Abstract.** It says that the filter acts on the logarithms of the prices. It gives the correlations over all valid pairs and the difference on shared dates as two separate measurements. It says that the evidence for the higher mean and the higher threshold was weaker at the first cutoff and that the later data are an exploratory extension. "Became firm" is withdrawn.
- **The threshold.** It was described as the range within which gaps are left open. The results do not show that: at the headline delay after the closure neither slope differs from zero, and the two do not differ from each other. The text now calls it the size of the gap at which the coefficients change. "Wider band" stays as the name of a higher threshold, and Chapter 1 and Section 4.6 say what it does not show.
- **Rounding.** Under a wider rule the largest false gain is 0.0722 and the estimate 0.0723. Table 4.17 had said that it reaches the estimate. It now says that it practically reaches it and stays just below. A p-value of 0.0503 had been printed as 0.050 in Table 4.5 and has a fourth digit now. A reading of the whole text found no other comparison that depends on rounding.
- **Coverage.** The text already said that the 90 percent intervals of the contrast are too narrow for the short period. It now also says that the other bootstrap intervals are nominal, and the Limitations repeat the figure of 84 percent.
- **Guide.** The table of folders in `docs/GUIDE.md` listed three that are not in this repository.
- **Verification.** 1,192 tests passed and 1 was skipped, in the repository and in a copy that holds only the files of the next commit. The final code ran all 35 stages from the two archives in a clean copy, with the documented command and no warning. It gave the same 2,437 keys, the same 16 figures and the same 53 tables. Fifty tables have the same bytes, and T10, T15 and T23 differ by less than 1e-11. No value is undefined, and every p-value lies between 0 and 1. The manuscript has 162 pages, and the four chapters end on page 78.

## S-029 · December 28, 2026 · Old references, three answers restated, and the final repository

- **Old references.** Comments, docstrings, `.gitignore`, `ARCHITECTURE.md`, the guide of the pilot and the comments of the bibliography named files that stayed with the original study, or a section of `ARCHITECTURE.md` that has another number now. They were corrected or now state the fact itself. The logs and the proposal of the original study keep their wording, and a note at the top of each says what stayed there. No executable line changed: the syntax trees of all changed Python files are the same without their docstrings. The stages were therefore not run again, and the rebuild of S-028 still holds.
- **Entry S-012.** It had read one answer as the supervisor's agreement to analysis after November 8. Only the page count was confirmed. The entry and Section 6 of `RESTRUCTURE.md` now separate what was confirmed from what was assumed, and say that the registration of the title was intended for December 28.
- **Spaces in the figures.** Matplotlib ends each line of an SVG path with a space, in all 16 figures. The library offers no setting for it. The figures are left as they are, because generated files are not edited and the spaces have no effect.
- **Repository.** The work of December 26 to 28 was first kept in another private repository. This one starts with a single commit of the checked files. The earlier commits are kept privately.

## S-030 · December 28, 2026 · The repository is to be public

The author decided to open this repository. Appendix A.1 had said that it is private and available on request, and now gives its address. The raw data stay out of it, and the archive of the main results is still given on request. The student ID was taken out of the title page, the proposal and the pilot, and `reports/build_thesis.py --student-id` adds it to the copy for the school. The two built PDFs of the pilot carried it and were left out, and its sources stay. Two remarks in the old decision log that dealt with the supervision and not with the study have the wording of the earlier public copy. No result and no other sentence of the thesis changed.

## S-031 · December 28, 2026 · The second line of the title

The author changed the second line of the title from "Price Cointegration and Hedging Risk Before and After the 2026 Strait of Hormuz Closure" to "Cointegration, Hedge Effectiveness and Residual Risk Before and After the 2026 Strait of Hormuz Closure". The first line stays. The title page and the README carry the new one. The text did not use the words "residual risk", so Section 2.8 now defines them as the risk that remains after hedging and names its measures, and the paragraph "Risk that remains" of Chapter 4 is now called "Residual risk". No result changed.
