#import "template.typ": num, cnt, longdate, cont

== From Transactions to Samples

A discrete-time signal assigns one value to each integer index. In this study the index $n$ counts trading sessions in Shanghai. The input at a given index consists of the Brent, WTI and Shanghai settlements, expressed in dollars per barrel for the main comparison. A row also carries the calendar date and indicators that describe how each value was obtained. The indicators are part of the measurement record. Two identical prices can mean either that the exchange reported no change or that the last settlement was carried into a day without a quotation.

Let $P_j[n]$ denote the settlement of channel $j$ attached to row $n$. A channel is one series observed over time. The recorded price may itself combine many measurements. If trades occur at prices $p_i$ and have volumes $v_i$ in a session, a volume-weighted settlement has the form

$ P[n] = (sum_(i in I_n) v_i p_i) / (sum_(i in I_n) v_i). $ <eq-sampler>

#cont Here $I_n$ is the set of trades in the interval used by the exchange. A trade of twice the volume receives twice the weight. The formula illustrates the Shanghai convention. Other exchanges can use a different interval and procedure. Where a transaction occurs within the interval therefore matters, even if all dates have been reconciled perfectly.

=== Session Time and Clock Time

In clock time, the interval from Friday to Monday exceeds the interval from Monday to Tuesday. On a calendar with no intervening session both occupy one index step. The arithmetic below uses a regular grid in *session index*. A shift of one sample always has that meaning, even across a long holiday. The analysis cannot convert a peak on this grid to a fixed number of hours.

Consider two windows of measurement that overlap only partly. A common disturbance in the overlap can enter both measurements. A disturbance outside the overlap can enter adjacent measurements instead. This explains why a delayed association may be observed even without a physical propagation delay. The sampling windows and the economic response both affect the result @burns1998correlations.

== First Differences as a Digital Filter <sec-filter>

A filter produces an output sequence from input samples according to a rule. The input here is the natural logarithm of a strictly positive price measured relative to one unit of price. Taking the logarithm makes a change between two values a log ratio. Let $u[n]$ be this log price. The filter uses the present and preceding samples with weights $1$ and $-1$,

$ r[n] = u[n] - u[n-1] = ln(P[n]/P[n-1]). $ <eq-return-filter>

The first output requires two observations. A zero or negative price makes the logarithm undefined. One such observation can invalidate two successive outputs. A program that discards that price before differencing would create a new return over a longer interval. Here the invalid outputs keep their positions until the pairing step.

=== Impulse Response and Frequency Response

The impulse response is the output for a unit sample surrounded by zeros. For the differencing operation it consists of a positive unit followed by a negative unit. All later values vanish. This is a finite impulse response (FIR) filter @dspfirst. It requires one saved input per channel. Once the current observation has arrived, the filter needs no future sample to compute its output.

The filter sends a constant record to zero. An alternating sequence of positive and negative units produces alternating values of twice the amplitude. More generally, substituting the input $u[n]=exp("i" omega n)$ into @eq-return-filter gives

$ H(exp("i" omega)) = 1 - exp(-"i" omega), quad abs(H(exp("i" omega))) = 2 abs(sin(omega/2)). $ <eq-response>

Here $omega$ is angular frequency in radians per session and $"i"^2=-1$. Slow fluctuations are attenuated relative to faster ones. Differencing therefore emphasizes short changes and can amplify rapidly alternating measurement errors. The response describes the linear filter applied *after* taking logarithms. Neither taking logarithms nor choosing admissible observations is a linear operation.

A permanent jump in the log input produces one impulse in the difference. This property matters when the contract used for a channel changes. Joining two contract prices can create just such a jump without a corresponding change in the value of either contract. The program flags that interval before computing the correlations.

=== What the Filter Leaves Out

A change in the units of a price by a constant positive multiplier adds a constant to its logarithm. The difference removes that constant. Converting from yuan to dollars at a varying rate has a different effect. The dollar log return equals the yuan log return less the log change in yuan per dollar. Common units make changes easier to compare but also introduce an extra measured signal. @sec-panel documents the observation time of that rate.

The original levels remain available on a parallel path. Two series can move apart slowly while sharing short fluctuations. Alternatively, a stable relationship between levels may coexist with low daily return correlation. Discarding the levels would prevent investigation of either case. @sec-cointegration explains the distinct conditions required for a stable combination of levels.

== Extracting Correlation at a Specified Lag <sec-ccf>

Let $x[n]$ be an Atlantic log return and $y[n]$ the Shanghai dollar log return. A *lag* is the integer displacement between indices in a pair. The convention in this thesis pairs $x[n]$ with $y[n+k]$. At positive $k$, the Shanghai observation comes later. Reversing the channel order changes the sign attached to the same physical pairing. The order must therefore accompany every reported lag @psuccf.

