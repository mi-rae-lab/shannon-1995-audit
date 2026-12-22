"""Render the public theorem inventory from reviewed notes and Lean output."""
import argparse
import csv
from hashlib import sha256
import json
from pathlib import Path
import re

from source_check import read_filter_boundary

ROOT = Path(__file__).resolve().parent
VERSION = "1.2.0"
PREFIX = "ShannonExact."
ANALYTIC = "ShannonAnalytic."
VERIFIED = "Verified"
CONDITIONAL = "Conditionally Verified"

# Interpretation and source links are editorial judgments. Inspect.lean supplies
# the proposition binders and direct references, independently of these notes.
MODEL = "S95-002 S95-004 S95-047 S95-048"
FILTER = "S95-020"
SCORING = "J98-004 J98-025 J98-027"
MARKS = "J98-004 J98-027"
NOTES = {
    "Anova.center_le": ("", "Centering at the mean minimizes the sum of squared deviations.", "Positive sample size."),
    "Anova.residual_eq": ("S95-002 S95-004", "Row centering followed by column centering equals double centering.", "Any 8 × 4 array."),
    "Anova.ssError_le": (MODEL, "The error sum of squares is at most 8.", "All 32 proportions lie in [0, 1]."),
    "Anova.four_lower": ("", "A four-term sum of squares bounds the pooled contrast.", "Algebraic inequality for five scalars."),
    "Anova.ssFilter_ge": (MODEL, "Filter sum of squares is at least 6δ².", "δ contrasts three equally weighted columns against column zero."),
    "Anova.f_lower": (MODEL, "F is at least 21δ²/4.", "Bounded cells, positive residual variation and the defined 3,21 ratio."),
    "Anova.necessary": (MODEL + " " + FILTER, "δ² < 1/525 and the absolute gap is below 4.37 percentage points.", "Bounded cells, positive residual variation and model F < 0.01."),
    "Report.printed_F_cannot_reject": (FILTER, "F is below the critical cutoff.", "F < 0.01 and c ≥ 4.8735. The analytic extension proves the cutoff bracket for the reference law."),
    "Report.upper_tail_bound": (FILTER, "The tail is at least 0.99858396 and exceeds 0.01.", "Nonnegative F < 0.01, decreasing or flat tail, and a supplied lower bound at 0.01. Tails.f_nonrejection derives that bound."),
    "Report.other_six": ("J98-004 J98-007 J98-028", "Bounds the mean of the other six given the overall mean.", "Equal listener weights and two scores at most 100. The 85 and 90 thresholds are hypothetical."),
    "Report.pooling_example": ("S95-047 S95-051", "Two triples average 86 with last entries 88 and 90.", "Synthetic example of non-uniqueness. No study score is recovered."),
    "Report.sentence_capacity": ("S95-005 S95-044 S95-045", "16 × 24 ≤ 48 × 12.", "Hypothetical per-condition demand versus inventory. Actual list allocation is unknown."),
    "Report.rectification": ("S95-006 S95-030 J98-001 J98-002 J98-013", "Twice the positive part minus absolute value equals the input.", "Pointwise before filtering. No claim about study waveforms."),
    "Report.paired_reduction": (SCORING, "D > 0 and squared t times D equals 7S².", "Eight pairs, positive centered sum of squares and the stated paired-statistic equations."),
    "Scoring.rounded_unique": (SCORING, "The only possible (S,D) is (620,384).", "S ≤ 800, dispersion congruence and half-up rounding to 83.71. Positivity is declared separately."),
    "Scoring.rounding_witness": (SCORING, "A synthetic vector realizes (620,384) with rounding.", "Eight differences capped at 100. No unique observed vector follows."),
    "Scoring.truncation_witness": (SCORING, "Truncation permits a mean difference of 89.5.", "Synthetic vector with truncation to two decimals."),
    "Scoring.denominator_witness": (SCORING, "A different denominator permits a gap between 91.23 and 91.24 points.", "Synthetic 204-word scoring example."),
    "Scoring.signed_rounded_unique": (SCORING, "Signed differences force absolute sum 620 and D = 384.", "Eight integers in [−100,100], positive D, dispersion equation and nearest rounding. The absolute difference of means is 77.5."),
    "Tails.f_boundary": (FILTER, "At 0.01 the tail lies strictly between 0.9985839 and 0.9985840.", "Square-root equation, π and arctangent bounds and a supplied F survival identity."),
    "Tails.f_nonrejection": (FILTER, "A literal nonnegative F < 0.01 forces tail ≥ 0.99858396, excluding 1% significance.", "The F survival identity, monotonicity, y ≥ 0, 700y² = 1, π ≥ 3.14159265 and an upper bound on arctan. No numerical tail premise."),
    "Tails.t_boundary": (MARKS, "At magnitude 3.17 the two-sided tail lies between 0.015 and 0.016 and half is below 0.01.", "Exact printed magnitude, auxiliary equations, elementary bounds and the t(7) identity. Tail choice unknown."),
    "Thresholds.table_sizes": (MARKS, "The four lists contain 9, 12, 15 and 15 entries, 51 total.", "Lengths of encoded lists."),
    "Thresholds.all_classified": (MARKS, "No encoded entry has an ambiguous interval grade.", "Fixed two-sided cutoff intervals."),
    "Thresholds.fifty_matches": (MARKS, "50 of 51 encoded marks match the calculated grade.", "Fixed unadjusted two-sided rule."),
    "Thresholds.unique_mismatch": (MARKS, "The only mismatch is −3.17 in Table II, vowels, column 4.", "The calculated 5%-only category is internal to the grading rule."),
    "Thresholds.negative_tail": (MARKS, "−3.17 clears the one-sided 1% cutoff but misses the two-sided 1% cutoff.", "Fixed rounding endpoints. Direction would need advance specification."),
    "Thresholds.grade_sound": (MARKS, "The grade agrees with comparisons throughout the rational input ranges.", "Positive scale, magnitude and critical values inside the stated intervals and unambiguous grade."),
    "Thresholds.negative_tail_sound": (MARKS, "The signed value lies below the negative critical point throughout the intervals.", "Positive scale, signed value and lower-tail cutoff in their stated ranges."),
}

