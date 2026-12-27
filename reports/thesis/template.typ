// Two-sided A4 layout. Center headings and folios on the text area.
#let main-title(it, size: 19pt) = text(size: size, weight: "bold", hyphenate: false, it)

// The SEEE wordmark PNG carries a wide transparent margin: the ink sits at
// x 7.7-92.2 percent and y 32.3-58.1 percent of the file. Trim it at render
// time so the two logos balance, leaving the asset itself untouched.
// `h` is the height of the ink, not of the file.
#let seee-logo(h) = box(
  width: 3.466 * h,
  height: h,
  clip: true,
  // `place` anchors to the box, unlike `move`, which breaks under an outer
  // horizon or right alignment. Both image dimensions are fixed so that the
  // image is not shrunk to fit the box.
  place(
    top + left,
    dx: -0.316 * h,
    dy: -1.249 * h,
    image("images/seee_logo.png", width: 4.101 * h, height: 3.871 * h),
  ),
)

#let hust-logo(h) = image("images/hust_logo.png", height: h)

// "Chapter 1" at level 1, "1.3" and "1.3.4" below it.
#let chapter-numbering(..n) = {
  let parts = n.pos()
  if parts.len() == 1 { "Chapter " + str(parts.at(0)) } else { parts.map(str).join(".") }
}

#let chapter-number() = counter(heading).get().first()

// "Appendix A" at level 1, "A.1" and "A.1.2" below it. Switch with #appendix().
#let appendix-numbering(..n) = {
  let parts = n.pos()
  let letter = numbering("A", parts.at(0))
  if parts.len() == 1 { "Appendix " + letter } else {
    (letter, ..parts.slice(1).map(str)).join(".")
  }
}

#let in-appendix = state("in-appendix", false)

#let appendix(body) = {
  counter(heading).update(0)
  in-appendix.update(true)
  set heading(numbering: appendix-numbering)
  body
}

// "2.1" in the chapters, "A.1" in the appendices.
//
// The chapter is baked into the counter value itself (chapter * 100 + index,
// plus 10000 in the appendices) rather than read from the heading counter.
// A numbering function is also called while the outlines are laid out, where
// the ambient heading counter is still 0, which is what turns every entry of
// the List of Tables into "Table 0.1". Deriving the chapter from `n` alone
// keeps the body and the outlines in agreement.
#let element-numbering(n) = {
  if n >= 10000 {
    numbering("A.1", calc.floor((n - 10000) / 100), calc.rem(n, 100))
  } else {
    numbering("1.1", calc.floor(n / 100), calc.rem(n, 100))
  }
}

#let reset-element-counters() = context {
  let c = counter(heading).get().first()
  let base = if in-appendix.get() { 10000 + c * 100 } else { c * 100 }
  counter(figure.where(kind: image)).update(base)
  counter(figure.where(kind: table)).update(base)
  counter(figure.where(kind: raw)).update(base)
  counter(math.equation).update(base)
}

// Placeholder body text, so that running heads, footnotes and spacing can be
// checked before the chapters are written. Set `draft` to false to silence it;
// every call disappears, leaving the real prose behind.
#let draft = false
// The student ID is not in the repository. `reports/build_thesis.py --student-id` passes it in for the copy of the school.
#let student-id = sys.inputs.at("student-id", default: none)
// Put before text that continues the sentence of the equation above it: the line starts at the margin, not as a new paragraph.
#let cont = h(-1cm)
// The line between an equation and the list of its symbols; sticky, so a page never ends on it.
#let where(symbols) = {
  block(sticky: true, below: 10.05pt)[where:]
  set list(indent: 1cm)
  symbols
}

#let ph(n) = if draft { lorem(n) }
#let phnote(body) = if draft { footnote(body) }
// A scaffold sentence: shown while drafting and gone in the final build, so a
// sentence whose citations or cross-references are not written yet cannot reach
// the PDF half-formed ("runs from  to ,"). Wrap the WHOLE sentence, not its parts.
#let phs(body) = if draft { body }
#let phcite(..keys) = if draft { keys.pos().map(k => cite(k)).join([ ]) }
#let phref(name) = if draft { ref(label(name)) }

#let phfig(name, caption) = if draft {
  [#figure(
    rect(
      width: 100%,
      height: 110pt,
      fill: luma(247),
      stroke: 0.5pt + luma(160),
      align(center + horizon, text(fill: luma(110))[placeholder figure]),
    ),
    caption: caption,
    kind: image,
    supplement: [Figure],
  )#label(name)]
}

