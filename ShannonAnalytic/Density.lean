module

public import ShannonAnalytic.Base
import Mathlib.Analysis.Calculus.Deriv.Pow

/-!
# Integrals of the two unnormalized density kernels

The F(3,21) kernel is used on the nonnegative half-line. The t(7) kernel
is even, so its integral from zero suffices for a two-sided calculation.
Here we change variables on finite intervals and show that both masses
increase weakly as the upper endpoint moves to the right of zero.
-/

@[expose] public section

noncomputable section

namespace ShannonAnalytic

def fKernel (x : ℝ) : ℝ := Real.sqrt x / (1 + x / 7)^12

def fMass (x : ℝ) : ℝ := ∫ t in (0 : ℝ)..x, fKernel t

def tKernel (x : ℝ) : ℝ := 1 / (1 + x^2 / 7)^4

def tMass (x : ℝ) : ℝ := ∫ t in (0 : ℝ)..x, tKernel t

theorem fKernel_continuousOn : ContinuousOn fKernel (Set.Ici 0) := by
  refine ContinuousOn.div (f := Real.sqrt) (g := fun x : ℝ => (1 + x / 7)^12)
    (by fun_prop) (by fun_prop) ?_
  intro x hx
  change 0 ≤ x at hx
  positivity

theorem tKernel_continuous : Continuous tKernel := by
  refine Continuous.div (f := fun _ : ℝ => 1) (g := fun x : ℝ => (1 + x^2 / 7)^4)
    (by fun_prop) (by fun_prop) ?_
  intro x
  positivity

/-- The substitution t = 7u² removes the square root for nonnegative u. -/
theorem fMass_subst {y : ℝ} (hy : 0 ≤ y) :
    fMass (7 * y^2) =
      14 * Real.sqrt 7 * (∫ u in (0 : ℝ)..y, u^2 / (1 + u^2)^12) := by
  have hd : ∀ u ∈ Set.uIcc (0 : ℝ) y,
      HasDerivAt (fun v : ℝ => 7 * v^2) (7 * (2 * u)) u := by
    intro u _
    simpa using (hasDerivAt_pow 2 u).const_mul (7 : ℝ)
  have hr : (fun v : ℝ => 7 * v^2) '' Set.uIcc (0 : ℝ) y ⊆ Set.Ici 0 := by
    rintro _ ⟨v, _, rfl⟩
    exact mul_nonneg (by norm_num) (sq_nonneg v)
  have hs := intervalIntegral.integral_comp_mul_deriv'
    (f' := fun u => 7 * (2 * u)) hd (by fun_prop) (fKernel_continuousOn.mono hr)
  calc
    fMass (7 * y^2) = ∫ u in (0 : ℝ)..y, fKernel (7 * u^2) * (7 * (2 * u)) := by
      simpa only [fMass, Function.comp_apply, zero_pow (by decide : (2 : ℕ) ≠ 0),
        mul_zero] using hs.symm
    _ = _ := by
      rw [← intervalIntegral.integral_const_mul]
      apply intervalIntegral.integral_congr
      intro u hu
      rw [Set.uIcc_of_le hy] at hu
      dsimp only [fKernel]
      rw [Real.sqrt_mul (by norm_num : (0 : ℝ) ≤ 7), Real.sqrt_sq hu.1,
        mul_div_cancel_left₀ _ (by norm_num : (7 : ℝ) ≠ 0)]
      ring

/-- Rescaling the t kernel is valid for either orientation of the interval. -/
theorem tMass_subst (y : ℝ) :
    tMass (Real.sqrt 7 * y) =
      Real.sqrt 7 * (∫ u in (0 : ℝ)..y, 1 / (1 + u^2)^4) := by
  have hs := intervalIntegral.smul_integral_comp_mul_left
    (a := 0) (b := y) tKernel (Real.sqrt 7)
  rw [smul_eq_mul, mul_zero] at hs
  unfold tMass
  rw [← hs]
  apply congrArg (fun z : ℝ => Real.sqrt 7 * z)
  apply intervalIntegral.integral_congr
  intro u _
  dsimp only [tKernel]
  rw [mul_pow, Real.sq_sqrt (by norm_num : (0 : ℝ) ≤ 7),
    mul_div_cancel_left₀ _ (by norm_num : (7 : ℝ) ≠ 0)]

theorem fMass_mono {x y : ℝ} (hx : 0 ≤ x) (hxy : x ≤ y) : fMass x ≤ fMass y := by
  unfold fMass
  apply intervalIntegral.integral_mono_interval le_rfl hx hxy
  · refine Filter.Eventually.of_forall fun t => ?_
    change 0 ≤ fKernel t
    unfold fKernel
    positivity
  · exact ContinuousOn.intervalIntegrable_of_Icc (hx.trans hxy)
      (fKernel_continuousOn.mono Set.Icc_subset_Ici_self)

theorem tMass_mono {x y : ℝ} (hx : 0 ≤ x) (hxy : x ≤ y) : tMass x ≤ tMass y := by
  unfold tMass
  apply intervalIntegral.integral_mono_interval le_rfl hx hxy
  · refine Filter.Eventually.of_forall fun t => ?_
    change 0 ≤ tKernel t
    unfold tKernel
    positivity
  · exact tKernel_continuous.intervalIntegrable 0 y

end ShannonAnalytic