# These laws are defined by their density kernels. The links identify the
# application of a lemma, even if the lemma itself holds more generally.
F_RESULTS = {
    "atanF": "Specializes the arctangent bounds to the nonnegative root of 700y² = 1.",
    "fCriticalBracket": "The upper tail crosses 1% between 4.8735 and 4.8745.",
    "fCriticalRounding": "Any 1% critical value lies strictly inside that rounding interval.",
    "printedBelowCritical": "Any F below 0.01 lies below every 1% upper-tail cutoff.",
    "fKernel_continuousOn": "The F kernel is continuous on the nonnegative half-line.",
    "fMass_subst": "Substituting 7y² expresses the mass as an integral of a rational function for y ≥ 0.",
    "fMass_mono": "The integrated F kernel is nondecreasing for nonnegative arguments.",
    "fTotal_pos": "The proposed normalizing constant is positive.",
    "fKernel_nonneg": "The kernel is nonnegative on its support.",
    "fMass_formula": "The integral up to 7y² is 14√7 times J₁₀ − J₁₁ for y ≥ 0.",
    "fMass_limit": "The finite integral tends to the proposed total at infinity.",
    "fIntegral": "The positive half-line integral exists and equals fTotal.",
    "fProbability": "The normalized kernel defines a probability measure.",
    "fAntitone": "The upper-tail probability is nonincreasing on the real line.",
    "fTail_eq": "For x ≥ 0 the tail equals one minus the normalized integral up to x.",
    "fClosed": "Expresses the complementary probability at 7y² through J₁₀ − J₁₁ for y ≥ 0.",
    "fPrecise": "The upper tail at 0.01 lies strictly between 0.99858396016493309182 and 0.99858396016493309183.",
    "printedTailPrecise": "At any argument below 0.01 the tail exceeds 0.99858396016493309182.",
    "primitiveF": "The transformed F integral is J₁₀ − J₁₁.",
    "weightF": "The difference of the two recurrence weights equals 4199/524288.",
    "f_coefficient": "Derives the rational coefficient of y when y² = 1/700.",
    "fTail_continuousOn": "The tail is continuous on the nonnegative half-line.",
    "fTail_strictAntiOn": "The tail decreases strictly on the nonnegative half-line.",
    "uniqueFCritical": "There is exactly one nonnegative cutoff with upper tail 1%.",
    "fIdentity": "Derives the boundary formula for the nonnegative root of 700y² = 1.",
    "fBoundary": "The reference tail at 0.01 is between 0.9985839 and 0.9985840.",
    "fNonrejection": "For 0 ≤ F < 0.01 the tail is at least 0.99858396 and exceeds 0.01.",
    "sharpBracket": "The 1% tail lies strictly between the probabilities at 4.874046197000 and 4.874046197001.",
    "sharpCritical": "Exactly one 1% cutoff lies in that open interval of width 10⁻¹².",
    "literalF": "For 0 ≤ x < 0.01 the mass above x exceeds 0.99858396016493309182, ruling out upper-tail rejection at 1%.",
}

