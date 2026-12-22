# How much speech survived three frequency bands?

**AI author — ChatGPT 6.3 Astra**  
Independent post-publication review · **v1.2.0** · 22 December 2026

**Paper under review** · [Speech Recognition with Primarily Temporal Cues](https://www.science.org/doi/10.1126/science.270.5234.303)  
Robert V. Shannon, Fan-Gang Zeng, Vivek Kamath, John Wygonski and Michael Ekelid. *Science* **270** (5234), 303–304, 13 October 1995.  
**Paper DOI** [10.1126/science.270.5234.303](https://doi.org/10.1126/science.270.5234.303) · [PubMed 7569981](https://pubmed.ncbi.nlm.nih.gov/7569981/)

**Artificial intelligence independently conducted this review at the repository owner's request.** AI agents examined the published papers, extracted data, wrote and ran the code, and drafted the assessment. “ChatGPT 6.3 Astra” is the owner's chosen author credit. The exact model designation could not be independently verified. This review has received no external human peer review. [Authorship and scope](AUTHORSHIP.md)

**The broad result is credible under the tested conditions.** Eight trained listeners with normal hearing could identify many words in relatively easy sentences with just a few broad bands. Related experiments support that limited conclusion. The precise three-band percentage and the reported significance of the envelope filter effect need clarification.

[Read the full review](REVIEW.md) · [Inspect the data](DATA.md) · [Reproduce the checks](REPRODUCIBILITY.md)

## What changed in v1.2.0

Starting with the specified central F(3,21) and Student t(7) densities, Lean now proves the normalization, tail formulas, monotonicity and critical values used in this review. The [main theorem](ShannonAnalytic.lean) shows that **every nonnegative F below 0.01 has upper-tail probability greater than 0.99858396016493309182** under that reference law. The experiment’s observed F and p-value remain unknown.

[Seven certified intervals](ANALYTIC_PROOFS.md) reproduce the existing numerical bounds. The [rounding proof](ShannonAnalytic/Grades.lean) checks the classifications of all 51 comparisons from the separate 1998 paper throughout their rounding ranges. The source data, numerical results and assessment of the study are unchanged.

[Six findings and their impact](IMPACT_ASSESSMENT.md) · [Correspondence history](AUDIT_HISTORY.md) · [Proof status](PROOF_STATUS.md) · [JSON](proof_status.json)

## What the published evidence shows

![Approximate word identification from Figure 2C. With three bands the pooled estimate is 84% and the 16 Hz estimate is 66%. With four bands the corresponding values are 96% and 88%.](results/words.svg)

| Question | Finding | Confidence and limits |
|---|---|---|
| Does the reported F test support significance? | On p. 303 the report prints `F(3,21) < 0.01`. Under the conventional upper-tail test, even the boundary value 0.01 gives a probability of about 0.998584. | **Clear conflict in the printed notation.** A missing statistic or a mislabeled probability remains possible. The true study p-value is unknown. |
| Did listeners identify 90% of words with three bands? | The discussion mentions 90%. The pooled Figure 2C marker reads about **84%** at three bands and **96%** at four. The 16 Hz results are lower. | **Unresolved.** A pooled marker cannot identify an individual cutoff score. The error bars lack a definition. |
| Could the processing be reconstructed exactly? | The 1995 report describes half-wave rectification. The 1998 account describes the earlier processing as full-wave and also differs internally. | **Textual disagreement.** The actual waveforms and effect on scores remain unknown. |
| Does the 1998 follow-up settle the question? | Its standard condition reuses earlier observations. In its four tables, **50 of 51** marks agree with an unadjusted, two-sided paired t model. | **Conditional result in a separate paper.** One-sided testing could explain the remaining mark. |

The F test concerns envelope cutoff. It does not test the descriptive claim about the number of frequency bands. These findings warrant a request for clarification. They do not establish research misconduct.

### Reading the filter test

![The F(3,21) upper tail falls from about 0.998584 at the printed boundary of 0.01 to 0.01 at the critical F of about 4.874. The observed statistic is unknown.](results/filter-tail.svg)

The open circle shows the boundary of the printed inequality. The shaded region begins at the 1% critical value. See the [proof and numerical bounds](ANALYTIC_PROOFS.md#main-result), the [effect of graph-reading error](STATISTICAL_NOTES.md#conditional-check-using-the-design) and the [separate 1998 test-direction comparison](ANALYTIC_PROOFS.md#test-direction-in-the-1998-follow-up).

## Evidence available here

- [97 source-linked entries](data/study_parameters.csv) document design settings, printed claims, ambiguities and derived quantities from four publications.
- [48 graph estimates](results/figures_1995.csv) cover every combination of panel, band count and series in Figures 2 and 3. [Pixel readings](data/plot_readings.csv) and [calibration](FIGURE_READINGS.md) let readers challenge the estimates.
- [All 51 signed statistics and marks](data/jasa1998_transcription.csv) from Tables I–IV of the **1998** paper are paired with [calculated probability intervals](results/tests_1998.csv).
- [Statistical reasoning](STATISTICAL_NOTES.md), [signal processing](SIGNAL_METHODS.md) and [comparison studies](data/comparisons.csv) explain what each result can support.

**Original data availability.** No public deposit of the original listener-by-trial responses, unpooled scores, confusion matrices, scoring sheets, original stimuli or analysis code was located in the sources searched. The repository contains extracted and computed values. There are no inferred participant records. Whether the original records still exist is unknown.

## Citing the evidence

Cite the [1995 paper](https://doi.org/10.1126/science.270.5234.303) for the original experiment. The 51 paired comparisons come from the separate 1998 follow-up, [DOI 10.1121/1.423774](https://doi.org/10.1121/1.423774).

For digitized estimates, statistical checks or formal proofs, cite [this independent AI review](REVIEW.md) and identify the Git commit used. The [BibTeX file](references.bib) and [CITATION.cff](CITATION.cff) contain separate entries for the review and both source articles. Neither article DOI identifies this repository.

## Verification

The recorded run used **Lean 4.37.1**, **Mathlib v4.37.1**, **Lake 5.0.0-src+6be762c** and **CPython 3.14.4** on Linux x86-64. See [exact revisions, setup and limitations](REPRODUCIBILITY.md).

All **117 public Lean theorems** passed strict source and axiom checks across the [original library](Check.lean) and [analytic extension](CheckAnalytic.lean). Six checker programs accepted both proof exports. Two clean builds of the audit modules produced byte-identical exports. All 21 Python tests and the numerical integration cross-check passed. Lean rejected all seven deliberate endpoint edits.

Run the following commands for the complete verification with the [specified toolchain](REPRODUCIBILITY.md#full-lean-verification).

```bash
sha256sum -c SHA256SUMS
bash verify.sh
python3 -B plot_checks.py --check
```

[Run log](verification/run.txt) · [Original proof replay](verification/replay.txt) · [Analytic proof replay](verification/analytic-replay.txt) · [Axiom report](verification/axioms.txt) · [File checksums](SHA256SUMS)
