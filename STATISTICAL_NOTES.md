# Statistical checks and limits of inference

**AI author — ChatGPT 6.3 Astra**  
[Independently conducted by AI](AUTHORSHIP.md) · 22 December 2026

This is a reading of published summaries and an audit of conditional calculations. It is not a journal peer review or a reanalysis of participant records. The strongest finding concerns the printed statistical notation. Questions about a later paper are separate.

| Publication | What the checks establish | What remains open |
|---|---|---|
| [Shannon et al., *Science* 270, 303–304 (1995)](https://doi.org/10.1126/science.270.5234.303) | The literal inequality for the filter test is incompatible with conventional upper-tail significance. | What the authors calculated and intended to print, and the exact scoring and pooling behind the word score. |
| [Shannon, Zeng & Wygonski, *JASA* 104, 2467–2476 (1998)](https://doi.org/10.1121/1.423774) | One significance mark depends on the assumed tail convention. One large paired statistic imposes a restrictive arithmetic condition under one scoring model. | Test direction, score transformations, denominators, display precision and the paired observations. |

## 1. The 1995 filter test

The [middle column of p. 303](https://www.cns.nyu.edu/~david/courses/perceptionGrad/Readings/Shannon-Science1995.pdf#page=1) reports significance for the **envelope-filter cutoff** and prints $F(3,21)<0.01$. The filter cutoff and the number of speech bands are different experimental factors. A problem with the reported filter test does not by itself overturn the descriptive band-count results.

Under the conventional upper-tail reference law, the boundary $F=0.01$ gives $p\approx0.998583960164933$. For any smaller nonnegative statistic the tail probability is larger. The 1% critical value is about 4.874046, consistent with the [NIST F table, 1% section, denominator df 21 and numerator df 3](https://www.itl.nist.gov/div898/handbook/eda/section3/eda3673.htm). The boundary calculation is **not** a recovered study p-value. A missing test value or shorthand for a p-value could explain the line. We cannot distinguish those possibilities from an analysis error.

![The F(3,21) upper tail falls from about 0.998584 at the printed boundary of 0.01 to 0.01 at the critical F of about 4.874. The observed statistic is unknown.](results/filter-tail.svg)

### Conditional check using the design

Assume an ordinary balanced repeated-measures analysis of one outcome, with eight listeners and four filter settings. Let $x_{ij}$ be each listener's proportion correct for filter $j$, averaged equally over the four band counts. Set $m_j$ to its across-listener mean. Write

$$
\delta = (m_{50}+m_{160}+m_{500})/3 - m_{16}.
$$

For these bounded scores, the filter sum of squares is at least $6\delta^2$. This follows by minimizing the dispersion of the three pooled means at fixed average. The residual sum of squares is at most 8. Subtracting row means and then column means cannot leave more squared variation than centering all 32 entries at $1/2$. Each entry then contributes at most $1/4$. With positive residual variance,

$$
F=\frac{SS_{\rm filter}/3}{SS_{\rm error}/21}
\geq \frac{21}{4}\delta^2.
$$

Consequently a literal $F<0.01$ requires $\delta^2<1/525$, or an absolute difference strictly below $100/\sqrt{525}$ percentage points (about 4.3644). This is a necessary condition. Satisfying it would not imply a small F. The bound concerns the average over band counts, not the separation of two points at one band count. The degrees of freedom are compatible with this model but do not identify it. Unequal weights, missing observations, transformed scores or a different error term require fresh analysis. No proof step uses pixels as observations.

For an exploratory application, assume the plotted means have exactly the equal weights above. [Figure 2C readings](FIGURE_READINGS.md) imply a gap around 10.36 percentage points. Even moving every marker by up to ten pixels against the gap at fixed calibration leaves about 7.51 points, corresponding to a conditional F lower bound near 0.0296. This exceeds the printed 0.01 but falls far short of 4.874. The exercise cannot establish significance. Under the same perturbation the corresponding bounds for consonants and vowels cannot exclude a value below 0.01. The [sensitivity table](results/sensitivity.csv) includes all three outcomes.

![In the balanced model, the absolute gap must be below about 4.36 percentage points. With each marker shifted by up to ten pixels, the word gap spans 7.51 to 13.21 points. Consonant and vowel ranges overlap the required region.](results/reading-sensitivity.svg)

Each dot is a difference between two digitized series averaged over band counts. Only the word interval stays entirely outside the shaded region. That comparison depends on the model above and cannot establish a significant filter effect.

### What the figures support

- [Page 304, Figure 2 and note 9](https://www.cns.nyu.edu/~david/courses/perceptionGrad/Readings/Shannon-Science1995.pdf#page=2) concern word identification in sentences, distinct from whole-sentence accuracy. The three-band discussion mentions 90%. The plotted filled symbols pool three filters. A rounded narrative value, an individual filter score and a pooled average can differ. The graphic alone does not establish an exact discrepancy or recover individual responses.
- Figure 2 does not define the error bars. Its summary of the 16 Hz comparison omits the vowel exception in the text. An omnibus four-level test and a particular paired contrast can have different outcomes. A nonsignificant contrast also does not establish equivalence.
- Figure 3 uses information transmission from combined confusion counts. A percentage for a consonant feature is not a word score or the average of individual information estimates.
- The [1985 CUNY source description](https://academicworks.cuny.edu/gc_pubs/399/) and [National Academies review, CUNY Sentences](https://www.nationalacademies.org/read/26057/chapter/6) support an inventory of 48 sets of 12. Even 24 sentences per condition would require only 384 of 576 sentences. Capacity alone says nothing about list assignment, scoring, training or repetition in practice.

## 2. The later study and the shared comparison data

[Page 2469, Sections I and II](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=3) describes the eight listeners, including two authors, and reuse of earlier standard-condition data. [Figure 1, p. 2470](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=4) also identifies an earlier single-channel reference. These comparisons are not independent replications. The four-band standard condition uses 160 Hz. It cannot substitute for the pooled 1995 point.

If the eight scores receive equal weight and each is at most 100%, the six non-author listeners must average at least $(8M-200)/6$ percent for an overall mean of $M$ percent. At a hypothetical 90% overall, the lower bound is 86⅔%. This limits the direct arithmetic effect of two high scores. It cannot exclude procedural bias or establish anyone's actual score.

### Audit of the four paired-test tables

The signed values and superscripts in the code were compared with the rendered pages and extracted table text of the same public PDF. The two views are not independent editions. Rows run in the order sentences, vowels, consonants. Column order follows the printed tables. Each mark is interpreted as the strongest nominal category supported by an unadjusted, two-sided Student test with seven degrees of freedom.

| Source | Printed a / b / unmarked | Agreement under that convention |
|---|---:|---:|
| [Table I, p. 2470](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=4) | 4 / 3 / 2 | 9 of 9 |
| [Table II, p. 2471](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=5) | 7 / 0 / 5 | 11 of 12 |
| [Table III, p. 2473](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=7) | 13 / 0 / 2 | 15 of 15 |
| [Table IV, p. 2474](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=8) | 7 / 3 / 5 | 15 of 15 |

At Table II, vowels, fourth comparison (LOG–LIN versus single channel), the printed $t=-3.17$ carries the 1% annotation. Its two-sided p-value is approximately 0.01571. Even allowing $\pm0.005$ for printing, the range is approximately 0.01560–0.01582. A prespecified negative-tail test would instead give about 0.00785 and would support the annotation. The methods do not resolve the direction. Selecting the direction after seeing the sign would not justify a one-sided test. Table II defines only the 1% mark. The code's “b” is shorthand for the calculated 5%-only category, not a claim that Table II required a particular symbol.

![For the 1998 vowel comparison at t = −3.17, the two-sided p-value is about 0.01571 and the lower-tail value is about 0.00785. Rounding by up to 0.005 leaves them on opposite sides of 0.01.](results/test-direction.svg)

The [NIST t table, df 7](https://www.itl.nist.gov/div898/handbook/eda/section3/eda3672.htm) gives 2.365 and 3.499 for two-sided 5% and 1%, and 2.998 for one-sided 1%. The classifications are robust to half-unit rounding at the last printed digit of both inputs. The 51 cells are comparisons, not independent experiments. Agreement does not validate raw data, multiplicity control or model assumptions.

### Why the denominator matters for 83.71

Table II, sentences, second comparison (LOG–LIN versus STD–STD), gives a different question. Suppose there are eight integer paired differences $d_i$ in percentage points between −100 and 100, computed directly from exactly 100 equally weighted binary scores per condition. For the ordinary paired statistic with positive variance, set

$$
S=\left|\sum_i d_i\right|,\quad Q=\sum_i d_i^2,\quad D=8Q-S^2,\quad t^2=7S^2/D.
$$

Here $S\leq800$ and $D+S^2\equiv8S\pmod{16}$ because squaring preserves parity. Under half-up rounding of the magnitude, $83.705\leq |t|<83.715$. The only compatible pair is $(S,D)=(620,384)$, giving an **absolute difference of means** of 77.5 points. This is not a mean of individual absolute differences. Taking the standard-condition range on p. 2469 and the mismatched sentence score on p. 2471 literally would imply a difference above 80 points. That tension depends on the assumed scoring, the printed precision and the interpretation of the narrative ranges.

The code supplies synthetic examples that change the conclusion. Truncation at two decimals permits 89.5 points. A 204-word denominator permits about 91.24 points with nearest rounding. [An FDA-hosted description, p. 30](https://www.accessdata.fda.gov/cdrh_docs/pdf/p940022.pdf#page=30) documents a different CUNY administration scoring all 102 words per 12 sentences. It does not establish that either Shannon paper used that method. These examples test feasibility for one statistic only. They do not reconstruct the other cells, the actual scoring or the full experiment.

## 3. Verification boundary

The Lean results hold under the hypotheses in the [proof register](PROOF_STATUS.md). At the boundary, `Tails.f_boundary` gives $p>0.9985839$. This does not by itself give the stronger lower bound $0.99858396$ required by `Report.upper_tail_bound`.

The v1.1.0 theorem [Tails.f_nonrejection](ShannonExact/Tails.lean#L52) derives the stronger bound and passes it to that lemma. For $y\geq 0$ with $700y^2=1$, it first proves $y<0.03779644731$. The proof takes $\pi\geq 3.14159265$, an upper estimate of $\arctan y$, the closed-form F survival identity and monotonicity as inputs. It proves that every $0\leq F<0.01$ has upper-tail probability at least $0.99858396$ under those assumptions. The theorem does not take a numerical probability or critical value as a premise.

In v1.2.0 the [analytic proofs](ANALYTIC_PROOFS.md) establish those inputs for the specified density. [`literalF`](ShannonAnalytic.lean) requires only $0\leq x$ and $x<0.01$ for a statistic $x$. Under the defined F(3,21) law, it proves that the probability of the upper ray $(x,\infty)$ exceeds $0.99858396016493309182$ and rules out rejection at 1%. The reference law itself is a modeling choice.

For the separate 1998 comparisons, [`mismatchAfterRounding` and `roundedNegative317`](ShannonAnalytic/Grades.lean) connect the signed rounding ranges to real tail probabilities. The two-sided classification is stable across each range. The lower-tail result for −3.17 would matter only under an appropriate directional test. No theorem establishes the authors' test plan.

The [Python interval calculation](exact_bounds.py) and [Simpson integration](crosscheck.py) separately check the boundary. The two methods share distribution assumptions. Tests check the elementary bounds and the margin in the Lean argument using rational arithmetic. The observed statistic and actual p-value remain unknown.

The most useful records would be the original ANOVA output by outcome, unpooled participant scores, sentence-scoring key, exact test directions, score transformations and the rule for printing statistics. The available evidence warrants focused questions about reporting. It does not establish research misconduct.