#let phtab(name, caption) = if draft {
  [#figure(
    table(
      columns: 4,
      align: (left, right, right, right),
      table.header([Series], [Estimate], [Std. error], [$p$]),
      [Brent], [--], [--], [--],
      [WTI], [--], [--], [--],
      [SC], [--], [--], [--],
      table.hline(),
    ),
    caption: caption,
    kind: table,
    supplement: [Table],
  )#label(name)]
}

#let phcode(name, caption, body) = if draft {
  [#figure(body, caption: caption, kind: raw, supplement: [Listing])#label(name)]
}

#let thesis(body) = {
  set page(
    paper: "a4",
    margin: (inside: 3cm, outside: 2cm, top: 2cm, bottom: 2.3cm),
    binding: left,
    numbering: none,
    footer: none,
    footer-descent: 35%,
  )
  set text(font: "Times New Roman", size: 13pt, lang: "en", region: "US")
  set par(justify: true, leading: 10.05pt, spacing: 16.05pt,
    first-line-indent: (amount: 1cm, all: true))

  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 35%, stroke: 0.5pt), gap: 0.65em, indent: 1.2em)
  show footnote.entry: set text(size: 9.5pt)

  // A reference to a chapter prints "Chapter 4" (the numbering already says
  // so) and to anything below it "Section 4.3". The default supplement would
  // print "Section Chapter 4" for a chapter.
  set heading(numbering: chapter-numbering)
  show heading.where(level: 1): set heading(supplement: none)
  show heading.where(level: 1): it => {
    set par(first-line-indent: 0pt, justify: false)
    pagebreak(weak: true)
    if it.numbering != none { reset-element-counters() }
    let prefix = if it.numbering != none {
      context [#numbering(it.numbering, ..counter(heading).get()). ]
    }
    block(above: 0pt, below: 38pt, width: 100%, sticky: true,
      align(center, text(size: 16pt, weight: "bold", hyphenate: false, upper([#prefix#it.body]))))
  }
  show heading.where(level: 2): it => {
    set par(first-line-indent: 0pt, justify: false)
    block(above: 21pt, below: 13pt, sticky: true, text(size: 14pt, weight: "bold", it))
  }
  show heading.where(level: 3): it => {
    set par(first-line-indent: 0pt, justify: false)
    block(above: 16pt, below: 12pt, sticky: true, text(size: 13pt, weight: "bold", style: "italic", it))
  }
  show outline: set par(first-line-indent: 0pt, justify: false, leading: 8pt, spacing: 10pt)
  show outline: set block(spacing: 9pt)
  show outline.entry.where(level: 1): set text(weight: "bold")
  // The title of each exhibit, for its caption and for the lists. What an exhibit shows is a body paragraph beside it.
  let titles = (
    "tab-findings": [Findings and limits by hypothesis],
    "tab-benchmarks": [Crude oil benchmarks and futures contracts],
    "tab-rank": [Cointegrating ranks in earlier studies],
    "tab-alpha": [Evidence on price adjustment in earlier studies],
    "tab-sources": [Data sources and coverage],
    "tab-missing": [Missing trading days by cause],
    "tab-chronology": [Chronology of the Hormuz disruption],
    "fig-levels": [Daily settlement prices],
    "fig-spreads": [Price differences between benchmarks],
    "fig-closure-gap": [Gap between Brent and Shanghai crude in 2026],
    "fig-volatility": [Rolling volatility of daily returns],
    "tab-descriptives": [Daily returns before and after the closure],
    "fig-workflow": [Research workflow],
    "tab-design": [Research questions and decision rules],
    "tab-software": [Software used in the analysis],
    "tab-rank-split": [Trace tests before and after the closure],
    "tab-prewar": [Estimates before the closure for the dollar system],
    "tab-postbreak-model": [Daily error correction before and after the closure],
    "tab-postbreak-specs": [Sensitivity of the adjustment test to model choice],
    "tab-postbreak-checks": [Checks on the adjustment test],
    "fig-alpha-compare": [Shanghai adjustment before and after the closure],
    "fig-threshold-compare": [Thresholds before and after the closure by delay],
    "fig-decay": [Closing of a gap at two speeds],
    "fig-band-model": [Spread inside and outside a band of inaction],
    "fig-loss-limit": [Loss limit and expected shortfall],
    "fig-alpha-rolling": [Rolling estimates of Shanghai adjustment],
    "fig-band": [Spreads and estimated thresholds before the closure],
    "tab-band-cells": [Sensitivity of the threshold before the closure],
    "tab-band-compare": [Threshold estimates by period and delay],
    "fig-break-dates": [Break dates in the daily spread],
    "tab-shift": [Mean shifts in the spread at the closure],
    "tab-validation": [Break dates near the invasion of Ukraine],
    "tab-validation-replication": [Pre-invasion rank and adjustment estimates],
    "tab-returns": [Daily returns used in the risk analysis],
    "tab-ratios": [Minimum-variance hedge ratios and effectiveness],
    "tab-change": [Changes in hedge effectiveness],
    "fig-ratio": [Rolling hedge ratios for Brent and WTI],
    "tab-var": [Value at risk and expected shortfall],
    "tab-backtest": [Coverage tests for limits set before the closure],
    "fig-backtest": [Daily returns and breaches of the earlier loss limits],
    "tab-extra": [Changes in expected shortfall per barrel],
    "tab-brent-corrections": [Brent prices replaced on five roll dates],
    "tab-roll-dates": [Contract identity and roll dates],
    "tab-integration": [Unit-root and stationarity tests],
    "tab-trace": [Trace statistics for the replication panel],
    "tab-rank-grid": [Rank estimates across specifications],
    "tab-adjustment": [Adjustment in the replication panel],
    "tab-reconciliation": [Adjustment by frequency, sample and calendar],
    "tab-orders": [Tests of Shanghai adjustment by lag order],
    "fig-alpha-forest": [Shanghai adjustment across specifications],
    "tab-break-calibration": [How often the search places a break near the closure],
    "tab-sweeps": [Scope of the sensitivity checks],
    "fig-two-dates": [One event recorded under two settlement dates],
    "fig-sessions": [Settlement windows of the three futures markets],
    "fig-observers": [News collected by two observers of one price],
    "fig-average-weights": [Weights of the news in a single reading and in an average],
    "fig-blocks": [One draw of the circular block bootstrap],
    "fig-difference": [Magnitude response of the first difference],
    "fig-loop": [Error correction as a feedback loop],
    "tab-filter-inputs": [Output of the first difference for four inputs],
    "tab-hand": [Worked example of a lagged correlation],
    "tab-masks": [One roll in the price record and the rows it removes],
    "tab-parameters": [Settings of the signal analysis],
    "lst-corr": [Lagged correlation with a mask],
    "lst-contrast": [Contrast on circular blocks of matched dates],
    "tab-contracts": [Contract rules that shape the price record],
    "tab-pairs": [Rows that remain for the lag analysis],
    "fig-clock": [Contrast created by two observation times],
    "tab-delay": [Recovery of a planted delay],
    "fig-lag-profile": [Lagged correlation of daily returns],
    "tab-contrast": [Matched contrast before and after the closure],
    "tab-stretches": [Matched contrast in equal stretches before the closure],
    "fig-windows": [Correlations produced by settlement windows],
    "fig-false-gain": [Adjustment gains created by settlement times],
    "tab-cutoffs": [Main results at the two cutoff dates],
    "tab-contrast-change": [Change in the matched contrast],
    "tab-deletion": [Matched contrast with one return removed],
    "tab-window-settings": [Settlement-window model by setting],
    "tab-gain-settings": [Adjustment gain without any adjustment of Shanghai by setting],
    "tab-clock": [Contrast of two clocks by offset],
    "tab-lag-orders": [Lag orders chosen before and after the closure],
    "tab-contrast-checks": [Matched contrast by currency and trading volume],
    "tab-change-coverage": [Simulated coverage of the interval of the change],
    "tab-gain-checks": [False gain under other rules and volumes],
    "tab-own-correlation": [Correlation of each return with the one before it],
    "tab-published-lags": [Rank correlation with Shanghai beside the published values],
  )
  // Limit the clickable title to the text before the dotted leader.
  show outline.entry: it => {
    let exhibit = it.element.func() == figure
    let title = if exhibit {
      titles.at(str(it.element.label))
    } else if it.level == 1 {
      upper(it.body())
    } else { it.body() }
    let prefix = it.prefix()
    let target = it.element.location()
    // The contents list third-level headings of the chapters only.
    let in-appendix = not exhibit and it.level == 3 and (
      numbering(it.element.numbering, ..counter(heading).at(target)).starts-with(regex("[A-Z]"))
    )
    if in-appendix { return }
    set text(weight: if exhibit or it.level > 1 { "regular" } else { "bold" })
    if it.level == 1 and not exhibit {
      let text = if prefix == none { title } else {
        let number = numbering(it.element.numbering, ..counter(heading).at(target))
        upper[#number. #it.body()]
      }
      block(width: 100%, above: 14pt, below: 10pt, [
        #link(target, text) #h(1fr) #it.page()
      ])
    } else {
      it.indented(prefix, [
        #link(target, title) #box(width: 1fr, repeat[. ]) #it.page()
      ])
    }
  }
  // Use surnames in the sentence and the same bracketed number as the list.
  show cite: it => {
    if it.form == "prose" {
      cite(it.key, form: "author", style: "chicago-author-date")
      [~]
      cite(it.key, supplement: it.supplement)
    } else { it }
  }
  show bibliography: set par(first-line-indent: 0pt, spacing: 16pt)
  show list: set par(first-line-indent: 0pt)
  show terms: set par(first-line-indent: 0pt)
  show enum: set par(first-line-indent: 0pt)

  // Figure 2.1, Table 2.1, equation (2.1): reset at every chapter.
  set figure(numbering: element-numbering)
  show figure.where(kind: table): set figure.caption(position: top)
  // Use the same short title in the lists and beside each exhibit.
  show figure: exhibit => {
    show figure.caption: it => {
      set par(first-line-indent: 0pt, leading: 4pt, justify: false)
      let title = titles.at(str(exhibit.label), default: none)
      let head = if title == none { it.body } else { title }
      block(width: 100%, breakable: false, {
        align(center, text(size: 11pt, weight: "bold")[
          #it.supplement #context it.counter.display(it.numbering). #head
        ])
      })
    }
    exhibit
  }
  // Large tables may span pages. Illustrations stay attached to their captions.
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: image): set block(breakable: false)

  // Full grid, as in the school's reference thesis: every cell has a border.
  // The `table.hline()` rules the tables still carry take the grid's weight, so
  // they draw over a grid line instead of thickening it.
  // Alignment, set in each table: numbers, dates, codes, symbols and short labels are centered
  // with their headings; the column that names the rows and running text stay on the left.
  // Every cell stands in the middle of the height of its row.
  set table.cell(align: horizon)
  set table(inset: (x: 4pt, y: 3.6pt), stroke: 0.5pt)
  set table.hline(stroke: 0.5pt)
  // Justification and hyphenation are for running prose, not for cells. Left on,
  // they broke T4's ten columns into "Win-/dow", "Quan-/tity" and a three-line
  // "Shang-/hai SC,/ USD", which tripled the row heights and pushed the table
  // onto a second page away from its caption.
  show table: set par(justify: false, leading: 0.52em, first-line-indent: 0pt)
  show table: set text(size: 10pt, hyphenate: false)
  // The header row is bold. A text weight does not reach math ($n$, $p$), so the math in the header
  // is thickened with a thin outline instead of being rebuilt, which would match its own rule.
  show table.cell.where(y: 0): set text(weight: "bold")
  show table.cell.where(y: 0): it => {
    show math.equation: set text(stroke: 0.35pt)
    it
  }

  set math.equation(numbering: n => [(#element-numbering(n))])

  body
}

// Inline scalars come from reports/thesis/tables/numbers.json, never typed by hand
// (`ARCHITECTURE.md` invariant 6). Tables load from CSV at the point of use, e.g.
//   #figure(table(..), caption: [..]) with csv("tables/T09_vecm_replication.csv")
#let nums = json("tables/numbers.json")
#let num(key, digits: 3) = {
  let v = nums.at(key, default: none)
  if v == none { text(fill: red)[?#key] } else if type(v) == float {
    str(calc.round(v, digits: digits))
  } else { str(v) }
}
// A count with thousands separators ("2,000"), for the chapters that quote counts of 1,000 or more.
#let commas(s) = {
  let cs = s.clusters()
  cs.enumerate().map(((i, c)) => if i > 0 and calc.rem(cs.len() - i, 3) == 0 { "," + c } else { c }).join()
}
#let cnt(key) = commas(str(nums.at(key)))
// A count out of a total, as a sentence says it: "all 8", "none of the 8", "5 of the 8".
#let out-of(part, total) = {
  let (a, b) = (nums.at(part), nums.at(total))
  if a == b [all #b] else if a == 0 [none of the #b] else [#a of the #b]
}
// A small count written as a word.
#let in-words(key) = ("zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine").at(nums.at(key))
// A count that reads "none" when it is zero.
#let or-none(v) = if str(v) == "0" [none] else [#v]
// How many of the five alternatives of the sup-F test are rejected against.
#let of-five(key) = if nums.at(key) == 5 [all five] else [#nums.at(key) of the five]

// The daily dollar specifications of the headline test (T31, thin ones left out): how many reject, and what the same test gives when the
// relation of the pre-war window is held in both windows. The assertions hold words of the abstract, 4.4, 4.9 and the Conclusion.
#let daily-tests = {
  let rows = csv("tables/T31_headline_test.csv", row-type: dictionary).filter(r => (
    r.frequency == "Daily" and r.currency == "USD" and r.thin_post == "false"
  ))
  let k = int(rows.find(r => r.headline == "true").k_ar_diff)
  let rejects = rows.filter(r => r.reject == "true")
  let held = rows.filter(r => r.reject_c == "true")
  assert(rows.len() == nums.head_specs_daily and rejects.len() == nums.head_rejected_daily, message: "the counts of T31 and the keys differ")
  assert(rejects.all(r => int(r.k_ar_diff) < k), message: "the text says that every rejecting specification has fewer lags than the headline")
  assert(held.all(r => r.pre_calendar == "Nulls preserved, day dropped" and int(r.k_ar_diff) < k), message: "the text says that the rejections with the vector held drop the day and use fewer lags than the headline")
  let held-post = rows.map(r => float(r.alpha_post_c))
  assert(rows.all(r => float(r.alpha_post_c) > 0 and float(r.alpha_post_c) < float(r.alpha_pre)), message: "the text says that with the vector held every coefficient after the closure is positive and below the earlier one")
  (rejects: rejects.len(), held: held.len(), held-min: calc.min(..held-post), held-max: calc.max(..held-post))
}

// The half-life of the spread before and after the closure in the same daily dollar specifications (T15): in how
// many it is shorter after the closure, and in how many of those the two 90 percent intervals do not overlap.
#let half-lives = {
  let rows = csv("tables/T15_vecm_pre_post.csv", row-type: dictionary).filter(r => (
    r.frequency == "Daily" and r.currency == "USD" and r.series == "Shanghai SC, USD"
  ))
  let after(a) = rows.find(b => b.window == "Post-break" and b.transform == a.transform and b.k_ar_diff == a.k_ar_diff)
  let pairs = rows.filter(r => r.window == "Pre-war" and after(r) != none).map(a => (a, after(a)))
  assert(pairs.len() == nums.head_specs_daily, message: "the half-lives do not cover the specifications of the headline comparison")
  (
    faster: pairs.filter(((a, b)) => float(b.half_life) < float(a.half_life)).len(),
    apart: pairs.filter(((a, b)) => float(b.half_life_hi) < float(a.half_life_lo)).len(),
  )
}

// The delays of the band comparison in one currency (T32, headline arm, and T33), as strings: `lin` where linearity is rejected after the
// closure, `met` and `met-block` where the criterion for a wider band is met on independent and on block draws, `lin-met` and
// `lin-met-block` where both hold, `revert` where the slope outside the band rejects a unit root, and `all` where everything holds.
#let band-delays(currency) = {
  let post = csv("tables/T32_tar_postbreak.csv", row-type: dictionary).filter(r => r.arm == "Pre-war relation, centred at zero" and r.currency == currency)
  let both = csv("tables/T33_tar_comparison.csv", row-type: dictionary).filter(r => r.currency == currency)
  assert(post.len() == both.len(), message: "T32's headline arm and T33 must hold the same delays")
  let lin = post.filter(r => float(r.p_sup_wald) < 0.05).map(r => r.m)
  let revert = post.filter(r => float(r.p_t_out) < 0.05).map(r => r.m)
  let met = both.filter(r => r.claim == "true").map(r => r.m)
  let met-block = both.filter(r => r.claim_block == "true").map(r => r.m)
  let and-lin(ms) = ms.filter(m => m in lin)
  (
    lin: lin, met: met, met-block: met-block, lin-met: and-lin(met), lin-met-block: and-lin(met-block),
    revert: revert, all: and-lin(met-block).filter(m => m in met and m in revert),
  )
}
// Delays in a sentence: "7 and 10", "7, 8, and 10".
#let delay-list(days) = if days.len() < 3 { days.join(" and ") } else { days.slice(0, -1).join(", ") + ", and " + days.last() }

// A date key from numbers.json written the way prose writes it: March 12, 2026.
// The pipeline keeps dates as ISO strings so they sort and compare; prose should
// not show them that way.
#let longdate(key) = {
  let v = nums.at(key, default: none)
  if v == none { text(fill: red)[?#key] } else {
    let p = v.split("-").map(int)
    datetime(year: p.at(0), month: p.at(1), day: p.at(2)).display("[month repr:long]\u{00a0}[day padding:none], [year]")
  }
}
