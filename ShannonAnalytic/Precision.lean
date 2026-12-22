module

public import ShannonAnalytic.Results

/-!
# Direct rational enclosures of the two boundary probabilities

The polynomial inequalities follow from the signs of derivatives. The
rational witnesses are checked inside Lean. No decimal input is a float.
-/
@[expose] public section
namespace ShannonAnalytic

noncomputable def a19 (x : ℝ) : ℝ :=
  x - x^3/3 + x^5/5 - x^7/7 + x^9/9 - x^11/11 + x^13/13 - x^15/15 + x^17/17 - x^19/19

theorem atanPrecise {x : ℝ} (hx : 0 ≤ x) :
    a19 x ≤ Real.arctan x ∧ Real.arctan x ≤ a19 x + x^21/21 := by
  have hd (z : ℝ) : HasDerivAt a19
      (1 - z^2 + z^4 - z^6 + z^8 - z^10 + z^12 - z^14 + z^16 - z^18) z := by
    have h3 := (hasDerivAt_id' z).sub ((hasDerivAt_pow 3 z).div_const 3)
    have h7 := (h3.add ((hasDerivAt_pow 5 z).div_const 5)).sub ((hasDerivAt_pow 7 z).div_const 7)
    have h11 := (h7.add ((hasDerivAt_pow 9 z).div_const 9)).sub ((hasDerivAt_pow 11 z).div_const 11)
    have h15 := (h11.add ((hasDerivAt_pow 13 z).div_const 13)).sub ((hasDerivAt_pow 15 z).div_const 15)
    have h19 := (h15.add ((hasDerivAt_pow 17 z).div_const 17)).sub ((hasDerivAt_pow 19 z).div_const 19)
    refine h19.congr_deriv ?_
    norm_num
  have hlo : Monotone (fun z => Real.arctan z - a19 z) := by
    refine monotone_of_hasDerivAt_nonneg (f' := fun z => z^20 / (1 + z^2)) ?_ ?_
    · intro z
      refine ((Real.hasDerivAt_arctan z).sub (hd z)).congr_deriv ?_
      field_simp
      ring
    · intro z
      change 0 ≤ z^20 / (1 + z^2)
      positivity
  have hhi : Monotone (fun z => a19 z + z^21/21 - Real.arctan z) := by
    refine monotone_of_hasDerivAt_nonneg (f' := fun z => z^22 / (1 + z^2)) ?_ ?_
    · intro z
      refine (((hd z).add ((hasDerivAt_pow 21 z).div_const 21)).sub
        (Real.hasDerivAt_arctan z)).congr_deriv ?_
      norm_num
      field_simp
      ring
    · intro z
      change 0 ≤ z^22 / (1 + z^2)
      positivity
  have h0 : a19 0 = 0 := by norm_num [a19]
  exact ⟨by simpa [h0, sub_nonneg] using hlo hx, by simpa [h0, sub_nonneg] using hhi hx⟩

private theorem bracketRoot {x a b : ℝ} (hx : 0 ≤ x) (ha : 0 < a) (hb : 0 < b)
    (hl : a^2 < x^2) (hu : x^2 < b^2) : a < x ∧ x < b := by
  constructor
  · by_contra! h
    nlinarith only [hl, mul_nonneg (sub_nonneg.mpr h) (add_nonneg ha.le hx)]
  · by_contra! h
    nlinarith only [hu, mul_nonneg (sub_nonneg.mpr h) (add_nonneg hx hb.le)]

set_option maxHeartbeats 3000000 in
theorem fPrecise :
    99858396016493309182/100000000000000000000 < fTail (1/100) ∧
    fTail (1/100) < 99858396016493309183/100000000000000000000 := by
  let y := Real.sqrt (1/700)
  have hy : 0 ≤ y := Real.sqrt_nonneg _
  have hs : y^2 = 1/700 := Real.sq_sqrt (by norm_num)
  obtain ⟨hl, hu⟩ := bracketRoot hy
    (by norm_num : (0:ℝ) < 0.0377964473009227227214516)
    (by norm_num : (0:ℝ) < 0.0377964473009227227214517)
    (by rw [hs]; norm_num) (by rw [hs]; norm_num)
  have lower := (atanPrecise (by norm_num : (0:ℝ) ≤ 0.0377964473009227227214516)).1.trans
    (Real.arctan_mono hl.le)
  have upper := (Real.arctan_mono hu.le).trans
    (atanPrecise (by norm_num : (0:ℝ) ≤ 0.0377964473009227227214517)).2
  norm_num [a19] at lower upper
  have he := fIdentity hy (by rw [hs]; norm_num)
  constructor
  · by_contra! h
    linarith only [he, upper, hl, Real.pi_gt_d20, mul_le_mul_of_nonneg_right h Real.pi_pos.le]
  · by_contra! h
    linarith only [he, lower, hu, Real.pi_lt_d20, mul_le_mul_of_nonneg_right h Real.pi_pos.le]

set_option maxHeartbeats 3000000 in
theorem tPrecise :
    1570784889630611244/100000000000000000000 < tTwo (317/100) ∧
    tTwo (317/100) < 1570784889630611245/100000000000000000000 := by
  let y := Real.sqrt (100489/70000)
  have hy : 0 ≤ y := Real.sqrt_nonneg _
  have hs : y^2 = 100489/70000 := Real.sq_sqrt (by norm_num)
  obtain ⟨hl, hu⟩ := bracketRoot hy
    (by norm_num : (0:ℝ) < 1.1981473794392503102700174)
    (by norm_num : (0:ℝ) < 1.1981473794392503102700175)
    (by rw [hs]; norm_num) (by rw [hs]; norm_num)
  have h1 : 1 ≤ y := by linarith
  have hp : 0 < y+1 := by linarith
  have sl : 0.0901429000132820545835403 ≤ (y-1)/(y+1) :=
    (le_div_iff₀ hp).mpr (by linarith)
  have su : (y-1)/(y+1) ≤ 0.0901429000132820545835404 :=
    (div_le_iff₀ hp).mpr (by linarith)
  have lower := (atanPrecise (by norm_num : (0:ℝ) ≤ 0.0901429000132820545835403)).1.trans
    (Real.arctan_mono sl)
  have upper := (Real.arctan_mono su).trans
    (atanPrecise (by norm_num : (0:ℝ) ≤ 0.0901429000132820545835404)).2
  norm_num [a19] at lower upper
  have he := tIdentity h1 (by rw [hs]; norm_num)
  constructor
  · by_contra! h
    linarith only [he, upper, hu, Real.pi_gt_d20, mul_le_mul_of_nonneg_right h Real.pi_pos.le]
  · by_contra! h
    linarith only [he, lower, hl, Real.pi_lt_d20, mul_le_mul_of_nonneg_right h Real.pi_pos.le]

theorem printedTailPrecise {F : ℝ} (h : F < 1/100) :
    99858396016493309182/100000000000000000000 < fTail F :=
  lt_of_lt_of_le fPrecise.1 (fAntitone h.le)

end ShannonAnalytic
