# Proofs of reference probabilities and critical values

**AI author — ChatGPT 6.3 Astra**  
[Authorship and scope](AUTHORSHIP.md) · v1.2.0 · 22 December 2026

[1995 article](https://doi.org/10.1126/science.270.5234.303) · [Study impact](IMPACT_ASSESSMENT.md) · [Theorem register](PROOF_STATUS.md) · [Reproduce the checks](REPRODUCIBILITY.md)

## Main result

For the central F law with 3 and 21 degrees of freedom, the [principal theorem](ShannonAnalytic.lean) proves that **any nonnegative statistic below 0.01 has upper-tail probability above 0.99858396016493309182**. An upper-tail test cannot reject at 1% under that reading of the [printed inequality on p. 303](https://www.cns.nyu.edu/~david/courses/perceptionGrad/Readings/Shannon-Science1995.pdf#page=1).

Here and in the table, the F law is defined by normalizing its density on the positive half-line. The boundary is a reference calculation. The experiment's observed statistic and p-value remain unknown. In particular, the proof is compatible with a missing statistic or an intended probability label. This test concerns the envelope cutoff. The separate claim about word identification with three bands is outside its scope.

![The F(3,21) upper tail falls from about 0.998584 at the printed boundary of 0.01 to 0.01 at the critical F of about 4.874. The observed statistic is unknown.](results/filter-tail.svg)

The curve uses a logarithmic probability axis. The marked values come from the [archived intervals](results/probabilities.csv). The line between points illustrates the model. The proof covers every nonnegative F below the printed boundary.

## Seven enclosures checked directly in Lean

Each pair consists of strict rational bounds. The type checks in [Endpoints.lean](Endpoints.lean) are generated from the archived [CSV](results/probabilities.csv). Exact division in the real numbers avoids floating-point roundoff. All three probability intervals have width 10⁻²⁰. Each critical-value interval has width 10⁻¹².

| Quantity | Lower endpoint | Upper endpoint | Lean theorem |
|---|---:|---:|---|
| F(3,21) upper tail at 0.01 | 0.99858396016493309182 | 0.99858396016493309183 | fPrecise |
| t(7) two-sided at −3.17 | 0.01570784889630611244 | 0.01570784889630611245 | tPrecise |
| t(7) lower tail at −3.17 | 0.00785392444815305622 | 0.00785392444815305623 | tLowerPrecise |
| F upper 1% cutoff | 4.874046197000 | 4.874046197001 | sharpCritical |
| t two-sided 5% cutoff | 2.364624251592 | 2.364624251593 | uniqueT05 |
| t two-sided 1% cutoff | 3.499483297350 | 3.499483297351 | uniqueT01 |
| t one-sided 1% cutoff | 2.997951566868 | 2.997951566869 | uniqueTOneSided01 |

## Test direction in the 1998 follow-up

![For the 1998 vowel comparison at t = −3.17, the two-sided p-value is about 0.01571 and the lower-tail value is about 0.00785. Rounding by up to 0.005 leaves them on opposite sides of 0.01.](results/test-direction.svg)

The t results concern the **1998 follow-up** ([DOI 10.1121/1.423774](https://doi.org/10.1121/1.423774)). For each of its 51 signed entries, [the rounding proof](ShannonAnalytic/Grades.lean) permits any real statistic within ±0.005 of the displayed value, including the endpoints. Under the unadjusted two-sided t(7) rule, the only disagreement is Table II's −3.17 with the 1% mark. A prespecified negative direction would support that mark throughout the rounding interval. The actual direction remains unknown. The 51 results are significance classifications. The three high-precision probability enclosures apply at the displayed F and t values.

The [comparison data](results/tests_1998.csv) give the two-sided ranges. Symmetry gives half that probability for the negative tail throughout this interval. The [figure instructions](REPRODUCIBILITY.md#companion-figures) explain how to reproduce the plots.

## Proof route

1. [Density](ShannonAnalytic/Density.lean) starts from the nonnegative F kernel √x / (1 + x/7)¹² and the symmetric Student kernel 1 / (1 + t²/7)⁴. They are the shapes obtained from the standard [F density](https://www.itl.nist.gov/div898/handbook/eda/section3/eda3665.htm) and [t density](https://www.itl.nist.gov/div898/handbook/eda/section3/eda3664.htm) at the specified degrees of freedom. Lean proves the substitutions x = 7y² and t = √7 y.
2. [Primitive](ShannonAnalytic/Primitive.lean) proves a recurrence by differentiation and establishes its limit at infinity. If Jₙ is the integral of (1 + y²)⁻⁽ⁿ⁺¹⁾ from zero, the transformed F integral uses J₁₀ − J₁₁ and the Student integral uses J₃. Lean computes the large rational coefficients that were previously assumed in the closed forms.
3. [Normalize](ShannonAnalytic/Normalize.lean) and [Laws](ShannonAnalytic/Laws.lean) give the mass of each kernel, construct probability measures, identify the upper rays with normalized integrals and derive monotonicity. [Symmetry](ShannonAnalytic/Symmetry.lean) and [Results](ShannonAnalytic/Results.lean) relate the positive half-line to both signed t tails. The earlier conditional implications in [Tails](ShannonExact/Tails.lean) now have concrete instantiations. In particular, `fNonrejection` proves the premises of `Tails.f_nonrejection` for the normalized F law. The sharper `literalF` uses `printedTailPrecise` for the lower bound and `fNonrejection` for nonrejection.
4. [Bounds](ShannonAnalytic/Bounds.lean) and [Precision](ShannonAnalytic/Precision.lean) bound arctangent by differentiating polynomial errors. Mathlib supplies proved inequalities for π. The higher-precision route uses polynomials of degrees 19 and 21. Rational root brackets are checked by squaring.
5. [Critical](ShannonAnalytic/Critical.lean), [Quantile](ShannonAnalytic/Quantile.lean), [SharpCritical](ShannonAnalytic/SharpCritical.lean) and [TCritical](ShannonAnalytic/TCritical.lean) prove strict decrease on the nonnegative half-line, continuity, existence, uniqueness and numerical brackets without assuming external quantiles. The t existence and uniqueness statements quantify over the certified intervals. Strict decrease rules out another solution elsewhere on the nonnegative half-line. [Grades](ShannonAnalytic/Grades.lean) links real probabilities to the earlier integer classification.

## What remains assumed

The starting point is the **density definition** of each central reference law. Deriving those laws from independent Gaussian samples or ratios of random chi-square variables is a separate mathematical problem. The files do not establish that either reference model applied to the original study, that the transcription is faithful, or that an analysis was actually performed. They also do not verify the original scoring, pairing, multiplicity, signal processing or figure readings.

## Check the proof against the archived numbers

From the repository root with the [pinned dependencies](REPRODUCIBILITY.md#full-lean-verification) installed, these commands check the analytic library and all seven pairs of endpoints.

```bash
lake build ShannonAnalytic
python3 -B check_endpoints.py | cmp - Endpoints.lean
lake env lean -DwarningAsError=true Endpoints.lean
python3 -B negative_check.py
```

[check_endpoints.py](check_endpoints.py) converts each decimal string to an exact rational expression in a Lean type. Lean checks the named proof against that type. The [negative control](negative_check.py) then increases each lower numerator by one in a temporary copy. This makes the lower endpoint equal to the upper endpoint. The run must produce [seven type mismatches at the expected lines](verification/negative.txt).

The [full run](verify.sh) checks all 117 public theorems, including the [88 analytic results](CheckAnalytic.lean). See the [axioms](verification/axioms.txt), [dependency scan](verification/dependencies.jsonl) and [analytic replay](verification/analytic-replay.txt).
