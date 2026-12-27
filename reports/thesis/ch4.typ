#import "template.typ": num, longdate, nums, commas, cnt, cont, where, in-words

// Chapter 3, data and sample construction. Counts of 1,000 or more get thousands separators.
#let fixed(v, d: 3) = {
  let parts = str(calc.round(calc.abs(float(v)), digits: d)).split(".")
  let frac = if parts.len() > 1 { parts.at(1) } else { "" }
  (if float(v) < 0 and calc.round(float(v), digits: d) != 0 { "−" } else { "" }) + parts.at(0) + "." + frac + "0" * (d - frac.len())
}
#let split-roll = csv("tables/T02_roll_dates.csv", row-type: dictionary).find(r => r.series == "SC" and r.roll_date == nums.break_date)

= Data and Methodology <ch-data>

This chapter describes the three price records, how they are placed on one index and turned into returns, and how the period is divided at the closure. It then sets out the
measurements made on them: the correlation at each lag, the price models, the hedge and the loss limits, and the controls that show what the measurements can and cannot detect.

== Research Design <sec-design>

The three prices are treated as a discrete-time signal with three channels, one value per channel and Shanghai session. @fig-workflow shows the steps. After the records have been
aligned, two paths separate. On the first path the prices pass through a filter that turns them into returns, and the returns are correlated at several lags and used to evaluate a hedge. On the
second path the price levels are kept, because the gap between two prices can only be studied on levels.

#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    set text(size: 10pt)
    let step(body, shade: false) = block(width: 100%, inset: 6pt, stroke: 0.5pt, fill: if shade { luma(242) } else { white }, align(center, body))
    grid(columns: (1fr, 1fr, 1fr), column-gutter: 8pt, row-gutter: 4pt, align: center + horizon,
      grid.cell(colspan: 3, step([*Three daily price records* \ Align the sessions, convert the currency, mark rolls and carried prices], shade: true)),
      grid.cell(colspan: 3, [↓]),
      grid.cell(colspan: 3, step([*Division at #longdate("break_date")* \ The same calculation before and after the closure])),
      [↓], [↓], [↓],
      grid.cell(colspan: 2, step([*First difference of the log price* \ Returns with a validity marker])),
      step([*Price levels* \ Unfiltered]),
      [↓], [↓], [↓],
      step([*Correlation by lag* \ Matched contrast]),
      step([*Same-day returns* \ Hedge and loss limits]),
      step([*Gap between prices* \ Gain, breaks and band]),
      [↓], [↓], [↓],
      grid.cell(colspan: 3, step([*Controls* \ Planted delays, two clocks, settlement windows, false gain, other specifications], shade: true)),
    )
  },
  caption: [],
) <fig-workflow>]

@tab-design lists the questions, the evidence for each and the rule by which it is read. E1 to E3 are the questions about the measurement. Q1 to Q3 are the financial questions of the original proposal (@sec-hypotheses).

#block(breakable: false)[#figure(
  table(
    columns: (1fr, 1.35fr, 2fr), align: left,
    table.header([Question], [Evidence], [Decision or interpretation]),
    [E1. Alignment], [Correlation by lag, matched contrast], [The lag with the largest correlation, and the interval of the contrast in each period and of its change (@sec-sample).],
    [E2. Reliability], [Planted delays, two clocks, simulated intervals, other samples], [Share of records in which a planted delay is found, distance from the expected contrast, and share of intervals that hold the true value (@sec-robustness).],
    [E3. Exposure], [Same-day hedge, loss limits, false-gain simulation], [Variance removed on the dates of the position, and the gain that clocks create when there is none (@sec-hedging, @sec-robustness).],
    [Q2. Adjustment], [Error-correction model in each period], [One-sided test of a fall in Shanghai's gain, with a bootstrap check (@sec-split).],
    [Q2b. Band], [Threshold regression], [Compare the intervals of the two periods at the same delay, and check that all four are reliable, two for each period (@sec-threshold).],
    [Q1. Rank], [Johansen trace test], [Trace test at 5 percent (@sec-vecm-method). The rank after the closure is only described (@sec-rank-results).],
    [Break timing], [Break searches and a test at a fixed date], [Does a shift coincide with the event, and how precisely can it be dated (@sec-break-method)?],
    [Q3. Risk], [Hedged returns and losses beyond the limits], [Variance removed, and hits against the limits set before the closure, read separately (@sec-hedging).],
    table.hline(),
  ),
  caption: [],
) <tab-design>]

