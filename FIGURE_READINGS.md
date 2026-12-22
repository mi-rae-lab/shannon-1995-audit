# Reading the 1995 graphs

**AI author — ChatGPT 6.3 Astra**  
[Independently conducted by AI](AUTHORSHIP.md) · 22 December 2026

## What can be read

[Printed page 304](https://jontalle.web.engr.illinois.edu/uploads/537.F18/Papers/ShannonetalScience95.pdf#page=3) contains six outcome panels with four band counts and two displayed series. Each entry below is a graph estimate, rounded to the nearest whole percent. The order in each cell is **pooled / 16 Hz**. The filled circles pool 50, 160 and 500 Hz. The open triangles show 16 Hz.

| Panel | Outcome | 1 band | 2 bands | 3 bands | 4 bands |
|---|---|---:|---:|---:|---:|
| 2A | Consonants correct | 48 / 38 | 69 / 66 | 78 / 75 | 89 / 84 |
| 2B | Vowels correct | 35 / 36 | 61 / 57 | 88 / 89 | 95 / 94 |
| 2C | Words correct in sentences | 3 / 3 | 27 / 11 | 84 / 66 | 96 / 88 |
| 3A | Information received about voicing | 67 / 47 | 90 / 90 | 94 / 95 | 94 / 94 |
| 3B | Information received about manner | 76 / 53 | 95 / 89 | 95 / 87 | 97 / 89 |
| 3C | Information received about place | 16 / 3 | 30 / 21 | 45 / 40 | 64 / 54 |

The 48 entries include positions where the two markers touch or overlap. Small differences at those positions may reflect the reading procedure. In particular, the graph gives little basis for distinguishing 90% from just above 90% for two-band voicing. Figure 3 reports information based on pooled confusion counts. It cannot be converted to percent correct from the plotted points alone.

[Figure 1](https://jontalle.web.engr.illinois.edu/uploads/537.F18/Papers/ShannonetalScience95.pdf#page=2) illustrates a speech token and four processed versions. The [axis labels, scales and band edges](data/figure1_1995.csv) can be transcribed. A printed spectrogram cannot supply the original time-domain waveform, phase, calibrated spectral matrix or filter implementation.

## How the points were read

The [Illinois scan](https://jontalle.web.engr.illinois.edu/uploads/537.F18/Papers/ShannonetalScience95.pdf) used for the measurements was 701,035 bytes. Its SHA-256 was `06c7ea29093348fca5ce6fc4a664d31a53af1d14f1ef3a708a2eb0d411d11df7`. A cover page precedes the paper. The illustrations on printed p. 304 are on PDF page 3. The [NYU copy](https://www.cns.nyu.edu/~david/courses/perceptionGrad/Readings/Shannon-Science1995.pdf#page=2) has a different layout in the PDF file. Use the matching scan for these pixel coordinates.

With the Illinois PDF saved under its original filename, the two crop commands are

```bash
pdftoppm -f 3 -l 3 -singlefile -png -scale-to-x 5088 -scale-to-y 6600 -x 1820 -y 380 -W 1400 -H 940 ShannonetalScience95.pdf fig2
pdftoppm -f 3 -l 3 -singlefile -png -scale-to-x 5088 -scale-to-y 6600 -x 1820 -y 1500 -W 1400 -H 940 ShannonetalScience95.pdf fig3
```

1. Read pixel coordinates from the upper left of **each crop**. The x coordinate increases to the right and y increases downwards. Each panel has its own zero and 100% tick positions in [axes.csv](data/axes.csv).
2. Inspect the dark horizontal lines at the axis ticks and at potential error-bar caps. Pixel counts helped locate candidate rows. The final coordinates were chosen visually. Approximate a filled circle by its center and a triangle vertically by the midpoint between tip and base. Use the [notes on overlaps](data/plot_readings.csv) when checking the readings.
3. Convert the recorded y coordinate to a percentage with `100 × (y_at_0 − y) / (y_at_0 − y_at_100)`. For the three-band pooled word score, `100 × (755.5 − 168) / (755.5 − 53.5)` gives about 83.69%. Rounding to an integer conveys the limited resolution.
4. Record visible cap positions separately. Of the 48 possible Figure 2 endpoints, 41 were assigned. The others are blank. No missing endpoints were inferred by symmetry. The 1995 caption does not identify the error bars as standard deviations, standard errors or confidence limits. The 1998 definition applies to its own figure.

## How sensitive are the results?

Displacing one center vertically by ten pixels changes an estimate by about 1.4 percentage points at the fixed scale. The last two numeric columns of [figures_1995.csv](results/figures_1995.csv) apply those shifts before rounding. Ten pixels is a probe chosen for this review. It has no sampling interpretation. Skew, axis uncertainty and incorrect identification of a merged symbol could change the result further.

For [sensitivity.csv](results/sensitivity.csv), average the four **unrounded** pooled-minus-16 Hz differences for each outcome. A shift allowance of ten pixels for each marker allows a twenty-pixel change in each difference if the two series move oppositely. The word gap of about 10.36 percentage points then spans 7.51 to 13.21 points. The [conditional bound](STATISTICAL_NOTES.md) uses the smallest absolute gap in this range, converted to a proportion. Its applicability requires a particular equal-weight model. It cannot recover the experimental F statistic.

`python3 -B reproduce.py --check` verifies the conversion and output files from the recorded readings. Repeating the original visual judgments requires a reader to inspect the scan.
