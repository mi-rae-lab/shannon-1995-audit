module

public import ShannonAnalytic.Laws
public import ShannonAnalytic.Bounds
public import ShannonAnalytic.Symmetry

/-!
# End-to-end checks of the printed boundaries

All numerical inputs here are exact rational constants. The results are about
reference probabilities. They do not supply missing observations.
-/
open MeasureTheory Set
noncomputable section
public section
namespace ShannonAnalytic

theorem fIdentity {y : ℝ} (hy : 0 ≤ y) (hsq : 700 * y^2 = 1) :
    (1 - fTail (1 / 100)) * Real.pi =
      2 * (Real.arctan y - (462029512702912387446352152817402900 /
        491168317888233427831341145731662553) * y) := by
  have h := fClosed hy
  rw [show 7*y^2 = 1/100 by linarith, f_coefficient (by linarith : y^2 = 1/700)] at h
  rw [h]
  ring

/-- At the printed boundary, with no probability or analytic premises. -/
theorem fBoundary :
    9985839 / 10000000 < fTail (1 / 100) ∧
    fTail (1 / 100) < 9985840 / 10000000 := by
  let y : ℝ := Real.sqrt (1/700)
  have hy : 0 ≤ y := Real.sqrt_nonneg _
  have hs : 700*y^2 = 1 := by
    unfold y
    rw [Real.sq_sqrt (by norm_num)]
    norm_num
  exact ShannonExact.Tails.f_boundary y (Real.arctan y) Real.pi _ hy hs
    ⟨by linarith [Real.pi_gt_d20], by linarith [Real.pi_lt_d20]⟩
    (atanF hy hs) (fIdentity hy hs)

/-- The literal inequality cannot support rejection at the 1% upper-tail level.
There are no numerical tail, monotonicity or density assumptions. -/
theorem fNonrejection {F : ℝ} (hl : 0 ≤ F) (hu : F < 1 / 100) :
    99858396 / 100000000 ≤ fTail F ∧ 1 / 100 < fTail F := by
  let y : ℝ := Real.sqrt (1/700)
  have hy : 0 ≤ y := Real.sqrt_nonneg _
  have hs : 700*y^2 = 1 := by
    unfold y
    rw [Real.sq_sqrt (by norm_num)]
    norm_num
  exact ShannonExact.Tails.f_nonrejection fTail F y (Real.arctan y) Real.pi
    ⟨hl, hu⟩ (fun _ _ _ hab => fAntitone hab) hy hs
    (by linarith [Real.pi_gt_d20]) (atanF hy hs).2 (fIdentity hy hs)

/-- The t(7) density on the full real line has unit mass. -/
theorem student_mass :
    (∫ t : ℝ, tKernel t / (2*tTotal)) = 1 := by
  rw [integral_div, tKernel_total tIntegral.1, tIntegral.2]
  exact div_self (by have := tTotal_pos; positivity)

/-- The magnitude tail agrees with integration over both tails on the real line. -/
theorem student_two_sided {x : ℝ} (hx : 0 ≤ x) :
    (∫ t in Iio (-x) ∪ Ioi x, tKernel t / (2*tTotal)) = tTwo x := by
  have h := kernelMeasure_tail tIntegral.1 tKernel_nonneg tTotal_pos hx
  change tTwo x = _ at h
  rw [h, integral_div, integral_div, tKernel_two_tails tIntegral.1 hx]
  have := tTotal_pos
  field_simp

theorem student_lower_tail {x : ℝ} (hx : 0 ≤ x) :
    (∫ t in Iio (-x), tKernel t / (2*tTotal)) = tTwo x / 2 := by
  have h := kernelMeasure_tail tIntegral.1 tKernel_nonneg tTotal_pos hx
  change tTwo x = _ at h
  rw [h, integral_div, integral_div, tKernel_tail_symmetry]
  have := tTotal_pos
  field_simp

theorem tIdentity {y : ℝ} (hy : 1 ≤ y) (hsq : 70000 * y^2 = 100489) :
    (1 - tTwo (317 / 100)) * Real.pi =
      2 * (Real.pi/4 + Real.arctan ((y-1)/(y+1)) +
        (8323557015410000 / 14866555105920507) * y) := by
  have hy0 : 0 ≤ y := by linarith
  have h := tClosed hy0
  have hmul : Real.sqrt 7 * y = 317/100 := by
    have he : (Real.sqrt 7 * y)^2 = (317/100:ℝ)^2 := by
      rw [mul_pow, Real.sq_sqrt (by norm_num)]
      linarith
    nlinarith [show 0 ≤ Real.sqrt 7 * y by positivity]
  rw [hmul, t_coefficient (by linarith : y^2 = 100489/70000), atanShift hy] at h
  rw [h]
  ring

/-- The exact displayed magnitude in the separate 1998 paper, before rounding uncertainty. -/
theorem tBoundary :
    15 / 1000 < tTwo (317 / 100) ∧ tTwo (317 / 100) < 16 / 1000 ∧
    tTwo (317 / 100) / 2 < 1 / 100 := by
  let y : ℝ := Real.sqrt (100489/70000)
  let u := (y-1)/(y+1)
  have hy : 0 ≤ y := Real.sqrt_nonneg _
  have hs : 70000*y^2 = 100489 := by
    unfold y
    rw [Real.sq_sqrt (by norm_num)]
    norm_num
  have h1 : 1 ≤ y := by nlinarith
  have hu : 0 ≤ u := div_nonneg (by linarith) (by linarith)
  exact ShannonExact.Tails.t_boundary y u (Real.arctan u) Real.pi _ hy hs
    (div_mul_cancel₀ _ (by linarith : y+1 ≠ 0))
    ⟨by linarith [Real.pi_gt_d20], by linarith [Real.pi_lt_d20]⟩
    (atanT hu) (tIdentity h1 hs)

end ShannonAnalytic
