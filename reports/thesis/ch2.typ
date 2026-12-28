#import "template.typ": cont, where

// Chapter 2. The concepts are stated for a signal, a series or an asset in general; the oil market enters only in the literature
// review (ch3.typ). The foundations of the price models are in Appendix C.
#let ink = rgb("#2166ac")
#let axis = 0.7pt

= Theoretical Foundations <ch-background>

This chapter covers the methods used to measure how three recorded prices move together. It starts with how a daily record is made, because
the time at which a price is read affects every later result. It then covers uncertainty, filtering, correlation at a chosen lag, feedback between
levels and the variance left after a hedge. The last section reviews earlier studies. The economic and econometric background of the price
models is given in @app-foundations.

== Discrete-Time Signals <sec-signals>

*Signal and index.* A discrete-time signal is a sequence of numbers $x[n]$, one for each integer $n$ #cite(<oppenheim2010discrete>, form: "normal").
The square brackets show that the argument is a position in the sequence and not a time in seconds. Several signals recorded on the same index form a
multichannel signal, and each of them is a channel.

*Index time and clock time.* When a signal is recorded on working days, a step from Friday to Monday covers three days and a step from Monday
to Tuesday covers one. Both count as one step of the index. A shift of one sample therefore means one session later, and it cannot be converted
into a fixed number of hours.

*Random signal.* A recorded signal is treated as one outcome of a random mechanism that could have produced others. The signal is stationary when its mean, its
variance and the way it relates to its own past do not change along the index. White noise is the simplest case: its values have mean zero, the same
variance, and no correlation with one another.

*Moments.* Stationarity is stated with the first two moments of the signal. For a stationary signal
$ "E"(x[n]) = mu, quad quad "Cov"(x[n], x[n-k]) = gamma(k), $ <eq-stationary>
#where[
- $"E"$ is the expected value, the average over all records the mechanism could produce;
- $mu$ is the mean, which is the same at every $n$;
- $gamma(k)$ is the autocovariance at distance $k$. It depends on the distance between two values and not on their position, and $gamma(0)$ is the variance.
]

Only one record is observed in practice. The averages over all possible records are therefore replaced by averages along the index, which is reasonable if the signal is stationary and distant values are nearly unrelated.

*Random walk.* If each value is the previous one plus white noise,
$ p[n] = p[n-1] + e[n], $ <eq-walk>
#cont where $p[n]$ is the level and $e[n]$ the new part at step $n$, the signal is a random walk. Its variance grows with $n$, so it is not stationary. The change
$p[n] - p[n-1]$ is white noise, which is stationary. Prices behave much like random walks, so their changes and their levels answer different questions and are studied with
different tools (@sec-filtering, @sec-feedback).

*Validity.* A record can hold values that should not be used, such as a jump that appears where two instruments are joined into one record. A second signal
$M[n]$, equal to one where a row is valid and zero where it is not, keeps this information beside the data. Marking a row differs from deleting it. After a
deletion the rows on both sides become neighbors, and a step of one then spans a longer time than every other step. With a marker, every row keeps its place and the invalid ones
are left out at the last moment, when pairs are formed (@sec-crosscorr).

*Step and impulse.* Two artificial signals are used to describe systems. The unit impulse equals one at $n = 0$ and zero elsewhere. The unit step
equals zero before $n = 0$ and one from there on. A permanent rise in a price is a step in its level and an impulse in its change.

*Level and change.* A price can be recorded as a level or as a change. The two contain the same information apart from the starting value, because the changes add up to the level. They differ in what can be measured with a short record. The level of a random walk drifts away from any value, so its average says little about the mechanism. Its changes have a fixed mean and variance,
and an average over them becomes more precise with every new observation.

== Sampling, Averaging and Alignment <sec-sampling>

*Sampling.* A price changes throughout the day, but a daily record keeps one value per session. The rule that produces this value is the sampler. The
simplest sampler reads the price at one fixed time. If the price follows a random walk within the day, the change between two readings is the sum of
everything that happened between them.

*Two clocks.* Suppose that two observers read the same price once per session, and that the second reads it earlier than the first by a fraction $f$ of a
session. Write the news of session $n$ as two parts, $A[n]$ before the earlier reading and $B[n]$ after it. The changes that the two observers record are
$ x[n] = A[n] + B[n], quad quad y[n] = B[n-1] + A[n], $ <eq-two-clocks>
#where[
- $x[n]$ is the change recorded by the observer who reads later in the session;
- $y[n]$ is the change recorded by the observer who reads earlier;
- $A[n]$ and $B[n]$ are independent, with mean zero and variances $1 - f$ and $f$.
]

@fig-observers shows which parts each observer collects.