*Planned and exploratory parts.* The hypotheses Q1 to Q3 and their rules were fixed in an internal proposal of September 25, 2026, before any estimate for the period after the closure was computed. No external registry was used. The original analysis was planned to end on November 8, with data to #longdate("original_cutoff").
The analysis of lags and clocks was added on December 26. Its settings were written down before it was run on the final data, but the results of the original study and of a pilot run were already known. It is therefore exploratory.

*Two cutoff dates.* Also on December 26, the data were extended to #longdate("sample_end"), the end of the last full week before the middle of December. This was decided after the results to #longdate("original_cutoff"), had been seen. A second look at the same question is weaker evidence than its $p$-values suggest, so @tab-cutoffs gives the main results at both dates. Other later decisions are listed in @sec-posthoc.

*Limits of the design.* There is one closure and no market that was left unaffected, so other changes in supply, demand or trading at the same time cannot be separated from it. The date that divides the sample comes from the chronology of events and not from a search in the prices.

*Terms.* A cell fixes the frequency, the sample, the calendar, the treatment of the negative WTI settlement and the currency of Shanghai crude. A specification also fixes the number of lagged changes. The headline is the primary specification of a comparison, chosen before the comparison was made.

== Data Sources <sec-sources>

The channels are Brent, West Texas Intermediate (WTI) and SC, the crude oil contract of the INE, from #longdate("sample_start"), to #longdate("sample_end"). @tab-sources lists every series, with the coverage and the number of values found in the
archived files. The vendor column names the source of each file: yfinance reads Yahoo Finance, akshare reads a vendor's copy of the INE listing, and FRED is the Federal Reserve Economic Data service.

*Fields.* For SC the value is the settlement price in the listing. For Brent and WTI it is the vendor's daily closing value. That value stands for the settlement price here, because the vendor does not label it as one. The text calls all three values settlements for short.

