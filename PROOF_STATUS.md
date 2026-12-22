# Proof status · v1.2.0

**117 public Lean theorems** · 60 verified · 57 conditionally verified  
[Machine-readable register](proof_status.json) · [Lean dependency scan](verification/dependencies.jsonl) · [Axioms](verification/axioms.txt) · [Study impact](IMPACT_ASSESSMENT.md)

**Verified** means the stated mathematical result has no additional explicit propositional premises. It can still concern a fixed transcription, a synthetic example or an abstract mathematical structure. **Conditionally Verified** means the theorem declares such premises. Both categories require kernel checking. Neither certifies the original observations.

## What the evidence supports

| Source ID | Status | Scope |
|---|---|---|
| S95-020 | Conditionally Verified | Printed F inequality conflicts with conventional upper-tail significance. |
| S95-020 | Verified | Lean proves a strict interval of width 10⁻²⁰ for the F(3,21) upper tail at 0.01. Python checks the same endpoints. The observed p-value remains unknown. |
| S95-020 | Requires Original Data | Observed F and p require the original output or a documented reanalysis. |
| S95-051 | Unresolved | An individual cutoff score cannot be recovered from the pooled marker. |
| S95-006 | Unresolved | The operation used on the actual stimuli remains unknown. |
| J98-028 | Unresolved | The baseline is described as reused. The underlying observations cannot be matched here. |
| J98-027 | Conditionally Verified | For all 51 entries within ±0.005 the only disagreement under the unadjusted two-sided t(7) rule is −3.17 marked a. The lower-tail rule supports that mark. The historical test direction is unknown. |
| J98-025 | Conditionally Verified | The 83.71 constraint depends on scoring and rounding. |

**Unresolved** indicates that the published information leaves alternatives open. **Requires Original Data** includes cases where the original statistical output would suffice. See the [source rows](data/study_parameters.csv), [1998 comparisons](data/jasa1998_transcription.csv) and [probability intervals](results/probabilities.csv).

## How to read the dependencies

For S95-020, `Tails.f_nonrejection` supplies the missing boundary estimate for `Report.upper_tail_bound` using a tail identity and elementary bounds. The analytic extension now proves the identity, the bounds and monotonicity for the normalized F(3,21) density. [`literalF`](ShannonAnalytic.lean) needs only 0 ≤ x and x < 0.01. Neither a tail probability nor a critical value is supplied to that theorem. The reference laws start from density definitions. Their applicability to the original observations is a separate question.

