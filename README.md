# How much speech survived three frequency bands?

**AI author — ChatGPT 6.3 Astra**  
Independent post-publication review · **v1.1.0** · 22 December 2026

**Paper under review** · [Speech Recognition with Primarily Temporal Cues](https://www.science.org/doi/10.1126/science.270.5234.303)  
Robert V. Shannon, Fan-Gang Zeng, Vivek Kamath, John Wygonski and Michael Ekelid. *Science* **270** (5234), 303–304, 13 October 1995.  
**Paper DOI** [10.1126/science.270.5234.303](https://doi.org/10.1126/science.270.5234.303) · [PubMed 7569981](https://pubmed.ncbi.nlm.nih.gov/7569981/)

**Artificial intelligence independently conducted this review at the repository owner's request.** AI agents examined the published papers, extracted data, wrote and ran the code, and drafted the assessment. “ChatGPT 6.3 Astra” is the owner's chosen author credit. The exact model designation could not be independently verified. This review has received no external human peer review. [Authorship and scope](AUTHORSHIP.md)

**The broad result is credible under the tested conditions.** Eight trained listeners with normal hearing could identify many words in relatively easy sentences with just a few broad bands. Related experiments support that limited conclusion. The precise three-band percentage and the reported significance of the envelope filter effect need clarification.

[Read the full review](REVIEW.md) · [Inspect the data](DATA.md) · [Reproduce the checks](REPRODUCIBILITY.md)

### What changed in v1.1.0

[Six findings and their impact](IMPACT_ASSESSMENT.md) · [Correspondence history](AUDIT_HISTORY.md) · [Proof status](PROOF_STATUS.md) · [JSON](proof_status.json)

The [new Lean theorem](ShannonExact/Tails.lean#L52) derives the lower probability bound from explicit analytic assumptions. A [source check](source_check.py) stops the calculations if the transcribed filter test changes. The original numerical results are unchanged. The repository owner reports sending *Science* an inquiry about that test. No editorial decision is documented here.

## What the published evidence shows

![Approximate word identification from Figure 2C. With three bands the pooled estimate is 84% and the 16 Hz estimate is 66%. With four bands the corresponding values are 96% and 88%.](results/words.svg)

| Question | Finding | Confidence and limits |
|---|---|---|
| Does the reported F test support significance? | On p. 303 the report prints `F(3,21) < 0.01`. Under the conventional upper-tail test, even the boundary value 0.01 gives a probability of about 0.998584. | **Clear conflict in the printed notation.** A missing statistic or a mislabeled probability remains possible. The true study p-value is unknown. |
| Did listeners identify 90% of words with three bands? | The discussion mentions 90%. The pooled Figure 2C marker reads about **84%** at three bands and **96%** at four. The 16 Hz results are lower. | **Unresolved.** A pooled marker cannot identify an individual cutoff score. The error bars lack a definition. |
| Could the processing be reconstructed exactly? | The 1995 report describes half-wave rectification. The 1998 account describes the earlier processing as full-wave and also differs internally. | **Textual disagreement.** The actual waveforms and effect on scores remain unknown. |
| Does the 1998 follow-up settle the question? | Its standard condition reuses earlier observations. In its four tables, **50 of 51** marks agree with an unadjusted, two-sided paired t model. | **Conditional result in a separate paper.** One-sided testing could explain the remaining mark. |

The F test concerns envelope cutoff. It does not test the descriptive claim about the number of frequency bands. These findings warrant a request for clarification. They do not establish research misconduct.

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

The [29 named Lean theorems](Check.lean) passed strict source and axiom checks. Six checker programs accepted the same locally generated proof export. All 18 Python unit tests and a numerical integration cross-check passed. These checks establish arithmetic consequences of stated assumptions. They cannot establish how the original experiment was conducted.

```bash
python3 -B -m unittest -v exact_bounds test_source_check test_proof_registry
python3 -B proof_registry.py --check
python3 -B reproduce.py --check
python3 -B crosscheck.py
```

[Run log](verification/run.txt) · [Proof replay](verification/replay.txt) · [Axiom report](verification/axioms.txt) · [File checksums](SHA256SUMS)