T_RESULTS = {
    "atanT": "Bounds arctangent between the cubic and linear polynomials on nonnegative inputs.",
    "tKernel_continuous": "The t kernel is continuous on the real line.",
    "tMass_subst": "Substituting √7 y expresses the signed integral from zero through a rational integrand.",
    "tMass_mono": "The integrated kernel is nondecreasing on the nonnegative half-line.",
    "gradeAtReal": "A definite integer grade agrees with the two-sided probability rule within ±0.005.",
    "gradeAllEntries": "The two-sided rule agrees with the integer classifier throughout each of the 51 rounding intervals.",
    "mismatchAfterRounding": "Only −3.17 marked a disagrees with the unadjusted two-sided rule, even allowing ±0.005.",
    "roundedNegative317": "Throughout [−3.175, −3.165], the two-sided tail lies between 1% and 5% and the lower tail is below 1%.",
    "tTotal_pos": "The normalizing constant for the positive half-line is positive.",
    "tKernel_nonneg": "The kernel is nonnegative on the positive half-line and at zero.",
    "tMass_formula": "The integral from zero to √7 y equals √7 times J₃.",
    "tMass_limit": "The finite integral tends to the proposed positive half-line mass at infinity.",
    "tIntegral": "The positive half-line integral exists and equals tTotal.",
    "absTProbability": "The normalized positive half-line kernel defines a probability measure for the magnitude.",
    "tAntitone": "The upper tail of the magnitude is nonincreasing on the real line.",
    "tTwo_eq": "For x ≥ 0 the magnitude tail equals one minus the normalized integral up to x.",
    "tClosed": "Expresses the complement of the magnitude tail at √7 y through J₃ for y ≥ 0.",
    "tPrecise": "The two-sided probability at magnitude 3.17 lies between 0.01570784889630611244 and 0.01570784889630611245.",
    "primitiveT": "The transformed t integral is J₃.",
    "weightT": "The third recurrence weight equals 5/16.",
    "t_coefficient": "Derives the rational coefficient of y when y² = 100489/70000.",
    "student_mass": "The normalized signed density integrates to one on the real line.",
    "student_two_sided": "For x ≥ 0 the two open tails beyond ±x have combined mass tTwo x.",
    "student_lower_tail": "For x ≥ 0 the mass below −x equals half the magnitude tail at x.",
    "tIdentity": "Derives the boundary formula at magnitude 3.17 given 70000y² = 100489 and y ≥ 1.",
    "tBoundary": "At 3.17 the magnitude tail lies between 0.015 and 0.016 and half is below 0.01.",
    "tKernel_tail_symmetry": "Opposite half-line integrals coincide by symmetry.",
    "tKernel_integrable": "Integrability on the positive half-line implies integrability on the entire line.",
    "tKernel_total": "The full integral doubles the positive half-line integral under integrability.",
    "tKernel_two_tails": "For x ≥ 0 the two tails have twice the upper-tail mass under integrability.",
    "tSharp05Bracket": "Brackets the 5% two-sided crossing to width 10⁻¹².",
    "tCritical05Bracket": "Brackets the 5% two-sided crossing between 2.3645 and 2.3655.",
    "tSharp01Bracket": "Brackets the 1% two-sided crossing to width 10⁻¹².",
    "tCritical01Bracket": "Brackets the 1% two-sided crossing between 3.4985 and 3.4995.",
    "tSharp02Bracket": "Brackets the 2% two-sided crossing to width 10⁻¹².",
    "tCritical02Bracket": "Brackets the 2% two-sided crossing between 2.9975 and 2.9985.",
    "tTwo_continuousOn": "The magnitude tail is continuous on the nonnegative half-line.",
    "tTwo_strictAntiOn": "The magnitude tail decreases strictly on the nonnegative half-line.",
    "tUnique": "A strict probability bracket with ordered nonnegative endpoints contains exactly one crossing.",
    "tLowerPrecise": "At −3.17 the lower tail lies between 0.00785392444815305622 and 0.00785392444815305623.",
    "uniqueT05": "The unique two-sided 5% crossing in the bracket lies between 2.364624251592 and 2.364624251593.",
    "uniqueT01": "The unique two-sided 1% crossing in the bracket lies between 3.499483297350 and 3.499483297351.",
    "uniqueTOneSided01": "The unique one-sided 1% crossing in the positive bracket lies between 2.997951566868 and 2.997951566869.",
}