#figure(
  kind: image, supplement: [Figure],
  {
    set text(size: 10pt)
    set par(first-line-indent: 0pt, leading: 5pt)
    let cell(body, active: false) = block(width: 100%, inset: 6pt,
      stroke: 0.5pt + luma(165), fill: if active {rgb("#d5e9f5")} else {white}, align(center, body))
    grid(columns: (1.4fr,1fr,1fr,1fr,1fr),gutter: 3pt,align: horizon,
      [*Session*],..(0,1,2,3).map(i=>cell(str(i))),
      [*Atlantic*],cell([$x[0]$]),cell([$x[1]$],active:true),cell([$x[2]$]),cell([$x[3]$]),
      [*Shanghai*],cell([$y[0]$]),cell([$y[1]$]),cell([$y[2]$],active:true),cell([$y[3]$]),
      grid.cell(colspan:5,align(center,[At $k=+1$, the shaded pair uses Atlantic session 1 and Shanghai session 2.])))
  },caption:[],
) <fig-grid>

At lag zero the samples in @fig-grid line up vertically. At lag one, each Atlantic observation pairs with the Shanghai observation one column to its right. The rightmost Atlantic observation has no partner. Wrapping it back to the first Shanghai observation would introduce a pair separated by almost the full record.

=== Valid Pairs

Let $M[n]$ equal one if both returns on row $n$ pass the data checks, and zero otherwise. For a record of $N$ returns indexed from zero, define

$ I_k = {n : 0 <= n < N, 0 <= n+k < N, M[n] M[n+k] = 1}. $ <eq-mask>

The count $N_k$ is the number of elements of $I_k$. Requiring both rows to pass both channels' checks is conservative. It excludes some pairs in which the selected values alone would have been available. In return, every retained date is a valid same-session observation too. Holding the row indices fixed is essential. If row 2 in @fig-grid is invalid, row 1 and row 3 remain two steps apart.

=== Centering and Normalization

For each shift, subtract the two means computed over its valid pairs. Write $a_n = x[n] - overline(x)_k$ and $b_n = y[n+k] - overline(y)_k$. The sample cross-correlation used here is

$ C_(x y)(k) = (sum_(n in I_k) a_n b_n) / (sqrt(sum_(n in I_k) a_n^2) sqrt(sum_(n in I_k) b_n^2)). $ <eq-ccf>

Each product is positive if both deviations have the same sign. Large deviations contribute more than small ones. Division by the lengths of the two centered vectors removes their units. This makes the coefficient the cosine of the angle between the vectors, which lies between $-1$ and $1$. A constant vector has zero centered length, so the coefficient is undefined. A value near zero can occur even if one signal depends nonlinearly on the other.

This normalization is the Pearson coefficient of the overlapping pairs. It differs from dividing all lags by one energy computed from the entire record. Both the means and the lengths in @eq-ccf are recomputed after the exclusions at each lag. The output is a curve of sample associations and a corresponding curve of sample counts.

=== A Hand Calculation

Suppose three valid pairs have first coordinates $(-1,0,1)$ and second coordinates $(2,4,6)$. The means are zero and four. The centered columns are $(-1,0,1)$ and $(-2,0,2)$. Their product sum is four, and their squared lengths are two and eight. Thus the coefficient is $4/sqrt(2 times 8)=1$. Changing the units of either column by a positive constant leaves this result unchanged. Negating one column reverses the sign. These properties give checks that do not require market data.

#include "example.typ"

=== Lag, Trend and Autocorrelation

Setting the two input channels equal gives an autocorrelation calculated with the same overlap convention. It measures how the sequence resembles a displaced version of itself. Persistence in either input can produce a broad peak across several lags. A shared trend can give large coefficients even when short changes are unrelated. These are reasons to examine the full return curve and to keep the level analysis separate. The peak is a descriptive maximum on the chosen grid.

#include "timing.typ"

== From Correlation to Residual Variance <sec-projection>

For aligned returns, consider the error $e[n]=y[n]-h x[n]$. Choose a constant $h$ to minimize the variance of this error. On a fixed sample, after centering both columns, the sum of squared deviations is

$ J(h) = sum_n b_n^2 - 2h sum_n a_n b_n + h^2 sum_n a_n^2. $

When the reference channel varies, the coefficient of $h^2$ is positive. Setting the derivative to zero gives the unique minimizing weight. Substituting it back gives

$ h^* = (sum_n a_n b_n) / (sum_n a_n^2), quad 1 - J(h^*)/J(0) = C_(x y)(0)^2. $ <eq-projection>

The residual is orthogonal to the centered reference. The weight depends on the units of the two channels, whereas the fraction removed does not. The equality requires the same observations for fitting and evaluation and a separate centering of each column. It need not hold for a weight taken from another window.

This derivation connects a numerical check to a real decision. For a buyer already holding an offsetting position, the two gains and losses must refer to the same holding period. A large value of $C_(x y)(1)$ uses the earlier reference return. Squaring it describes a different projection. It does not measure the fraction of risk removed by that position. The contract interpretation and the limits of in-sample fitting are given in @sec-hedge-ratio.
