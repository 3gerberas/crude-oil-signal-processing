#import "template.typ": num, nums, cnt, longdate, where, in-words

// Appendix A: code, roll dates, calendars and the changes to the design.
#let iso-long(s) = {
  let p = s.split("-").map(int)
  datetime(year: p.at(0), month: p.at(1), day: p.at(2)).display("[month repr:long]\u{00a0}[day padding:none], [year]")
}

= Data and Implementation <app-roll-dates>

This appendix describes the program and the data archive, the roll dates of the three contracts, the calendars and missing days, and the changes made to the design of the study.

#include "appa_code.typ"

== Roll Dates and Contract Identity <sec-roll-dates>

// The contract month whose search window holds the negative settlement. T02 columns: 0 series, 1 and 2 contract year
// and month, 3 last day, 6 roll date, 8 method, 11 day of a jump.
#let contract-label(year, month) = datetime(
  year: int(year),
  month: int(month),
  day: 1,
).display("[month repr:short] [year]")
#let negative-jump = csv("tables/T02_roll_dates.csv").slice(1).find(r => r.at(0) == "CL=F" and r.at(11) == nums.at("wti_negative_settlement"))
#assert(negative-jump.at(11) < negative-jump.at(3), message: "the negative settlement no longer precedes the last day")
// The contracts whose last trading day fell before the last Shanghai trading day of its month.
#let roll-early = csv("tables/T02_roll_dates.csv").slice(1).filter(r => (
  r.at(0) == "SC" and r.at(3).slice(0, 7) == r.at(6).slice(0, 7)
)).map(r => "SC" + r.at(1).slice(2) + if r.at(2).len() == 1 { "0" } else { "" } + r.at(2))

@tab-roll-dates lists the observed contract switches for Shanghai and the computed
roll dates for Brent and WTI. The Method column records how each date was obtained.

For Brent and WTI the continuous futures series splice contracts without saying
when, so each switch has to be _computed_. The last trading day of a contract follows from the NYMEX and ICE
rules. The front contract trades through that day, so the first price of the next contract, and with it the
price gap between the two, comes on the next trading day. That day is taken as the roll date. The vendor does not
state on which day it changes contract, so the date rests on this rule.

On five Brent roll dates in 2018 and 2019 the vendor's price is not that of the next contract. The open, the high, the low and the close of the
day are the same number, which repeats the last close of the old contract to within three cents. No other day of the Brent or the WTI
series from #longdate("sample_start"), on has a single price of this kind. Reports of the oil market published at the time give the settlement price of the next contract, and the thesis uses it in place of the
vendor's price. @tab-brent-corrections lists both prices, the vendor's price less the settlement, and the source of the settlement. The archived file keeps the
vendor's prices, and the replacement is made when the file is read. Four of the five days enter the daily panel, because May 1, 2018, is a holiday in Shanghai, and none enters a weekly
panel.

// A number with `d` decimals and a minus sign; "n/a" where the table has none.
#let or-na(v, d: 3) = if v == "" { "n/a" } else {
  let (whole, ..frac) = str(calc.round(calc.abs(float(v)), digits: d)).split(".")
  let frac = frac.join("")
  if frac == none { frac = "" }
  (if float(v) < 0 { "−" } else { "" }) + whole + "." + frac + "0" * (d - frac.len())
}
#let correction-source = (
  "2018-05-01": <sprague2018may>,
  "2018-06-01": <sprague2018june>,
  "2018-08-01": <dawn2018commodities>,
  "2018-11-01": <dtn2018crash>,
  "2019-02-01": <reuters2019jobs>,
)
#let corrections = csv("tables/T36_brent_corrections.csv", row-type: dictionary)
#assert(corrections.len() == 5 and corrections.all(r => r.date in correction-source))
#block(breakable: false)[#figure(
  table(
    columns: 5,
    align: center,
    table.header([Roll date], [Vendor (\$/bbl)], [Settlement (\$/bbl)], [Difference (\$/bbl)], [Source]),
    ..corrections.map(r => (r.date, or-na(r.vendor, d: 2), or-na(r.settlement, d: 2), or-na(r.error, d: 2), cite(correction-source.at(r.date)))).flatten(),
    table.hline(),
  ),
  caption: [],
) <tab-brent-corrections>]

