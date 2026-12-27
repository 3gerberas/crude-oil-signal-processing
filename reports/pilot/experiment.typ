#import "template.typ": phnote, num, longdate, nums, commas, cnt, cont, in-words

// Chapter 3, data and sample construction. Counts of 1,000 or more get thousands separators.
#let pct(s) = str(calc.round(float(s), digits: 2))
#let iso-long(s) = {
  let p = s.split("-").map(int)
  datetime(year: p.at(0), month: p.at(1), day: p.at(2)).display("[month repr:long]\u{00a0}[day padding:none], [year]")
}
// The SC row of the roll table that falls on the split date (T02 columns:
// 6 roll date, 9 roll gap in percent, 10 spliced return in percent).
#let split-roll = csv("../thesis/tables/T02_roll_dates.csv").slice(1).find(r => r.at(0) == "SC" and r.at(6) == nums.break_date)
// The two expiry dates quoted in the contract-mechanics section are read from T02: the build stops if they move.
#let sc-expiry(y, m) = csv("../thesis/tables/T02_roll_dates.csv").slice(1).find(r => r.at(0) == "SC" and r.at(1) == y and r.at(2) == m).at(3)
#assert(sc-expiry("2025", "10") == "2025-09-30" and sc-expiry("2018", "10") == "2018-09-20", message: "the SC2510 or SC1810 expiry date quoted in the contract mechanics has changed")

// T03, pivoted from one row per (series, reason) to one row per reason.
#let missing = csv("../thesis/tables/T03_missing_data.csv").slice(1)
#let reasons = missing.map(r => r.at(1)).dedup().filter(x => x != "Unexplained") + ("Unexplained",)
#let missing-days(series, reason) = {
  let m = missing.find(r => r.at(0) == series and r.at(1) == reason)
  if m == none { [--] } else { m.at(2) }
}
#let missing-total(series) = missing.filter(r => r.at(0) == series).map(r => int(r.at(2))).sum()

= Experimental Design and Parameters <ch-data>

#include "processing.typ"

#include "checks.typ"

== Design of the Comparison <sec-design>

The design estimates the same models on prices from before the closure and from after it, and compares the results.
The second window starts on #longdate("break_date"), a date taken from the chronology of events
and not from the searches for breaks in the data. The comparison covers three futures markets,
with Shanghai crude priced in dollars in the primary model. Because there is a single disruption and
no unaffected comparison market, the design cannot isolate the effect of the closure
from other changes in supply, demand or trading conditions. @tab-design gives, for each research question, the evidence used and the
rule by which it is read.

#block(breakable: false)[#figure(
  table(
    columns: (1fr, 1.35fr, 2fr), align: left,
    table.header([Question], [Evidence], [Decision or interpretation]),
    [Timing], [Shifted return pairs], [Compare lags zero and one on common dates. Report all shifts as exploratory (@sec-extract).],
    [Q2. Adjustment], [Split-sample VECM], [One-sided test of a fall in Shanghai's coefficient, with a bootstrap check (@sec-split).],
    [Q2b. Band], [Threshold regression], [Compare intervals at the same delay and check the reliability of all four intervals (@sec-threshold).],
    [Q1. Rank], [Johansen trace], [Report the post-closure rank descriptively (@sec-vecm-method).],
    [Break timing], [Break searches and a fixed-date test], [Assess whether a shift coincides with the event and how precisely it can be dated (@sec-break-method).],
    [Q3. Risk], [Hedge returns and losses beyond the limits], [Measure the variance removed and test coverage of the pre-war limits separately (@sec-hedging).],
    table.hline(),
  ),
  caption: [],
) <tab-design>]

A *cell* fixes the frequency, sample, calendar (@sec-panel), treatment of the negative
WTI settlement and currency of Shanghai crude. A specification also fixes the lag order.
An *arm* is a variant that changes one feature, such as whether the equilibrium relation is
re-estimated, and the headline model is the primary specification. Rules described as pre-registered are those of the internal proposal (@sec-hypotheses), because the study used no external registry, and @sec-posthoc distinguishes later decisions.

