module

public import ShannonAnalytic.Base

/-!
# Normalization on the positive half-line

For a continuous nonnegative kernel, the limit of the integrals on finite
intervals suffices to establish integrability and compute the total mass.
All set integrals below use Lebesgue measure on the real line.
-/

@[expose] public section

open Filter MeasureTheory Set
open scoped Topology

namespace ShannonAnalytic

/-- The limiting mass of a nonnegative kernel agrees with its Lebesgue integral. -/
theorem total_of_limit {k : ℝ → ℝ} {c : ℝ}
    (hc : ContinuousOn k (Ici 0)) (hp : ∀ x, 0 ≤ x → 0 ≤ k x)
    (hl : Tendsto (fun x => ∫ t in (0 : ℝ)..x, k t) atTop (𝓝 c)) :
    IntegrableOn k (Ioi 0) ∧ (∫ t in Ioi (0 : ℝ), k t) = c := by
  have hk : ∀ x : ℝ, IntegrableOn k (Ioc 0 x) := by
    intro x
    exact (hc.mono Icc_subset_Ici_self).integrableOn_Icc.mono_set Ioc_subset_Icc_self
  have hn : Tendsto (fun x => ∫ t in (0 : ℝ)..x, ‖k t‖) atTop (𝓝 c) := by
    refine hl.congr' ?_
    filter_upwards [eventually_ge_atTop (0 : ℝ)] with x hx
    rw [intervalIntegral.integral_of_le hx, intervalIntegral.integral_of_le hx]
    exact setIntegral_congr_fun measurableSet_Ioc fun t ht =>
      (Real.norm_of_nonneg (hp t ht.1.le)).symm
  have hi := integrableOn_Ioi_of_intervalIntegral_norm_tendsto
    (b := id) (l := atTop) c 0 hk tendsto_id hn
  exact ⟨hi, tendsto_nhds_unique
    (intervalIntegral_tendsto_integral_Ioi 0 hi (b := id) (l := atTop) tendsto_id) hl⟩

/-- The finite interval includes its right endpoint and the upper tail excludes it. -/
theorem tail_split {k : ℝ → ℝ} {x : ℝ}
    (hi : IntegrableOn k (Ioi 0)) (hx : 0 ≤ x) :
    (∫ t in Ioi (0 : ℝ), k t) = (∫ t in (0 : ℝ)..x, k t) + (∫ t in Ioi x, k t) :=
  (intervalIntegral.integral_interval_add_Ioi hi (hi.mono_set (Ioi_subset_Ioi hx))).symm

/-- Dividing by the positive total mass gives a density on the positive half-line. -/
theorem normalize_kernel {k : ℝ → ℝ} {c : ℝ}
    (hi : IntegrableOn k (Ioi 0)) (hp : ∀ x, 0 ≤ x → 0 ≤ k x)
    (htot : (∫ t in Ioi (0 : ℝ), k t) = c) (hc : 0 < c) :
    IntegrableOn (fun t => k t / c) (Ioi 0) ∧
    (∀ x, 0 ≤ x → 0 ≤ k x / c) ∧ (∫ t in Ioi (0 : ℝ), k t / c) = 1 := by
  refine ⟨hi.integrable.div_const c, fun x hx => div_nonneg (hp x hx) hc.le, ?_⟩
  rw [integral_div, htot, div_self hc.ne']

/-- Express the integral of the normalized density above a nonnegative threshold
using only the mass up to the threshold and the total mass. -/
theorem normalized_tail {k : ℝ → ℝ} {x c : ℝ}
    (hi : IntegrableOn k (Ioi 0)) (hx : 0 ≤ x)
    (htot : (∫ t in Ioi (0 : ℝ), k t) = c) (hc : 0 < c) :
    (∫ t in Ioi x, k t / c) = 1 - (∫ t in (0 : ℝ)..x, k t) / c := by
  have h : (∫ t in Ioi x, k t) = c - (∫ t in (0 : ℝ)..x, k t) :=
    (sub_eq_iff_eq_add'.mpr (htot.symm.trans (tail_split hi hx))).symm
  rw [integral_div, h, sub_div, div_self hc.ne']

/-- The measure with density `k / c` relative to Lebesgue measure on `(0, ∞)`. -/
noncomputable def kernelMeasure (k : ℝ → ℝ) (c : ℝ) : Measure ℝ :=
  (volume.restrict (Ioi (0 : ℝ))).withDensity (fun t => ENNReal.ofReal (k t / c))

/-- For a nonnegative kernel with positive finite mass, the normalization gives
a probability measure on the real line concentrated on the positive half-line. -/
theorem kernelMeasure_isProbability {k : ℝ → ℝ} {c : ℝ}
    (hi : IntegrableOn k (Ioi 0)) (hp : ∀ x, 0 ≤ x → 0 ≤ k x)
    (htot : (∫ t in Ioi (0 : ℝ), k t) = c) (hc : 0 < c) :
    IsProbabilityMeasure (kernelMeasure k c) := by
  obtain ⟨hi', hp', hu⟩ := normalize_kernel hi hp htot hc
  have hn : 0 ≤ᵐ[volume.restrict (Ioi (0 : ℝ))] (fun t : ℝ => k t / c) :=
    (ae_restrict_mem measurableSet_Ioi).mono fun t ht => hp' t (le_of_lt ht)
  constructor
  rw [kernelMeasure, withDensity_apply _ MeasurableSet.univ, Measure.restrict_univ,
    ← ofReal_integral_eq_lintegral_ofReal hi'.integrable hn, hu, ENNReal.ofReal_one]

/-- The real measure of an upper ray equals the integral of the normalized kernel. -/
theorem kernelMeasure_tail {k : ℝ → ℝ} {x c : ℝ}
    (hi : IntegrableOn k (Ioi 0)) (hp : ∀ x, 0 ≤ x → 0 ≤ k x)
    (hc : 0 < c) (hx : 0 ≤ x) :
    (kernelMeasure k c).real (Ioi x) = ∫ t in Ioi x, k t / c := by
  have hti : IntegrableOn (fun t => k t / c) (Ioi x) :=
    (hi.mono_set (Ioi_subset_Ioi hx)).integrable.div_const c
  have htp : 0 ≤ᵐ[volume.restrict (Ioi x)] (fun t : ℝ => k t / c) :=
    (ae_restrict_mem measurableSet_Ioi).mono fun t ht =>
      div_nonneg (hp t (hx.trans (le_of_lt ht))) hc.le
  rw [kernelMeasure, withDensity_real_apply _ measurableSet_Ioi,
    Measure.restrict_restrict measurableSet_Ioi, inter_eq_left.mpr (Ioi_subset_Ioi hx)]
  exact (integral_eq_lintegral_of_nonneg_ae htp hti.integrable.aestronglyMeasurable).symm

/-- The upper-tail probability cannot increase as the threshold rises. -/
theorem kernelMeasure_tail_antitone (k : ℝ → ℝ) {c : ℝ}
    (h : IsProbabilityMeasure (kernelMeasure k c)) :
    Antitone (fun x => (kernelMeasure k c).real (Ioi x)) := by
  intro x y hxy
  exact measureReal_mono (Ioi_subset_Ioi hxy)

end ShannonAnalytic