#figure(
  text(size: 9pt, table(
    columns: 7,
    align: (left, left, left) + (center,) * 4,
    table.header(repeat: true, [Series], [Role], [Instrument], [Identifier], [Vendor], [Coverage], [Observations]),
    ..csv("tables/T01_data_sources.csv").slice(1).map(r => (
      r.at(0), r.at(1).replace(regex(" \(D-\d+\)"), ""), r.at(2), raw(r.at(3).replace("SC_ALL", "per contract")), r.at(4),
      [#r.at(5) -- #r.at(6)], [#commas(r.at(7)) #r.at(8)],
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-sources>

Only dates that carry a value are counted. SC is counted in contract-days, because the source lists every contract separately and the front-month record of #cnt("sc_trading_days") sessions is built from it (@sec-contract-mechanics).
The `BZ=F` series is Brent Last Day Financial futures, a contract of the New York Mercantile Exchange (NYMEX) that settles in cash against the Brent price of the Intercontinental Exchange (ICE). "Brent" means this contract throughout. The two spot series were downloaded for a comparison that was not made, and they enter no result.

*Choice of the channels.* Brent, WTI and SC are the three prices studied by #cite(<fanelli2026hmm>, form: "prose"), whose result before the closure is replicated here. All three are settled by an exchange, which avoids the artificial links that arise when a
reporting agency quotes one grade at a fixed distance from another (@sec-spot-prices). The grades that can be delivered against SC include Dubai, a crude from the Gulf #cite(<di2021shanghai>, form: "normal"), whereas Brent and WTI price Atlantic crude. Platts Dubai was left out because its price is
assessed, and the basket behind it was cut from five grades to two in March 2026 #cite(<tchilinguirian2026brentdubai>, form: "normal", supplement: [p. 40]). A change in that series could be a change in how it is measured.

*Checks on the sources.* Three checks were made on the series. First, on the dates compared, the prices of `BZ=F` equal the ICE Brent prices in the figure of the study that is replicated. Second, the prices around every roll were searched for values that repeat the day before, which found the five Brent prices described in @app-roll-dates. This check was made in December 2026, and all results were computed again after it (@sec-posthoc). Third, every weekday without a price was compared with the public holidays of its country, which explains all but
#in-words("audit_unexplained") missing prices (@sec-processing).

*Archive.* Every download is stored under its date with its source, row count and SHA-256 digest, and all results are rebuilt from the archive without the network. The raw data are not published, for licensing reasons (@app-code).

== Contract Mechanics <sec-contract-mechanics>

@tab-contracts lists the properties of the three contracts that matter for the record. One contract covers 1,000 barrels in each market @ine2024crudemanual.

#block(breakable: false)[#figure(
  text(size: 9pt, table(
    columns: (auto, 1fr, 1fr, 1fr), align: left,
    table.header([Property], [Brent], [WTI], [Shanghai crude (SC)]),
    [Exchange], [NYMEX, settled against ICE Brent], [NYMEX], [INE],
    [Quotation], [Dollars per barrel], [Dollars per barrel], [Yuan per barrel],
    [Settlement price], [That of ICE Brent, an average over two minutes], [Average over two minutes for the most active month], [Average over the trading day],
    [Last trading day], [Last business day of the second month before delivery], [Three business days before the 25th of the month before delivery], [Last trading day of the month before delivery],
    [How a roll is found], [Computed from the rule], [Computed from the rule], [Seen in the listing],
    [Price jump at a roll], [Not measurable], [Not measurable], [Measured],
    table.hline(),
  )),
  caption: [],
) <tab-contracts>]

=== Settlement Times <sec-settlement-times>

The three exchanges do not read the price at the same time, and they do not read it in the same way. ICE takes the weighted average of the Brent trades in the two minutes from 19:28 London time @ice2026brent. In summer that is just before 02:30 of the next day in Beijing.
The settlement of the NYMEX contract used here equals that of ICE Brent @cme2026crude. INE as a rule takes the volume-weighted average of all trades of a trading day @ine2026clearing[Art.~34], and its trading day begins with the night session of the business day before @ine2026general[Art.~83]. @fig-sessions places both on one clock. The figure is schematic. The Atlantic window is drawn wider than two minutes, and the pause of INE from 10:15 to 10:30 is left out. Two consequences matter for everything that follows.

- The Shanghai settlement of a date is complete at 15:00 in Beijing. The Atlantic settlement of the same date follows more than eleven hours later. News from the American trading day is in the Atlantic price of date $n$ and reaches the Shanghai price on date $n + 1$ at the earliest.
- The Shanghai settlement is an average and not a reading. In the terms of @sec-sampling it is an averaging sampler, that is, a filter followed by a sampler (@sec-filtering), and news from late in its window enters it with a small weight.

// The trading day of INE and the settlement of the Atlantic contracts on one clock, in hours from 18:00 of the evening before.
#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    set text(size: 9pt)
    let w = 390pt
    let at(hour) = hour / 36 * w
    let blue = rgb("#2166ac")
    let red = rgb("#b2182b")
    let bar(from, to, y) = place(dx: at(from), dy: y, rect(width: at(to - from), height: 13pt, fill: rgb("#d6e6f4"), stroke: 0.6pt + blue))
    box(width: w + 10pt, height: 118pt, {
      place(dx: 0pt, dy: 0pt, text(weight: "bold")[Shanghai: average over the shaded hours])
      bar(3, 8.5, 15pt); bar(15, 17.5, 15pt); bar(19.5, 21, 15pt)
      bar(27, 32.5, 15pt)
      place(dx: at(2.4), dy: 31pt, [night session])
      place(dx: at(15.4), dy: 31pt, [day sessions])
      place(dx: at(26.0), dy: 31pt, [night session of date $n + 1$])
      place(line(start: (at(21), 11pt), end: (at(21), 88pt), stroke: (paint: blue, thickness: 0.9pt, dash: "dashed")))
      place(dx: at(21.2), dy: 46pt, text(fill: blue)[settlement of date $n$ complete])
      place(dx: 0pt, dy: 64pt, text(weight: "bold")[Atlantic: one short window])
      place(dx: at(32.2), dy: 73pt, rect(width: at(0.35), height: 13pt, fill: red, stroke: none))
      place(dx: at(18.6), dy: 74pt, box(width: at(13.2), align(right, text(fill: red)[settlement of date $n$])))
      place(line(start: (0pt, 92pt), end: (w, 92pt), stroke: 0.7pt))
      for (hour, label) in ((0, [18:00]), (6, [0:00]), (12, [6:00]), (18, [12:00]), (24, [18:00]), (30, [0:00]), (36, [6:00])) {
        place(line(start: (at(hour), 92pt), end: (at(hour), 96pt), stroke: 0.7pt))
        place(dx: at(hour) - 15pt, dy: 98pt, box(width: 30pt, align(center, label)))
      }
      place(dx: 0pt, dy: 109pt, box(width: w, align(center)[Time in Beijing, from the evening before date $n$]))
    })
  },
  caption: [],
) <fig-sessions>]