#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    set text(size: 10.5pt)
    let step(body, shade: false) = block(width: 100%, inset: 6pt,
      stroke: 0.5pt, fill: if shade { luma(242) } else { white },
      align(center, body))
    grid(columns: (1fr, 1fr, 1fr), column-gutter: 8pt, row-gutter: 4pt,
      align: center + horizon,
      grid.cell(colspan: 3, step([*Brent, WTI and Shanghai settlements* \ Align trading dates, convert prices and identify contract rolls], shade: true)),
      grid.cell(colspan: 3, [↓]),
      grid.cell(colspan: 3, step([*Event split on #longdate("break_date")* \ Construct the pre-war and post-closure samples])),
      [↓], [↓], [↓],
      step([*Price levels* \ Rank and adjustment]),
      step([*Price spread* \ Breaks and thresholds]),
      step([*Log differences* \ Correlations and risk]),
      [↓], [↓], [↓],
      grid.cell(colspan: 3, step([*Evaluation* \ Compare estimates, intervals and sensitivity to model choices], shade: true)),
    )
  },
  caption: [],
) <fig-workflow>]

@fig-workflow shows how the three paths differ. The price levels
preserve contract changes, the spread depends on the fitted weights, and the primary
risk sample excludes returns across a roll in either leg of the hedge.

== Contract Mechanics <sec-contract-mechanics>

Brent and WTI enter the system as vendor-maintained continuous front-month
series. The vendor's continuous series for SC, `SC0`, is built differently: on each date it
tracks the main contract, the INE contract that is most actively traded, rather than the one
closest to delivery. A cross-check against the exchange's daily
records, as a second vendor feed reports them, found that `SC0` reported the prices of
the highest-volume contract on every sampled date. A later check on September 22,
2026, found it reporting SC2611, the main contract, rather than SC2610, the nearest. On the day a roll crosses over,
the series can lag the exchange's volume ranking by one session. The effect of using the main contract on the headline test is reported as a check (@sec-adjustment-checks), so how much the choice of the nearest contract matters is measured for that test alone.
The difference between the two contracts matters because the cointegration, VECM and TAR stages are specified on unadjusted front-month levels, and a main-contract series
moves between maturities on a liquidity criterion, so part of its variation is
movement along the forward curve. The SC leg is therefore rebuilt from primary
data. Every contract INE listed on every SC trading day from
#longdate("sc_first_date"), to #longdate("sc_last_date"), is archived
(#cnt("sc_contract_days") contract-days across #num("sc_distinct_contracts")
distinct contracts). The front-month series is the listed contract with the
earliest delivery month strictly after the current month. It is taken on each of the
#cnt("sc_trading_days") trading days and uses #num("sc_contracts_used") contracts.

The price taken for each contract is INE's daily settlement, the volume-weighted
average of all the trades of a trading day, and an INE trading day begins with a
night session on the evening of the previous working day @ine2024crudemanual. The
trading day of #longdate("break_date"), therefore began on the evening of Friday, February
27, a night session INE did not cancel @ine2025holidays, before the
operations of February 28. The first settlement of SC after the split mixes trades
made before the operations with trades made after them. The prices of Brent
and WTI on that date, by contrast, come from sessions that opened after the operations.
The settlement of SC on the following trading day is the first made only of later trades. The split is not moved for this one observation.

// The contracts whose last trading day fell before the last Shanghai trading day of its month: every SC row of T2
// is an observed switch, so a contract that ran to the end of its month is replaced on the first row of the next.
#let roll-early = csv("../thesis/tables/T02_roll_dates.csv").slice(1).filter(r => (
  r.at(0) == "SC" and r.at(3).slice(0, 7) == r.at(6).slice(0, 7)
)).map(r => "SC" + r.at(1).slice(2) + if r.at(2).len() == 1 { "0" } else { "" } + r.at(2))
The date on which the series switches contracts is read off the listing and is not derived from INE's published rule, under which trading ceases on the last trading day of the month before the
delivery month. The rule describes recent contracts: SC2510 last appears on September
30, 2025. It does not describe #roll-early.len() of the earlier contracts, the last of them #roll-early.last(), which stopped
trading before the end of the month. SC1810, for example, last appears on September 20, 2018. A rule-derived date would have
misdated those rolls and spliced the series at the wrong price. @tab-roll-dates records each switch and the return it
introduces. The three legs roll on different schedules, so on a given day their front months can be for different delivery
months. Each spread between two legs therefore contains the difference between two points of the forward curve, and a widening
of a spread after the closure may be partly a change in that curve.