// Which parts of the news two observers collect. It carries no numbers.
#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    set text(size: 9.5pt)
    let shared-now = rgb("#d6e6f4")
    let shared-next = rgb("#f6d9d5")
    let pane(body, fill: white) = block(width: 100%, inset: (y: 6pt, x: 1pt), stroke: 0.6pt, fill: fill, align(center, body))
    block(width: 88%, grid(
      columns: (1.5fr,) + (1fr,) * 6, row-gutter: 3pt, align: center + horizon,
      [Session], grid.cell(colspan: 2, [$n - 1$]), grid.cell(colspan: 2, [$n$]), grid.cell(colspan: 2, [$n + 1$]),
      [News], pane([$A[n-1]$]), pane([$B[n-1]$]), pane([$A[n]$], fill: shared-now), pane([$B[n]$], fill: shared-next), pane([$A[n+1]$]), pane([$B[n+1]$]),
      [Later clock], grid.cell(colspan: 2, []), grid.cell(colspan: 2, pane([$x[n]$], fill: luma(240))), grid.cell(colspan: 2, []),
      [Earlier clock], [], grid.cell(colspan: 2, pane([$y[n]$], fill: shared-now)), grid.cell(colspan: 2, pane([$y[n+1]$], fill: shared-next)), [],
    ))
  },
  caption: [],
) <fig-observers>]

The two records share $A[n]$ on the same index and $B[n]$ one index apart. All other parts are independent, so only the shared part contributes to the covariance of the two changes, with $"Var"(A[n]) = 1 - f$ on the same index and $"Var"(B[n]) = f$ one step later. Both records have a variance of one, so their correlations are
$ "corr"(x[n], y[n]) = 1 - f, quad quad "corr"(x[n], y[n+1]) = f. $ <eq-clock>
The difference between the second and the first is $2 f - 1$. It is positive when the offset exceeds half a session. Nobody in this example reacts late, since both observers read the same
price. A correlation that is larger one step later can therefore come from the clocks alone. Problems of this kind are known in finance as nonsynchronous
or asynchronous data @scholes1977estimating @lo1990econometric @burns1998correlations.

*Independent noise.* If each observer adds an error of its own, the shared parts stay the same and the variances grow. Every correlation then falls by one common
factor. The ratio of the correlations at two lags is not affected, so two records are compared with a model through ratios rather than levels.

=== The Averaging Sampler <sec-averaging>

Some records report an average of the price over a window instead of one reading. An early change is contained in more of the averaged prices than a late one, so it has a larger weight. Let the window cover the whole session, and let $v$ be the position within the session, from zero at its start to one at its end. A piece of news at position $v$ is contained in the share $1 - v$ of the averaged prices of its own session. The rest of
it, the share $v$, enters with the average of the next session. The change of the average from one session to the next therefore collects the news of two sessions, with the weights $v$ on the earlier and $1 - v$ on the later one (@fig-average-weights).

// Weights of the news in the change of a single reading and of an average. It carries no numbers.
#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    set text(size: 9.5pt)
    let red = rgb("#b2182b")
    let (left, w, h) = (96pt, 130pt, 40pt)
    box(width: left + 2 * w + 10pt, height: 142pt, {
      for (y, name) in ((52pt, [Change of a \ single reading]), (116pt, [Change of \ an average])) {
        place(dx: 0pt, dy: y - 32pt, name)
        place(line(start: (left, y), end: (left + 2 * w, y), stroke: axis))
        for i in range(3) { place(line(start: (left + i * w, y), end: (left + i * w, y + 4pt), stroke: axis)) }
      }
      place(dx: left + w, dy: 52pt - h, rect(width: w, height: h, fill: rgb("#f6d9d5"), stroke: 1pt + red))
      place(polygon(fill: rgb("#d6e6f4"), stroke: 1pt + ink, (left, 116pt), (left + w, 116pt - h), (left + 2 * w, 116pt)))
      place(dx: left, dy: 123pt, box(width: w, align(center)[news of session $n - 1$]))
      place(dx: left + w, dy: 123pt, box(width: w, align(center)[news of session $n$]))
    })
  },
  caption: [],
) <fig-average-weights>]

Write the variance of one session's news as one, spread evenly over the session. The variance of the change of the average and its covariance with the next change are then
$ integral_0^1 v^2 dif v + integral_0^1 (1 - v)^2 dif v = 2 / 3, quad quad integral_0^1 v (1 - v) dif v = 1 / 6. $ <eq-average>

Two effects follow.

- *Neighboring changes are correlated.* Neighboring changes of the average have a correlation of $(1\/6) \/ (2\/3) = 1\/4$ even when the price itself is a random walk. #cite(<working1960note>, form: "prose") derived this value for averages of many prices.
- *The average lies earlier in time.* An observer who takes one reading at the end of the session collects the news of session $n$ with weight one. Its covariance with the average of the same session is $integral_0^1 (1 - v) dif v = 1\/2$, and with that of the next session it is also $1\/2$. The correlation is $(1\/2) \/ sqrt(2\/3) approx 0.61$ at both lags. An average over the session thus behaves like a reading taken in the middle of it.

If the single reading is taken later than the end of the window, the correlation moves further toward the next session. Some of the news is then so late that it reaches the average only partly in the next session and the rest in the one after it. The correlation can be positive two steps later, which two single readings never give in @eq-clock.

=== Alignment of Two Records

