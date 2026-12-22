module

public import ShannonAnalytic.Precision

/-!
# Critical value brackets for the magnitude of Student t with seven degrees of freedom

For each endpoint c, compare c² with 7y² for a nearby rational y. The closed
form at √7 y only needs rational operations, π and arctan y. The two comparisons
for each rounding bin use interior points, so the endpoint conclusions follow
from antitonicity alone.
-/

public section
namespace ShannonAnalytic

private theorem leftEndpoint {c y p : ℝ} (hy : 0 ≤ y) (hsq : c^2 ≤ 7*y^2)
    (h : 2 * J 3 y / (5/16) < (1 - p) * Real.pi) : p < tTwo c := by
  have hle : c ≤ Real.sqrt 7 * y := by
    apply le_of_sq_le_sq _ (by positivity)
    rw [mul_pow, Real.sq_sqrt (by norm_num)]
    exact hsq
  rw [← tClosed hy] at h
  exact lt_of_lt_of_le (by linarith only [lt_of_mul_lt_mul_right h Real.pi_pos.le]) (tAntitone hle)

private theorem rightEndpoint {c y p : ℝ} (hc : 0 ≤ c) (hy : 0 ≤ y) (hsq : 7*y^2 ≤ c^2)
    (h : (1 - p) * Real.pi < 2 * J 3 y / (5/16)) : tTwo c < p := by
  have hle : Real.sqrt 7 * y ≤ c := by
    apply le_of_sq_le_sq _ hc
    rw [mul_pow, Real.sq_sqrt (by norm_num)]
    exact hsq
  rw [← tClosed hy] at h
  exact lt_of_le_of_lt (tAntitone hle) (by linarith only [lt_of_mul_lt_mul_right h Real.pi_pos.le])

set_option maxHeartbeats 3000000 in
theorem tSharp05Bracket :
    1/20 < tTwo (2364624251592/1000000000000) ∧ tTwo (2364624251593/1000000000000) < 1/20 := by
  constructor
  · refine leftEndpoint (y := 0.89374395911781) (by norm_num) (by norm_num) ?_
    have hs := atanShiftBelow (by norm_num : (0:ℝ) ≤ 0.89374395911781)
    have hb := (atanPrecise (by norm_num :
      (0:ℝ) ≤ (1 - 0.89374395911781) / (0.89374395911781 + 1))).1
    norm_num [J, a19] at hs hb ⊢
    linarith only [hs, hb, Real.pi_gt_d20]
  · refine rightEndpoint (y := 0.89374395911818) (by norm_num) (by norm_num) (by norm_num) ?_
    have hs := atanShiftBelow (by norm_num : (0:ℝ) ≤ 0.89374395911818)
    have hb := (atanPrecise (by norm_num :
      (0:ℝ) ≤ (1 - 0.89374395911818) / (0.89374395911818 + 1))).2
    norm_num [J, a19] at hs hb ⊢
    linarith only [hs, hb, Real.pi_lt_d20]

theorem tCritical05Bracket :
    1/20 < tTwo (23645/10000) ∧ tTwo (23655/10000) < 1/20 :=
  ⟨lt_of_lt_of_le tSharp05Bracket.1 (tAntitone (by norm_num)),
   lt_of_le_of_lt (tAntitone (by norm_num)) tSharp05Bracket.2⟩

set_option maxHeartbeats 3000000 in
theorem tSharp01Bracket :
    1/100 < tTwo (3499483297350/1000000000000) ∧ tTwo (3499483297351/1000000000000) < 1/100 := by
  constructor
  · refine leftEndpoint (y := 1.32268036028749) (by norm_num) (by norm_num) ?_
    have hs := atanShift (by norm_num : (1:ℝ) ≤ 1.32268036028749)
    have hb := (atanPrecise (by norm_num :
      (0:ℝ) ≤ (1.32268036028749 - 1) / (1.32268036028749 + 1))).2
    norm_num [J, a19] at hs hb ⊢
    linarith only [hs, hb, Real.pi_gt_d20]
  · refine rightEndpoint (y := 1.32268036028786) (by norm_num) (by norm_num) (by norm_num) ?_
    have hs := atanShift (by norm_num : (1:ℝ) ≤ 1.32268036028786)
    have hb := (atanPrecise (by norm_num :
      (0:ℝ) ≤ (1.32268036028786 - 1) / (1.32268036028786 + 1))).1
    norm_num [J, a19] at hs hb ⊢
    linarith only [hs, hb, Real.pi_lt_d20]

theorem tCritical01Bracket :
    1/100 < tTwo (34985/10000) ∧ tTwo (34995/10000) < 1/100 :=
  ⟨lt_of_lt_of_le tSharp01Bracket.1 (tAntitone (by norm_num)),
   lt_of_le_of_lt (tAntitone (by norm_num)) tSharp01Bracket.2⟩

