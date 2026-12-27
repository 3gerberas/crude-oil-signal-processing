# Protocol of the signal analysis

Written on December 26, 2026, before any stage of `src/signals/` was run at the new cutoff.

## What had been seen

- The original study froze its analysis on November 8, 2026. All its results at the cutoff of September 30, 2026 were known.
- The pilot (`reports/pilot/`) had measured the lag profile, the matched contrast, the clock control and the deletion check at that cutoff. The correlation was largest at lag +1 in both periods.
- A rough simulation on December 26 showed that settlement windows alone can give a positive adjustment coefficient when the true one is zero.

Every result of `src/signals/` is therefore exploratory. The hypotheses Q1, Q2, Q2b and Q3 keep their original tests and rules.

## Data

- Cutoff: Friday, December 11, 2026, the end of the last full week before December 15. The author chose the extension on December 26, after seeing the results to September 30. Both cutoffs are reported.
- The tables at the original cutoff are kept in `reports/baseline/tables`.
- Split, masks, roll dates and fill cap are unchanged.

## Settings

| Item | Setting |
|---|---|
| Pairing | Atlantic return on row n with the Shanghai return on row n + k. Positive k means Shanghai is later |
| Lags | -5 to +5 |
| Masks | Base: both returns defined, no roll on either leg. Fresh: also no carried Atlantic price at either end |
| Contrast D | Correlation at +1 less correlation at 0, on the same Shanghai dates |
| Resampling | 2,000 circular block draws of matched triplets, 90 percent interval, block 20, with 10 and 30 beside it |
| Change in D | After less before, from independent draws of the two periods |
| Equal stretches | D on consecutive stretches before the closure, each with as many sessions as the period after it, counted back from the last session before the closure |
| Deletion | One return row removed at a time |

## Settlement-window model

One latent price observed by two clocks on a grid of half hours, Beijing time, weekdays only.

- Atlantic: the price at 02:30 on the next day (14:30 in New York, summer time).
- Shanghai: the mean over 21:00 to 02:30, 09:00 to 11:30 and 13:30 to 15:00. The night session's share of the weight is 0.3, 0.5 or 0.7.
- Share of the news in New York hours: the variance of a half hour from 20:00 to 02:30 is 1, 3 or 6 times that of any other.
- Compared with a second Shanghai clock that reads the last price of the day only.

The volumes and the intraday variance are assumptions. Daily data cannot check them.

## False adjustment gain

Two prices share the latent price and differ by a gap that closes with a half-life of 4, 8 or 20 days. The standard deviation of the daily shock to the gap is 0.5, 1.0, 1.25 or 1.5 times that of the shared price.

- The true share of the correction made by Shanghai is 0 or 0.5.
- The gain is the least-squares coefficient of Shanghai's change on the last gap, with 0, 1 and 2 lagged changes and known weights. The published model estimates its weights and has three prices, so the comparison is of size only.
- 200 records per setting, each as long as the period before the closure.
- **Reading rule.** Only settings whose correlation at lag +1 lies within 0.05 of the pre-closure Brent value count. The thesis reports their whole range beside the published gain. If the range includes the published gain, the text says that the gain can be produced by settlement times alone.

---

## Added on December 27, 2026, after all results were known

The settings above and the results they gave stay the reference. These checks were added by a later check of the whole work (S-018). They are
run by the stages `signal_checks`, `backtest` and `cutoffs`.

| Check | Setting |
|---|---|
| Currency | The contrast with the Shanghai return in yuan, same masks, 2,000 draws, block 20 |
| Volume | The contrast on returns whose two sessions both had a trade in the nearest Shanghai contract, and on those with at least 100 lots (`config.THIN_VOLUME_LOTS`, the limit the data section already used) |
| Interval of the change | 1,000 pairs of records from two clocks with noise, both with the correlations of Brent before the closure, on the real lengths and masks, 2,000 draws, block 20. The true change is zero |
| False gain | The reading rule with a tolerance of 0.025, 0.075 and 0.100, with a target from price changes instead of log returns, and with a night share of 0.3 and 0.7 |
| Cutoffs | Rejections of the adjustment test at both cutoffs, on the daily dollar specifications that were estimated at both (T47) |
| Hits of the loss limits | A 90 percent interval of the share of hits from the stationary bootstrap, mean block 20, 2,000 draws |

One correction concerns the price models: a lag order is compared and estimated only if the rows can carry it (S-016).