For the 1998 follow-up, [`mismatchAfterRounding`](ShannonAnalytic/Grades.lean) links the encoded grades to the two-sided t(7) probabilities. [Seven exact endpoint checks](Endpoints.lean) connect the archived decimals to the two laws. See the [statistical notes](STATISTICAL_NOTES.md) for the distinction between these reference calculations and the study claims.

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
| [printed_F_cannot_reject](ShannonExact/Report.lean#L24) | Conditionally Verified · `hf, hc` | F is below the critical cutoff. F < 0.01 and c ≥ 4.8735. The analytic extension proves the cutoff bracket for the reference law. | — |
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

## Analytic · Bounds

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [atanBounds](ShannonAnalytic/Bounds.lean#L18) | Conditionally Verified · `hx` | Bounds arctangent by degree-three and degree-five polynomials on nonnegative inputs. Auxiliary mathematical result. | — |
| [atanF](ShannonAnalytic/Bounds.lean#L49) | Conditionally Verified · `hy, hsq` | Specializes the arctangent bounds to the nonnegative root of 700y² = 1. F(3,21) reference calculation. | atanBounds |
| [atanT](ShannonAnalytic/Bounds.lean#L63) | Conditionally Verified · `hu` | Bounds arctangent between the cubic and linear polynomials on nonnegative inputs. 1998 t(7) reference calculation. | atanBounds |
| [atanShiftBelow](ShannonAnalytic/Bounds.lean#L68) | Conditionally Verified · `hy` | Rewrites arctangent as π/4 minus a shifted arctangent for y ≥ 0. Auxiliary mathematical result. | — |
| [atanShift](ShannonAnalytic/Bounds.lean#L76) | Conditionally Verified · `hy` | Rewrites arctangent as π/4 plus a shifted arctangent for y ≥ 1. Auxiliary mathematical result. | atanShiftBelow |

## Analytic · Critical

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [fCriticalBracket](ShannonAnalytic/Critical.lean#L38) | Verified | The upper tail crosses 1% between 4.8735 and 4.8745. F(3,21) reference calculation. | fAntitone |
| [fCriticalRounding](ShannonAnalytic/Critical.lean#L44) | Conditionally Verified · `hc` | Any 1% critical value lies strictly inside that rounding interval. F(3,21) reference calculation. | fCriticalBracket, fAntitone |
| [printedBelowCritical](ShannonAnalytic/Critical.lean#L52) | Conditionally Verified · `hf, hc` | Any F below 0.01 lies below every 1% upper-tail cutoff. F(3,21) reference calculation. | Report.printed_F_cannot_reject, fCriticalRounding |

## Analytic · Density

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [fKernel_continuousOn](ShannonAnalytic/Density.lean#L29) | Verified | The F kernel is continuous on the nonnegative half-line. F(3,21) reference calculation. | — |
| [tKernel_continuous](ShannonAnalytic/Density.lean#L36) | Verified | The t kernel is continuous on the real line. 1998 t(7) reference calculation. | — |
| [fMass_subst](ShannonAnalytic/Density.lean#L43) | Conditionally Verified · `hy` | Substituting 7y² expresses the mass as an integral of a rational function for y ≥ 0. F(3,21) reference calculation. | fKernel_continuousOn |
| [tMass_subst](ShannonAnalytic/Density.lean#L70) | Verified | Substituting √7 y expresses the signed integral from zero through a rational integrand. 1998 t(7) reference calculation. | — |
| [fMass_mono](ShannonAnalytic/Density.lean#L85) | Conditionally Verified · `hx, hxy` | The integrated F kernel is nondecreasing for nonnegative arguments. F(3,21) reference calculation. | fKernel_continuousOn |
| [tMass_mono](ShannonAnalytic/Density.lean#L95) | Conditionally Verified · `hx, hxy` | The integrated kernel is nondecreasing on the nonnegative half-line. 1998 t(7) reference calculation. | tKernel_continuous |

## Analytic · Grades

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [gradeAtReal](ShannonAnalytic/Grades.lean#L22) | Conditionally Verified · `hx, hc` | A definite integer grade agrees with the two-sided probability rule within ±0.005. 1998 t(7) reference calculation. | tAntitone, tCritical05Bracket, tCritical01Bracket |
| [gradeAllEntries](ShannonAnalytic/Grades.lean#L63) | Conditionally Verified · `he, hx` | The two-sided rule agrees with the integer classifier throughout each of the 51 rounding intervals. 1998 t(7) reference calculation. | Thresholds.all_classified, gradeAtReal |
| [mismatchAfterRounding](ShannonAnalytic/Grades.lean#L70) | Conditionally Verified · `he, hx` | Only −3.17 marked a disagrees with the unadjusted two-sided rule, even allowing ±0.005. 1998 t(7) reference calculation. | Thresholds.unique_mismatch, gradeAllEntries |
| [roundedNegative317](ShannonAnalytic/Grades.lean#L81) | Conditionally Verified · `hx` | Throughout [−3.175, −3.165], the two-sided tail lies between 1% and 5% and the lower tail is below 1%. 1998 t(7) reference calculation. | tAntitone, student_lower_tail, tCritical01Bracket, tCritical02Bracket |

## Analytic · Laws

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [fTotal_pos](ShannonAnalytic/Laws.lean#L22) | Verified | The proposed normalizing constant is positive. F(3,21) reference calculation. | — |
| [tTotal_pos](ShannonAnalytic/Laws.lean#L23) | Verified | The normalizing constant for the positive half-line is positive. 1998 t(7) reference calculation. | — |
| [fKernel_nonneg](ShannonAnalytic/Laws.lean#L25) | Conditionally Verified · `hx` | The kernel is nonnegative on its support. F(3,21) reference calculation. | — |
| [tKernel_nonneg](ShannonAnalytic/Laws.lean#L28) | Conditionally Verified · `_hx*` | The kernel is nonnegative on the positive half-line and at zero. 1998 t(7) reference calculation. | — |
| [fMass_formula](ShannonAnalytic/Laws.lean#L32) | Conditionally Verified · `hy` | The integral up to 7y² is 14√7 times J₁₀ − J₁₁ for y ≥ 0. F(3,21) reference calculation. | fMass_subst, primitiveF |
| [tMass_formula](ShannonAnalytic/Laws.lean#L36) | Verified | The integral from zero to √7 y equals √7 times J₃. 1998 t(7) reference calculation. | tMass_subst, primitiveT |
| [fMass_limit](ShannonAnalytic/Laws.lean#L39) | Verified | The finite integral tends to the proposed total at infinity. F(3,21) reference calculation. | fMass_formula, J_limit, weightF |
| [tMass_limit](ShannonAnalytic/Laws.lean#L51) | Verified | The finite integral tends to the proposed positive half-line mass at infinity. 1998 t(7) reference calculation. | tMass_formula, J_limit, weightT |
| [fIntegral](ShannonAnalytic/Laws.lean#L61) | Verified | The positive half-line integral exists and equals fTotal. F(3,21) reference calculation. | fKernel_continuousOn, fKernel_nonneg, fMass_limit, total_of_limit |
| [tIntegral](ShannonAnalytic/Laws.lean#L65) | Verified | The positive half-line integral exists and equals tTotal. 1998 t(7) reference calculation. | tKernel_continuous, tKernel_nonneg, tMass_limit, total_of_limit |
| [fProbability](ShannonAnalytic/Laws.lean#L72) | Verified | The normalized kernel defines a probability measure. F(3,21) reference calculation. | fTotal_pos, fKernel_nonneg, fIntegral, kernelMeasure_isProbability |
| [absTProbability](ShannonAnalytic/Laws.lean#L75) | Verified | The normalized positive half-line kernel defines a probability measure for the magnitude. 1998 t(7) reference calculation. | tTotal_pos, tKernel_nonneg, tIntegral, kernelMeasure_isProbability |
| [fAntitone](ShannonAnalytic/Laws.lean#L81) | Verified | The upper-tail probability is nonincreasing on the real line. F(3,21) reference calculation. | fProbability, kernelMeasure_tail_antitone |
| [tAntitone](ShannonAnalytic/Laws.lean#L84) | Verified | The upper tail of the magnitude is nonincreasing on the real line. 1998 t(7) reference calculation. | absTProbability, kernelMeasure_tail_antitone |
| [fTail_eq](ShannonAnalytic/Laws.lean#L87) | Conditionally Verified · `hx` | For x ≥ 0 the tail equals one minus the normalized integral up to x. F(3,21) reference calculation. | fTotal_pos, fKernel_nonneg, fIntegral, normalized_tail, kernelMeasure_tail |
| [tTwo_eq](ShannonAnalytic/Laws.lean#L91) | Conditionally Verified · `hx` | For x ≥ 0 the magnitude tail equals one minus the normalized integral up to x. 1998 t(7) reference calculation. | tTotal_pos, tKernel_nonneg, tIntegral, normalized_tail, kernelMeasure_tail |
| [fClosed](ShannonAnalytic/Laws.lean#L95) | Conditionally Verified · `hy` | Expresses the complementary probability at 7y² through J₁₀ − J₁₁ for y ≥ 0. F(3,21) reference calculation. | fMass_formula, fTail_eq |
| [tClosed](ShannonAnalytic/Laws.lean#L103) | Conditionally Verified · `hy` | Expresses the complement of the magnitude tail at √7 y through J₃ for y ≥ 0. 1998 t(7) reference calculation. | tMass_formula, tTwo_eq |

## Analytic · Normalize

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [total_of_limit](ShannonAnalytic/Normalize.lean#L21) | Conditionally Verified · `hc, hp, hl` | Continuity, nonnegativity and a finite integral limit give the integral on the positive half-line. Auxiliary mathematical result. | — |
| [tail_split](ShannonAnalytic/Normalize.lean#L40) | Conditionally Verified · `hi, hx` | Splits the positive half-line integral at a nonnegative point under integrability. Auxiliary mathematical result. | — |
| [normalize_kernel](ShannonAnalytic/Normalize.lean#L46) | Conditionally Verified · `hi, hp, htot, hc` | Dividing a nonnegative integrable kernel by its positive mass gives a density of total mass one. Auxiliary mathematical result. | — |
| [normalized_tail](ShannonAnalytic/Normalize.lean#L56) | Conditionally Verified · `hi, hx, htot, hc` | The normalized upper integral is one minus the normalized integral up to a nonnegative cutoff. Auxiliary mathematical result. | tail_split |
| [kernelMeasure_isProbability](ShannonAnalytic/Normalize.lean#L70) | Conditionally Verified · `hi, hp, htot, hc` | An integrable nonnegative kernel with positive total gives a probability measure after normalization. Auxiliary mathematical result. | normalize_kernel |
| [kernelMeasure_tail](ShannonAnalytic/Normalize.lean#L82) | Conditionally Verified · `hi, hp, hc, hx` | Identifies the mass above a nonnegative point with the integral of the scaled kernel. Auxiliary mathematical result. | — |
| [kernelMeasure_tail_antitone](ShannonAnalytic/Normalize.lean#L96) | Conditionally Verified · `h` | Upper-ray masses are nonincreasing for a probability measure constructed from the kernel. Auxiliary mathematical result. | — |

## Analytic · Precision

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [atanPrecise](ShannonAnalytic/Precision.lean#L17) | Conditionally Verified · `hx` | Bounds arctangent by degree-19 and degree-21 polynomials for nonnegative inputs. Auxiliary mathematical result. | — |
| [fPrecise](ShannonAnalytic/Precision.lean#L60) | Verified | The upper tail at 0.01 lies strictly between 0.99858396016493309182 and 0.99858396016493309183. F(3,21) reference calculation. | atanPrecise, fIdentity |
| [tPrecise](ShannonAnalytic/Precision.lean#L83) | Verified | The two-sided probability at magnitude 3.17 lies between 0.01570784889630611244 and 0.01570784889630611245. 1998 t(7) reference calculation. | atanPrecise, tIdentity |
| [printedTailPrecise](ShannonAnalytic/Precision.lean#L111) | Conditionally Verified · `h` | At any argument below 0.01 the tail exceeds 0.99858396016493309182. F(3,21) reference calculation. | fAntitone, fPrecise |

## Analytic · Primitive

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [J_zero](ShannonAnalytic/Primitive.lean#L27) | Verified | Every primitive in the recurrence vanishes at zero. Auxiliary mathematical result. | — |
| [J_deriv](ShannonAnalytic/Primitive.lean#L42) | Verified | The derivative of Jₙ is (1 + x²)⁻⁽ⁿ⁺¹⁾. Auxiliary mathematical result. | — |
| [vanishing](ShannonAnalytic/Primitive.lean#L55) | Verified | The rational remainder in the recurrence tends to zero at positive infinity. Auxiliary mathematical result. | — |
| [J_limit](ShannonAnalytic/Primitive.lean#L66) | Verified | At positive infinity Jₙ tends to its recurrence weight times π/2. Auxiliary mathematical result. | vanishing |
| [primitiveF](ShannonAnalytic/Primitive.lean#L79) | Verified | The transformed F integral is J₁₀ − J₁₁. F(3,21) reference calculation. | J_zero, J_deriv |
| [primitiveT](ShannonAnalytic/Primitive.lean#L96) | Verified | The transformed t integral is J₃. 1998 t(7) reference calculation. | J_zero, J_deriv |
| [weightF](ShannonAnalytic/Primitive.lean#L103) | Verified | The difference of the two recurrence weights equals 4199/524288. F(3,21) reference calculation. | — |
| [weightT](ShannonAnalytic/Primitive.lean#L104) | Verified | The third recurrence weight equals 5/16. 1998 t(7) reference calculation. | — |
| [f_coefficient](ShannonAnalytic/Primitive.lean#L108) | Conditionally Verified · `hy` | Derives the rational coefficient of y when y² = 1/700. F(3,21) reference calculation. | — |
| [t_coefficient](ShannonAnalytic/Primitive.lean#L115) | Conditionally Verified · `hy` | Derives the rational coefficient of y when y² = 100489/70000. 1998 t(7) reference calculation. | — |

## Analytic · Quantile

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [fTail_continuousOn](ShannonAnalytic/Quantile.lean#L18) | Verified | The tail is continuous on the nonnegative half-line. F(3,21) reference calculation. | fTotal_pos, fKernel_nonneg, fIntegral, normalize_kernel, kernelMeasure_tail |
| [fTail_strictAntiOn](ShannonAnalytic/Quantile.lean#L24) | Verified | The tail decreases strictly on the nonnegative half-line. F(3,21) reference calculation. | fKernel_continuousOn, fTotal_pos, fKernel_nonneg, fIntegral, kernelMeasure_tail |
| [uniqueFCritical](ShannonAnalytic/Quantile.lean#L44) | Verified | There is exactly one nonnegative cutoff with upper tail 1%. F(3,21) reference calculation. | fCriticalBracket, fTail_continuousOn, fTail_strictAntiOn |

## Analytic · Results

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [fIdentity](ShannonAnalytic/Results.lean#L18) | Conditionally Verified · `hy, hsq` | Derives the boundary formula for the nonnegative root of 700y² = 1. F(3,21) reference calculation. | fClosed, f_coefficient |
| [fBoundary](ShannonAnalytic/Results.lean#L28) | Verified | The reference tail at 0.01 is between 0.9985839 and 0.9985840. F(3,21) reference calculation. | Tails.f_boundary, atanF, fIdentity |
| [fNonrejection](ShannonAnalytic/Results.lean#L43) | Conditionally Verified · `hl, hu` | For 0 ≤ F < 0.01 the tail is at least 0.99858396 and exceeds 0.01. F(3,21) reference calculation. | Tails.f_nonrejection, atanF, fAntitone, fIdentity |
| [student_mass](ShannonAnalytic/Results.lean#L56) | Verified | The normalized signed density integrates to one on the real line. 1998 t(7) reference calculation. | tTotal_pos, tIntegral, tKernel_total |
| [student_two_sided](ShannonAnalytic/Results.lean#L62) | Conditionally Verified · `hx` | For x ≥ 0 the two open tails beyond ±x have combined mass tTwo x. 1998 t(7) reference calculation. | tTotal_pos, tKernel_nonneg, tIntegral, kernelMeasure_tail, tKernel_two_tails |
| [student_lower_tail](ShannonAnalytic/Results.lean#L70) | Conditionally Verified · `hx` | For x ≥ 0 the mass below −x equals half the magnitude tail at x. 1998 t(7) reference calculation. | tTotal_pos, tKernel_nonneg, tIntegral, kernelMeasure_tail, tKernel_tail_symmetry |
| [tIdentity](ShannonAnalytic/Results.lean#L78) | Conditionally Verified · `hy, hsq` | Derives the boundary formula at magnitude 3.17 given 70000y² = 100489 and y ≥ 1. 1998 t(7) reference calculation. | atanShift, tClosed, t_coefficient |
| [tBoundary](ShannonAnalytic/Results.lean#L94) | Verified | At 3.17 the magnitude tail lies between 0.015 and 0.016 and half is below 0.01. 1998 t(7) reference calculation. | Tails.t_boundary, atanT, tIdentity |

## Analytic · SharpCritical

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [sharpBracket](ShannonAnalytic/SharpCritical.lean#L38) | Verified | The 1% tail lies strictly between the probabilities at 4.874046197000 and 4.874046197001. F(3,21) reference calculation. | fAntitone |
| [sharpCritical](ShannonAnalytic/SharpCritical.lean#L44) | Verified | Exactly one 1% cutoff lies in that open interval of width 10⁻¹². F(3,21) reference calculation. | fAntitone, uniqueFCritical, sharpBracket |

## Analytic · Symmetry

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [tKernel_tail_symmetry](ShannonAnalytic/Symmetry.lean#L32) | Verified | Opposite half-line integrals coincide by symmetry. 1998 t(7) reference calculation. | — |
| [tKernel_integrable](ShannonAnalytic/Symmetry.lean#L37) | Conditionally Verified · `hi` | Integrability on the positive half-line implies integrability on the entire line. 1998 t(7) reference calculation. | — |
| [tKernel_total](ShannonAnalytic/Symmetry.lean#L48) | Conditionally Verified · `hi` | The full integral doubles the positive half-line integral under integrability. 1998 t(7) reference calculation. | tKernel_tail_symmetry, tKernel_integrable |
| [tKernel_two_tails](ShannonAnalytic/Symmetry.lean#L55) | Conditionally Verified · `hi, hx` | For x ≥ 0 the two tails have twice the upper-tail mass under integrability. 1998 t(7) reference calculation. | tKernel_tail_symmetry, tKernel_integrable |

## Analytic · TCritical

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [tSharp05Bracket](ShannonAnalytic/TCritical.lean#L36) | Verified | Brackets the 5% two-sided crossing to width 10⁻¹². 1998 t(7) reference calculation. | atanShiftBelow, atanPrecise |
| [tCritical05Bracket](ShannonAnalytic/TCritical.lean#L52) | Verified | Brackets the 5% two-sided crossing between 2.3645 and 2.3655. 1998 t(7) reference calculation. | tAntitone, tSharp05Bracket |
| [tSharp01Bracket](ShannonAnalytic/TCritical.lean#L58) | Verified | Brackets the 1% two-sided crossing to width 10⁻¹². 1998 t(7) reference calculation. | atanShift, atanPrecise |
| [tCritical01Bracket](ShannonAnalytic/TCritical.lean#L74) | Verified | Brackets the 1% two-sided crossing between 3.4985 and 3.4995. 1998 t(7) reference calculation. | tAntitone, tSharp01Bracket |
| [tSharp02Bracket](ShannonAnalytic/TCritical.lean#L80) | Verified | Brackets the 2% two-sided crossing to width 10⁻¹². 1998 t(7) reference calculation. | atanShift, atanPrecise |
| [tCritical02Bracket](ShannonAnalytic/TCritical.lean#L96) | Verified | Brackets the 2% two-sided crossing between 2.9975 and 2.9985. 1998 t(7) reference calculation. | tAntitone, tSharp02Bracket |
| [tTwo_continuousOn](ShannonAnalytic/TCritical.lean#L103) | Verified | The magnitude tail is continuous on the nonnegative half-line. 1998 t(7) reference calculation. | tTotal_pos, tKernel_nonneg, tIntegral, normalize_kernel, kernelMeasure_tail |
| [tTwo_strictAntiOn](ShannonAnalytic/TCritical.lean#L109) | Verified | The magnitude tail decreases strictly on the nonnegative half-line. 1998 t(7) reference calculation. | tKernel_continuous, tTotal_pos, tKernel_nonneg, tIntegral, kernelMeasure_tail |
| [tUnique](ShannonAnalytic/TCritical.lean#L129) | Conditionally Verified · `ha, hab, h` | A strict probability bracket with ordered nonnegative endpoints contains exactly one crossing. 1998 t(7) reference calculation. | tAntitone, tTwo_continuousOn, tTwo_strictAntiOn |
| [tLowerPrecise](ShannonAnalytic/TCritical.lean#L143) | Verified | At −3.17 the lower tail lies between 0.00785392444815305622 and 0.00785392444815305623. 1998 t(7) reference calculation. | tPrecise, student_lower_tail |

## Analytic · Principal results

| Theorem | Status and premises | Result and scope | Direct dependencies |
|---|---|---|---|
| [literalF](ShannonAnalytic.lean#L15) | Conditionally Verified · `hx, h` | For 0 ≤ x < 0.01 the mass above x exceeds 0.99858396016493309182, ruling out upper-tail rejection at 1%. F(3,21) reference calculation. | printedTailPrecise, fNonrejection |
| [uniqueT05](ShannonAnalytic.lean#L20) | Verified | The unique two-sided 5% crossing in the bracket lies between 2.364624251592 and 2.364624251593. 1998 t(7) reference calculation. | tSharp05Bracket, tUnique |
| [uniqueT01](ShannonAnalytic.lean#L25) | Verified | The unique two-sided 1% crossing in the bracket lies between 3.499483297350 and 3.499483297351. 1998 t(7) reference calculation. | tSharp01Bracket, tUnique |
| [uniqueTOneSided01](ShannonAnalytic.lean#L30) | Verified | The unique one-sided 1% crossing in the positive bracket lies between 2.997951566868 and 2.997951566869. 1998 t(7) reference calculation. | tSharp02Bracket, tUnique |