A price alone cannot tell a contract change from a move of the market. As a check on the dates, the
#num("roll_search_days") trading days either side of each last day are also searched for a
return whose modified $z$-score, which is median-based and measured against a
local baseline, reaches #num("roll_jump_z"). The score of the return $R_t$ on day $t$ is
$ z_t = (R_t - "med"(R)) / (1.4826 thin "MAD"(R)), $
#where[
- $R_t$ is the change in the price from the previous trading day, divided by the size of the previous price;
- $"med"(R)$ is the median return of the baseline, the 60 trading days before the search window and the 60 after it;
- $"MAD"(R)$ is the median distance of the baseline returns from that median;
- the factor 1.4826 makes the denominator comparable with a standard deviation when returns are normal.
]

The score has no unit: it counts how many such standard deviations the return lies from the median. Of
#num("roll_contract_months_brent_wti") contract months,
#num("roll_jumps_detected_brent_wti") have such a jump in their window, and in #num("roll_jumps_on_roll_brent_wti") of these it falls on
the roll date. Most contract changes are therefore too small to stand out from ordinary price moves, and a jump does not
move the roll date. The largest score of all belongs to WTI's #contract-label(..negative-jump.slice(1, 3)) contract, on
#longdate("wti_negative_settlement"), the day of the negative settlement. That day came before the contract's last day, so the jump
is a price of the expiring contract and not a change to the next one. Because the vendor
publishes no per-contract history for these two tickers, the _size_ of a contract change cannot be measured, and the two gap columns
of the table are not available for any Brent or WTI row.

For Shanghai crude the switch is _observed_. The series is
constructed in this thesis from the exchange's per-contract daily listing, so
the day the front-month contract changes is known exactly. Both contracts are also quoted on the last day of the old one, which
measures the splice directly. The #num("roll_switches_sc") SC switches are
therefore reported with two figures that measure different things. The
_roll gap_ compares the two contracts on the last day both are quoted, so it is
purely the step the splice introduces. Its median absolute value is
#num("roll_gap_abs_median_pct_sc", digits: 2) percent, and it is positive at
#num("roll_gap_positive_sc") of #num("roll_switches_sc") switches. A sign test rejects equal chances of a positive and a negative gap ($p$ #num("roll_gap_sign_test_p")), although it treats
the switches as independent. The _spliced return_ is the one-day move
the constructed series prints on the roll date, which combines the gap with that day's
market move. Its median absolute value is
#num("spliced_return_abs_median_pct_sc", digits: 2) percent. Only the first is
an artifact of changing contract, and treating the second as one overstates the
artifact and can misattribute its direction.

The switch is read off the listing and not from the published rule, under which trading ends on the last trading day of the month before the delivery month. The rule describes recent contracts. It does not describe #roll-early.len() of the earlier ones, the last of them #roll-early.last(), which stopped trading before the end of the month.
// Presentation only: every row and number of the generated table is kept.
#let series-name = ("BZ=F": "Brent", "CL=F": "WTI", "SC": "SC")
#let method-name = (
  "next_session": "Expiration rule",
  "observed_switch": "Observed switch",
)

In @tab-roll-dates the contract is the delivery month. The last day is the computed termination date for Brent and WTI, and the
contract's last observed day in the exchange listing for SC. For all three series the roll date is the first trading day on the
next contract. The method says how it was found: from the exchange's expiration rule for Brent and WTI, or from the switch observed in the SC listing.

The column $|z|$ is the absolute modified $z$-score of a one-day return relative to a local median. For Brent and WTI it is the largest
score in the search window, and for SC the score on the observed roll date. The last two columns are the roll gap and the spliced return
described above, and both are n/a for Brent and WTI.

