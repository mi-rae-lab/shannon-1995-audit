module

public import ShannonAnalytic.Precision
public import ShannonAnalytic.Quantile

/-! # Twelve-place enclosure of the upper 1% F critical value -/
public section
namespace ShannonAnalytic

set_option maxHeartbeats 8000000 in
private theorem nearLeft :
    1/100 < fTail (7 * (83444131840241/100000000000000)^2) := by
  have ht := fClosed (by norm_num : (0:ℝ) ≤ 83444131840241/100000000000000)
  have h := atanShiftBelow (by norm_num : (0:ℝ) ≤ 83444131840241/100000000000000)
  have hb := (atanPrecise (by norm_num :
    (0:ℝ) ≤ (1 - 83444131840241/100000000000000) / (83444131840241/100000000000000 + 1))).1
  norm_num [J] at ht
  norm_num [a19] at h hb
  by_contra! he
  have hp := mul_le_mul_of_nonneg_right he Real.pi_pos.le
  norm_num at hp
  linarith only [ht, h, hb, hp, Real.pi_gt_d20]

set_option maxHeartbeats 8000000 in
private theorem nearRight :
    fTail (7 * (83444131840248/100000000000000)^2) < 1/100 := by
  have ht := fClosed (by norm_num : (0:ℝ) ≤ 83444131840248/100000000000000)
  have h := atanShiftBelow (by norm_num : (0:ℝ) ≤ 83444131840248/100000000000000)
  have hb := (atanPrecise (by norm_num :
    (0:ℝ) ≤ (1 - 83444131840248/100000000000000) / (83444131840248/100000000000000 + 1))).2
  norm_num [J] at ht
  norm_num [a19] at h hb
  by_contra! he
  have hp := mul_le_mul_of_nonneg_right he Real.pi_pos.le
  norm_num at hp
  linarith only [ht, h, hb, hp, Real.pi_lt_d20]

theorem sharpBracket :
    1/100 < fTail (4874046197000/1000000000000) ∧
    fTail (4874046197001/1000000000000) < 1/100 :=
  ⟨lt_of_lt_of_le nearLeft (fAntitone (by norm_num)),
   lt_of_le_of_lt (fAntitone (by norm_num)) nearRight⟩

theorem sharpCritical :
    ∃! c : ℝ, fTail c = 1/100 ∧
      4874046197000/1000000000000 < c ∧ c < 4874046197001/1000000000000 := by
  obtain ⟨c, ⟨_, h⟩, hu⟩ := uniqueFCritical
  refine ⟨c, ⟨h, ?_, ?_⟩, ?_⟩
  · by_contra! ha
    exact (not_le_of_gt sharpBracket.1) ((fAntitone ha).trans_eq h)
  · by_contra! hb
    exact (not_le_of_gt sharpBracket.2) (h.symm.trans_le (fAntitone hb))
  · rintro d ⟨hd, hpos, _⟩
    exact hu d ⟨le_trans (by norm_num) hpos.le, hd⟩

end ShannonAnalytic
