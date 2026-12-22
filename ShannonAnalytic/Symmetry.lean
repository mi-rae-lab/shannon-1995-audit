module

public import ShannonAnalytic.Density

/-!
# Reflection of the t(7) kernel

Negation preserves Lebesgue measure and the kernel is even. Thus the two
tails have equal mass. Integrability on the positive half-line suffices
to justify adding the two integrals, including at the origin.
-/

public section

open MeasureTheory Set

namespace ShannonAnalytic

private theorem negPreimage_Ioi (x : ℝ) :
    (fun t : ℝ => -t) ⁻¹' Ioi x = Iio (-x) := by
  ext t
  simp only [mem_preimage, mem_Ioi, mem_Iio]
  constructor <;> intro h <;> linarith

private theorem negPreservesVolume :
    MeasurePreserving (fun t : ℝ => -t) volume volume :=
  Measure.measurePreserving_neg _

private theorem negEmbedding : MeasurableEmbedding (fun t : ℝ => -t) :=
  (Homeomorph.neg ℝ).measurableEmbedding

theorem tKernel_tail_symmetry (x : ℝ) :
    (∫ t in Iio (-x), tKernel t) = ∫ t in Ioi x, tKernel t := by
  simpa only [negPreimage_Ioi, tKernel, neg_sq] using
    negPreservesVolume.setIntegral_preimage_emb negEmbedding tKernel (Ioi x)

theorem tKernel_integrable (hi : IntegrableOn tKernel (Ioi 0)) : Integrable tKernel := by
  have he : tKernel ∘ (fun t : ℝ => -t) = tKernel := by
    funext t
    simp only [Function.comp_apply, tKernel, neg_sq]
  have hl : IntegrableOn tKernel (Iio 0) := by
    simpa only [negPreimage_Ioi, neg_zero, he] using
      (negPreservesVolume.integrableOn_comp_preimage negEmbedding).mpr hi
  have hc : IntegrableOn tKernel (Iic 0) :=
    Iff.mpr integrableOn_Iic_iff_integrableOn_Iio hl
  simpa only [Iic_union_Ioi, integrableOn_univ] using hc.union hi

theorem tKernel_total (hi : IntegrableOn tKernel (Ioi 0)) :
    (∫ t : ℝ, tKernel t) = 2 * (∫ t in Ioi 0, tKernel t) := by
  have hs := tKernel_tail_symmetry 0
  rw [neg_zero] at hs
  rw [← intervalIntegral.integral_Iic_add_Ioi (tKernel_integrable hi).integrableOn hi,
    integral_Iic_eq_integral_Iio, hs, two_mul]

theorem tKernel_two_tails (hi : IntegrableOn tKernel (Ioi 0)) {x : ℝ} (hx : 0 ≤ x) :
    (∫ t in Iio (-x) ∪ Ioi x, tKernel t) = 2 * (∫ t in Ioi x, tKernel t) := by
  have hd : Disjoint (Iio (-x)) (Ioi x) := by
    refine Set.disjoint_left.mpr ?_
    intro t ht ht'
    exact (not_lt_of_ge (neg_le_self hx)) (lt_trans ht' ht)
  have h := tKernel_integrable hi
  rw [setIntegral_union hd measurableSet_Ioi h.integrableOn h.integrableOn,
    tKernel_tail_symmetry, two_mul]

end ShannonAnalytic
