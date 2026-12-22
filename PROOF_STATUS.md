# Proof status · v1.1.0

**29 public Lean theorems** · 14 verified · 15 conditionally verified  
[Machine-readable register](proof_status.json) · [Lean dependency scan](verification/dependencies.jsonl) · [Axioms](verification/axioms.txt) · [Study impact](IMPACT_ASSESSMENT.md)

**Verified** means the stated mathematical result has no additional explicit propositional premises. It can still concern a fixed transcription, a synthetic example or an abstract mathematical structure. **Conditionally Verified** means the theorem declares such premises. Both categories require kernel checking. Neither certifies the original observations.

## What the evidence supports

| Source ID | Status | Scope |
|---|---|---|
| S95-020 | Conditionally Verified | Printed F inequality conflicts with conventional upper-tail significance. |
| S95-020 | Computationally Checked | Upper-tail probability at the boundary, not an observed p-value. |
| S95-020 | Requires Original Data | Observed F and p require the original output or a documented reanalysis. |
| S95-051 | Unresolved | An individual cutoff score cannot be recovered from the pooled marker. |
| S95-006 | Unresolved | The operation used on the actual stimuli remains unknown. |
| J98-028 | Unresolved | The baseline is described as reused. The underlying observations cannot be matched here. |
| J98-027 | Conditionally Verified | The −3.17 mark depends on the tail convention. |
| J98-025 | Conditionally Verified | The 83.71 constraint depends on scoring and rounding. |

**Computationally Checked** refers to a numerical calculation. **Unresolved** indicates that the published information leaves alternatives open. **Requires Original Data** includes cases where the original statistical output would suffice. See the [source rows](data/study_parameters.csv), [1998 comparisons](data/jasa1998_transcription.csv) and [probability intervals](results/probabilities.csv).

## How to read the dependencies

For S95-020, `Tails.f_nonrejection` derives the boundary premise `h01` of `Report.upper_tail_bound` from a closed-form identity and elementary bounds. This route needs no computed p-value as input. The weaker `Tails.f_boundary` bound alone would not supply `h01`. Python checks the boundary separately. [Statistical notes](STATISTICAL_NOTES.md) describe the remaining assumptions.

[Inspect.lean](Inspect.lean) records explicit proposition binders and direct references among public theorems. An asterisk means that a binder does not occur in the applied proof term after beta reduction. Occurrence alone does not establish logical necessity. Private helpers, definitions, implicit type classes and imported results are outside this dependency list. The signed scoring theorem passes a positivity assumption to a lemma whose proof does not need that argument.

