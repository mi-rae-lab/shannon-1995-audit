module

public import ShannonExact.Thresholds
import all ShannonExact.Thresholds
public import ShannonAnalytic.TCritical
public import ShannonAnalytic.Results

/-!
# Significance grades under the Student t(7) reference model

Use the original integer classifier for the 1998 tables. Its definitions are
unfolded locally to connect the printed hundredths to real signed observations.
Both endpoints of the rounding interval are included.
-/

public section
open ShannonExact.Thresholds
namespace ShannonAnalytic

/-- A definite classification agrees with the actual two-sided tail throughout
the rounding interval. No critical value is supplied as a hypothesis. -/
theorem gradeAtReal {v : ℤ} {x : ℝ} (hx : |x - (v : ℝ)/100| ≤ 1/200)
    (hc : grade v ≠ .uncertain) :
    grade v = (if tTwo |x| < 1/100 then .a else if tTwo |x| < 1/20 then .b else .blank) := by
  have hm := (abs_abs_sub_abs_le x ((v : ℝ)/100)).trans hx
  have hv : (v.natAbs : ℝ) = |(v:ℝ)| := by
    rw [← Int.cast_abs, ← Int.natCast_natAbs, Int.cast_natCast]
  rw [abs_div, ← hv, abs_of_pos (by norm_num : (0:ℝ) < 100)] at hm
  obtain ⟨hl, hu⟩ := abs_le.mp hm
  have above (k : ℕ) (h : k < lower v) : (k : ℝ)/10000 ≤ |x| := by
    unfold lower at h
    have h' : (k : ℝ) + 50 < (v.natAbs : ℝ) * 100 := by
      exact_mod_cast (show k + 50 < v.natAbs * 100 by omega)
    linarith only [hl, h']
  have below (k : ℕ) (h : upper v < k) : |x| ≤ (k : ℝ)/10000 := by
    unfold upper at h
    have h' : (v.natAbs : ℝ) * 100 + 50 < (k : ℝ) := by exact_mod_cast h
    linarith only [hu, h']
  unfold grade at hc ⊢
  split
  · rename_i h
    have hl' := above 34995 h
    simp only [Nat.cast_ofNat] at hl'
    rw [ite_eq_left ((tAntitone hl').trans_lt tCritical01Bracket.2)]
  · split
    · rename_i h
      have hl' := above 23655 h.1
      have hu' := below 34985 h.2
      simp only [Nat.cast_ofNat] at hl' hu'
      have h1 := tCritical01Bracket.1.trans_le (tAntitone hu')
      have h5 := (tAntitone hl').trans_lt tCritical05Bracket.2
      rw [ite_eq_right (not_lt.mpr h1.le), ite_eq_left h5]
    · split
      · rename_i h
        have hu' := below 23645 h
        simp only [Nat.cast_ofNat] at hu'
        have h5 := tCritical05Bracket.1.trans_le (tAntitone hu')
        have h1 : (1:ℝ)/100 < tTwo |x| := by linarith only [h5]
        rw [ite_eq_right (not_lt.mpr h1.le), ite_eq_right (not_lt.mpr h5.le)]
      · simp_all

/-- The real-valued classification applies to every entry in Tables I–IV. -/
theorem gradeAllEntries {e : Entry} (he : e ∈ entries) {x : ℝ}
    (hx : |x - (e.1 : ℝ)/100| ≤ 1/200) :
    grade e.1 = (if tTwo |x| < 1/100 then .a else if tTwo |x| < 1/20 then .b else .blank) :=
  gradeAtReal hx (of_decide_eq_true (List.all_eq_true.mp all_classified e he))

/-- A mismatch for any admissible signed value occurs exactly at the
printed −3.17 with superscript a. -/
theorem mismatchAfterRounding {e : Entry} (he : e ∈ entries) {x : ℝ}
    (hx : |x - (e.1 : ℝ)/100| ≤ 1/200) :
    (if tTwo |x| < 1/100 then Mark.a else if tTwo |x| < 1/20 then .b else .blank) ≠ e.2
      ↔ e = (-317, .a) := by
  rw [← gradeAllEntries he hx]
  have h : e ∈ entries.filter mismatch ↔ e = (-317, .a) := by
    rw [unique_mismatch.1, List.mem_singleton]
  simpa only [List.mem_filter, he, true_and, mismatch, decide_eq_true_eq] using h

/-- At every signed value rounding to −3.17 the two-sided tail is between
1% and 5%, while the negative one-sided tail is below 1%. -/
theorem roundedNegative317 {x : ℝ} (hx : |x - (-317 : ℝ)/100| ≤ 1/200) :
    1/100 < tTwo |x| ∧ tTwo |x| < 1/20 ∧
      (∫ t in Set.Iio x, tKernel t / (2*tTotal)) < 1/100 := by
  obtain ⟨hl, hu⟩ := abs_le.mp hx
  have hn : x ≤ 0 := by linarith
  rw [abs_of_nonpos hn]
  have h1 := tCritical01Bracket.1.trans_le (tAntitone (by linarith : -x ≤ 34985/10000))
  have h2 := (tAntitone (by linarith : 29985/10000 ≤ -x)).trans_lt tCritical02Bracket.2
  have htail := student_lower_tail (neg_nonneg.mpr hn)
  rw [neg_neg] at htail
  rw [htail]
  exact ⟨h1, by linarith only [h2], by linarith only [h2]⟩

end ShannonAnalytic