=== Brent and WTI Roll Dates

The vendor does not publish the convention behind the Brent and WTI series, so
their roll dates are computed from the exchanges' rules. WTI terminates three
business days before the twenty-fifth calendar day of the month before delivery,
or four if the twenty-fifth is not a business day. Brent terminates on the last business
day of the second month before delivery, with an adjustment at the New Year. The front contract trades through that last day, so the roll date is the next trading
day, on which the series first shows the price of the next contract. On five Brent roll dates in 2018 and 2019 the vendor repeats the last price of the old contract instead. The published settlement price of
the next contract replaces it on those days (@tab-brent-corrections). @app-roll-dates reports every
contract month, together with a search for large returns around each last day. Business
days leave out weekends and public holidays: those of the New York exchanges for WTI, and those of
England for Brent, whose rule counts London business days.

For SC the switch is observed and the size of each splice can be measured. For Brent
and WTI the date rests on the rule and the size cannot be measured, because without per-contract history
there is no second price on the switch day to compare against. Every roll-gap figure in
this thesis is therefore an SC figure.
=== Unadjusted Levels and Returns on Roll Days

The cointegration, VECM and TAR models use unadjusted front-month prices.
Cointegration is a statement about levels, and back-adjusting a series shifts every
historical level by the accumulated gaps, whereas a return is distorted only on the roll day.
For the risk analysis, #cite(<aluigi2026illiquid>, form: "prose") provide one
way to avoid a mechanical jump in returns by subtracting the roll gap. That
requires the prices of the expiring and of the incoming contract, which the vendor series do not provide for Brent
and WTI, so the primary risk sample excludes returns on dates when either leg
rolls (@sec-hedging). The alternative retains those dates.

#cite(<fanelli2026hmm>, form: "prose"), whose study is replicated in
@app-robustness, set roll effects aside. They accept that a rolled series carries a
non-negligible roll yield, the part of a futures return that comes from the slope of the forward curve (@sec-rolls).
They argue, however, that it is common to the three legs, so that
it largely offsets within a cointegrating combination whose coefficients sum to
about zero. Across the #num("roll_switches_sc") SC switches the median absolute
gap between the expiring and the incoming contract is
#num("roll_gap_abs_median_pct_sc", digits: 2) percent of price, and
#num("roll_gap_positive_sc") of the gaps are positive, the incoming contract
trading above the one it replaces. A two-sided binomial sign test against a gap
equally likely to fall either way rejects, with $p$ #num("roll_gap_sign_test_p").
The test treats the signs as independent, however, and a persistent slope of the forward curve
would make them dependent, so the $p$-value overstates the evidence.

The count is consistent with a systematic SC roll yield, which Fanelli et al. allow for. It does not test whether the yield cancels across legs, because the
Brent and WTI splice sizes are not observable here. The levels stay unadjusted, as
the research design specifies and as the replication requires, and the per-switch
gaps in @app-roll-dates show how large each step is.

=== Liquidity of the Nearest Contract

On #cnt("sc_thin_days") of #cnt("sc_trading_days") trading days, fewer than
#cnt("sc_thin_volume_lots") lots of the nearest SC contract traded. On
#cnt("sc_zero_volume_days") of those days there were no trades, so the settlement
was a calculated price. The nearest delivery lay more than one month ahead on
#cnt("sc_months_ahead_gt1_days") days. The nearest contract is kept on the thinly traded days as well. This keeps the rule
consistent, and switching to the most active contract would change the exposure, but thin
trading can make daily adjustment appear slower.