The most active WTI contract settles on the average of the trades from 14:28 to 14:30 New York time. For most of the year these are the same two minutes as for Brent. A contract that expires on the day settles on the trades from 14:00 to 14:30 instead @cme2026crude, and the record used here holds each contract to its last day. The two Atlantic clocks are thus close to each other on nearly all days, though not identical on every one. In winter the Atlantic settlement comes one hour later in Beijing time, because China does not change its clocks. The simulations use the summer time, and the difference of one hour is small beside the offset of more than eleven.

=== The Front-Month Record and Its Rolls <sec-front-month>

*Front-month series.* Each contract ends in a given month, so a long record joins several contracts. Brent and WTI are read as the vendor's continuous front-month series. For SC the vendor's continuous series follows the most active contract, which is often not the nearest one. The SC record is therefore built here from the prices of all
#num("sc_distinct_contracts") listed contracts (#cnt("sc_contract_days") contract-days). On each session it takes the contract with the earliest delivery month after the current month. The effect of using the most active contract instead is checked in @sec-adjustment-checks.

*Rolls.* A roll is the day on which the record moves to the next contract. For SC it is seen in the listing, and the prices of both contracts on the last common day measure the jump that the change creates. For Brent and WTI the dates are computed from the exchanges' rules, and the jump cannot be measured, because the vendor gives no price of the second contract. On
five Brent rolls in 2018 and 2019 the vendor repeats the last price of the old contract, and the published settlement of the new one replaces it. @app-roll-dates lists every roll and the five corrections. Across the #num("roll_switches_sc") SC rolls the median absolute jump is #num("roll_gap_abs_median_pct_sc", digits: 2) percent of the price, and
#num("roll_gap_positive_sc") of the jumps are upward.

*Rules for the computed dates.* WTI trading ends three business days before the 25th day of the month before delivery, or four if the 25th is not a business day. Brent trading ends on the last business day of the second month before delivery, with an adjustment at the New Year. The contract trades through its last day, so the first price of the next contract belongs to the next trading day, and that day is the roll. Business days leave out the holidays of New York for WTI and of
England for Brent.

*Levels and returns on roll days.* The two parts of the analysis treat a roll differently. A return on a roll day compares two contracts, and nobody holding either of them earned it, so it is excluded from the lag analysis and from the hedge. The price models use levels. There the jump stays in the record, because removing it would shift all earlier prices by the sum of all later jumps, and the gap between two markets would no longer be the one that was observed. #cite(<fanelli2026hmm>, form: "prose") also
use levels with their jumps. The effect on the estimated gain is checked in @sec-adjustment-checks.

*Different delivery months.* The three contracts roll on different schedules, so their front months can stand for different months of delivery on the same day. A gap between two prices therefore contains some of the difference between an earlier and a later delivery. If that difference grew after the closure, part of a wider gap comes from it.

