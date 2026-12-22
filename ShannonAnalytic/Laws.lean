module

public import ShannonAnalytic.Primitive
public import ShannonAnalytic.Density
public import ShannonAnalytic.Normalize

/-!
# F(3,21) and the magnitude of Student t(7), defined by their density kernels

The normalization constants are evaluated as limits of finite integrals.
The tail functions below refer to actual probability measures on the reals.
-/
open MeasureTheory Filter Set
open scoped Topology
noncomputable section
@[expose] public section
namespace ShannonAnalytic

def fTotal : ℝ := 14 * Real.sqrt 7 * ((4199 / 524288) * (Real.pi / 2))
def tTotal : ℝ := Real.sqrt 7 * ((5 / 16) * (Real.pi / 2))

theorem fTotal_pos : 0 < fTotal := by unfold fTotal; positivity
theorem tTotal_pos : 0 < tTotal := by unfold tTotal; positivity

theorem fKernel_nonneg (x : ℝ) (hx : 0 ≤ x) : 0 ≤ fKernel x := by
  unfold fKernel
  positivity
theorem tKernel_nonneg (x : ℝ) (_hx : 0 ≤ x) : 0 ≤ tKernel x := by
  unfold tKernel
  positivity

theorem fMass_formula {y : ℝ} (hy : 0 ≤ y) :
    fMass (7 * y^2) = 14 * Real.sqrt 7 * (J 10 y - J 11 y) := by
  rw [fMass_subst hy, primitiveF]

theorem tMass_formula (y : ℝ) : tMass (Real.sqrt 7 * y) = Real.sqrt 7 * J 3 y := by
  rw [tMass_subst, primitiveT]

theorem fMass_limit : Tendsto fMass atTop (𝓝 fTotal) := by
  have hs : Tendsto (fun x : ℝ => Real.sqrt (x / 7)) atTop atTop :=
    Real.tendsto_sqrt_atTop.comp (tendsto_id.atTop_div_const (by norm_num : (0:ℝ) < 7))
  have hj := (((J_limit 10).sub (J_limit 11)).const_mul (14 * Real.sqrt 7)).comp hs
  rw [← sub_mul, weightF] at hj
  refine hj.congr' ?_
  filter_upwards [eventually_ge_atTop (0:ℝ)] with x hx
  change 14 * Real.sqrt 7 * (J 10 (Real.sqrt (x / 7)) - J 11 (Real.sqrt (x / 7))) = fMass x
  rw [← fMass_formula (Real.sqrt_nonneg _), Real.sq_sqrt (by positivity)]
  congr 1
  ring

theorem tMass_limit : Tendsto tMass atTop (𝓝 tTotal) := by
  have h : 0 < Real.sqrt 7 := by positivity
  have hs : Tendsto (fun x : ℝ => x / Real.sqrt 7) atTop atTop :=
    tendsto_id.atTop_div_const h
  have hj := ((J_limit 3).const_mul (Real.sqrt 7)).comp hs
  rw [weightT] at hj
  refine hj.congr' (Eventually.of_forall fun x => ?_)
  change Real.sqrt 7 * J 3 (x / Real.sqrt 7) = tMass x
  rw [← tMass_formula, mul_div_cancel₀ _ h.ne']

theorem fIntegral : IntegrableOn fKernel (Ioi 0) ∧
    (∫ t in Ioi (0:ℝ), fKernel t) = fTotal :=
  total_of_limit fKernel_continuousOn fKernel_nonneg fMass_limit

theorem tIntegral : IntegrableOn tKernel (Ioi 0) ∧
    (∫ t in Ioi (0:ℝ), tKernel t) = tTotal :=
  total_of_limit tKernel_continuous.continuousOn tKernel_nonneg tMass_limit

def fLaw : Measure ℝ := kernelMeasure fKernel fTotal
def absTLaw : Measure ℝ := kernelMeasure tKernel tTotal

theorem fProbability : IsProbabilityMeasure fLaw :=
  kernelMeasure_isProbability fIntegral.1 fKernel_nonneg fIntegral.2 fTotal_pos

theorem absTProbability : IsProbabilityMeasure absTLaw :=
  kernelMeasure_isProbability tIntegral.1 tKernel_nonneg tIntegral.2 tTotal_pos

def fTail (x : ℝ) : ℝ := fLaw.real (Ioi x)
def tTwo (x : ℝ) : ℝ := absTLaw.real (Ioi x)

theorem fAntitone : Antitone fTail :=
  kernelMeasure_tail_antitone fKernel fProbability

theorem tAntitone : Antitone tTwo :=
  kernelMeasure_tail_antitone tKernel absTProbability

theorem fTail_eq {x : ℝ} (hx : 0 ≤ x) : fTail x = 1 - fMass x / fTotal :=
  (kernelMeasure_tail fIntegral.1 fKernel_nonneg fTotal_pos hx).trans
    (normalized_tail fIntegral.1 hx fIntegral.2 fTotal_pos)

theorem tTwo_eq {x : ℝ} (hx : 0 ≤ x) : tTwo x = 1 - tMass x / tTotal :=
  (kernelMeasure_tail tIntegral.1 tKernel_nonneg tTotal_pos hx).trans
    (normalized_tail tIntegral.1 hx tIntegral.2 tTotal_pos)

theorem fClosed {y : ℝ} (hy : 0 ≤ y) :
    (1 - fTail (7 * y^2)) * Real.pi = 2 * (J 10 y - J 11 y) / (4199 / 524288) := by
  rw [fTail_eq (by positivity), fMass_formula hy, sub_sub_cancel]
  unfold fTotal
  have hp := Real.pi_pos
  have hs : 0 < Real.sqrt 7 := by positivity
  field_simp

theorem tClosed {y : ℝ} (hy : 0 ≤ y) :
    (1 - tTwo (Real.sqrt 7 * y)) * Real.pi = 2 * J 3 y / (5 / 16) := by
  rw [tTwo_eq (by positivity), tMass_formula, sub_sub_cancel]
  unfold tTotal
  have hp := Real.pi_pos
  have hs : 0 < Real.sqrt 7 := by positivity
  field_simp

end ShannonAnalytic