GENERAL_RESULTS = {
    "atanBounds": "Bounds arctangent by degree-three and degree-five polynomials on nonnegative inputs.",
    "atanShiftBelow": "Rewrites arctangent as π/4 minus a shifted arctangent for y ≥ 0.",
    "atanShift": "Rewrites arctangent as π/4 plus a shifted arctangent for y ≥ 1.",
    "total_of_limit": "Continuity, nonnegativity and a finite integral limit give the integral on the positive half-line.",
    "tail_split": "Splits the positive half-line integral at a nonnegative point under integrability.",
    "normalize_kernel": "Dividing a nonnegative integrable kernel by its positive mass gives a density of total mass one.",
    "normalized_tail": "The normalized upper integral is one minus the normalized integral up to a nonnegative cutoff.",
    "kernelMeasure_isProbability": "An integrable nonnegative kernel with positive total gives a probability measure after normalization.",
    "kernelMeasure_tail": "Identifies the mass above a nonnegative point with the integral of the scaled kernel.",
    "kernelMeasure_tail_antitone": "Upper-ray masses are nonincreasing for a probability measure constructed from the kernel.",
    "atanPrecise": "Bounds arctangent by degree-19 and degree-21 polynomials for nonnegative inputs.",
    "J_zero": "Every primitive in the recurrence vanishes at zero.",
    "J_deriv": "The derivative of Jₙ is (1 + x²)⁻⁽ⁿ⁺¹⁾.",
    "vanishing": "The rational remainder in the recurrence tends to zero at positive infinity.",
    "J_limit": "At positive infinity Jₙ tends to its recurrence weight times π/2.",
}

ALL_NOTES = {PREFIX + key: value for key, value in NOTES.items()}
for summaries, ids, scope in [
    (F_RESULTS, FILTER, "F(3,21) reference calculation."),
    (T_RESULTS, MARKS, "1998 t(7) reference calculation."),
    (GENERAL_RESULTS, "", "Auxiliary mathematical result."),
]:
    for short_name, summary in summaries.items():
        if ANALYTIC + short_name in ALL_NOTES:
            raise ValueError(f"Duplicate analytic note for {short_name}")
        ALL_NOTES[ANALYTIC + short_name] = (ids, summary, scope)


# These are assessments of evidence, separate from theorems about exact inputs.
FINDINGS = [
    ("S95-020", CONDITIONAL, "Printed F inequality conflicts with conventional upper-tail significance.", ["Report.printed_F_cannot_reject", "Tails.f_nonrejection", ANALYTIC + "literalF", ANALYTIC + "sharpCritical"]),
    ("S95-020", VERIFIED, "Lean proves a strict interval of width 10⁻²⁰ for the F(3,21) upper tail at 0.01. Python checks the same endpoints. The observed p-value remains unknown.", [ANALYTIC + "fPrecise"]),
    ("S95-020", "Requires Original Data", "Observed F and p require the original output or a documented reanalysis.", []),
    ("S95-051", "Unresolved", "An individual cutoff score cannot be recovered from the pooled marker.", ["Report.pooling_example"]),
    ("S95-006", "Unresolved", "The operation used on the actual stimuli remains unknown.", ["Report.rectification"]),
    ("J98-028", "Unresolved", "The baseline is described as reused. The underlying observations cannot be matched here.", []),
    ("J98-027", CONDITIONAL, "For all 51 entries within ±0.005 the only disagreement under the unadjusted two-sided t(7) rule is −3.17 marked a. The lower-tail rule supports that mark. The historical test direction is unknown.", ["Thresholds.unique_mismatch", ANALYTIC + "mismatchAfterRounding", ANALYTIC + "roundedNegative317", ANALYTIC + "tPrecise", ANALYTIC + "tLowerPrecise"]),
    ("J98-025", CONDITIONAL, "The 83.71 constraint depends on scoring and rounding.", ["Scoring.signed_rounded_unique", "Scoring.denominator_witness"]),
]