*The first session after the closure.* The SC trading day of #longdate("break_date"), began on the evening of Friday, February 27, a night session that INE did not cancel @ine2025holidays. Its settlement therefore mixes trades from before and after the start of the war. That day is also a roll of both Brent and SC, with a jump of #fixed(split-roll.roll_gap_pct, d: 2) percent between the two SC contracts. No return used to compare the two periods spans the division, but the price models see the level of that day.

*Thin trading.* On #cnt("sc_thin_days") of the #cnt("sc_trading_days") sessions fewer than #cnt("sc_thin_volume_lots") lots of the nearest SC contract were traded, and on #cnt("sc_zero_volume_days") there was no trade, so the settlement was a calculated price. These days are kept, because a switch to the most active contract would change the price that is studied, and the lag analysis is repeated without them (@tab-contrast-checks). Thin trading can make a price appear to respond late, and daily data cannot separate this from a true delay. Trading in SC is also more expensive. #cite(<fanelli2026hmm>, form: "prose") estimate half the difference between buying and selling prices at 0.54 percent of the price for SC, 0.06 percent for Brent and 0.20 percent for WTI.

== Data Preparation <sec-panel>

=== Currency and Calendar

*Currency.* SC settles in yuan and the other two in dollars. The dollar price of SC is
$ p_t^"USD" = p_t^"CNY" / "FX"_t, $ <eq-fx>
#cont where $p_t^"CNY"$ is the settlement on day $t$ in yuan per barrel, $"FX"_t$ the rate in yuan per dollar and $p_t^"USD"$ the price in dollars per barrel. The rate is the noon quotation in New York, which is struck after the Shanghai settlement of the same date. A rate at the Shanghai close was not obtained. On #num("sc_fx_carried_days") sessions no rate was
published, and the latest one is used, at most #num("sc_fx_max_lag_business_days") business days old. Conversion adds the movement of the exchange rate to the Shanghai channel: the logarithmic return in dollars is the return in yuan less the change of $ln "FX"_t$. The lag analysis is therefore repeated in yuan (@tab-contrast-checks). The price models are estimated in both currencies, with dollars as the headline.

*Calendar.* The index is the Shanghai session. A day without Shanghai trading has no row. If Brent or WTI did not trade on a Shanghai session, its last price is carried forward for at most #num("fill_cap") sessions, and the row is flagged. This happened on #num("panel_brent_filled") sessions for Brent and #num("panel_wti_filled") for WTI. The daily record has
#cnt("panel_daily_rows") rows. The weekly record takes the Monday session and has #num("panel_weekly_rows") rows, because a week whose Monday is a holiday in Shanghai has none. A further record follows the construction of the study that is replicated. @sec-processing describes it and lists the missing days by cause.

*Reason for the Shanghai index.* Shanghai has the longest holidays: it was closed on #num("audit_gaps_sc") weekdays of the period, against #num("audit_gaps_brent") for Brent and #num("audit_gaps_wti") for WTI. An index of all weekdays would need Shanghai prices carried forward through the Spring Festival and the National Day holidays, for a week or more. Each such stretch would hold a run of zero returns followed by one large return, and the correlations would describe the filling rule.
On the Shanghai index the carried prices are those of single days, nearly all of them holidays of the exchanges in the United States.

=== Returns and the Validity Marker <sec-validity>

*The filter.* The returns are the first differences of the log prices (@eq-return), computed on consecutive rows and separately in each period. The filter has the weights 1 and −1 and needs one earlier value, so the first row of each period has no return. After a Shanghai holiday the return of every channel covers the whole holiday, so the channels span the same dates. A return in the text is a change of the logarithm, and a value of 0.01 is a change of about one percent.

*The validity marker.* A row of the pair Brent and Shanghai is valid in the base sample if two conditions hold: both returns are defined, and neither channel changed its contract on that row. The same applies to WTI and Shanghai. The return of WTI is undefined on the two rows that touch #longdate("wti_negative_settlement"), when WTI settled below zero. A stricter sample also excludes every row on which the Atlantic price at either
end was carried forward.