Trading costs also differ across markets. #cite(<fanelli2026hmm>, form: "prose")
estimate effective half bid–ask spreads of 53.71 basis points for SC, 5.80 for
Brent and 20.24 for WTI. The bid–ask spread is the gap between the highest price a buyer offers and the lowest price a seller accepts, here
relative to the price, and a basis point is one hundredth of a percentage point. These are costs of trading and do not measure the full cost of moving a barrel
between regions.

== Data Preparation <sec-panel>

=== Currency

SC settles in yuan and Brent and WTI in dollars, so one leg must be converted.
Converting SC puts a second integrated process, the exchange rate, into the
Shanghai leg alone. A break in the dollar price of SC could then be a break in the
yuan--dollar rate rather than in the oil market. Leaving SC in yuan instead gives up
comparability of levels. Both choices have a drawback, so the system is
estimated in both currencies, and a result that appears in only one is reported as such. The dollar system is the headline and the yuan system a check on it (@sec-split).
The conversion uses the Federal Reserve's yuan--dollar rate, quoted as yuan per
dollar, so the dollar price is the yuan settlement divided by it,
$ p_t^"USD" = p_t^"CNY" / "FX"_t, $ <eq-fx>
#cont where $p_t^"CNY"$ is the settlement of SC on day $t$ in yuan per barrel, $"FX"_t$ is the rate in yuan per dollar and $p_t^"USD"$ is the
price in dollars per barrel. The rate itself has two imperfections. It is a noon New York
quotation, struck after the Shanghai settlement on the same calendar day, and no free source
offers a Shanghai-close rate. It also prints on United States business days while SC trades
on the Shanghai calendar, so #cnt("sc_fx_same_day_days") of the
#cnt("sc_trading_days") trading days have a same-day quotation and
#num("sc_fx_carried_days") do not. Those take the most recent rate on or before
them, at most #num("fill_cap") business days old, and each observation carries its
rate's own date so that the substitution can be audited. The longest carry is
#num("sc_fx_max_lag_business_days") business days. The last day of the sample is not a carried day, because the rate was also
observed on #longdate("fx_last_obs"). #if nums.sc_usd_missing_days == 0 [No dollar price is missing.] else [Where no
quotation lies within the bound the dollar price is left missing, which happens
on #num("sc_usd_missing_days") days.]

=== Calendars and Frequency

The three series do not trade on the same days, so one calendar must be the
reference. This thesis takes Shanghai's, the shortest of the three, as #cite(<zanatta2025statarb>, form: "prose")
does for a system that contains the same three markets. A day on which Shanghai did not trade has no row.
Zanatta leaves an Atlantic gap empty, whereas this thesis carries a value forward for a short time, as
described next. The tables call this calendar "Nulls preserved," because it does not pad the days without Shanghai trading, as the replication's calendar does. The daily panel's
#cnt("panel_daily_rows") rows, one per Shanghai trading day, all carry four prices: Brent, WTI, and SC in
both currencies. Where an Atlantic contract did not trade on a Shanghai trading day, its value on the previous
Shanghai trading day is carried forward, for at most #num("fill_cap") Shanghai trading days. A longer gap would be left
empty, but no gap in this sample is longer. The carried value is flagged in
its own column so that any stage can exclude it. On almost every carried day that value is the contract's
own last settlement. The exception is the first session after the Spring Festival of 2024, which fell on a US
holiday, so that the value carried is the one from before the festival and not the Atlantic settlement of the
previous Friday. A carried value contributes a return
of exactly zero, which lowers measured volatility and adds serial correlation
that comes only from the filling rule, so the carry is capped and flagged. #cite(<di2021shanghai>, form: "prose") instead carry the last price forward whenever
one of their markets is closed (@sec-baselines). Over a long closure this records a run of zero changes and
delays the measured response until trading resumes, which is what the cap limits.