The JSON includes exact source headers and SHA-256 fingerprints. The source IDs provide study context. The links and interpretations were assigned by the AI reviewer. A source ID does not mean Lean read a study row. The approach adapts statement tracking and conditional verdicts from [She and Wang’s KAPPA preprint](https://arxiv.org/abs/2610.35596). This project uses its own code. See [how to regenerate and check the register](REPRODUCIBILITY.md#proof-register).

## Anova

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [center_le](ShannonExact/Anova.lean#L30) | Conditionally Verified · `hn` | Centering at the mean minimizes the sum of squared deviations. Positive sample size. | — |
| [residual_eq](ShannonExact/Anova.lean#L70) | Verified | Row centering followed by column centering equals double centering. Any 8 × 4 array. | — |
| [ssError_le](ShannonExact/Anova.lean#L83) | Conditionally Verified · `h` | The error sum of squares is at most 8. All 32 proportions lie in [0, 1]. | Anova.center_le |
| [four_lower](ShannonExact/Anova.lean#L106) | Verified | A four-term sum of squares bounds the pooled contrast. Algebraic inequality for five scalars. | — |
| [ssFilter_ge](ShannonExact/Anova.lean#L112) | Verified | Filter sum of squares is at least 6δ². δ contrasts three equally weighted columns against column zero. | Anova.four_lower |
| [f_lower](ShannonExact/Anova.lean#L118) | Conditionally Verified · `h, he` | F is at least 21δ²/4. Bounded cells, positive residual variation and the defined 3,21 ratio. | Anova.ssError_le, Anova.ssFilter_ge |
| [necessary](ShannonExact/Anova.lean#L126) | Conditionally Verified · `h, he, hf` | δ² < 1/525 and the absolute gap is below 4.37 percentage points. Bounded cells, positive residual variation and model F < 0.01. | Anova.f_lower |

## Report

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [printed_F_cannot_reject](ShannonExact/Report.lean#L24) | Conditionally Verified · `hf, hc` | F is below the critical cutoff. F < 0.01 and c ≥ 4.8735. The critical value comes from an external table or interval calculation. | — |
| [upper_tail_bound](ShannonExact/Report.lean#L32) | Conditionally Verified · `hmono, h01, hF` | The tail is at least 0.99858396 and exceeds 0.01. Nonnegative F < 0.01, decreasing or flat tail, and a supplied lower bound at 0.01. Tails.f_nonrejection derives that bound. | — |
| [other_six](ShannonExact/Report.lean#L42) | Conditionally Verified · `ha, hb, ht` | Bounds the mean of the other six given the overall mean. Equal listener weights and two scores at most 100. The 85 and 90 thresholds are hypothetical. | — |
| [pooling_example](ShannonExact/Report.lean#L50) | Verified | Two triples average 86 with last entries 88 and 90. Synthetic example of non-uniqueness. No study score is recovered. | — |
| [sentence_capacity](ShannonExact/Report.lean#L56) | Verified | 16 × 24 ≤ 48 × 12. Hypothetical per-condition demand versus inventory. Actual list allocation is unknown. | — |
| [rectification](ShannonExact/Report.lean#L59) | Verified | Twice the positive part minus absolute value equals the input. Pointwise before filtering. No claim about study waveforms. | — |
| [paired_reduction](ShannonExact/Report.lean#L70) | Conditionally Verified · `hC, hp, ht` | D > 0 and squared t times D equals 7S². Eight pairs, positive centered sum of squares and the stated paired-statistic equations. | — |

## Scoring

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [rounded_unique](ShannonExact/Scoring.lean#L42) | Conditionally Verified · `hs, _hd*, hp, hr` | The only possible (S,D) is (620,384). S ≤ 800, dispersion congruence and half-up rounding to 83.71. Positivity is declared separately. | — |
| [rounding_witness](ShannonExact/Scoring.lean#L69) | Verified | A synthetic vector realizes (620,384) with rounding. Eight differences capped at 100. No unique observed vector follows. | — |
| [truncation_witness](ShannonExact/Scoring.lean#L75) | Verified | Truncation permits a mean difference of 89.5. Synthetic vector with truncation to two decimals. | — |
| [denominator_witness](ShannonExact/Scoring.lean#L83) | Verified | A different denominator permits a gap between 91.23 and 91.24 points. Synthetic 204-word scoring example. | — |
| [signed_rounded_unique](ShannonExact/Scoring.lean#L110) | Conditionally Verified · `hn, hc, hd, hdisp, hr` | Signed differences force absolute sum 620 and D = 384. Eight integers in [−100,100], positive D, dispersion equation and nearest rounding. The absolute difference of means is 77.5. | Scoring.rounded_unique |

## Tails

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [f_boundary](ShannonExact/Tails.lean#L26) | Conditionally Verified · `hy, hsq, hpi, ha, hid` | At 0.01 the tail lies strictly between 0.9985839 and 0.9985840. Square-root equation, π and arctangent bounds and a supplied F survival identity. | — |
| [f_nonrejection](ShannonExact/Tails.lean#L52) | Conditionally Verified · `hF, hmono, hy, hsq, hpi, ha, hid` | A literal nonnegative F < 0.01 forces tail ≥ 0.99858396, excluding 1% significance. The F survival identity, monotonicity, y ≥ 0, 700y² = 1, π ≥ 3.14159265 and an upper bound on arctan. No numerical tail premise. | Report.upper_tail_bound |
| [t_boundary](ShannonExact/Tails.lean#L75) | Conditionally Verified · `hy, hsq, hu, hpi, ha, hid` | At magnitude 3.17 the two-sided tail lies between 0.015 and 0.016 and half is below 0.01. Exact printed magnitude, auxiliary equations, elementary bounds and the t(7) identity. Tail choice unknown. | — |

## Thresholds

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [table_sizes](ShannonExact/Thresholds.lean#L65) | Verified | The four lists contain 9, 12, 15 and 15 entries, 51 total. Lengths of encoded lists. | — |
| [all_classified](ShannonExact/Thresholds.lean#L69) | Verified | No encoded entry has an ambiguous interval grade. Fixed two-sided cutoff intervals. | — |
| [fifty_matches](ShannonExact/Thresholds.lean#L72) | Verified | 50 of 51 encoded marks match the calculated grade. Fixed unadjusted two-sided rule. | — |
| [unique_mismatch](ShannonExact/Thresholds.lean#L76) | Verified | The only mismatch is −3.17 in Table II, vowels, column 4. The calculated 5%-only category is internal to the grading rule. | — |
| [negative_tail](ShannonExact/Thresholds.lean#L82) | Verified | −3.17 clears the one-sided 1% cutoff but misses the two-sided 1% cutoff. Fixed rounding endpoints. Direction would need advance specification. | — |
| [grade_sound](ShannonExact/Thresholds.lean#L90) | Conditionally Verified · `hd, hx, h05, h01, hc` | The grade agrees with comparisons throughout the rational input ranges. Positive scale, magnitude and critical values inside the stated intervals and unambiguous grade. | — |
| [negative_tail_sound](ShannonExact/Thresholds.lean#L114) | Conditionally Verified · `hd, hx, hc` | The signed value lies below the negative critical point throughout the intervals. Positive scale, signed value and lower-tail cutoff in their stated ranges. | — |