#let example = csv("tables/T48_roll_example.csv", row-type: dictionary)
#let on-roll = example.position(r => r.rolled == "true")
#assert(example.map(r => r.valid) == ("true", "true", "false", "true", "true") and example.map(r => r.matched) == ("true", "true", "false", "false", "true"), message: "the text says which rows the roll removes")
#assert(example.last().carried == "true" and float(example.last().hedge) == 0 and example.slice(0, 4).all(r => r.carried == "false"), message: "the text says that the last row holds a carried price")
#assert(calc.abs(float(example.at(on-roll).hedge)) == calc.max(..example.map(r => calc.abs(float(r.hedge)))))
#let iso-long(s) = {
  let p = s.split("-").map(int)
  datetime(year: p.at(0), month: p.at(1), day: p.at(2)).display("[month repr:long]\u{00a0}[day padding:none], [year]")
}

*Example of an excluded return.* @tab-masks shows the rows around the Brent roll with the largest return after the closure. On #iso-long(example.at(on-roll).date), the record moves from the expiring contract to the next one, and the filter gives a Brent return of #fixed(example.at(on-roll).hedge). Part of it is the difference between two delivery months, which nobody holding either contract gained or
lost. The row is marked invalid and stays in its place. A matched comparison needs two consecutive valid rows (@eq-contrast), so the next date is lost as well. The last row shows a carried price: Brent did not trade, its return is zero, and the row is dropped only in the stricter sample.