The weekly series is the Monday observation. It has #num("panel_weekly_rows") observations, because a week
whose Monday is not a Shanghai trading day has none. The choice of Monday follows the replicated study. Six prices of Brent and WTI read from
its first figure equal the Monday prices to the cent. The number of observations agrees: in the final year of its sample, which it holds back for
testing, the study reports #num("ffr_test_mondays") weekly observations, the number of Mondays in the
window. The count alone rules out only Fridays, of which there are #num("ffr_test_fridays").

A second pair of panels, the replication panels, follows that study's own convention: every weekday is present and a non-trading day carries the
previous value. Two days are left out: the first day of trading of SC, #longdate("sample_start"), which
the study's published counts show it dropped, and #longdate("wti_negative_settlement"), the day on
which WTI settled below zero, which the thesis's own panels keep. The pair holds #cnt("panel_ffr_daily_rows")
daily and #num("panel_ffr_weekly_rows") weekly observations, matching the published figures. The thesis therefore uses three calendars:

- its own panels follow the Shanghai calendar, have no row for a day on which Shanghai was closed, and cap the carry-forward;
- the replication panels follow the replicated study, with padded weekdays that carry the previous value
  without limit and leave out the two days above;
- the thesis's own panel without #longdate("wti_negative_settlement"), is used where a comparison needs it (@sec-reconciliation).

The study's sample,
#longdate("sample_start"), to #longdate("reconcile_end_replication"), is called here the replication window.
Over that window SC traded on
#cnt("sc_days_ffr_window") days and in #num("sc_weeks_ffr_window") of the
window's calendar weeks, because INE closes for a whole week at the Spring
Festival and at National Day. That leaves #num("sc_weeks_closed_ffr_window") weeks
without any Shanghai observation, and carrying a value forward within
the fill cap cannot supply one.
INE, ICE and NYMEX trade in different, partly overlapping sessions, so the three
settlements in one daily row are struck at different clock times.
#cite(<yang2020transmission>, form: "prose"), using five-minute data from the
first three months of INE trading, find that SC adjusts to deviations from its
relationship with Brent and WTI in INE's overnight session, when the Atlantic
markets are open. They also find that SC leads them in its daytime session. A daily panel referenced
to Shanghai is therefore likely to show SC responding, because the Atlantic close
that preceded it is already in SC's information set. The weekly frequency absorbs
a session offset that the daily frequency cannot, but it does not remove the offset. That is part of the
reason @ch-results reports daily and weekly results side by side.
=== Missing Trading Days

Completeness is measured against the calendar weekday: every Monday to Friday in
the sample window, of which there are #cnt("audit_weekdays"). Against that
reference Shanghai did not trade on #num("audit_gaps_sc") weekdays, Brent on
#num("audit_gaps_brent") and WTI on #num("audit_gaps_wti"), and @tab-missing gives the reason for each one that
could be explained. Almost all are public holidays. The Spring Festival and
National Day close the exchange for runs of consecutive days, which is why some
weeks have no Shanghai observation, whereas the Atlantic venues lose single days
that the fill rule bridges.

The count of missing days also checks the panel. An Atlantic gap becomes a carried value only if
Shanghai traded that day. On the #num("audit_closed_everywhere") weekdays of an Atlantic gap
when Shanghai was closed as well, there is no panel row to carry anything into. Subtracting
those from each Atlantic gap count predicts #num("audit_carried_brent") carried
values for Brent and #num("audit_carried_wti") for WTI, and the panel's own flags
count #num("panel_brent_filled") and #num("panel_wti_filled"). The predicted and the flagged count agree for each series. They come from separate calculations on the same raw files.

