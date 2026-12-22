module

public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.Ring
public import Mathlib.Tactic.NormNum
public import ShannonExact.Report

/-!
# Checking the direction of two tail probabilities without critical-value tables

These implications take the *identities* for the distributions and elementary
bounds on pi and atan as hypotheses. They do not assume either numerical p value.
The distribution identities follow from the cosine-integral recurrence given in
exact_bounds.py. After reducing the coefficient of y, the survival probability
satisfies (1 - p) pi = 2 (atan y + b y). Here P denotes pi.
-/

public section
namespace ShannonExact.Tails

variable {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K]

/-- F(3,21) at F = 1/100.  y = sqrt(1/700), a = atan y. The atan
    bounds are the 2- and 3-term truncations, using y² = 1/700.
    The last hypothesis is the exact closed-form survival identity. -/
theorem f_boundary (y a P p : K)
    (hy : 0 ≤ y) (hsq : 700 * y^2 = 1)
    (hpi : 314159 / 100000 ≤ P ∧ P ≤ 314160 / 100000)
    (ha : y - y / 2100 ≤ a ∧ a ≤ y - y / 2100 + y / 2450000)
    (hid : (1 - p) * P =
      2 * (a - (462029512702912387446352152817402900 /
        491168317888233427831341145731662553) * y)) :
    9985839 / 10000000 < p ∧ p < 9985840 / 10000000 := by
  have hy₁ : 37796447 / 1000000000 < y := by
    by_contra! h
    nlinarith only [hsq, mul_nonneg (sub_nonneg.mpr h) (show 0 ≤ 37796447 / 1000000000 + y by linarith)]
  have hy₂ : y < 37796448 / 1000000000 := by
    by_contra! h
    nlinarith only [hsq, mul_nonneg (sub_nonneg.mpr h) (show 0 ≤ y + 37796448 / 1000000000 by linarith)]
  have hp0 : 0 ≤ P := by linarith [hpi.1]
  constructor
  · by_contra! h
    linarith only [hid, ha.2, hy₂, hpi.1, mul_nonneg (sub_nonneg.mpr h) hp0]
  · by_contra! h
    linarith only [hid, ha.1, hy₁, hpi.2, mul_nonneg (sub_nonneg.mpr h) hp0]

/-- Connect the analytic identity at 0.01 to the literal printed inequality.
    A tighter lower bound on pi and a sharper rational upper bound on y
    let us discharge the h01 premise of Report.upper_tail_bound. Neither
    a tail probability nor a critical value is taken as a numerical premise.
    The identity, elementary inequalities and antitonicity are still inputs. -/
theorem f_nonrejection (sf : K → K) (F y a P : K)
    (hF : 0 ≤ F ∧ F < 1 / 100)
    (hmono : ∀ u v : K, 0 ≤ u → u ≤ v → sf v ≤ sf u)
    (hy : 0 ≤ y) (hsq : 700 * y^2 = 1)
    (hpi : 314159265 / 100000000 ≤ P)
    (ha : a ≤ y - y / 2100 + y / 2450000)
    (hid : (1 - sf (1 / 100)) * P =
      2 * (a - (462029512702912387446352152817402900 /
        491168317888233427831341145731662553) * y)) :
    99858396 / 100000000 ≤ sf F ∧ 1 / 100 < sf F := by
  have hyUpper : y < 3779644731 / 100000000000 := by
    by_contra! h
    nlinarith only [hsq, mul_nonneg (sub_nonneg.mpr h)
      (show 0 ≤ y + 3779644731 / 100000000000 by linarith only [hy])]
  have h01 : 99858396 / 100000000 ≤ sf (1 / 100) := by
    by_contra! h
    have hp0 : 0 ≤ P := by linarith
    linarith only [hid, ha, hyUpper, hpi, mul_nonneg (sub_nonneg.mpr h.le) hp0]
  exact ShannonExact.Report.upper_tail_bound sf F hmono h01 hF

/-- Two-sided t(7) at |t| = 317/100. Here y = |t|/sqrt(7),
    u = (y-1)/(y+1), a = atan u, so atan y = pi/4 + a.
    In the predicted negative direction the one-sided probability is p/2. -/
theorem t_boundary (y u a P p : K)
    (hy : 0 ≤ y) (hsq : 70000 * y^2 = 100489)
    (hu : u * (y + 1) = y - 1)
    (hpi : 31415 / 10000 ≤ P ∧ P ≤ 31416 / 10000)
    (ha : u - u^3 / 3 ≤ a ∧ a ≤ u)
    (hid : (1 - p) * P =
      2 * (P / 4 + a + (8323557015410000 / 14866555105920507) * y)) :
    15 / 1000 < p ∧ p < 16 / 1000 ∧ p / 2 < 1 / 100 := by
  have hy₁ : 11981 / 10000 < y := by
    by_contra! h
    nlinarith only [hsq, mul_nonneg (sub_nonneg.mpr h) (show 0 ≤ 11981 / 10000 + y by linarith)]
  have hy₂ : y < 11982 / 10000 := by
    by_contra! h
    nlinarith only [hsq, mul_nonneg (sub_nonneg.mpr h) (show 0 ≤ y + 11982 / 10000 by linarith)]
  have hy' : 0 ≤ y + 1 := by linarith
  have hu₁ : 9012 / 100000 < u := by
    by_contra! h
    linarith only [hu, hy₁, mul_nonneg (sub_nonneg.mpr h) hy']
  have hu₂ : u < 9017 / 100000 := by
    by_contra! h
    linarith only [hu, hy₂, mul_nonneg (sub_nonneg.mpr h) hy']
  have hcube : u^3 ≤ (91 / 1000)^3 := by
    have hm : 0 ≤ (91 / 1000)^2 + 91 / 1000 * u + u^2 := by
      linarith [sq_nonneg u]
    linarith only [mul_nonneg (show 0 ≤ 91 / 1000 - u by linarith) hm]
  have hp0 : 0 ≤ P := by linarith [hpi.1]
  have lower : 15 / 1000 < p := by
    by_contra! h
    linarith only [hid, ha.2, hy₂, hu₂, hpi.1, mul_nonneg (sub_nonneg.mpr h) hp0]
  have upper : p < 16 / 1000 := by
    by_contra! h
    linarith only [hid, ha.1, hy₁, hu₁, hcube, hpi.2, mul_nonneg (sub_nonneg.mpr h) hp0]
  exact ⟨lower, upper, by linarith⟩

end ShannonExact.Tails