*Alignment.* Before two records are compared, their values must be placed on one index. The choice has three parts: which sessions form the index, what is entered when one market is
closed, and which value belongs to which row. If a closed market is given its last value again, as a zero-order hold does in a
converter, the record shows a change of zero followed by a change over two sessions. Both are products of the rule. A limit on how long a value may be held, and a marker for the rows that hold it, keep the effect small and
visible.

*What a daily record can show.* The recorded correlations combine the clocks, the averaging and any true late response. A daily record
gives the correlations but not enough information to divide them among the three. This can only be studied with a model in which the clocks are known and nobody responds late, and by
asking how much of the observed pattern that model produces.

== Statistical Inference <sec-inference>

The data are one record of finite length, and another record from the same mechanism would give other numbers. Statistical inference describes how large such differences
can be @hamilton1994time.

=== Estimates, Tests and Model Choice

*Standard error and interval.* An estimator is a rule that turns a sample into a number, the estimate. The standard error is the standard deviation of that number
across repeated samples. For the mean of $T$ independent observations with standard deviation $sigma$ it is $sigma \/ sqrt(T)$, so four times as many observations halve it. A 90 percent confidence interval is built by a procedure that contains
the true value in 90 percent of repeated samples. This share is its coverage. The coverage can fall short of 90 percent in a small sample, and it
can be measured by simulation when the true value is known.

*Test and p-value.* A null hypothesis states a reference value, and the alternative states what is set against it. The statistic
$ t = (hat(theta) - theta_0) / "se"(hat(theta)) $
#cont divides the distance between the estimate $hat(theta)$ and the reference value $theta_0$ by the standard error. The $p$-value is the probability, if the null is true, of a
statistic at least as extreme as the observed one. The null is rejected when the $p$-value is below a level chosen in advance, often 5 percent, or equivalently when the statistic passes its critical value. A one-sided test looks
for a departure in one direction only.

*Two estimates.* For two independent estimates with standard errors $"se"_1$ and $"se"_2$, the statistic for a difference is
$ z = (hat(theta)_1 - hat(theta)_2) / sqrt("se"_1^2 + "se"_2^2). $ <eq-two-estimates>
If the two estimates are correlated, twice their covariance must be subtracted under the root.

*Restrictions.* The likelihood of a model is the probability density of the data, read as a function of the model's parameters. The likelihood-ratio statistic is twice the fall in the maximized log likelihood
when a restriction is imposed. The Wald statistic judges the same restriction by the distance of the unrestricted estimates from it. In large samples both follow a
chi-squared distribution with one degree of freedom per restriction.

*Searches.* Some models have a parameter that exists only if the null is false, such as the date of a change @davies1977hypothesis. The largest statistic over all candidates is then used,
and its critical values must allow for the search @andrews1993tests @hansen1996inference.

*Model size.* The Akaike information criterion (AIC) @akaike1974new and the Schwarz information criterion (SIC) @schwarz1978estimating add a penalty for each
parameter to the lack of fit, and the model with the smallest value is chosen. For more than seven observations the SIC penalizes a parameter more heavily, so it selects smaller models.

*Counts and many tests.* If $n$ independent events each occur with probability $p_0$, the number that occurs is binomial, which gives the probability of
seeing at least as many as were observed. The sign test uses $p_0 = 1\/2$ @dixon1946statistical. When many specifications are tried, some give a small $p$-value by chance @dunn1961multiple. Reporting all of them shows how much the result depends on the choice @leamer1983lets, but does not
correct the error rate.

=== Dependent Observations <sec-robust-errors>

If neighboring observations resemble each other, a record holds less information than its length suggests, and a standard error that assumes independence is too small. A standard error that
allows for unequal variances is White's @white1980heteroskedasticity. For serial dependence the variance is replaced by the long-run variance, which the Newey--West estimator @newey1987simple computes as
$ hat(sigma)_"lr"^2 = hat(gamma)_0 + 2 sum_(j=1)^L (1 - j / (L + 1)) hat(gamma)_j, $ <eq-longrun>
#where[
- $hat(gamma)_0$ is the sample variance and $hat(gamma)_j$ the sample covariance of the series with its own value $j$ steps earlier;
- $L$ is the bandwidth, the longest distance that is included;
- the factor in front of $hat(gamma)_j$ gives distant covariances a smaller weight.
]

A larger bandwidth allows for longer dependence and makes the estimate noisier.

=== Simulation and the Bootstrap <sec-bootstrap>

*Simulation.* Artificial records can be drawn from a model whose properties are known. If nothing is planted in them, the share of records in which a method reports a finding is
its false-alarm rate. If an effect is planted, the share is its detection rate. This is how a method is checked before it is applied to data whose true answer is unknown.

*Placebo.* A method can also be applied to real data at dates where nothing is known to have happened @abadie2015comparative. If it often reports an effect there, a similar result
at the date of interest means less.

*Block bootstrap.* The bootstrap draws new records from the observed one and repeats the estimate on each. Drawing single rows would destroy the dependence between neighbors, so runs of consecutive rows are drawn
instead. In the circular version the blocks have a fixed length, and a block that reaches the end of the record continues at its start @politis1992circular. In the stationary bootstrap the length of
each block is random with a chosen mean @politis1994stationary. A percentile interval takes the quantiles of the estimates across the draws. A studentized interval first divides each draw's deviation by its own standard error
@davison1997bootstrap.