set_option maxHeartbeats 3000000 in
theorem tSharp02Bracket :
    1/50 < tTwo (2997951566868/1000000000000) ∧ tTwo (2997951566869/1000000000000) < 1/50 := by
  constructor
  · refine leftEndpoint (y := 1.13311918407846) (by norm_num) (by norm_num) ?_
    have hs := atanShift (by norm_num : (1:ℝ) ≤ 1.13311918407846)
    have hb := (atanPrecise (by norm_num :
      (0:ℝ) ≤ (1.13311918407846 - 1) / (1.13311918407846 + 1))).2
    norm_num [J, a19] at hs hb ⊢
    linarith only [hs, hb, Real.pi_gt_d20]
  · refine rightEndpoint (y := 1.13311918407882) (by norm_num) (by norm_num) (by norm_num) ?_
    have hs := atanShift (by norm_num : (1:ℝ) ≤ 1.13311918407882)
    have hb := (atanPrecise (by norm_num :
      (0:ℝ) ≤ (1.13311918407882 - 1) / (1.13311918407882 + 1))).1
    norm_num [J, a19] at hs hb ⊢
    linarith only [hs, hb, Real.pi_lt_d20]

theorem tCritical02Bracket :
    1/50 < tTwo (29975/10000) ∧ tTwo (29985/10000) < 1/50 :=
  ⟨lt_of_lt_of_le tSharp02Bracket.1 (tAntitone (by norm_num)),
   lt_of_le_of_lt (tAntitone (by norm_num)) tSharp02Bracket.2⟩

open MeasureTheory Set

theorem tTwo_continuousOn : ContinuousOn tTwo (Ici 0) := by
  have hi := (normalize_kernel tIntegral.1 tKernel_nonneg tIntegral.2 tTotal_pos).1
  apply hi.continuousOn_Ici_primitive_Ioi.congr
  intro x hx
  exact kernelMeasure_tail tIntegral.1 tKernel_nonneg tTotal_pos hx

theorem tTwo_strictAntiOn : StrictAntiOn tTwo (Ici 0) := by
  intro x hx y _ hxy
  change 0 ≤ x at hx
  have hy : 0 < y := hx.trans_lt hxy
  have hp : 0 < ∫ t in x..y, tKernel t := by
    refine intervalIntegral.integral_pos hxy
      tKernel_continuous.continuousOn
      (fun t ht => tKernel_nonneg t (hx.trans ht.1.le))
      ⟨y, right_mem_Icc.mpr hxy.le, ?_⟩
    unfold tKernel
    positivity
  have hi := tIntegral.1.mono_set (Ioi_subset_Ioi hx)
  rw [← intervalIntegral.integral_Ioi_sub_Ioi hi hxy.le] at hp
  unfold tTwo absTLaw
  rw [kernelMeasure_tail tIntegral.1 tKernel_nonneg tTotal_pos hy.le,
    kernelMeasure_tail tIntegral.1 tKernel_nonneg tTotal_pos hx,
    integral_div, integral_div]
  exact div_lt_div_of_pos_right (sub_pos.mp hp) tTotal_pos

/-- A strict bracket for an upper tail determines its unique cutoff. -/
theorem tUnique {p a b : ℝ} (ha : 0 ≤ a) (hab : a ≤ b)
    (h : p < tTwo a ∧ tTwo b < p) :
    ∃! c : ℝ, tTwo c = p ∧ a < c ∧ c < b := by
  have hc : ContinuousOn tTwo (Icc a b) := tTwo_continuousOn.mono fun _ hx => ha.trans hx.1
  obtain ⟨c, hmem, heq⟩ := intermediate_value_Icc' hab hc
    (show p ∈ Icc (tTwo b) (tTwo a) from ⟨h.2.le, h.1.le⟩)
  refine ⟨c, ⟨heq, ?_, ?_⟩, ?_⟩
  · by_contra! hle
    exact (not_le_of_gt h.1) ((tAntitone hle).trans_eq heq)
  · by_contra! hle
    exact (not_le_of_gt h.2) (heq.symm.trans_le (tAntitone hle))
  · rintro d ⟨hd, hlt, _⟩
    exact tTwo_strictAntiOn.injOn (ha.trans hlt.le) (ha.trans hmem.1) (hd.trans heq.symm)

theorem tLowerPrecise :
    785392444815305622/100000000000000000000 <
      (∫ t in Iio (-(317/100:ℝ)), tKernel t / (2*tTotal)) ∧
      (∫ t in Iio (-(317/100:ℝ)), tKernel t / (2*tTotal)) <
      785392444815305623/100000000000000000000 := by
  rw [student_lower_tail (by norm_num : (0:ℝ) ≤ 317/100)]
  constructor <;> linarith [tPrecise.1, tPrecise.2]

end ShannonAnalytic