#block(breakable: false)[#figure(
  text(size: 9.5pt, table(
    columns: 7, align: center,
    table.header([Session], [Brent (\$/bbl)], [Shanghai (\$/bbl)], [Brent return], [Shanghai return], [Valid], [Matched date]),
    ..example.map(r => (
      r.date, fixed(r.brent, d: 2), fixed(r.sc_usd, d: 2), fixed(r.hedge, d: 3), fixed(r.exposure, d: 3),
      if r.valid == "true" [Yes] else [No, roll], if r.matched == "true" [Used] else [Not used],
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-masks>]

== Event Chronology <sec-chronology>

#let chronology = csv("tables/T05_event_chronology.csv").slice(1)
#let documented = chronology.filter(r => r.at(2) != "VERIFY")
#assert(chronology.len() == nums.chron_events_n and
  chronology.len() - documented.len() == nums.chron_verify_n and
  documented.all(r => r.at(2).trim() != ""),
  message: "Check the source and row counts for the event chronology")
#assert(documented.filter(r => r.at(3) == "yes").len() == nums.at("chron_candidates_n"),
  message: "A candidate break date is missing from the chronology")
@tab-chronology lists the documented events up to the end of the data. The sources are issue 149 of the Oxford Energy Forum (OEF), the Short-Term Energy Outlook (STEO) of the EIA in its July @eia2026steo and December @eia2026steodec editions, the reference dates of #cite(<aluigi2026illiquid>, form: "prose"), a news report of the announcement of the closure @aljazeera2026closed, and #cite(<mertzanis2026inflation>, form: "prose") for the ceasefire. Entries whose source could not be confirmed are left out (#num("chron_verify_n") of them). Of the
#documented.len() entries shown, #num("chron_cited_n") rest on published sources and the others on the price record.

#figure(
  text(size: 9pt, table(
    columns: (auto, 1fr, auto, auto),
    align: (center, left, left, center),
    table.header(repeat: true, [Date], [Event], [Source], [Candidate]),
    ..documented.map(r => (
      r.at(0),
      [#show "mb/d": box
        #r.at(1)],
      r.at(2).replace("This thesis, panel_daily", "This thesis, from the panel"),
      r.at(3),
    )).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-chronology>

A date without a day comes from a source that gives only the month. OEF 149 stands for #cite(<fattouh2026shock>, form: "prose"), #cite(<tchilinguirian2026brentdubai>, form: "prose") and #cite(<ingram2026gcc>, form: "prose"). GCC is the Gulf Cooperation Council, OPEC the Organization of the Petroleum Exporting Countries, and mb/d means million barrels per day.

*Candidate dates.* The #num("chron_candidates_n") candidate dates have an exact day and a plausible reason to change the relation between the prices. The break searches are compared with them. The rows for October and November were added when the data were extended, and neither is a candidate, because choosing test dates after seeing the prices would favor finding a break.

*Division of the sample.* The EIA dates the effective closure to February 28, 2026, a Saturday. The last session before it is #longdate("prewar_end"), and the first after it is #longdate("break_date"), the day on which an adviser to the commander of the Islamic Revolutionary Guard Corps (IRGC) announced the closure. The period after the division holds several phases: the first disruption, a ceasefire, a partial reopening and renewed losses of output. An
estimate for it is an average over all of them.

*Prices and rolls.* The highest Brent price after the closure, \$#num("chron_brent_post_max", digits: 2) on #longdate("chron_brent_post_max_date"), falls on the last day of a contract, and the lowest, \$#num("chron_brent_post_min", digits: 2) on #longdate("chron_brent_post_min_date"), on the first day of another. Both are properties of the front-month record as much as of the market.

== Sample Construction <sec-sample>

*Periods.* The period before the closure runs from #longdate("sample_start"), to #longdate("prewar_end"), with #cnt("desc_n_pre") sessions and #cnt("desc_n_pre_weekly") weekly rows. The period after it runs from #longdate("break_date"), to #longdate("sample_end"), with #cnt("desc_n_post") sessions and #cnt("desc_n_post_weekly") weekly rows. It is short, and every estimate from it carries a wide interval.

*Lagged pairs.* The Atlantic return on row $n$ is paired with the Shanghai return on row $n + k$, for $k$ from $-#num("sig_max_lag")$ to $#num("sig_max_lag")$ sessions. At a positive lag Shanghai is later. The pairs are formed on the full index and then filtered by the marker, so an excluded row never brings two distant sessions together. @lst-corr gives the calculation of one correlation.

#figure(
  ```python
  def lagged_correlation(x, y, valid, lag):
      n = np.arange(max(0, -lag), len(x) - max(0, lag))
      n = n[valid[n] & valid[n + lag]]  # mask after pairing
      a, b = x[n] - x[n].mean(), y[n + lag] - y[n + lag].mean()
      return (a * b).sum() / np.sqrt((a * a).sum() * (b * b).sum())
  ```,
  caption: [Lagged correlation with a mask],
  kind: raw,
  supplement: [Listing],
) <lst-corr>

#let profile-n(ch, p, mask, lag) = int(csv("tables/T37_lag_profile.csv", row-type: dictionary).find(r => r.channel == ch and r.period == p and r.mask == mask and int(r.lag) == lag).n)
#let sessions = ("Pre-war": nums.desc_n_pre, "Post-break": nums.desc_n_post)
#let dropped(ch, p, what) = nums.at("hedge_" + lower(ch) + "_" + if p == "Pre-war" { "pre" } else { "post" } + "_dropped_" + what)
#let count-columns = ("Brent", "WTI").map(ch => ("Pre-war", "Post-break").map(p => (ch, p))).flatten().chunks(2)
#for (ch, p) in count-columns {
  assert(sessions.at(p) - 1 - dropped(ch, p, "undefined") - dropped(ch, p, "rolls") == profile-n(ch, p, "Base", 0), message: "the count of usable returns does not add up")
}
*From sessions to pairs.* @tab-pairs shows how many rows remain at each step. The first row of a period has no return. Rolls remove the most rows, more for WTI than for Brent, because its rolls coincide less often with those of Shanghai. A pair at lag one needs two consecutive valid rows, so one excluded row usually costs two pairs. The stricter sample is given in the last rows.

#block(breakable: false)[#figure(
  text(size: 9.5pt, table(
    columns: (1fr, auto, auto, auto, auto),
    align: (left,) + (center,) * 4,
    table.header([Rows], [Brent, before], [Brent, after], [WTI, before], [WTI, after]),
    ..(
      ([Sessions in the period], (ch, p) => sessions.at(p)),
      ([First row, no return], (ch, p) => 1),
      ([Undefined return, negative price], (ch, p) => dropped(ch, p, "undefined")),
      ([Roll in either channel], (ch, p) => dropped(ch, p, "rolls")),
      ([*Valid returns, pairs at lag zero*], (ch, p) => profile-n(ch, p, "Base", 0)),
      ([Pairs at lag one], (ch, p) => profile-n(ch, p, "Base", 1)),
      ([Stricter sample, pairs at lag zero], (ch, p) => profile-n(ch, p, "Fresh", 0)),
      ([Stricter sample, pairs at lag one], (ch, p) => profile-n(ch, p, "Fresh", 1)),
    ).map(r => (r.at(0), ..count-columns.map(c => commas(str((r.at(1))(..c)))))).flatten(),
    table.hline(),
  )),
  caption: [],
) <tab-pairs>]

