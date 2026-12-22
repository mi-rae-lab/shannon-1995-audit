module

public import ShannonAnalytic.Results

/-! # A table-free bracket for the 1% F critical value -/
open Set
public section
namespace ShannonAnalytic

set_option maxHeartbeats 4000000 in
private theorem lowerPoint :
    1/100 < fTail (7 * (83442/100000)^2) := by
  have ht := fClosed (by norm_num : (0:ℝ) ≤ 83442/100000)
  have h := atanShiftBelow (by norm_num : (0:ℝ) ≤ 83442/100000)
  have hb := (atanBounds (by norm_num :
    (0:ℝ) ≤ (1 - 83442/100000) / (83442/100000 + 1))).1
  norm_num [J] at ht
  norm_num at h hb
  by_contra! he
  have hp := mul_le_mul_of_nonneg_right he Real.pi_pos.le
  norm_num at hp
  linarith only [ht, h, hb, hp, Real.pi_gt_d20]

set_option maxHeartbeats 4000000 in
private theorem upperPoint :
    fTail (7 * (83446/100000)^2) < 1/100 := by
  have ht := fClosed (by norm_num : (0:ℝ) ≤ 83446/100000)
  have h := atanShiftBelow (by norm_num : (0:ℝ) ≤ 83446/100000)
  have hb := (atanBounds (by norm_num :
    (0:ℝ) ≤ (1 - 83446/100000) / (83446/100000 + 1))).2
  norm_num [J] at ht
  norm_num at h hb
  by_contra! he
  have hp := mul_le_mul_of_nonneg_right he Real.pi_pos.le
  norm_num at hp
  linarith only [ht, h, hb, hp, Real.pi_lt_d20]

theorem fCriticalBracket :
    1/100 < fTail (48735/10000) ∧ fTail (48745/10000) < 1/100 :=
  ⟨lt_of_lt_of_le lowerPoint (fAntitone (by norm_num)),
   lt_of_le_of_lt (fAntitone (by norm_num)) upperPoint⟩

/-- Any threshold giving exactly a 1% upper tail lies inside the rounding bin. -/
theorem fCriticalRounding {c : ℝ} (hc : fTail c = 1/100) :
    48735/10000 < c ∧ c < 48745/10000 := by
  constructor
  · by_contra! h
    exact (not_le_of_gt fCriticalBracket.1) ((fAntitone h).trans_eq hc)
  · by_contra! h
    exact (not_le_of_gt fCriticalBracket.2) (hc.symm.trans_le (fAntitone h))

theorem printedBelowCritical {F c : ℝ} (hf : F < 1/100) (hc : fTail c = 1/100) :
    F < c ∧ ¬ (c ≤ F) :=
  ShannonExact.Report.printed_F_cannot_reject F c hf (fCriticalRounding hc).1.le

end ShannonAnalytic
