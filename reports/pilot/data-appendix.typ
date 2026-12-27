#import "template.typ": ph, phnote, phcite, phref, phfig, phtab, phcode, num, nums, longdate, where

// Appendix A - roll dates and contract identity (T2) - S7, Fri 13 Nov
// The table is generated; this file only presents it (see tables/T02_roll_dates.csv).

= Data and Implementation <app-roll-dates>

This appendix explains how to reproduce the calculations and how the
study dates each contract roll.

#include "rebuild.typ"

== Roll Dates and Contract Identity <sec-roll-dates>

// The contract month whose search window holds the negative settlement. T02 columns: 0 series, 1 and 2 contract year
// and month, 3 last day, 6 roll date, 8 method, 11 day of a jump.
#let contract-label(year, month) = datetime(
  year: int(year),
  month: int(month),
  day: 1,
).display("[month repr:short] [year]")
#let negative-jump = csv("../thesis/tables/T02_roll_dates.csv").slice(1).find(r => r.at(0) == "CL=F" and r.at(11) == nums.at("wti_negative_settlement"))
#assert(negative-jump.at(11) < negative-jump.at(3), message: "the negative settlement no longer precedes the last day")

@tab-roll-dates lists the observed contract switches for Shanghai and the computed
roll dates for Brent and WTI. The Method column records how each date was obtained.

For Brent and WTI the continuous futures series splice contracts without saying
when, so each switch has to be _computed_. The last trading day of a contract follows from the NYMEX and ICE
rules. The front contract trades through that day, so the first price of the next contract, and with it the
price gap between the two, comes on the next trading day. That day is taken as the roll date. The vendor does not
state on which day it changes contract, so the date rests on this rule.

On five Brent roll dates in 2018 and 2019 the vendor's price is not that of the next contract. The open, the high, the low and the close of the
day are the same number, which repeats the last close of the old contract to within three cents. No other day of the Brent or the WTI
series has a single price of this kind. Reports of the oil market published at the time give the settlement price of the next contract, and the thesis uses it in place of the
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
#let corrections = csv("../thesis/tables/T36_brent_corrections.csv", row-type: dictionary)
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
#num("roll_gap_positive_sc") of #num("roll_switches_sc") switches. A sign test rejects equal chances of a positive and a negative gap, although it treats
the switches as independent (@sec-contract-mechanics). The _spliced return_ is the one-day move
the constructed series prints on the roll date, which combines the gap with that day's
market move. Its median absolute value is
#num("spliced_return_abs_median_pct_sc", digits: 2) percent. Only the first is
an artifact of changing contract, and treating the second as one overstates the
artifact and can misattribute its direction.

The switch is read off the listing rather than from INE's stated cessation rule
because that rule does not describe every contract up to early 2023
(@sec-contract-mechanics).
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
    ..csv("../thesis/tables/T02_roll_dates.csv")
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

== Event Chronology <sec-chronology>

#let chronology = csv("../thesis/tables/T05_event_chronology.csv").slice(1)
#let documented = chronology.filter(r => r.at(2) != "VERIFY")
#assert(chronology.len() == nums.chron_events_n and
  chronology.len() - documented.len() == nums.chron_verify_n and
  documented.all(r => r.at(2).trim() != ""),
  message: "Check the source and row counts for the event chronology")
#assert(documented.filter(r => r.at(3) == "yes").len() == nums.at("chron_candidates_n"),
  message: "A candidate break date is missing from the chronology")
@tab-chronology lists documented events and price landmarks through the data cutoff.
It retains all #num("chron_candidates_n") candidate break dates, each with an exact date and a
plausible mechanism for changing a long-run relationship. The break searches are compared with
these dates and with the contract changes in @sec-contract-mechanics. The
chronology draws on five sources: commentary in issue 149 of the Oxford Energy Forum (OEF), the
Short-Term Energy Outlook (STEO) of July 2026 of the EIA @eia2026steo, the reference dates of
#cite(<aluigi2026illiquid>, form: "prose"), chosen independently of this thesis
on ICE data, a news report of the announcement of the closure @aljazeera2026closed, and
#cite(<mertzanis2026inflation>, form: "prose") for the date of the ceasefire.
The table omits #num("chron_verify_n") entries for which a source could not be confirmed.
Of the #documented.len() entries shown, #num("chron_cited_n") draw on published sources and
the remainder on the price panel. The split date, #longdate("break_date"), is the first trading session after the weekend on which
the EIA outlook dates the effective closure, February 28. The announcement of the closure by an adviser to the IRGC's commander on
#longdate("break_date"), reported by Al Jazeera @aljazeera2026closed, is consistent with the split date.
#figure(
  text(size: 9pt, table(
    columns: (auto, 1fr, auto, auto),
    align: (center, left, left, center),
    table.header(repeat: true, [Date], [Event], [Source], [Candidate]),
        ..documented
      .map(r => (
        r.at(0),
        [#show "mb/d": box
          #r.at(1)],
        r.at(2).replace("This thesis, panel_daily", "This thesis, from the panel"),
        r.at(3),
      ))
      .flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-chronology>

A date of the form YYYY-MM is a row whose source gives a month and no day, and
such a row is never a break candidate, since a month cannot be compared against a
break estimate. OEF 149 is #cite(<fattouh2026shock>, form: "prose"),
#cite(<fattouh2026benchmarks>, form: "prose"),
#cite(<tchilinguirian2026brentdubai>, form: "prose") and #cite(<ingram2026gcc>, form: "prose"). GCC is the Gulf Cooperation
Council, OPEC the Organization of the Petroleum Exporting Countries and mb/d
million barrels per day.

The rows dated from the panel are the three Brent price landmarks and the data
cutoff. After the closure, Brent's front month first settles above \$#num("chron_brent_threshold") on
#longdate("chron_brent_first_100_date"), reaches its highest post-break settlement
of \$#num("chron_brent_post_max", digits: 2) on
#longdate("chron_brent_post_max_date"), and its lowest of
\$#num("chron_brent_post_min", digits: 2) on
#longdate("chron_brent_post_min_date"). The landmarks are read from the
unadjusted front-month series, and two of them sit on contract changes. The highest
settlement falls on the last day of the Brent contract that @app-roll-dates computes to
expire that day, and the lowest on the first session after the August contract's
last day, so both are features of the front-month series as well as of the market.

The split date also falls on a roll. Brent's front-month contract is computed to
expire on #longdate("prewar_end"), the last pre-war session, so the first
post-break session is the first on the next contract. The SC series itself
changes contract on #longdate("break_date"), with a gap of
#pct(split-roll.at(9)) percent between the old and new contracts and a spliced
return of #pct(split-roll.at(10)) percent that day (@app-roll-dates). The first
post-break return of the unadjusted series therefore carries a roll as well as
the closure. The descriptive statistics in @sec-descriptives leave that return out, but a model
estimated on the levels sees the splice.

The chronology records several phases, including the initial disruption, a ceasefire and partial reopening. The EIA outlook records flows resuming after the memorandum. The sources
used here do not establish the status of passage after July. A single split at #longdate("break_date"),
therefore compares the earlier data with a period of changing conditions. The candidate
dates are used to interpret the break estimates, which played no part in fixing the split.
