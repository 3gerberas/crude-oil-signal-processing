> **Historical.** This is the guide to the first draft of December 2026, with data to September 30, 2026. Its numbers, page references and
> commands do not describe the present thesis, which is in `reports/thesis/`. It is kept as evidence of what was known before the
> protocol was written.
>
> In the original repository, `hormuz-crude-cointegration`, this folder was `reports/et4900/`. The commands, the release script and
> `tests/test_release.py` named below belong there and do not run here. The two built PDFs named below are not
> included, and the sources stay. The code of the present thesis for the same analysis is `core_lib/crosscorr.py` and `src/signals/`.

# Time-Domain Signal Processing for Crude Oil Futures

**Cross-Correlation and Hedge Risk Across the 2026 Hormuz Closure**

This private review edition uses the corrected daily panel and the original risk and price results. The original manuscript and defence materials remain in their existing directories. Use `thesis-et4900.pdf` for review. The duplex copy starts Chapter 1 on the front of a sheet when printing from the cover.

**Decision before submission.** The timing experiment was designed after the original results were known and after the internal November 8 analysis deadline. Review this addition with the supervisor. Chapter 1, the conclusion and Appendix D explain its exploratory status. The event date, hypothesis tests and original estimates are unchanged.

## Reading guide

The [ET-E9 programme](https://seee.hust.edu.vn/vi/dao-tao/et-e9/) identifies ET4900 as the bachelor's project. The [2019 programme description, printed page 37](https://seee.hust.edu.vn/uploads/seee/education/2022/03/dtvt-12-cttt-cu-nhan-ht-nhung-thong-minh-va-iot-2019-v1.137618.10295.pdf#page=42) describes applying knowledge to an engineering problem, relating a solution to practical conditions and defending the work. It supplies context for this design. The supervisor supplied the DSP focus and page target.

| Printed pages | What to explain to the committee |
| --- | --- |
| 1–3 | Why two settlement records can assign the same disturbance to different dates. |
| 4–14 | How first differences filter log prices, how valid pairs determine each normalized correlation, and where the observations come from. Work the single-change example on page 7. |
| 15–30 | How the code aligns samples, marks rolls, controls input quality and checks for a known delay. Listing 3.1 comes from the executable Python source. |
| 31–36 | What the two simulated controls establish and how the result changes under stricter data checks. See Figures 4.1–4.2 and Tables 4.3–4.5. |
| 37–72 | How the price and exposure results relate to measurement. Page 68 reconciles the shifted correlation with the smaller fitted hedge effect. |
| 73 onward | Conclusion and references, followed by data audits (A), extra results (B), theory and selected comparisons (C) and econometric specifications and decisions (D). |

## Three numbers to distinguish

The session index follows Shanghai trading dates. At lag +1 the program pairs today's Atlantic return with the next Shanghai return. Holding the Shanghai dates fixed gives a fair comparison between zero and one session.

| Brent sample | Full zero lag | Matched zero lag | Matched lag +1 |
| --- | ---: | ---: | ---: |
| Before the split | 0.164 (1,804) | 0.158 (1,695) | 0.597 (1,695) |
| After the split | 0.226 (139) | 0.214 (132) | 0.614 (132) |

Counts are in parentheses. Only the first column, squared before rounding, recovers the original fitted hedge effectiveness. The peak describes the observed records. Different sampling windows can produce it even if both observers respond immediately. The daily data cannot identify a delay in hours or demonstrate a trading opportunity.

## Reproduce from the project root

Keep this directory inside the private checkout. It uses the existing thesis data, figures, bibliography, fonts and Python packages. Appendix A describes rebuilding the original inputs. With the prepared daily panel, T02 roll dates and T18 hedge results present, run the following commands.

```bash
uv run --offline --no-sync -m reports.et4900.extract
uv run --offline --no-sync -m pytest -q reports/et4900 tests/test_repo.py tests/test_thesis_pdf.py tests/test_release.py
uv run --offline --no-sync -m reports.et4900.build
uv run --offline --no-sync -m reports.et4900.build --duplex
```

The first command writes local tables T37–T41, two plots and the simulation settings. Its zero-lag check uses the original regression results. The next command tests the signal processing, repository and release rules and the **original** thesis PDF. Each of the final commands builds the new edition from saved outputs, verifies chapter and appendix order, and checks the 70–80 page body limit. The duplex command also checks page parity. The release script excludes this entire directory from the public copy.

## Preparing the defence

For a 15-minute talk, spend two minutes on the timing problem, three on the input grid and filter, three on the known-delay and sampling experiments, three on the market curves, three on the hedge and loss limits, and one on limitations. The previous outline uses different figure numbers. Keep the original model details available for questions.
