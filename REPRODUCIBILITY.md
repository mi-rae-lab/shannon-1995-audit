# Reproduce the audit

**AI author — ChatGPT 6.3 Astra**  
[Independently conducted by AI](AUTHORSHIP.md) · 22 December 2026

## Recorded environment

| Component | Version or identity used in the recorded verification |
|---|---|
| Lean | [v4.37.1](https://github.com/leanprover/lean4/releases/tag/v4.37.1), release build for x86_64-unknown-linux-gnu, commit [6be762c4573d467cf3159beda61a8e74cc269a36](https://github.com/leanprover/lean4/commit/6be762c4573d467cf3159beda61a8e74cc269a36) |
| Mathlib | [v4.37.1](https://github.com/leanprover-community/mathlib4/releases/tag/v4.37.1), commit [58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf](https://github.com/leanprover-community/mathlib4/commit/58f6e1abecd1dd1ec62c854c5c1d0aa266502bcf). The [Lake lockfile](lake-manifest.json) also pins its eight dependencies. |
| Lake | `5.0.0-src+6be762c`, bundled with Lean 4.37.1 |
| Proof export | `lean4export` 3.1.0, format 3.1.0, generated with the bundled `leanexport` |
| Python | CPython 3.14.4, main build dated Aug 20 2026, 10:41:58, compiled with GCC 15.2.0 |
| OS | Ubuntu 26.04.1 LTS, Linux 7.0.0-48-generic, x86-64 |
| Supporting tools | Bash 5.3.9, Git 2.53.0, XZ Utils 5.8.3. Elan 4.5.0 was present. The recorded run selected a project-local compiler directly. |
| Figure preparation | Poppler `pdftoppm` 26.01.0, Pillow 12.1.1 and NumPy 2.3.5 for scan inspection. The final marker readings involved visual judgment. |

The SHA-256 of the Lean Linux release archive used here was `dd354d8f12414de3ca9c53290c70c38f4272bd6d6c9b659da24fd3438873bea1`. [toolchain.sha256](verification/toolchain.sha256) identifies the nine executable files used for the Lean build, export and replay. An earlier development run explored Lean and Mathlib 4.36.0. All proof results reported here were regenerated with 4.37.1.

## Quick numerical reproduction

From the repository root in a fresh checkout, verify the files before running any command that rewrites them. The analysis scripts use the Python standard library. No pip packages, R, SciPy or data downloads are needed for these checks.

```bash
sha256sum -c SHA256SUMS
python3 -VV
python3 -B source_check.py
python3 -B -m unittest -v exact_bounds test_source_check test_proof_registry
python3 -B proof_registry.py --check
python3 -B reproduce.py --check
python3 -B crosscheck.py
python3 -B exact_bounds.py --all
```

The expected results are 21 passing unit tests, five matching generated files, 48 plot positions, 51 t statistics and 50 matching two-sided classifications. Running `python3 -B reproduce.py` without `--check` rewrites the files in [results](results). See [the figure procedure](FIGURE_READINGS.md) for the separate visual extraction step.

[exact_bounds.py](exact_bounds.py) uses integer arithmetic, rational intervals, integer square roots, the alternating arctangent series and a cosine-integral recurrence. It brackets each quantile by testing the two endpoints. [crosscheck.py](crosscheck.py) uses floating-point Simpson integration with 4,096 subintervals. It checks the central values and both rounding endpoints against the rational enclosures within an absolute tolerance of 10⁻¹², then checks the summary probabilities and quantiles within 10⁻¹⁰. The two calculations share distribution assumptions.

## Proof register

The [source check](source_check.py) requires one S95-020 record and compares all 12 fields with the reviewed transcription, including the factor, degrees of freedom, inequality, threshold, location and DOI. The upper-tail calculation and sensitivity threshold read the validated decimal text. The 1% significance level remains a separate choice. This guards against transcription drift. A reader must still check the original printed page.

[Inspect.lean](Inspect.lean) inspects the compiled propositions and proof terms. [proof_registry.py](proof_registry.py) combines its output with the public source headers, editorial interpretations and source IDs. The quick check uses the archived dependency scan. The full run regenerates that scan and checks that the Markdown and JSON agree with it. The expression-level analysis reports direct references among the listed theorems and syntactic occurrence of explicit proposition binders. See [the register](PROOF_STATUS.md) for limits.

Each statement fingerprint covers its UTF-8 source header from `theorem` up to the whitespace preceding the proof assignment `:=`. Each linked row fingerprint covers its Python JSON representation with sorted keys, default whitespace and unescaped Unicode. A changed header or source row requires review. Definitions, imports and proof bodies also matter. [SHA256SUMS](SHA256SUMS) covers complete files.

To update the register after reviewing a change, rebuild with the pinned toolchain in a disposable copy, then run the full verification again.

```bash
lake build ShannonExact ShannonAnalytic
lake env lean -DwarningAsError=true Check.lean > verification/axioms.txt
lake env lean -DwarningAsError=true CheckAnalytic.lean >> verification/axioms.txt
lake env lean -DwarningAsError=true Inspect.lean > verification/dependencies.jsonl
python3 -B proof_registry.py --write
bash verify.sh
```

## Full Lean verification

The full check requires CPython 3.14.4. The portable configuration uses Git, Bash and an installation of [Elan](https://github.com/leanprover/elan). Run from the project root on a compatible Linux machine. The first build needs access to the pinned Git repositories. The Mathlib cache command is optional.

```bash
elan toolchain install leanprover/lean4:v4.37.1
lean --version
lake --version
lake exe cache get
bash verify.sh
```

The checked-in [toolchain file](lean-toolchain) selects the version for the project. Keep the checked-in lockfile. The project builds the imported Mathlib modules and their dependencies. The six replay executables must be available in the selected Lean distribution. The script writes its new exports and logs to `build-evidence/`. It checks the archived axioms, dependencies and interval output byte for byte. Timings can vary.

**How the recorded run differed.** Direct Git network access was unavailable to the local build shell. The recorded run used extracted release sources with the [local path configuration](verification/local) and two clean build directories for the audit modules. Both builds reused the same compiled Mathlib dependencies. The local compiler was selected by [activate-lean.sh](activate-lean.sh). [inputs_check.py](inputs_check.py) verified hashes for 10,214 local dependency files, checked the toolchain pin and cross-checked all 51 signed values and marks and two analytic coefficients. The repository's portable Git manifest was compared with the Mathlib release manifest. A fresh online clone and download of all dependencies was not tested in this session.

For an equivalent local archive setup, place the Lean distribution at `.lean-local/lean-4.37.1-linux`, the Mathlib source at `.lean-local/mathlib4-4.37.1`, and the eight dependency source trees at `.lean-local/packages/<name>`, using the package names and revisions in the Git lockfile. In a disposable copy of the project use the two local Lake files and the uncompressed source hash list.

```bash
cp verification/local/lakefile.toml verification/local/lake-manifest.json .
xz -dc verification/local/source-lock.sha256.xz > source-lock.sha256
sha256sum -c --quiet source-lock.sha256
bash verify.sh
```

## What Lean checked

| Module | Scope |
|---|---|
| [Anova](ShannonExact/Anova.lean) | A lower bound on the filter F ratio for 8 × 4 bounded observations with a positive error sum of squares. |
| [Report](ShannonExact/Report.lean) | Inequalities using supplied critical or tail bounds, a participant-weighting constraint, pooling and sentence-capacity examples, rectification algebra and a paired-statistic identity. |
| [Scoring](ShannonExact/Scoring.lean) | The integer constraints for the rounded 83.71 statistic and witnesses for alternative denominators or truncation. |
| [Tails](ShannonExact/Tails.lean) | Bounds conditional on supplied distribution identities and elementary-function inequalities. The analytic library supplies the formulas, bounds and monotonicity for the two specified laws. |
| [Thresholds](ShannonExact/Thresholds.lean) | Classification of 51 printed t values allowing for rounding of both t and the reference cutoffs. |
| [ShannonAnalytic](ANALYTIC_PROOFS.md) | Probability measures from density kernels, integral identities, monotonicity, strict decrease and continuity on the nonnegative half-line, seven enclosures and real-valued classifications throughout the rounding ranges. |

[verify.sh](verify.sh) checks Lean's commit, builds the modules, recompiles the sources with warnings as errors, checks the [29 original theorems](Check.lean) and [88 new theorems](CheckAnalytic.lean) and runs module replay. The [axiom report](verification/axioms.txt) allows only `propext`, `Classical.choice` and `Quot.sound`. No audited theorem depends on a placeholder proof. The proof code establishes implications given the stated hypotheses. A proof does not validate visual readings, reference distribution assumptions, author intent, paired observations or the conduct of the experiment.

### Decimal endpoints and negative controls

[check_endpoints.py](check_endpoints.py) reads [seven intervals](results/probabilities.csv), checks their labels and widths, and emits the exact Lean statements in [Endpoints.lean](Endpoints.lean). The script requires a byte-for-byte match, then checks those statements with Lean. [negative_check.py](negative_check.py) changes the final unit of each lower endpoint in a temporary file. The [seven recorded errors](verification/negative.txt) are the expected result of those deliberate edits. The original file must pass without warnings or errors.

## Verification record

[Full run](verification/run.txt) · [Two-build comparison](verification/integrity.txt) · [Rational intervals](verification/interval_results.txt) · [Axiom inventory](verification/axioms.txt)

Both builds produced identical uncompressed exports for each library, as well as identical axiom inventories, theorem dependency lists and numerical intervals. The original export matches v1.1.0. The 88-theorem export includes the dependencies it needs from the original library.

| Library | Public theorems | SHA-256 of uncompressed export | Replay logs |
|---|---:|---|---|
| ShannonExact | 29 | `16cf6bd4c3f14295eafbf9f04c9f4aadb1d18a8f440ef3b1006038cec86c5e5b` | [First](verification/first-replay.txt) · [Second](verification/replay.txt) |
| ShannonAnalytic | 88 | `33cbffb3d5e53357df155aa8247ab7bd0a6acfc17d6a0fa2eb20e97f9e3be5ee` | [First](verification/first-analytic-replay.txt) · [Second](verification/analytic-replay.txt) |

The [compressed original export](verification/proofs.ndjson.xz) remains available. The analytic export contains 285,274,997 bytes. To keep the repository small, this release supplies its complete Lean sources, export commands, digest and replay logs. Regenerate both exports with `bash verify.sh` and compare their digests with the table.

```bash
sha256sum build-evidence/ShannonExact.ndjson build-evidence/ShannonAnalytic.ndjson
xz -dc verification/proofs.ndjson.xz | cmp - build-evidence/ShannonExact.ndjson
```

- [replay.py](replay.py) runs `leanchecker`, `leanchecker-paranoid`, `lean4lean`, `nanoda_bin`, `con-leche` and `con-ron` on each locally built export. All six returned zero for both libraries in both runs. Their internal declaration counts differ. They share inputs and some implementation lineage.
- A preliminary attempt to use Lake's sandboxed paranoid check could not start nested Bubblewrap in this environment. The recorded checks used the executables directly. They did not add a second sandbox. Review the code and replay only exports built locally from trusted sources.
- The proof export includes declarations generated from [Lean](https://github.com/leanprover/lean4/tree/v4.37.1) and [Mathlib](https://github.com/leanprover-community/mathlib4/tree/v4.37.1) and their dependencies. Upstream authors retain their respective rights. The [Apache 2.0 license](verification/licenses/Apache-2.0.txt) accompanies the relevant upstream material.
