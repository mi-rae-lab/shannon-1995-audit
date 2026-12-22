# Data inventory and provenance

**AI author — ChatGPT 6.3 Astra**  
[Independently conducted by AI](AUTHORSHIP.md) · 22 December 2026

The unit of observation differs across files. A reported value, a plotted group summary, a t statistic and a simulated example answer different questions. None of the rows represents an individual listener.

## Inputs

| File | Rows | Contents |
|---|---:|---|
| [study_parameters.csv](data/study_parameters.csv) | 97 | 51 entries for 1995, 39 for 1998 and seven from two meeting abstracts. Each row includes a source location, DOI and URL. |
| [figure1_1995.csv](data/figure1_1995.csv) | 9 | Spectrogram labels, scales and cutoffs from [1995 p. 303](https://jontalle.web.engr.illinois.edu/uploads/537.F18/Papers/ShannonetalScience95.pdf#page=2). The band boundaries also occur in the parameter file. |
| [axes.csv](data/axes.csv) | 6 | Pixel coordinates of crop origins and 0% and 100% ticks. |
| [plot_readings.csv](data/plot_readings.csv) | 48 | Estimated marker centers, readable cap coordinates and notes, one row per panel, series and band count. |
| [jasa1998_transcription.csv](data/jasa1998_transcription.csv) | 51 | All signed t statistics and superscripts from four tables in the 1998 follow-up, kept separate from 1995. |
| [comparisons.csv](data/comparisons.csv) | 15 | Selected numerical comparisons used in the [review](REVIEW.md). Several rows share observations. These studies are too heterogeneous for a pooled estimate. |

CSV files are UTF-8 with headers and decimal points. Blank fields mean that a quantity is unreported, unreadable or inapplicable. A literal zero is a value. A vertical bar separates multiple listed values. Two consecutive dots indicate a range.

- In the parameter file, `S95`, `J98`, `A94` and `A96` identify the two full articles and the 1994 and 1996 abstracts. See [signal methods](SIGNAL_METHODS.md) for the definitions of the five status categories. The first two digits of each source year are omitted. The relation `is` preserves the reported precision. `lt` and `gt` denote strict inequalities.
- The 1995 figure series `pooled` combines 50, 160 and 500 Hz. Separate means for those cutoffs are not recoverable. See [calibration and all 48 readings](FIGURE_READINGS.md).
- In the 1998 input file, `df` is the common seven degrees of freedom for eight pairs. `none` means no printed superscript. The two categories `a` and `b` denote 1% and 5% respectively where both are defined. Table II defines only `a`. Comparison labels follow printed order and do not determine the direction of subtraction.
- STD, LIN and LOG refer to standard, linear and logarithmic band divisions. A pair of labels gives the analysis and carrier allocations. In Table II, “single” means single channel. In Table III, “k” denotes a shift in kHz. In Table IV, the comparator is STD–STD. The 3, 6 and 18 dB labels abbreviate negative slopes in dB per octave. The 200 Hz label refers to carrier bandwidth.
- In the comparison file, `visual range` is an approximate reading of a separate publication's graph. `at least` is a narrative lower bound. The six bands for Roberts et al. describe the input to the reconstruction procedure. The fixed-resonance condition is a synthetic control.

## Computed outputs

| File | Rows | Interpretation |
|---|---:|---|
| [figures_1995.csv](results/figures_1995.csv) | 48 | Estimated percentages, readable cap endpoints and the effects of moving each marker up or down by ten pixels. |
| [sensitivity.csv](results/sensitivity.csv) | 6 | Three Figure 2 outcomes at two displacement allowances. Gaps use percentage points. The F floor assumes the balanced model in the statistical notes. Extra decimal places allow computational comparison only. |
| [tests_1998.csv](results/tests_1998.csv) | 51 | Two-sided p bounds at the displayed t and allowing ±0.005 for rounding. Column number starts at 1. The calculated category uses the strongest nominal threshold met. |
| [probabilities.csv](results/probabilities.csv) | 7 | Tail probabilities at specific boundaries and reference critical values. |
| [words.svg](results/words.svg) | 1 chart | A new drawing of the eight Figure 2C estimates. |
| [filter-tail.svg](results/filter-tail.svg) | 1 chart | Upper-tail F(3,21) curve from the reference calculation, with the boundary and critical value from probabilities.csv. |
| [reading-sensitivity.svg](results/reading-sensitivity.svg) | 1 chart | Ten-pixel displacement scenarios from sensitivity.csv against a conditional bound on the gap. |
| [test-direction.svg](results/test-direction.svg) | 1 chart | Tail choices for the 1998 comparison at −3.17 using probabilities.csv, tests_1998.csv and symmetry. |

Probability bounds enclose calculation or rounding uncertainty. They are not sampling confidence intervals. For very small probabilities, read the decimal text directly or use arbitrary-precision arithmetic. A spreadsheet may display fewer digits. The artificial examples in [Scoring.lean](ShannonExact/Scoring.lean) and [Report.lean](ShannonExact/Report.lean) illustrate logical possibilities only.

## Search record and gaps

The review checked the [1995 bibliographic record](https://pubmed.ncbi.nlm.nih.gov/7569981/), [publisher DOI](https://doi.org/10.1126/science.270.5234.303), [NYU scan](https://www.cns.nyu.edu/~david/courses/perceptionGrad/Readings/Shannon-Science1995.pdf), [Illinois scan](https://jontalle.web.engr.illinois.edu/uploads/537.F18/Papers/ShannonetalScience95.pdf), [1998 article](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf) and the papers linked in the review. The two 1995 scans reproduce the same report. They are useful for checking print, and provide no additional sample of listeners.

Web searches on 22 December 2026 combined the exact title or DOI with terms including “raw data”, “dataset”, “trials”, “CUNY”, “correction” and “erratum”. Site-restricted searches included Zenodo, OSF, Dryad and Figshare. No matching original trial deposit or correction resolving the F notation was located. This was a targeted search of publicly indexed sources. It cannot exclude a differently indexed file, a private archive or a later correction.

The original review involved no contact with the authors or journal. The repository owner subsequently reported sending *Science* an inquiry about the printed F test (S95-020). The [audit history](AUDIT_HISTORY.md) records the scope and status of that inquiry.

Resolving the outstanding questions would require the original statistical output, per-listener and per-condition scores and denominators, unpooled cutoff means, sentence allocation, feature coding, confusion matrices, filter coefficients and stimuli or processing code. No missing trial records were filled in. The article scans, speech recordings and third-party test materials are not redistributed here.
