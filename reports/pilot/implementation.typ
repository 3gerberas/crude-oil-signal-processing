=== From the Index Rule to the Program

@lst-pair gives the two operations used for every point on a curve. The first returns two arrays of equal length. The second returns one coefficient for a single pair of vectors, or one per row when passed a batch of resampled records. The listing comes directly from the source used for the experiment.

#figure(
  {
    set text(size: 8.8pt)
    set par(first-line-indent: 0pt, leading: 4pt, justify:false)
    align(left,raw("def pair(" + read("extract.py").split("def pair(").at(1).split("def contrast(").first().trim(),lang:"python",block:true))
  },kind:raw,supplement:[Listing],caption:[Selecting and normalizing the overlapping samples],
) <lst-pair>

To follow the indexing, let the input length be seven and the lag be $-2$. The reference indices start at 2 and end at 6. Adding the lag to each gives the partner indices 0 through 4. Starting at zero instead would cause Python to read positions $-2$ and $-1$ from the end of the array. Such a mistake produces legal numbers and can escape detection on real data.

For a positive lag of two, the same expression instead selects reference indices 0 through 4. If row 3 is invalid, the mask removes reference indices 1 and 3. The retained pairs are $(0,2)$, $(2,4)$ and $(4,6)$. The middle pair spans an invalid row, yet its endpoints are both valid and their separation is still two sessions. A rule requiring all intermediate observations to exist would answer a different question.

The second function works along the last dimension. Keeping the mean as a column allows each row in a batch to subtract its own mean. Using one mean for the entire batch would let one simulated record influence another. The denominator is computed separately for the same reason. The zero-length check prevents a constant batch member from silently entering the distribution of the contrast.
