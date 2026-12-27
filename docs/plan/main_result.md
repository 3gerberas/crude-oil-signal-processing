# The main result (Gate 3, THS-57)

**Status: the draft of November 1, 2026, kept as a record.** The thesis has the final wording: quote its abstract, 1.3 and
the General Conclusion, not this file. The figures below are kept in step with the results (last on December 24, 2026, D-122).

## The result in one sentence

> After the closure of the Strait of Hormuz on March 2, 2026, the speed at which Shanghai crude
> corrects departures from its long-run relation with Brent and WTI, estimated for each period, is
> not detectably lower than before (alpha_SC 0.072 before and -0.001 after; z = 1.00, one-sided p =
> 0.159), and although the threshold of the band within which arbitrage does not act is higher after
> the closure at every delay, the evidence that the band widened holds at some delays and not at the
> headline one, so the sample supports no claim that the market fragmented.

## What each clause rests on

The values are typed here and pinned to `reports/thesis/tables/numbers.json` by
`tests/test_repo.py`, so a rebuild that moves one fails there. The sources are the thesis tables
T15, T17, T31, T32 and T33 and the Results chapter, which says each of them in full.

<!-- keys:start -->
| Role | Key | As written |
|---|---|---|
| alpha_SC before the closure | `head_alpha_pre_daily` | 0.072 |
| alpha_SC after the closure | `head_alpha_post_daily` | -0.001 |
| the headline statistic | `head_z_daily` | 1.00 |
| its one-sided p-value | `head_p_daily` | 0.159 |
| delays at which the threshold is higher after | `tarpost_higher` | 10 |
| delays tried | `tarpost_delays` | 10 |
| widening claim, independent draws | `tarpost_claim` | 8 |
| widening claim, blocks | `tarpost_claim_block` | 5 |
| widening claim at the headline delay | `tarpost_claim_headline` | 0 |
| limit: standard error before the closure | `head_se_pre_daily` | 0.018 |
| limit: standard error after the closure | `head_se_post_daily` | 0.071 |
| limit: daily specifications that reject | `head_rejected_daily` | 7 |
| limit: daily specifications tried | `head_specs_daily` | 11 |
| limit: z with the vector held at its pre-war value | `head_common_z_daily` | 0.54 |
| limit: z in yuan | `head_z_cny_daily` | 0.08 |
| limit: p in yuan | `head_p_cny_daily` | 0.47 |
| limit: share of draws dropped at the headline delay after the closure, percent | `tarpost_dropped_pct` | 72.0 |
| limit: lower outer regime of the yuan estimate at the headline delay, observations | `tarpost_cny_n_low` | 1 |
| limit: earlier rolling windows at or below the last window | `rolling_prewar_below_last` | 6 |
| limit: earlier rolling windows | `rolling_prewar_windows` | 24 |
<!-- keys:end -->

## What the sentence does not say

- **It does not say "no change".** The standard error after the closure is several times that
  before it, so the test cannot tell a fall to zero from no fall at all, and the rolling estimate
  shows the same variability before the war. The thesis commits to the wording "not detectable in
  this sample" (Chapter 1, and Chapter 4, The Daily Comparison).
- **It is not specification-free.** At the headline order of two lagged differences the test does
  not reject; seven of the eleven daily dollar specifications do, six with fewer than two lagged differences and one with seven.
  The headline order is the replication's, which neither information criterion selects, and the
  specifications at the margin of rejection are the criteria's own picks (the Schwarz order after the closure and the
  Akaike order).
- **It does not say Shanghai stopped responding.** Shanghai's coefficient in the cointegrating
  vector moved from about -0.32 to about 0.06, so a near-zero adjustment may mean that Shanghai
  hardly enters the relation. Holding the pre-war vector does not resolve it.
- **It does not carry the yuan.** In yuan the pre-war adjustment is not distinguishable from zero,
  so the test has nothing to lose there, and it does not reject either.
- **It does not say the band widened at the headline delay.** The interval after the closure at
  that delay rests on a minority of its draws, and the yuan version rests on a lower outer regime
  of one observation.
- **It does not say integration either.** The rank after the closure is descriptive, and the
  sample is one event with several phases.

## What the adversarial review found (first pass, November 1, 2026)

D-003 sets the attack: the lag order, the roll dates, the contract identity, the break date and the
standard errors behind the z-test. The first pass (D-072, table T35; its
log stayed with the original study) leaves the sentence as it is: at the headline order no check rejects (z from -0.85 to 1.20, against
1.00 for the headline). It qualifies what the sentence means in two ways, which the
author may want in the wording or only in the Results text and the limitations. The headline cell's
pre-war residuals are serially correlated, and so are those of six of the seven specifications that reject; the seventh, with
clean residuals, lies on the 5 percent line. The pre-war adjustment of Shanghai, the "before" of the sentence, depends on how a few
days are treated: Shanghai's own roll days and April 20, 2020 (corrected on December 24, 2026, D-121; the
first pass blamed the roll days of all three markets). Whether the sentence changes, and the verdict, are
the author's. If the result did not survive, the plan's fallback is Tier A the same evening.

## Wording rules this sentence is held to (the project rules and Chapter 1)

- A failure to reject is "not detectable in this sample", never "no change" (the thesis's own
  commitment, Chapter 1).
- "No cointegration after the break" is not written as fragmentation unless the threshold test also
  finds no mean-reverting outer regime.
- "The band widened" needs non-overlapping bootstrap 90 percent intervals, and here also intervals
  that both rest on enough draws (D-065).
- The rank after the closure is always labeled descriptive.
