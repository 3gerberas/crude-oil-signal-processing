# Restructuring plan, revision 3

December 26, 2026. This replaces revision 2 ([`Time-Domain-Thesis-Plan.pdf`](Time-Domain-Thesis-Plan.pdf)) where the two differ. Everything not named here stays as in revision 2: the title (its second line was changed on December 28, S-031), the four chapter titles, E1 to E3, the masks, the sign of the lag, the rule that no result is required to have a certain sign.

## 1. What changed from revision 2, and why

| # | Revision 2 | Now | Reason |
|---|---|---|---|
| 1 | Two clocks that each read one price | Shanghai's clock is an average over its trading day | Shanghai settles at a volume-weighted average. Two single readings predict a correlation of exactly 0 at lag +2, but Brent shows 0.20 before the closure. An average gives 0.03 to 0.15, so it explains part of it and leaves a rest. An average is also a filter, so the subject gains an example from the data themselves |
| 2 | Timing affects only the correlation | A test of how much of the adjustment gain timing can create | The error-correction model reads the same two clocks. This links the signal part to the main result of the original thesis |
| 3 | Eight new code packages | The tested code copied unchanged, plus one package, `src/signals/` | Rebuilding tested code costs days and adds errors |
| 4 | No dates | Dates, a go/no-go on January 4 and a fallback | The defense is on January 18 |
| 5 | Theory moves into Appendix B | Theory is cut and becomes Appendix C. A list says which exhibits stay in Chapter 4 | Appendix B would have grown from 21 to about 76 pages |
| 6 | Section 2.7 Moving Windows, and 60-session rolling correlations | Section 2.7 Error Correction as Feedback, and nine equal stretches before the closure | A 60-session correlation is too noisy to read. The price model needs its theory in the body |
| 7 | Cutoff September 30, 2026 | Cutoff Friday, December 11, 2026 | The author's decision of December 26. It adds 47 sessions after the closure (147 to 194). Both cutoffs are reported |

## 2. What the thesis can say

First readings at the new cutoff. All are exploratory except the headline test, whose rule was fixed in September.

| Result | To September 30 | To December 11 | Reading |
|---|---|---|---|
| Adjustment of Shanghai, before to after | 0.072 to -0.001 (se 0.071) | 0.072 to 0.009 (se 0.061) | No reliable change at two lags |
| Headline test | z = 1.00, p = 0.159 | z = 1.00, p = 0.160 | Same verdict, but 3 of 6 roll-day checks now reject, against none |
| Shift of the spread at the closure | $2.47, p = 0.061 | $3.02, p = 0.004 | **Now below 5 percent.** Second look, see S-011 |
| Last break found, 5 percent search | 2026-03-17 | 2026-03-18 | Same place |
| Band, delay 1, before to after | $2.87 to $5.63, claim at 5 of 10 delays | $2.87 to $5.91, claim at 8 of 10 delays | **The widening rule is now met at the main delay.** See S-011 |
| Risk removed by a Brent hedge after the closure | 5.1 percent (2.1 to 9.4) | 4.5 percent (1.8 to 7.7) | Small in both |
| Breaches of the 95 percent limit, price rise, hedged | 25 against 7.0 expected | 29 against 9.2 expected | Limits from before are too low |
| Contrast D for Brent, before | 0.44 | 0.44 (0.37 to 0.51) | Unchanged by construction |
| Contrast D for Brent, after | 0.40 | 0.43 (0.29 to 0.56) | This interval is too narrow: it holds the truth 84 percent of the time, not 90 (S-008) |
| Change in D | -0.04 | -0.01 (-0.17 to 0.14) | No visible change in timing |
| Gain that settlement times create alone, two lagged changes | not measured | 0.010 to 0.063 | The estimate is 0.072. See S-005, and S-019 for what may be said |

**What this means for the story.** Three lines hold at both dates: the timing between the markets did not visibly change, a same-day hedge with Atlantic futures removes little of a Shanghai buyer's risk, and the headline test does not reject at its fixed setting. Two results are stronger at the later date: the price gap shifted, and the band around it widened. The thesis must show both dates for each, because the later date was chosen after the first results.

## 3. Contents and pages

**After the checks of December 27, 2026 (S-016 to S-021)** the page counts below have changed. The log has the present ones.

**Built on December 27, 2026:** 149 pages, of which Chapters 1 to 4 fill 71 (6, 18, 20 and 27), the Conclusion 3, and the appendices 13, 25 and 16. More exhibits stay in Chapter 4 than the table below says (S-013).

| Part | Pages | Sections |
|---|---|---|
| Chapter 1 Introduction | 7 | As in revision 2 |
| Chapter 2 Theoretical Foundations | 18 | 2.1 Discrete-Time Signals (2) · 2.2 Sampling, Averaging and Alignment (3) · 2.3 Statistical Inference (2) · 2.4 Digital Filtering (3) · 2.5 Autocorrelation (1) · 2.6 Cross-Correlation (3) · 2.7 Error Correction as Feedback (2) · 2.8 Residual Variance (1) · 2.9 Literature Review (1) |
| Chapter 3 Data and Methodology | 22 | The twelve current sections. 3.6 adds the masked estimator, 3.11 the controls and the settlement-window model |
| Chapter 4 Results and Evaluation | 28 | 4.1 (3) · 4.2 (11) · 4.3 and 4.4 (3) · 4.5 (1) · 4.6 (1) · 4.7 (3) · 4.8 (3) · 4.9 (2) · 4.10 (1) |
| Conclusion | 3 | Unnumbered, four parts |
| Appendix A Data and Implementation | 15 | Code and data, roll dates, processing details |
| Appendix B Supplementary Results | 30 | Existing diagnostics, plus the exhibits that leave Chapter 4 |
| Appendix C Economic and Econometric Foundations | 15 | Short versions of the current 2.1 to 2.8, for terms the results still use |

