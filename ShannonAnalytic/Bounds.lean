module

public import ShannonAnalytic.Base
public import Mathlib.Analysis.Calculus.Deriv.Pow

/-!
# Real arctangent bounds for the two probability calculations

Each polynomial error vanishes at zero and has a nonnegative derivative
on the whole real line. This avoids assuming convergence of a power series.
-/

public section

namespace ShannonAnalytic

/-- The cubic and quintic truncations bracket the arctangent on the nonnegative axis. -/
theorem atanBounds {x : ℝ} (hx : 0 ≤ x) :
    x - x ^ 3 / 3 ≤ Real.arctan x ∧
      Real.arctan x ≤ x - x ^ 3 / 3 + x ^ 5 / 5 := by
  have cubic (z : ℝ) : HasDerivAt (fun t : ℝ => t - t ^ 3 / 3) (1 - z ^ 2) z := by
    refine ((hasDerivAt_id' z).sub ((hasDerivAt_pow 3 z).div_const 3)).congr_deriv ?_
    norm_num
  have lower : Monotone (fun z : ℝ => Real.arctan z - (z - z ^ 3 / 3)) := by
    refine monotone_of_hasDerivAt_nonneg (f' := fun z => z ^ 4 / (1 + z ^ 2)) ?_ ?_
    · intro z
      refine ((Real.hasDerivAt_arctan z).sub (cubic z)).congr_deriv ?_
      field_simp
      ring
    · intro z
      change 0 ≤ z ^ 4 / (1 + z ^ 2)
      positivity
  have upper : Monotone (fun z : ℝ => z - z ^ 3 / 3 + z ^ 5 / 5 - Real.arctan z) := by
    refine monotone_of_hasDerivAt_nonneg (f' := fun z => z ^ 6 / (1 + z ^ 2)) ?_ ?_
    · intro z
      have h := (cubic z).add ((hasDerivAt_pow 5 z).div_const 5)
      refine (h.sub (Real.hasDerivAt_arctan z)).congr_deriv ?_
      norm_num
      field_simp
      ring
    · intro z
      change 0 ≤ z ^ 6 / (1 + z ^ 2)
      positivity
  constructor
  · simpa [sub_nonneg] using lower hx
  · simpa [sub_nonneg] using upper hx

/-- At the F boundary the substitution gives y² = 1/700. -/
theorem atanF {y : ℝ} (hy : 0 ≤ y) (hsq : 700 * y ^ 2 = 1) :
    y - y / 2100 ≤ Real.arctan y ∧
      Real.arctan y ≤ y - y / 2100 + y / 2450000 := by
  have h2 : y ^ 2 = 1 / 700 := by linarith
  have h3 : y ^ 3 / 3 = y / 2100 := by
    rw [show y ^ 3 = y * y ^ 2 by ring, h2]
    ring
  have h5 : y ^ 5 / 5 = y / 2450000 := by
    rw [show y ^ 5 = y * (y ^ 2) ^ 2 by ring, h2]
    ring
  rw [← h3, ← h5]
  exact atanBounds hy

/-- The t calculation needs just the cubic lower and linear upper bounds. -/
theorem atanT {u : ℝ} (hu : 0 ≤ u) :
    u - u ^ 3 / 3 ≤ Real.arctan u ∧ Real.arctan u ≤ u :=
  ⟨(atanBounds hu).1, Real.arctan_le_self hu⟩

/-- The argument on the right is nonnegative when y is between zero and one. -/
theorem atanShiftBelow {y : ℝ} (hy : 0 ≤ y) :
    Real.arctan y = Real.pi / 4 - Real.arctan ((1 - y) / (y + 1)) := by
  have h := Real.arctan_add (x := y) (y := -1) (by linarith)
  rw [Real.arctan_neg, Real.arctan_one, mul_neg_one, sub_neg_eq_add, add_comm (1 : ℝ) y,
      show y + -1 = -(1 - y) by ring, neg_div, Real.arctan_neg] at h
  linarith only [h]

/-- Subtract π/4 before using the bounds at the t boundary. -/
theorem atanShift {y : ℝ} (hy : 1 ≤ y) :
    Real.arctan y = Real.pi / 4 + Real.arctan ((y - 1) / (y + 1)) := by
  have h := atanShiftBelow (zero_le_one.trans hy)
  rw [show 1 - y = -(y - 1) by ring, neg_div, Real.arctan_neg, sub_neg_eq_add] at h
  exact h

end ShannonAnalytic