def digest(text):
    return sha256(text.encode("utf-8")).hexdigest()


def require(condition, message):
    if not condition:
        raise ValueError(message)


def signatures(root):
    """Read the project's public theorem headers, excluding private helpers."""
    result = {}
    paths = sorted((root / "ShannonExact").glob("*.lean"))
    paths.extend(sorted((root / "ShannonAnalytic").glob("*.lean")))
    for path in [*paths, root / "ShannonAnalytic.lean"]:
        prefix = PREFIX + path.stem + "." if path.parent.name == "ShannonExact" else ANALYTIC
        source = path.read_text(encoding="utf-8")
        for m in re.finditer(r"^theorem (\w+)\b.*?(?=\s+:=)", source, re.M | re.S):
            name = prefix + m[1]
            require(name not in result, f"Duplicate public theorem {name}")
            start = 1 + source.count("\n", 0, m.start())
            result[name] = (path.relative_to(root).as_posix(), start, m[0])
    return result


def inventory(root=ROOT):
    read_filter_boundary(root / "data/study_parameters.csv")
    with (root / "data/study_parameters.csv").open(encoding="utf-8", newline="") as stream:
        rows = list(csv.DictReader(stream))
    by_id = {r["id"]: r for r in rows}
    require(len(by_id) == len(rows), "Duplicate source ID")
    public = signatures(root)
    names = []
    for file, prefix, count in [("Check.lean", PREFIX, 29), ("CheckAnalytic.lean", ANALYTIC, 88)]:
        listed = re.findall(r"^#print axioms (\S+)", (root / file).read_text(), re.M)
        expected = {k for k in ALL_NOTES if k.startswith(prefix)}
        require(len(listed) == count and set(listed) == expected, f"{file} inventory mismatch")
        names.extend(listed)
    require(len(names) == len(set(names)) == len(public) == 117 and set(names) == set(public),
            "Missing or unlisted theorem")
    records = [json.loads(line) for line in
               (root / "verification/dependencies.jsonl").read_text().splitlines()]
    require([r["name"] for r in records] == names, "Rebuild the Lean dependency record")
    for r in records:
        name = r["name"]
        path, line, header = public[name]
        keys, result, limits = ALL_NOTES[name]
        ids = keys.split()
        require(set(ids) <= by_id.keys(), f"Missing parameter for {name}")
        require(set(r["direct_dependencies"]) <= public.keys(), f"Unknown dependency for {name}")
        expected = re.findall(r"\((_?h\w*)\s*:", header)
        require([p["name"] for p in r["hypotheses"]] == expected, f"Binder mismatch in {name}")
        r.update(status=CONDITIONAL if expected else VERIFIED,
                 source=path + f"#L{line}", statement=header, statement_sha256=digest(header),
                 source_ids=ids, result=result, scope=limits)
    findings = []
    for key, status, assessment, refs in FINDINGS:
        links = [n if n.startswith(ANALYTIC) else PREFIX + n for n in refs]
        require(key in by_id and set(links) <= public.keys(), f"Broken finding link for {key}")
        findings.append(dict(source_id=key, status=status, assessment=assessment, related_theorems=links))
    ids = sorted({k for r in records for k in r["source_ids"]} | {f[0] for f in FINDINGS})
    sources = {k: dict(doi=by_id[k]["doi"], page=by_id[k]["page"],
                       row_sha256=digest(json.dumps(by_id[k], sort_keys=True, ensure_ascii=False)))
               for k in ids}
    return dict(version=VERSION, lean="4.37.1", mathlib="v4.37.1", python="CPython 3.14.4",
                scope="Formal status concerns the written proposition only. Study interpretations require additional evidence.",
                source_table="data/study_parameters.csv", source_rows=sources,
                paired_table="data/jasa1998_transcription.csv",
                paired_table_sha256=sha256((root / "data/jasa1998_transcription.csv").read_bytes()).hexdigest(),
                findings=findings, theorems=records)