@fig-blocks shows how one artificial record is made. The calculation for an interval has four steps.

+ Draw starting positions at random until the blocks that begin there fill a record of the original length.
+ Copy the rows of the blocks, one block after the other. Rows that belong together, such as the values of several channels on one date, are copied together.
+ Compute the estimate on the new record in the same way as on the original one.
+ Repeat this many times and read the interval from the ordered estimates. For a 90 percent interval, 5 percent of them are cut off at each end.

// A record cut into blocks and reassembled. It carries no numbers.
#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    set text(size: 9.5pt)
    let shades = (rgb("#d6e6f4"), rgb("#f6d9d5"), rgb("#dcecd8"))
    let cell(fill) = box(width: 18pt, height: 16pt, stroke: 0.5pt, fill: fill)
    let row-of(marks) = stack(dir: ltr, ..marks.map(m => cell(if m == none { white } else { shades.at(m) })))
    grid(columns: (auto, auto), column-gutter: 12pt, row-gutter: 12pt, align: (left + horizon, left),
      [Observed record], row-of((2, none, none, 0, 0, 0, none, none, 1, 1, 1, none, none, none, 2, 2)),
      [Drawn record], row-of((1, 1, 1, 2, 2, 2, 0, 0, 0, 1, 1, 1, none, none, none, none)),
    )
  },
  caption: [],
) <fig-blocks>]

In the figure each shaded run is one block. The green block starts near the end of the record and continues at its beginning, and the red block is drawn twice. The drawn record is continued in the same way until it is full.

*Choice of the block.* Long blocks keep more of the dependence and leave fewer different blocks in a short record. Results are therefore given for several lengths, and the coverage of the interval can be checked on simulated records
as long as the real one.

=== Short Samples <sec-power>

The power of a test is the probability that it rejects a null that is false. It falls when the record is short, noisy or strongly dependent. A test that does not reject may therefore have missed a real change, so "not
detected" does not mean "absent." An interval says more, because it shows which sizes of change are still compatible with the data.

== Digital Filtering <sec-filtering>

*Filter.* A digital filter turns an input signal into an output signal by a fixed rule. A linear filter that does not change along the index is described completely by its impulse response $h[m]$, the output it gives for a unit impulse. For any other
input the output is the convolution
$ y[n] = sum_(m=0)^(K) h[m] thin u[n-m], $ <eq-fir>
#where[
- $u[n]$ is the input and $y[n]$ the output;
- $h[m]$ is the weight on the input $m$ steps earlier;
- $K$ is the order, the number of past inputs the filter needs.
]

A filter whose impulse response ends after $K$ steps is a finite impulse response (FIR) filter @oppenheim2010discrete. An average over the last
$K + 1$ values is an FIR filter with equal weights. The averaging sampler of @sec-sampling is a filter of this kind followed by a sampler.

*First difference.* The filter with the weights $h[0] = 1$ and $h[1] = -1$ gives the change from one step to the next. When its input is the logarithm of a
positive price $P[n]$, the output is the log return,
$ r[n] = ln P[n] - ln P[n-1] = ln (P[n] / P[n-1]). $ <eq-return>
For small changes the log return is close to the relative change of the price. It has no unit, so prices quoted per different quantities can be compared. A price of zero or below has no logarithm. One such price makes two consecutive returns undefined.

*Frequency response.* A signal can be described as a mixture of slow and fast oscillations. The frequency response of a filter gives the factor by which it multiplies each of them. If the input of the first difference is the oscillation $e^(j omega n)$, the output is
$ e^(j omega n) - e^(j omega (n - 1)) = H(omega) thin e^(j omega n), quad quad H(omega) = 2 j sin(omega / 2) thin e^(-j omega \/ 2), $ <eq-difference-response>
#where[
- $omega$ is the frequency in radians per session, from zero for a constant to $pi$ for a signal that changes its sign at every step;
- $j$ is the imaginary unit;
- $H(omega) = 1 - e^(-j omega)$ is the frequency response, written here as its size $2 sin(omega \/ 2)$, a constant phase shift of a quarter of a period, the factor $j$, and a delay.
]

Its size is
$ abs(H(omega)) = 2 abs(sin(omega / 2)). $ <eq-response> @fig-difference sketches this curve. The filter removes a constant completely and passes slow movements only weakly.
It doubles an oscillation that alternates at every step. Differencing thus turns the slow drift that makes price levels hard to compare into a small change at every step, and it also strengthens errors that last for only one session.