Section 4.2 becomes: 4.2.1 Verification on Controlled Signals · 4.2.2 Return Cross-Correlation · 4.2.3 Matched Comparisons · 4.2.4 Stability and Sensitivity · 4.2.5 Settlement Windows and the Adjustment Gain · 4.2.6 Pre-War Price Estimates.

### Exhibits in Chapter 4

The current chapter has 25 exhibits on 35 pages. Eleven stay and seven new ones enter.

| Section | Stays (current number) | New |
|---|---|---|
| 4.1 | Figure 4.1 prices · Table 4.1 returns | |
| 4.2 | Table 4.2 pre-war estimates | Clock offset (F16) · delay recovery (T44) · interval coverage (T46, in the text) · lag profile (F13) · matched contrast (T38) · equal stretches (T41) · settlement windows (F14) · false gain (F15) |
| 4.3, 4.4 | Table 4.4 error correction · Figure 4.5 adjustment | |
| 4.5, 4.6 | Figure 4.7 break dates · Figure 4.9 thresholds by delay | |
| 4.7, 4.8 | Table 4.9 hedge ratios · Table 4.11 loss limits · Table 4.12 coverage | |
| 4.10 | Table 4.14 findings | |
| To Appendix B | Figures 4.2, 4.3, 4.4, 4.6, 4.8, 4.10, 4.11 and Tables 4.3, 4.5, 4.6, 4.7, 4.8, 4.10, 4.13 | Change in the contrast (T39) · row deletion (T40) · settings of the windows (T42) and of the false gain (T43) · clock offset values (T45) |

## 4. Dates

| By | Work | Done when |
|---|---|---|
| Sun, Dec 27 | Steps 1 to 4: repository, data, code, first results | This revision |
| Mon, Dec 28 | The three questions in section 6 are settled | Answers are in the log |
| Done, Dec 27 | Steps 5a to 5c, Chapter 1, Conclusion, abstract, appendices (S-013) | The PDF builds and the checks of the text pass |
| Thu, Dec 31 | Step 5a: 3.1, 3.4, 3.6, 3.11 and 4.1, 4.2 | The signal part can be read alone |
| Sat, Jan 2 | Step 5b: Chapter 2 | Every term in 3 and 4 is explained before its use |
| Sun, Jan 3 | Step 5c: the rest of Chapters 3 and 4 at the new cutoff | Each sentence with a result has its key in `numbers.json` and its check back in the tests |
| **Mon, Jan 4** | **Go or no-go** | See below |
| Thu, Jan 7 | Chapter 1, Conclusion, abstract, appendices | The PDF builds with no missing key |
| Sat, Jan 9 | One review, then the text is frozen | 70 to 80 body pages, all tests pass |
| Mon, Jan 11 | Print files, submission | The form of the school |
| Wed, Jan 13 | Slides and notes | 13 slides, 15 minutes |
| Jan 14 to 17 | Rehearsal | |
| Mon, Jan 18 | Defense | |

**Go on January 4** only if the signal part, Chapter 2 and Chapters 3 and 4 are drafted, and the supervisor has agreed to the new title. **Otherwise defend the original thesis**, version 1.2, which is finished and untouched. The clock control and the false-gain figure can then serve as backup slides.

**Cost.** The author's study plan already fills every day to January 15, with two study days on most dates from December 31. It teaches the original chapters. The writing above does not fit beside it. If the new thesis goes ahead, study Days 1 to 14 and the risk days keep their value, and the break and threshold days can be cut to one summary each, because those results shrink to one page each.

## 5. State of the code

- The original stages run unchanged, apart from the place of the legend in F10. At the old cutoff the nine stages checked gave byte-identical tables.
- `src/signals/` adds `lag_profile`, `controls`, `windows` and `false_gain`, and since December 27 `signal_checks` (S-018). The lag profile and the contrast were written again from the protocol and match the pilot on all 88 values.
- The stage `cutoffs` sets the main results at both cutoffs side by side (T47).
- The text is rewritten and `reports/thesis/thesis.pdf` is built from it. `tests/test_claims.py` compares its statements with the tables, and `tests/test_thesis_pdf.py` compares the PDF with its sources (S-015).

## 6. Questions for the author

1. Is the title already registered with the school, and can it still change?
2. Did the supervisor set the 70 to 80 pages, and does the supervisor agree to analysis added after the freeze of November 8?
3. Is Appendix C acceptable, or must there be exactly two appendices?

**Answered on December 27, 2026 (S-012):** 1. The title was not registered on that day. Registration was intended for December 28. 2. The supervisor wants about 70 to 80 pages for the body. Agreement to analysis after November 8 was not stated separately and is not confirmed. 3. The author thinks a third appendix is allowed, so Appendix C is written. The school has not confirmed it.