def markdown(data):
    records = data["theorems"]
    n = sum(r["status"] == VERIFIED for r in records)
    top = f"""# Proof status · v{data['version']}

**{len(records)} public Lean theorems** · {n} verified · {len(records)-n} conditionally verified  
[Machine-readable register](proof_status.json) · [Lean dependency scan](verification/dependencies.jsonl) · [Axioms](verification/axioms.txt) · [Study impact](IMPACT_ASSESSMENT.md)

**Verified** means the stated mathematical result has no additional explicit propositional premises. It can still concern a fixed transcription, a synthetic example or an abstract mathematical structure. **Conditionally Verified** means the theorem declares such premises. Both categories require kernel checking. Neither certifies the original observations.

## What the evidence supports

| Source ID | Status | Scope |
|---|---|---|"""
    lines = [top]
    for f in data["findings"]:
        lines.append(f"| {f['source_id']} | {f['status']} | {f['assessment']} |")
    lines.append("""
**Unresolved** indicates that the published information leaves alternatives open. **Requires Original Data** includes cases where the original statistical output would suffice. See the [source rows](data/study_parameters.csv), [1998 comparisons](data/jasa1998_transcription.csv) and [probability intervals](results/probabilities.csv).

## How to read the dependencies

For S95-020, `Tails.f_nonrejection` supplies the missing boundary estimate for `Report.upper_tail_bound` using a tail identity and elementary bounds. The analytic extension now proves the identity, the bounds and monotonicity for the normalized F(3,21) density. [`literalF`](ShannonAnalytic.lean) needs only 0 ≤ x and x < 0.01. Neither a tail probability nor a critical value is supplied to that theorem. The reference laws start from density definitions. Their applicability to the original observations is a separate question.

For the 1998 follow-up, [`mismatchAfterRounding`](ShannonAnalytic/Grades.lean) links the encoded grades to the two-sided t(7) probabilities. [Seven exact endpoint checks](Endpoints.lean) connect the archived decimals to the two laws. See the [statistical notes](STATISTICAL_NOTES.md) for the distinction between these reference calculations and the study claims.

[Inspect.lean](Inspect.lean) records explicit proposition binders and direct references among public theorems. An asterisk means that a binder does not occur in the applied proof term after beta reduction. Occurrence alone does not establish logical necessity. Private helpers, definitions, implicit type classes and imported results are outside this dependency list. The signed scoring theorem passes a positivity assumption to a lemma whose proof does not need that argument.

The JSON includes exact source headers and SHA-256 fingerprints. The source IDs provide study context. The links and interpretations were assigned by the AI reviewer. A source ID does not mean Lean read a study row. The approach adapts statement tracking and conditional verdicts from [She and Wang’s KAPPA preprint](https://arxiv.org/abs/2610.35596). This project uses its own code. See [how to regenerate and check the register](REPRODUCIBILITY.md#proof-register).""")
    module = None
    for r in records:
        short = r["name"].split(".")[-1]
        group = Path(r["source"].split("#")[0]).stem
        if r["name"].startswith(ANALYTIC):
            group = "Analytic · " + ("Principal results" if group == "ShannonAnalytic" else group)
        if group != module:
            module = group
            lines.extend(["", "## " + group, "",
                          "| Theorem | Status and premises | Result and scope | Direct dependencies |",
                          "|---|---|---|---|"])
        premises = ", ".join(p["name"]+("" if p["occurs"] else "*") for p in r["hypotheses"])
        status = r["status"] + (f" · `{premises}`" if premises else "")
        deps = ", ".join(d.removeprefix(PREFIX).removeprefix(ANALYTIC) for d in r["direct_dependencies"]) or "—"
        lines.append(f"| [{short}]({r['source']}) | {status} | {r['result']} {r['scope']} | {deps} |")
    return "\n".join(lines) + "\n"


def run(check, root=ROOT):
    data = inventory(root)
    outputs = {"proof_status.json": json.dumps(data, ensure_ascii=False, indent=2) + "\n",
               "PROOF_STATUS.md": markdown(data)}
    for filename, content in outputs.items():
        path = root / filename
        if check:
            require(path.read_bytes() == content.encode(), f"Stale {filename}. Review the change before regenerating.")
        else:
            path.write_bytes(content.encode())
    print(f"Matched {len(data['theorems'])} theorem headers, dependencies and {len(data['findings'])} evidence entries.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--check", action="store_true", help="Fail on an out-of-date register")
    mode.add_argument("--write", action="store_true", help="Regenerate after reviewing the changes")
    run(parser.parse_args().check)