// A sketch of the magnitude response of the first difference. It carries no numbers.
#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    set text(size: 9.5pt)
    let (w, h) = (280pt, 96pt)
    let at(s) = (s * w, h - calc.sin(s * calc.pi / 2) * h)
    box(width: w + 110pt, height: h + 38pt, place(dx: 66pt, dy: 6pt, box(width: w, height: h, {
      place(curve(stroke: 1.4pt + ink, curve.move(at(0)), ..range(1, 41).map(i => curve.line(at(i / 40)))))
      place(line(start: (0pt, h), end: (w, h), stroke: axis))
      place(line(start: (0pt, -4pt), end: (0pt, h), stroke: axis))
      place(line(start: (0pt, 0pt), end: (w, 0pt), stroke: (paint: gray, thickness: 0.6pt, dash: "dotted")))
      place(dx: -66pt, dy: -5pt, box(width: 62pt, align(right)[doubled]))
      place(dx: -66pt, dy: h - 6pt, box(width: 62pt, align(right)[removed]))
      place(dx: -4pt, dy: h + 5pt, box(width: 110pt)[constant, slow drift])
      place(dx: w - 116pt, dy: h + 5pt, box(width: 120pt, align(right)[alternates every step]))
      place(dx: 0pt, dy: h + 20pt, box(width: w, align(center)[Frequency $omega$ of the input]))
      place(dx: 150pt, dy: 46pt, text(fill: ink)[size of the output])
    })))
  },
  caption: [],
) <fig-difference>]

*Known inputs.* The output of a filter for a few simple inputs can be worked out by hand, which gives a check of any program that applies it. @tab-filter-inputs lists four of them for the first difference. The step is the most important one. If two different instruments are
joined into one record, the level jumps at the joint, and the difference turns the jump into a single large value. That value has nothing to do with a change in the price of either instrument, so the row has to
be marked as invalid.

#block(breakable: false)[#figure(
  table(
    columns: (auto, auto, 1fr),
    align: (left, center, left),
    table.header([Input], [Output], [Meaning for a price record]),
    [Constant], [Zero], [A price that does not change has no return],
    [Straight line], [Constant], [A steady drift gives the same change at every step],
    [Unit step], [One impulse], [A permanent jump appears once, at the row where it happens],
    [Alternating sign], [Alternating sign, doubled], [An error that reverses the next day is strengthened],
    table.hline(),
  ),
  caption: [],
) <tab-filter-inputs>]

*Delay of the filter.* The last factor of @eq-difference-response is a delay of half a session, the same at every frequency. It reflects that a change between two readings belongs to the time between them. A delay that is the same for two channels does not alter their relative timing. This is why all channels have to pass through the same filter. If one channel were differenced and the other smoothed, the filters themselves would create a lag between them.

*Two channels through one filter.* The effect on the relation between two channels can be stated exactly. Let $gamma_(x y)(k)$ be the covariance of $x[n]$ and $y[n+k]$ for two stationary channels. After both have passed through the first difference, the covariance at lag $k$ is
$ 2 gamma_(x y)(k) - gamma_(x y)(k - 1) - gamma_(x y)(k + 1). $ <eq-filtered-cross>
The expression is symmetric in the two neighbors of $k$, so the filter does not favor earlier or later lags. It does change the shape. A slow common movement, which gives similar covariances at neighboring lags, is removed, and what remains shows at which lag the short movements of the two channels agree.

*Undoing the filter.* Adding up the output returns the level, apart from the starting value. The sum of the log returns over a week equals the log return of the week. Differences over longer spans can thus be built from daily ones without a second filter. The starting value is lost, and with it the information whether two levels are close to each other. A question about the gap between two levels therefore cannot be answered from returns.

*Errors in one row.* A wrong level in one row affects two outputs. The first return contains the error with a positive sign and the next with a negative one. If independent errors with variance $sigma_e^2$ are added to every level, the variance of the returns rises by $2 sigma_e^2$ and neighboring returns get a negative correlation. An isolated large return that is reversed on the next day is a sign of such an error.

*Order of the operations.* The logarithm, the difference and the marking of invalid rows cannot be exchanged freely. The logarithm is not linear, so it comes before the filter. If an invalid price were deleted before the difference is
taken, the filter would subtract two prices that are more than one session apart. The rows are therefore marked first, the difference is taken on the full record, and a return is valid only if both of its prices are.

== Autocorrelation <sec-autocorrelation>

*Definition.* The autocorrelation at lag $k$ is the correlation of a signal with its own value $k$ steps earlier. For a record $x[0], dots, x[N-1]$ with mean $overline(x)$ it is estimated by
$ hat(rho)(k) = (sum_(n=k)^(N-1) (x[n] - overline(x)) (x[n-k] - overline(x))) / (sum_(n=0)^(N-1) (x[n] - overline(x))^2). $ <eq-acf>
It equals one at lag zero. For white noise it is zero at all other lags, and an estimate from $N$ observations then lies within about $1.96 \/ sqrt(N)$ of zero in 95 percent of
records @box2015time.

*Typical shapes.* The autocorrelation shows how a signal was made. White noise has none beyond lag zero. A change of averages has one positive value at lag one and none after it (@eq-average). An error that is added to a level gives the changes a negative value at lag one. In a signal with persistence, which keeps part of its last value, the autocorrelation falls slowly with the lag, and for a random walk it stays close to one over many lags.