*Matched dates.* The contrast $D$ of @eq-contrast compares lag one with lag zero on the same Shanghai dates. For Brent this leaves #cnt("sig_brent_pre_match_n") dates before the closure and #cnt("sig_brent_post_match_n") after it, and for WTI #cnt("sig_wti_pre_match_n") and #cnt("sig_wti_post_match_n"). The interval comes from circular blocks of matched dates. The interval for the change of $D$ between the periods uses independent draws from each. @lst-contrast gives the calculation. The function `corr` is the correlation of @lst-corr without the mask, taken along the last axis.

#figure(
  ```python
  def contrast_draws(x, y, valid, block, draws, rng):
      t = 1 + np.flatnonzero(valid[1:] & valid[:-1])  # matched dates
      rows = len(t)
      first = rng.integers(rows, size=(draws, -(-rows // block), 1))
      pick = (first + np.arange(block)) % rows  # circular
      pick = pick.reshape(draws, -1)[:, :rows]
      previous, same, later = x[t - 1][pick], x[t][pick], y[t][pick]
      return corr(previous, later) - corr(same, later)
  ```,
  caption: [Contrast between two lags on circular blocks of matched dates],
  kind: raw,
  supplement: [Listing],
) <lst-contrast>

The remainder after division by the number of rows lets a block that reaches the last matched date continue at the first one. The 5th and 95th percentiles of the returned values are the ends of the interval. Its level of 90 percent is nominal: it is the level the procedure aims at, and @sec-verification measures how often it is reached. For the change between the periods, the draws of the later period less those of the earlier one are used in the same way.

*Settings.* @tab-parameters lists the settings of the lag analysis. They were fixed before it was run on the final data. A block holds #num("sig_block") successive matched dates, which can span a few more sessions where a row is missing. Results at other lengths are given beside it. The other bootstraps of the thesis draw blocks of random length or single rows, as stated where they are used.

#block(breakable: false)[#figure(
  table(
    columns: (auto, 1fr), align: (left, left),
    table.header([Item], [Setting]),
    [Input], [Log returns of Brent or WTI and of Shanghai crude in dollars],
    [Lags], [#sym.minus#num("sig_max_lag") to +#num("sig_max_lag") sessions, positive when Shanghai is later],
    [Base sample], [Both returns defined, no roll in either channel],
    [Stricter sample], [Also no carried Atlantic price at either end of the return],
    [Comparison], [Correlation at lag one less correlation at lag zero, on matched dates],
    [Interval], [90% percentile interval, #cnt("sig_draws") circular block draws, blocks of #num("sig_block"), with 10 and 30 as checks],
    [Change], [After the closure less before it, from independent draws],
    [Equal stretches], [The contrast on consecutive stretches before the closure, each as long as the period after it],
    [Deletion], [One return left out at a time],
    table.hline(),
  ),
  caption: [],
) <tab-parameters>]

*Equal stretches.* A period of #cnt("desc_n_post") sessions gives a noisier contrast than one of #cnt("desc_n_pre"). To show how much the contrast varies without any closure, the earlier period is cut into #num("sig_brent_stretches") consecutive stretches of #cnt("desc_n_post") sessions each, counted back from its last day, and $D$ is computed on every one.
