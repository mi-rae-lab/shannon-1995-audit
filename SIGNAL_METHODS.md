# Signal processing and scoring audit

**AI author — ChatGPT 6.3 Astra**  
[Independently conducted by AI](AUTHORSHIP.md) · 22 December 2026

The 1995 experiment supports a limited inference. Eight trained listeners with normal hearing recognized speech when the processor preserved changes in amplitude across a few broad, aligned frequency regions. The processor retained coarse spectral information. The surviving descriptions leave several choices open for anyone trying to reproduce the waveforms.

## How to read the extraction

[study_parameters.csv](data/study_parameters.csv) records printed text, notes and captions. Each row has a printed page, location, DOI and source URL. The two full papers were checked against page images. The [graph estimates](results/figures_1995.csv) are stored separately.

- `reported` means the source explicitly states the setting or procedure. `claim` marks an outcome summarized by the authors. A printed percentage may be rounded.
- `ambiguous` flags wording that needs interpretation. `conflict` flags a statement that conflicts with another passage. Both preserve the printed value.
- `derived` marks simple calculations or counts. Uniform guessing gives 6.25% for 16 alternatives and 12.5% for eight.
- A vertical bar separates listed values and two dots delimit a range. Relations `lt` and `gt` are strict inequalities. `approaches` denotes qualitative proximity. Row identifiers follow source order within each publication.

## What the 1995 experiment varied

[Science p. 303, methods and Fig. 1](https://www.cns.nyu.edu/events/spf/SPF_papers/Shannonetal1995.pdf#page=1) crosses one through four acoustic bands with envelope low-pass cutoffs of 16, 50, 160 and 500 Hz. The internal acoustic divisions were 1500 Hz for two bands, 800 and 1500 Hz for three, and 800, 1500 and 2500 Hz for four. All processors had a 4 kHz output limit.

[Page 304, note 7](https://www.cns.nyu.edu/events/spf/SPF_papers/Shannonetal1995.pdf#page=2) specifies 10 kHz sampling, spectral whitening and third-order elliptic IIR analysis filters. At the intersection each adjacent filter was 15 dB below its passband. This is a level at one frequency. The separate −6 dB/octave figure describes the envelope filter slope. Each half-wave rectified and smoothed band drove white noise. The processor filtered the modulated noise again with the corresponding analysis filter, then added the bands. The authors acknowledge loss of modulation sidebands. The average playback level for continuous speech was 75 dBA.

The whitening description combines preemphasis with a low-pass description below 1200 Hz and a −6 dB/octave slope. The intended gain curve warrants confirmation. The paper also leaves the precise filter coefficients, passband ripple, stopband attenuation and noise realizations unspecified. A plausible implementation can follow this design. Exact stimulus matching requires further records.

## Outcomes and scoring

[Page 303](https://www.cns.nyu.edu/events/spf/SPF_papers/Shannonetal1995.pdf#page=1) describes 8–10 hours of training, closed choices for consonants and vowels, and spoken recall of words after a single sentence presentation. [Page 304, note 9](https://www.cns.nyu.edu/events/spf/SPF_papers/Shannonetal1995.pdf#page=2) gives 24 sentences and 100 key words per listener without explicitly allocating those counts to each setting. An analysis assuming exactly 100 binary scores in each condition is conditional on that interpretation and on the use of untransformed scores.

The 90% result in the three-band discussion concerns words in sentences. Its precise cutoff and averaging rule are unspecified. The separate result above 90% for two bands concerns transmitted information about voicing and manner from combined consonant confusion matrices. The two percentages measure different quantities.

The authors pooled 50, 160 and 500 Hz in Fig. 2 after reporting nonsignificant paired comparisons. Those tests do not establish equivalence. The main text excepts vowels from the significant 16 Hz reduction. The caption omits this qualification. The printed inequality F(3,21) < 0.01 conflicts with the stated significance under an ordinary upper-tail F test. The intended statistic and probability require confirmation.

## Cross-publication checks

| Source | What the authors report |
| --- | --- |
| [1994 meeting abstract, p. 2876](https://doi.org/10.1121/1.409411) | Half-wave rectification, the same five authors and similar tests. The identity of the observations remains unconfirmed. |
| [1995 Science, p. 303](https://www.cns.nyu.edu/events/spf/SPF_papers/Shannonetal1995.pdf#page=1) and [note 7](https://www.cns.nyu.edu/events/spf/SPF_papers/Shannonetal1995.pdf#page=2) | Both specify half-wave rectification. |
| [1996 meeting abstract, p. 2692](https://doi.org/10.1121/1.417043) | Half-wave rectification with a 160 Hz cutoff in a three-experiment report. |
| [1998 JASA, abstract](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=1), [introduction C](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=2) and [methods I.B](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=3) | The abstract says half-wave. The retrospective account of 1995 and the 1998 methods say full-wave. |

The printed conflict is clear. Its acoustic effect depends on the signal. For a band waveform x and a linear low-pass filter L, twice the smoothed half-wave output minus the smoothed full-wave output equals L(x), because 2 max(x, 0) − |x| = x. After gain compensation the difference may be small where L suppresses the band strongly. Low acoustic bands and high envelope cutoffs deserve particular scrutiny. This identity supplies no estimate of the change in recognition scores.

[JASA p. 2469](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=3) explicitly reuses the earlier standard-condition results with the same eight listeners, including two authors. That comparison cannot count as independent replication. The later paper gives 100 Hz for preemphasis and allows two sampling rates. Changes in new experiments are possible. Section I.C states eight vowels yet lists twelve example words, leaving the tested inventory uncertain.

[JASA experiment II](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=5) reports sentence performance below 10% for the two extreme mismatches. [Experiment III](https://cpb-us-e2.wpmucdn.com/faculty.sites.uci.edu/dist/6/480/files/2015/08/1998-Shannon-Zeng-Wygonski-JASA.pdf#page=6) reports a decline from 80% to 10% after a 1 kHz carrier shift. These results reinforce the importance of frequency placement.

The most informative checks would match each session to the processing code or archived stimuli, then compare filter responses and rectification modes. A second check would match anonymized condition scores to list assignments, key-word rules, transformations, confusion matrices and the original statistical output. The reporting inconsistencies alone cannot establish what was implemented or why the accounts differ.