*Effective length.* Persistence reduces the information in a record. If each value keeps the share $phi$ of the one before it, the mean of $N$ values is about as precise as the mean of
$ N_"eff" = N (1 - phi) / (1 + phi) $ <eq-effective>
#cont independent values. With $phi = 0.9$, a record of 200 values tells as much about the mean as about 11 independent ones. Returns have little persistence and gaps between prices have much, so the same number of days gives a precise correlation of returns and an imprecise mean of a gap.

*Whiteness test.* The first $m$ autocorrelations of a model's residuals can be tested together with the Ljung--Box statistic @ljung1978measure
$ Q = N (N + 2) sum_(k=1)^m (hat(rho)(k)^2) / (N - k). $ <eq-ljung>
A large value means that the model has left a predictable part in its residuals. The standard errors of the model are then doubtful.

*Autoregressive model.* A signal that depends on its own past can be modeled as a weighted sum of its last values plus white noise. In signal processing this is linear prediction, and the noise is the prediction error. When several channels are predicted from the past of all of them, the model is a
vector autoregression (VAR) @lutkepohl2005new.

*Persistence and correlation between channels.* If two signals each change slowly, their correlation varies more from record to record than it would for white noise. Two unrelated random walks often show a large correlation by chance
@granger1974spurious. Correlations between channels are therefore computed on changes, and levels are compared by the method of @sec-feedback.

== Cross-Correlation <sec-crosscorr>

=== Correlation at a Chosen Lag

*Pairs and sign.* The cross-correlation of two channels compares $x$ at one position with $y$ at another. Here $x[n]$ is always paired with $y[n+k]$, so at a positive lag $k$ the value of
$y$ is the later one. The set of usable pairs is
$ I_k = {n : 0 <= n < N, med 0 <= n + k < N, med M[n] = M[n+k] = 1}, $ <eq-mask>
#cont where $N$ is the length of the record and $M$ the marker of @sec-signals. The marker is applied after the positions are fixed. An invalid row removes the pairs that touch it and leaves
the distance between all other rows unchanged.

*Estimator.* The correlation at lag $k$ is
$ C(k) = (sum_(n in I_k) a_n b_n) / (sqrt(sum_(n in I_k) a_n^2) sqrt(sum_(n in I_k) b_n^2)), $ <eq-ccf>
#where[
- $a_n = x[n] - overline(x)_k$ is the deviation of the first channel from its mean $overline(x)_k$ over the pairs in $I_k$;
- $b_n = y[n+k] - overline(y)_k$ is the deviation of the second channel from its mean $overline(y)_k$ over the same pairs.
]

The value lies between $-1$ and $1$ and does not depend on the units of the channels. It is Pearson's correlation of
the pairs that remain. Because the means and the sums are computed again at each lag, the values at different lags rest on slightly different rows. The number of pairs is reported with them.

*Several lags at once.* The band of $plus.minus 1.96 \/ sqrt(N)$ holds for one lag that was chosen in advance. A profile shows many lags, and among eleven lags of two unrelated channels at least one lies outside the band in more than 40 percent of records. A single value outside the band is therefore no finding. Two things make a peak credible: it is several times as large as the band, and it appears at the same lag in separate parts of the
record. The band also assumes that at least one of the two channels has no autocorrelation. If both are persistent, the estimates vary more.

*Worked example.* Let the first channel be $(1, 0, 0, 0, 0)$ and the second $(0, 1, 0, 0, 0)$, so that the second repeats the first one step later. @tab-hand gives the calculation. At lag zero both means are $0.2$. The sum of the products of the deviations is $-0.2$, and each sum of squares is $0.8$, so the correlation is $-0.25$. At lag one the four remaining pairs are equal, and the correlation is
one. The example shows two things. The delay is found at the lag where it was planted, and a correlation that should be zero can be clearly negative in a very short record.

#block(breakable: false)[#figure(
  table(
    columns: (auto, 1fr, auto, auto, auto),
    align: (center, center, center, center, center),
    table.header([Lag $k$], [Pairs $(x[n], y[n+k])$], [$sum a_n b_n$], [$sum a_n^2 = sum b_n^2$], [$C(k)$]),
    [0], [$(1,0), (0,1), (0,0), (0,0), (0,0)$], [$-0.2$], [$0.8$], [$-0.25$],
    [1], [$(1,1), (0,0), (0,0), (0,0)$], [$0.75$], [$0.75$], [$1$],
    table.hline(),
  ),
  caption: [],
) <tab-hand>]

=== Comparing Two Lags on the Same Dates

*Matched triplets.* To ask whether $y$ agrees more with the previous or with the current value of $x$, both correlations should use the same values of $y$. Each date $t$ therefore supplies a triplet $(x[t-1], x[t], y[t])$, and a date is used only if rows
$t - 1$ and $t$ are both valid. The contrast is
$ D = "corr"(x[t-1], y[t]) - "corr"(x[t], y[t]). $ <eq-contrast>
A positive $D$ means that $y$ agrees more with the value of $x$ one session earlier. For the two observers of @eq-two-clocks, $D = 2 f - 1$.

*Interval for the contrast.* The two correlations share the same $y$ and are not independent, so @eq-two-estimates does not apply. Instead, whole triplets are drawn in circular blocks (@sec-bootstrap), $D$ is computed on each draw, and the interval is read from the
quantiles. Drawing triplets keeps the three values of a date together, and drawing blocks keeps the order of neighboring dates.