// The table runs over several pages, so it starts on one of its own: its title and header would otherwise
// stand at the foot of the text above with a single row under them.
#pagebreak(weak: true)
#figure(
  table(
    columns: 8, inset: (x: 4pt, y: 3pt),
    align: (left,) + (center,) * 7,
    table.header(
      repeat: true,
      [Series], [Contract], [Last day], [Roll date], [$|z|$], [Method],
      [Gap (%)], [Spliced return (%)],
    ),
    ..csv("tables/T02_roll_dates.csv")
      .slice(1)
      .map(r => (
        series-name.at(r.at(0)),
        contract-label(r.at(1), r.at(2)),
        r.at(3),
        r.at(6),
                or-na(r.at(7), d: 2),
        method-name.at(r.at(8)),
        or-na(r.at(9)),
        or-na(r.at(10)),
      ))
      .flatten(),
    table.hline(),
  ),
  caption: [],
) <tab-roll-dates>

== Calendars and Missing Days <sec-processing>

*The Shanghai calendar.* The three exchanges are not open on the same days. The index of this thesis is the Shanghai session, the shortest of the three calendars, as in #cite(<zanatta2025statarb>, form: "prose"). An Atlantic price that is missing on a Shanghai session is carried forward and flagged. On almost every such day the carried price is the last settlement of the contract. The exception is the first session after the Spring Festival of
2024, which fell on a holiday in the United States, so that the carried price is the one from before the festival. A carried price gives a return of zero. This lowers the measured volatility and adds serial correlation that does not come from the market, which is why the carry is limited and flagged.

*The weekly record.* It holds the prices of Mondays, as in the study that is replicated. Six prices read from the first figure of that study equal the Monday prices to the cent, and its number of weekly observations in the final year, #num("ffr_test_mondays"), is the number of Mondays in it.

*The replication record.* It follows the study of #cite(<fanelli2026hmm>, form: "prose"), in which every weekday is present and a day without trading carries the previous price without a limit. Two days are left out: #longdate("sample_start"), which the published counts show was dropped, and #longdate("wti_negative_settlement"), when WTI settled below zero. The record has #cnt("panel_ffr_daily_rows") daily and #num("panel_ffr_weekly_rows") weekly
rows, equal to the published numbers. In that period SC traded on #cnt("sc_days_ffr_window") days, and #num("sc_weeks_closed_ffr_window") weeks have no Shanghai price at all.

*Completeness.* The sample holds #cnt("audit_weekdays") weekdays. Shanghai did not trade on #num("audit_gaps_sc") of them, Brent on #num("audit_gaps_brent") and WTI on #num("audit_gaps_wti"). @tab-missing gives the reasons, which come from the public holiday calendars of China, the United States and the United Kingdom. Labor Day is the holiday in early September for Brent and WTI and the one around May 1 for SC.

#let missing = csv("tables/T03_missing_data.csv").slice(1)
#let reasons = missing.map(r => r.at(1)).dedup().filter(x => x != "Unexplained") + ("Unexplained",)
#let missing-days(series, reason) = {
  let m = missing.find(r => r.at(0) == series and r.at(1) == reason)
  if m == none { [–] } else { m.at(2) }
}
#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: 4,
    align: (left,) + (center,) * 3,
    table.header([Reason], [Brent], [WTI], [SC]),
    ..reasons.map(reason => (reason, ..("Brent", "WTI", "SC").map(s => missing-days(s, reason)))).flatten(),
    [*Weekdays closed*], ..("Brent", "WTI", "SC").map(s => [*#missing.filter(r => r.at(0) == s).map(r => int(r.at(2))).sum()*]),
    table.hline(),
  )),
  caption: [],
) <tab-missing>]

#assert(nums.audit_carried_brent == nums.panel_brent_filled and nums.audit_carried_wti == nums.panel_wti_filled, message: "the counts of carried prices no longer agree")
The table also checks the record. On #num("audit_closed_everywhere") weekdays an Atlantic market and Shanghai were both closed, so there is no row to fill. Taking these from the missing Atlantic days leaves #num("audit_carried_brent") carried prices for Brent and #num("audit_carried_wti") for WTI, the same as the numbers of flagged rows.

No calendar explains the closures on #in-words("audit_unexplained_days") days (#nums.audit_unexplained_dates.split(", ").map(iso-long).join(", and ")). The first fits a special closure of the exchanges in the United States, because both Atlantic series are missing. The second concerns Shanghai alone and may be a gap in the data of the vendor.

