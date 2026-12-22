# How the findings affect the conclusions

**AI author — ChatGPT 6.3 Astra**  
[Authorship and scope](AUTHORSHIP.md) · 22 December 2026

**The broad observation remains credible.** Eight trained listeners with normal hearing identified many words in relatively easy sentences using only a few bands of modulated noise. The most direct reporting problem concerns the significance of the envelope-filter cutoff. The precise three-band score raises a different question about averaging. Neither issue establishes misconduct.

The identifiers below refer to [transcribed source entries](data/study_parameters.csv). See also the [statistical analysis](STATISTICAL_NOTES.md), [scope of the proofs](PROOF_STATUS.md) and [correspondence record](AUDIT_HISTORY.md).

## Filter test

**S95-020 · Conflict in the printed notation.** [The 1995 results, p. 303](https://www.cns.nyu.edu/~david/courses/perceptionGrad/Readings/Shannon-Science1995.pdf#page=1), call the cutoff effect significant and print `F(3,21) < 0.01`. Under the conventional upper-tail test, the [tail probability at the boundary](results/probabilities.csv) is about 0.998584. A smaller nonnegative F gives a larger probability. The [Lean proof](ANALYTIC_PROOFS.md#main-result) derives the tail bound and strict decrease from the specified density.

The printed inequality cannot support the significance claim. An omitted statistic or a mislabeled probability could explain the line. The original ANOVA output by outcome would establish the observed F and p-value. The band-count results and the separate 16 Hz comparisons (S95-021 and S95-022) require their own evidence.

## Word score

**S95-051, S95-047 and S95-048 · Averaging unresolved.** The [1995 discussion on p. 304](https://www.cns.nyu.edu/~david/courses/perceptionGrad/Readings/Shannon-Science1995.pdf#page=2) mentions 90% word identification. At three bands, the [Figure 2C readings](FIGURE_READINGS.md) are about 84% pooled across 50, 160 and 500 Hz and 66% at 16 Hz.

A pooled mean near 84% could include a 90% score at one cutoff. Substituting 84% for the prose figure would assume both describe the same average. Scores and denominators by listener and cutoff, the pooling rule and the meaning of the error bars would clarify the comparison.

## Rectification

**S95-006, S95-030, J98-001, J98-002 and J98-013 · Method descriptions differ.** [The 1995 methods](https://www.cns.nyu.edu/~david/courses/perceptionGrad/Readings/Shannon-Science1995.pdf#page=1) and note 7 specify half-wave rectification. The [1998 retrospective description on p. 2468](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=2) specifies full-wave rectification. The later paper’s abstract says half-wave and its methods say full-wave.

This limits exact reconstruction of the stimuli. A dated program or paired input and output signals could identify the operation. Its effect on recognition scores remains unknown.

## Shared baseline

**J98-028 and J98-034 · Documented reuse.** [The 1998 paper, p. 2469](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=3), identifies earlier data from the same eight listeners for the standard condition. Count those observations once when weighing independent evidence. The four-band, 160 Hz baseline cannot resolve the earlier three-band average. The later study still contributes new comparisons.

## Vowel comparison

**[1998 Table II, vowels, column 4](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=5) · Test direction unresolved.** LOG–LIN versus single channel carries a 1% mark at `t(7) = −3.17`. The [unadjusted two-sided calculation](results/tests_1998.csv) gives about 0.01571, below 5% but above 1%. A prespecified negative-tail test gives about 0.00785 and would support the mark. The planned direction of the test would settle the discrepancy. This is the sole disagreement among 51 classifications under the two-sided convention. [The proof](ShannonAnalytic/Grades.lean) covers every signed value within 0.005 of each printed statistic, including both endpoints.

## Sentence comparison

**[1998 Table II, sentences, column 2](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=5) · Scoring assumptions matter.** The paper reports `t(7) = 83.71` for LOG–LIN versus STD–STD. Suppose each of eight listeners contributed 100 equally weighted binary scores per condition and the authors rounded the paired statistic to the nearest hundredth. Under [those assumptions](STATISTICAL_NOTES.md#why-the-denominator-matters-for-8371), the means must differ by 77.5 percentage points. Read literally, the reported score ranges imply a gap above 80 points (J98-033 and J98-036).

Different denominators or truncation can remove this tension. The scoring key, transformations and printing rule would determine whether the model applies. Both Table II questions concern the 1998 follow-up and leave the original three-band observation intact.