*Why a contrast is used.* The contrast compares the two alignments on the same dates, so a difference between them cannot come from different dates. It does not remove the effect of noise. If independent noise in one record rises, both correlations and $D$ shrink by the same factor, although the timing stayed the same. The sign of $D$ and the ratio of the two correlations are not affected, so they are read beside its size.

*Reading of the result.* The largest value of $C(k)$ over the chosen lags is a description of the record. It does not show that one channel causes the other. The same pattern can come from a late response or from two clocks (@sec-sampling), or from a third signal that reaches the channels at different times. It also
does not give the size of the delay in hours.

== Error Correction as Feedback <sec-feedback>

=== Gap, Gain and Half-Life

*Gap between levels.* Two prices can each wander without limit while a weighted difference between them stays within bounds. Such prices are cointegrated @engle1987cointegration. The weighted difference
$s[n]$, the gap, is stationary and tends to return to its mean. @sec-cointegration states the conditions and the tests.

*Error-correction equation.* If the gap returns, at least one price must respond to it. In the error-correction model each price changes in response to the gap of the previous session,
$ Delta y_i [n] = alpha_i thin s[n-1] + "lagged changes" + epsilon_i [n], $ <eq-gain>
#where[
- $Delta y_i [n]$ is the change in price $i$;
- $s[n-1]$ is the gap one session earlier;
- $alpha_i$ is the adjustment coefficient of price $i$;
- the lagged changes are past changes of all prices, each with its own weight, and $epsilon_i [n]$ is the new disturbance.
]

*Feedback loop.* This is a feedback system @astrom2008feedback, drawn in @fig-loop. The gap is the error signal, and the adjustment coefficients are the gains with which the error is fed back into the prices. A gain of zero means that the price ignores the gap. The sign has to be read together with the weights that define the gap: a gain corrects the gap only if the resulting change makes the gap smaller.

// The loop of an error-correction model. It carries no numbers.
#block(breakable: false)[#figure(
  kind: image,
  supplement: [Figure],
  {
    set par(first-line-indent: 0pt, justify: false, leading: 4pt)
    set text(size: 9.5pt)
    let node(x, y, w, body, fill: white) = place(dx: x, dy: y, box(width: w, height: 34pt, stroke: 0.7pt, fill: fill, inset: 3pt, align(center + horizon, body)))
    let arrow(..points) = {
      let pts = points.pos()
      place(curve(stroke: 0.9pt, curve.move(pts.first()), ..pts.slice(1).map(p => curve.line(p))))
      let (a, b) = (pts.at(-2), pts.at(-1))
      let (dx, dy) = (if b.at(0) > a.at(0) { 1 } else if b.at(0) < a.at(0) { -1 } else { 0 }, if b.at(1) > a.at(1) { 1 } else if b.at(1) < a.at(1) { -1 } else { 0 })
      let (x, y) = b
      place(polygon(fill: black, (x, y), (x - 6pt * dx - 3pt * dy, y - 6pt * dy - 3pt * dx), (x - 6pt * dx + 3pt * dy, y - 6pt * dy + 3pt * dx)))
    }
    box(width: 404pt, height: 116pt, {
      node(74pt, 18pt, 88pt, [Add the change to the last level])
      node(212pt, 18pt, 88pt, [Weighted difference of the prices])
      node(143pt, 78pt, 88pt, [Multiply by the gain $alpha_i$], fill: rgb("#d6e6f4"))
      arrow((8pt, 28pt), (74pt, 28pt))
      arrow((162pt, 35pt), (212pt, 35pt))
      arrow((300pt, 35pt), (372pt, 35pt))
      arrow((336pt, 35pt), (336pt, 95pt), (231pt, 95pt))
      arrow((143pt, 95pt), (40pt, 95pt), (40pt, 44pt), (74pt, 44pt))
      place(dx: 0pt, dy: 14pt, [disturbance])
      place(dx: 170pt, dy: 21pt, [price])
      place(dx: 376pt, dy: 29pt, [gap])
      place(dx: 244pt, dy: 99pt, [gap of the last session])
      place(dx: 46pt, dy: 99pt, [correction])
    })
  },
  caption: [],
) <fig-loop>]

*Speed of the loop.* Let the gap be $s[n] = sum_i beta_i y_i [n]$ with the weights $beta_i$, and leave the lagged changes aside. Multiplying @eq-gain by the weights and adding over all prices gives
$ s[n] = (1 + rho) thin s[n-1] + e[n], quad quad rho = sum_i beta_i alpha_i, $ <eq-loop>
#cont where $e[n]$ is the weighted sum of the disturbances. The gap shrinks by the factor $1 + rho$ in every session, so the loop is stable when $abs(1 + rho) < 1$, that is, when $rho$ lies between $-2$ and zero. The time until half of the gap is gone is the half-life, which @eq-halflife computes from $rho$. The gain of one price can therefore fall while the gap closes as fast as before, because another price has taken over the correction. The gain $alpha_i$ is a change of price for each unit of the gap. The part of the gap that price $i$ closes is $-beta_i alpha_i$, and only the sum over all prices gives the speed of the loop.