== Changes to the Design <sec-posthoc>

The internal proposal of September 25, 2026, fixed the hypotheses, the division of the sample and the main test. This section lists what was changed or added later. Results that rest on these changes are checks or exploratory findings, and they cannot be counted as planned tests.

*Changes to the plan.* The constant of the price model is unrestricted, where the proposal placed it inside the long-run relation. The number of lagged changes in the main test comes from the equation of the replicated study and not from the Schwarz criterion that the proposal had named. It was chosen after a preliminary run on the replication data and before the comparison of the two periods. A comparison with spot prices, and a variant of the
threshold model in which the direction of the last change decides the regime, were planned and not carried out.

*Added after earlier estimates were known.*

- In the comparison of published estimates (@sec-reconciliation): the calendar without the day of the negative WTI price, a larger lag order, logarithms, yuan, two relations, the checks that leave out one observation, the residual diagnostics and the bootstrap.
- In the comparison of the two periods: the checks of the residuals, robust standard errors, the most active Shanghai contract, other dates of division, the roll-day variables and the calculation of power. The test at the orders that the Schwarz criterion selects, the rule of the proposal, was also computed only when the headline was known.
- In the break analysis: the test of a shift at the known date with its simulated reference and its comparison with earlier dates, the count of false alarms, and the tests on the gap itself.
- In the threshold model: the condition on the reliability of an interval, and the model on the gap less its new mean.
- In the risk analysis: the losses of a buyer, which were added on November 11, 2026, three days after the planned end of the analysis, and the comparison of the hits with the rise in volatility.
- In the description of the data: the count of days with a wide gap between Brent and Shanghai.

*Corrections in December 2026.* A check against the rules of the exchanges showed that the roll dates of Brent and WTI had been set to the last day of the old contract or to a day of a large price change near it. All #num("roll_contract_months_brent_wti") dates were computed again. A second check found the five Brent prices of @tab-brent-corrections. All results were computed again after each correction. The answers to the hypotheses did not change.

*The extension of December 26, 2026.* The study was reorganized around the timing of the records, and three things changed.

- The lag analysis, the controls, the settlement-window model and the false-gain simulation were added. Their settings were written down before the run on the final data. A pilot run on the data to #longdate("original_cutoff"), and the results of the original study were already known.
- The end of the data moved from #longdate("original_cutoff"), to #longdate("sample_end"), and every result was computed again. The new date is the end of a full week. It was chosen for being recent and not for its effect on any result, but the earlier results were known, so both sets are shown (@tab-cutoffs).
- Two entries were added to the chronology for October and November. They are not candidate dates in the break searches.

*Checks of December 27, 2026.* After the results of the extended study were known, a review of the whole work led to one correction and to further checks. The settings and the results fixed before were kept as the reference.

- *Correction of the lag orders.* On the #num("split_n_post_weekly") weekly rows after the closure, a model with eight lagged changes leaves too few rows for the trace test, and it fits the prices without error. The search for the lag order had accepted it. Such orders are now left out (@tab-lag-orders), and both criteria then select seven for the price levels. The rows concerned were marked as thin and supported no statement in the text. No daily result changed.
- *Checks added to the lag analysis.* The contrast was repeated with Shanghai in yuan and without sessions of little trade (@tab-contrast-checks). The correlations were compared with those of a published study on its own dates (@tab-published-lags), and the coverage of the interval was simulated, for a single contrast (@sec-verification) and for the change (@tab-change-coverage). The correlation of each return with the one before it was compared with the settlement-window model (@tab-own-correlation).
- *Checks added to the false-gain simulation.* The range of the false gain was computed under other tolerances, another target and other volumes of the night session (@tab-gain-checks). The rule fixed before the run and its result are unchanged.
- *Check added to the loss limits.* A bootstrap interval of the share of hits was added, because the coverage tests assume independent hits.
- *Check added to the cutoffs.* The rejections of the adjustment test are also counted on the specifications that were estimated at both dates (@sec-cutoffs).
- *Statements.* Several sentences had claimed more than the data support, mainly on the part that the settlement times play in the adjustment and in the hedge. They were made narrower.