Across the three series, #in-words("audit_unexplained") venue
closures fall outside every public-holiday calendar consulted, on
#in-words("audit_unexplained_days") distinct days
(#nums.audit_unexplained_dates.split(", ").map(iso-long).join(", and ")), one of
which closed two venues at once. One further Shanghai closure, on
#longdate("audit_adjacent_dates"), sits immediately before a Spring Festival
block and is read as the exchange extending that holiday by a day. Of the two
unexplained days, one appears against both Atlantic series but not Shanghai, as a one-off
closure of the US exchanges would. The other appears against
Shanghai alone with no Chinese holiday near it, which fits a gap in the vendor's history as well as it
fits a real closure. Prices alone cannot settle the cause, so both days stay unexplained.

#figure(
  text(size: 9pt, table(
    columns: 4,
    align: (left,) + (center,) * 3,
    table.header([Reason], [Brent], [WTI], [SC]),
    ..reasons
      .map(reason => (
        reason,
        ..("Brent", "WTI", "SC").map(series => missing-days(series, reason)),
      ))
      .flatten(),
    table.hline(),
    [*Weekdays closed*],
    ..("Brent", "WTI", "SC").map(series => [*#missing-total(series)*]),
    table.hline(),
  )),
  caption: [],
) <tab-missing>

@tab-missing counts, by reason, the weekdays on which each series did not trade. The reasons
come from the Chinese, US and UK public-holiday calendars. Labor Day is the holiday in early September for Brent and WTI and the
one around May 1 for SC. Substituted
working days, which China schedules around a holiday block, are attributed to the
festival they bridge, and "Unexplained" means that no calendar consulted accounts
for the closure.

== Sample Construction <sec-sample>

The main comparison uses all eligible observations from
#longdate("sample_start"), through #longdate("prewar_end"), for the pre-war
window. The second window runs from #longdate("break_date"), through
#longdate("sample_end"). This gives #cnt("desc_n_pre") daily sessions
before the split and #cnt("desc_n_post") after it. The corresponding
weekly counts are #cnt("desc_n_pre_weekly") and #cnt("desc_n_post_weekly").
Estimation uses fewer observations when differencing, lagging or omitting
roll dates requires it. Each table reports the sample appropriate to its model.

The replication panel ends on #longdate("reconcile_end_replication"), where the sample of the
replicated study ends. Its purpose is to check whether the published pre-war result can be
recovered under comparable assumptions. The full pre-war window then
provides the baseline for the event comparison (@sec-prewar). The check of the break searches
against the invasion of Ukraine in 2022 uses the thesis's own panel, and only the published study reproduced beside that check has its own series and dates
(@sec-validation). Neither exercise adds observations to the short
post-closure sample.

#include "model-settings.typ"

== Software <sec-software>

The analysis is written in Python. @tab-software lists the main software with the version used. The unit-root tests and the stationary bootstrap come from
published packages, as does the error-correction model of the replication and the pre-war baseline. The comparison before and after the closure uses an
estimator written for this thesis, which is checked to return the package's estimates. The trace and likelihood-ratio tests, the Gregory--Hansen and
Bai--Perron searches, the threshold model and the coverage tests were also written for this thesis, and each is checked on data for which the answer is
known, such as a simulated series with a break planted at a chosen date.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: (auto, auto, 1fr), align: (left, center, left),
    table.header([Software], [Version], [Used for]),
    [Python], [3.12], [All calculations],
    [Polars], [1.44.2], [Aligning and joining the price series],
    [NumPy], [2.5.3], [Simulations and the methods written for this thesis],
    [SciPy], [1.18.1], [Probability distributions and numerical optimization],
    [statsmodels], [0.15.0], [Lag selection, the error-correction model of the replication and the baseline, the critical values of the trace test and residual checks],
    [arch], [8.0.0], [Unit-root tests, residual-based cointegration tests and the stationary bootstrap],
    [Matplotlib], [3.11.2], [Figures],
    [akshare], [1.18.97], [Download of the Shanghai contracts],
    [yfinance], [1.7.0], [Download of the Brent and WTI series],
    [Typst], [0.15.1], [Typesetting],
    table.hline(),
  )),
  caption: [],
) <tab-software>]

The random numbers start from one fixed seed, 20260925, so a second run gives the same draws. The other fixed values, such as the number of
bootstrap draws and the block length, are stated with the methods they belong to.


#heading(level: 2, numbering: none, outlined: false)[Chapter Summary]

The session grid stays fixed through differencing and shifting. Every correlation carries a count of valid pairs. A separate comparison keeps the same Shanghai dates at both lags. The model and risk estimates use their original samples so that the new analysis can be checked against an existing variance calculation.