*Dead zone.* The gain need not be the same for every size of the gap. If a small gap is not worth correcting, the loop has a dead zone: inside a band nothing pulls the gap back, and outside it the feedback acts. The band threshold model of @sec-bands describes this case.

=== The Effect of Two Clocks on the Gain

Let two prices share the same news, let the first be read later in the session than the second, and suppose that the second price never responds to the gap. The news that arrives after the second reading is already in the first price and not yet
in the second. It therefore opens a gap in the record of session $n$. In session $n + 1$ it enters the second price as well, and the recorded gap closes. An estimate of @eq-gain then finds that the second price rises after a positive gap. The gain is positive although nothing was
corrected.

For the two clocks of @eq-two-clocks the size can be written down. Write $s[n]$ here for the true gap. The recorded gap is then $s[n] + B[n]$, and the next change of the second price is #box[$B[n] + A[n+1]$]. Let the true gap be independent of the news. The two terms then have only $B[n]$ in common. The least-squares coefficient without lagged changes is the covariance of the two divided by the variance of the recorded gap,
$ alpha_"false" = "Cov"(s[n] + B[n], med B[n] + A[n+1]) / "Var"(s[n] + B[n]) = f / (f + V), $ <eq-false-gain>
#cont where $f$ is the variance of the news that arrives between the two readings and $V$ the variance of the true gap, both measured against the variance of one session's news. If the true gap varies little, the false gain is close to one. If the true gap varies much more than the news of a day, it is close to zero.

Lagged changes in @eq-gain absorb part of this effect, because the last change of the first price contains the same news as the gap. They do not remove it completely when one of the records is an average, since the news is then spread over more than one session. @eq-false-gain also no longer holds in that case. The size is then found by simulating prices whose true gain is known and reading them with two clocks.

== Residual Variance <sec-residual>

*Hedged return.* Someone who is exposed to the price of one asset can hold a futures position in another one, so that a gain on the second offsets a loss on the first. Let $r^s [n]$ be the return of the exposure and $r^f [n]$ the return of the futures on the same dates. With $h$ units of value in
futures for each unit of exposure, what remains is
$ r^h [n] = r^s [n] - h thin r^f [n]. $ <eq-hedged>
The number $h$ is the hedge ratio. The risk that remains after hedging is called residual risk. We measure the overall variability of the hedged return by its variance and assess its tail risk using value at risk (VaR) and expected shortfall (ES).

*Best ratio.* The variance of the remainder is smallest at
$ h^* = "Cov"(r^s, r^f) / "Var"(r^f), $ <eq-ratio>
#cont which is the slope of the least-squares line of $r^s$ on $r^f$ @ederington1979hedging. It follows from the variance of the remainder,
$ "Var"(r^h) = "Var"(r^s) - 2 h "Cov"(r^s, r^f) + h^2 "Var"(r^f), $ <eq-hedged-variance>
#cont a parabola in $h$ whose lowest point is where its slope $-2 "Cov"(r^s, r^f) + 2 h "Var"(r^f)$ is zero. In signal terms, the futures return is used to predict the exposure's return, and the remainder is the prediction error.

*Hedge effectiveness.* The share of the variance that the position removes is
$ "HE"(h) = 1 - "Var"(r^s - h r^f) / "Var"(r^s). $ <eq-he>
Putting $h^*$ into @eq-hedged-variance leaves $"Var"(r^s) - "Cov"(r^s, r^f)^2 \/ "Var"(r^f)$. At the best ratio, on the rows from which the ratio was estimated, the effectiveness therefore equals the squared correlation at lag zero,
$ "HE"(h^*) = "Cov"(r^s, r^f)^2 / ("Var"(r^s) "Var"(r^f)) = C(0)^2. $ <eq-identity>
The identity links the hedge to the lag analysis and serves as a check of the program, because the two sides are computed in different ways.

A ratio estimated in one period and used in another has no such guarantee. Its effectiveness can even be negative.

*Which lag matters.* @eq-identity uses lag zero and no other. The gain and the loss offset each other only if they occur over the same dates, because the position is held on those dates. A large correlation at another lag says that the return of one record is associated with a later return of the other. It does not reduce the loss of someone who holds both positions today. With independent noise and no true relation, the expected value of $C(0)^2$ is about $1\/N$ and not zero, so a small effectiveness in a short record can be due to chance.

#include "ch3.typ"

#block(breakable: false)[
#heading(level: 2, numbering: none, outlined: false)[Chapter Summary]

A daily price record depends on when and how each price is read. Two records of the same price can be more strongly correlated one session apart than on the same date, although nobody reacts late. The first difference makes prices comparable and turns a change of instrument into
a single false value, which is marked before pairs are formed. The contrast between two lags is measured on the same dates, with an interval from resampled blocks. The gap between price levels is studied as a feedback loop, whose estimated gain can also be affected by the clocks. Only the correlation at lag zero determines the
variance that a hedge removes. @ch-data turns these methods into a procedure for the three crude oil prices.
]
