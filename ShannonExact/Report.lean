module

public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.Ring
public import Mathlib.Tactic.NormNum

/-!
# Shannon et al., Science 270, 303–304 (1995)

These are implications. The numbers from the paper and from the NIST F table
are inputs. This file does not establish author intent, the true test value
or a sampling distribution. We use exact ordered-field arithmetic.
-/

public section

namespace ShannonExact.Report

variable {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K]

/-- NIST, 1% upper critical value at df (3,21), 4.874 rounded to 3 decimals.
    Even allowing half a last digit, a literal F under .01 cannot reach it.
    The looser premise c ≥ 4.8735 is sufficient. -/
theorem printed_F_cannot_reject (F c : K) (hf : F < 1 / 100)
    (hc : 48735 / 10000 ≤ c) : F < c ∧ ¬ (c ≤ F) := by
  have h : F < c := by linarith
  exact ⟨h, not_le.mpr h⟩

/-- Conditional upper-tail probability. If a survival function is
    antitone and its value at 0.01 meets the supplied numerical bound,
    every nonnegative smaller F has at least that upper-tail probability. -/
theorem upper_tail_bound (sf : K → K) (F : K)
    (hmono : ∀ a b : K, 0 ≤ a → a ≤ b → sf b ≤ sf a)
    (h01 : 99858396 / 100000000 ≤ sf (1 / 100))
    (hF : 0 ≤ F ∧ F < 1 / 100) :
    99858396 / 100000000 ≤ sf F ∧ 1 / 100 < sf F := by
  have h := le_trans h01 (hmono F _ hF.1 hF.2.le)
  exact ⟨h, by linarith⟩

/-- Equal participant weighting, percentages on the 0–100 scale.
    Authors' maximum scores give a lower bound for the other six. -/
theorem other_six (a b m r : K) (ha : a ≤ 100) (hb : b ≤ 100)
    (ht : a + b + 6 * r = 8 * m) :
    (8 * m - 200) / 6 ≤ r ∧ (90 ≤ m → 260 / 3 ≤ r) ∧
      (85 ≤ m → 80 ≤ r) := by
  refine ⟨by linarith, ?_, ?_⟩ <;> intro h <;> linarith

/-- Even a known equal-weight pooled mean need not determine the
    50, 160, and 500 Hz cell scores. This example is hypothetical. -/
theorem pooling_example :
    (84 + 86 + 88 : Nat) = 3 * 86 ∧ (82 + 86 + 90 : Nat) = 3 * 86 ∧
    (88 : Nat) ≠ 90 := by decide

/-- The 1985 inventory is large enough for this particular design.
    This is not a claim about which lists were actually presented. -/
theorem sentence_capacity : 16 * 24 ≤ (48 * 12 : Nat) := by decide

/-- Pointwise identity for rectification, before filtering. -/
theorem rectification (x : K) : 2 * max x 0 - |x| = x := by
  rcases le_total 0 x with h | h
  · rw [max_eq_left h, abs_of_nonneg h]
    ring
  · rw [max_eq_right h, abs_of_nonpos h]
    ring

/-- For a paired t statistic computed from eight observations,
    establish the algebraic reduction by clearing denominators.
    S = signed sum, Q = sum of squares, C = centered sum of squares,
    T = squared statistic. The positive-variance condition is explicit. -/
theorem paired_reduction (S Q C T : K)
    (hC : 8 * C = 8 * Q - S^2) (hp : 0 < C)
    (ht : T * (C / 7 / 8) = (S / 8)^2) :
    0 < 8 * Q - S^2 ∧ T * (8 * Q - S^2) = 7 * S^2 := by
  rw [← hC]
  constructor
  · linarith
  · linarith

end ShannonExact.Report
