module

public import ShannonAnalytic.Critical

/-!
# Existence and uniqueness of the F(3,21) upper 1% critical value

Continuity gives existence inside the certified bracket. Every nontrivial
interval on the nonnegative half-line has positive mass, giving uniqueness.
-/

public section

open MeasureTheory Set

namespace ShannonAnalytic

theorem fTail_continuousOn : ContinuousOn fTail (Ici 0) := by
  have hi := (normalize_kernel fIntegral.1 fKernel_nonneg fIntegral.2 fTotal_pos).1
  apply hi.continuousOn_Ici_primitive_Ioi.congr
  intro x hx
  exact kernelMeasure_tail fIntegral.1 fKernel_nonneg fTotal_pos hx

theorem fTail_strictAntiOn : StrictAntiOn fTail (Ici 0) := by
  intro x hx y _ hxy
  change 0 ≤ x at hx
  have hy : 0 < y := hx.trans_lt hxy
  have hp : 0 < ∫ t in x..y, fKernel t := by
    refine intervalIntegral.integral_pos hxy
      (fKernel_continuousOn.mono fun _ ht => hx.trans ht.1)
      (fun t ht => fKernel_nonneg t (hx.trans ht.1.le))
      ⟨y, right_mem_Icc.mpr hxy.le, ?_⟩
    unfold fKernel
    positivity
  have hi := fIntegral.1.mono_set (Ioi_subset_Ioi hx)
  rw [← intervalIntegral.integral_Ioi_sub_Ioi hi hxy.le] at hp
  unfold fTail fLaw
  rw [kernelMeasure_tail fIntegral.1 fKernel_nonneg fTotal_pos hy.le,
    kernelMeasure_tail fIntegral.1 fKernel_nonneg fTotal_pos hx,
    integral_div, integral_div]
  exact div_lt_div_of_pos_right (sub_pos.mp hp) fTotal_pos

/-- The upper 1% critical value exists and is unique on the support. -/
theorem uniqueFCritical : ∃! c : ℝ, 0 ≤ c ∧ fTail c = 1/100 := by
  have ha : (0 : ℝ) ≤ 48735/10000 := by norm_num
  have hab : (48735 : ℝ)/10000 ≤ 48745/10000 := by norm_num
  have hc : ContinuousOn fTail (Icc (48735/10000) (48745/10000)) :=
    fTail_continuousOn.mono fun _ ht => ha.trans ht.1
  obtain ⟨c, hmem, heq⟩ := intermediate_value_Icc' hab hc
    (show (1 : ℝ)/100 ∈ Icc (fTail (48745/10000)) (fTail (48735/10000)) from
      ⟨fCriticalBracket.2.le, fCriticalBracket.1.le⟩)
  have h0 := ha.trans hmem.1
  refine ⟨c, ⟨h0, heq⟩, ?_⟩
  intro d hd
  exact fTail_strictAntiOn.injOn hd.1 h0 (hd.2.trans heq.symm)

end ShannonAnalytic
