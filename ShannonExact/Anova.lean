module

public import Mathlib.Algebra.Order.BigOperators.Group.Finset
public import Mathlib.Algebra.BigOperators.Fin
public import Mathlib.Tactic.Linarith
public import Mathlib.Tactic.Ring
public import Mathlib.Algebra.BigOperators.Field
public import Mathlib.Tactic.NormNum

/-!
# A necessary condition for a literal F < 0.01

Model only: eight listeners, four envelope filters. Each input cell is a
proportion in [0,1] after averaging over band counts with equal weights.
Column 0 is the 16 Hz condition. The other three are pooled with equal
weights. The test uses ordinary untransformed repeated-measures sums of
squares with degrees of freedom 3 and 21 and positive residual variation.
Nothing here identifies the analysis actually run or tests the band effect.
-/

public section

namespace ShannonExact.Anova

variable {K : Type*} [Field K] [LinearOrder K] [IsStrictOrderedRing K]

def avg {n : ℕ} (f : Fin n → K) : K := (∑ i, f i) / (n : K)

/-- Centering around the sample mean minimizes squared error. -/
theorem center_le {n : ℕ} (hn : 0 < n) (f : Fin n → K) (b : K) :
    (∑ i, (f i - avg f)^2) ≤ ∑ i, (f i - b)^2 := by
  have hn' : (0 : K) < (n : K) := Nat.cast_pos.mpr hn
  have hm : (∑ i, f i) = (n : K) * avg f := by
    unfold avg
    rw [mul_div_cancel₀ _ hn'.ne']
  have hz : ∑ i, (f i - avg f) = 0 := by
    rw [Finset.sum_sub_distrib]
    simp [hm]
  have hu : (∑ i, (f i - b)^2) =
      (∑ i, (f i - avg f)^2) + 0 * (2 * (avg f - b)) +
        (n : K) * (avg f - b)^2 := by
    calc
      _ = ∑ i, ((f i - avg f)^2 + (f i - avg f) * (2 * (avg f - b)) +
          (avg f - b)^2) := by
        apply Finset.sum_congr rfl
        intro i _
        ring
      _ = _ := by
        rw [Finset.sum_add_distrib, Finset.sum_add_distrib, ← Finset.sum_mul, hz]
        simp
  rw [hu, zero_mul, add_zero]
  exact le_add_of_nonneg_right (mul_nonneg hn'.le (sq_nonneg _))

/-- The four column means. -/
def means (x : Fin 8 → Fin 4 → K) (j : Fin 4) := avg (fun i => x i j)

def delta (x : Fin 8 → Fin 4 → K) : K :=
  (means x 1 + means x 2 + means x 3) / 3 - means x 0

def ssFilter (x : Fin 8 → Fin 4 → K) : K :=
  8 * ∑ j, (means x j - avg (means x))^2

/-- Removing row means, then the column means of row-centered scores,
    gives the subject × filter residual. -/
def rowCentered (x : Fin 8 → Fin 4 → K) (i : Fin 8) (j : Fin 4) : K :=
  x i j - avg (x i)

/-- The residual is the usual double-centered observation, including
    the grand-mean adjustment. -/
theorem residual_eq (x : Fin 8 → Fin 4 → K) (i : Fin 8) (j : Fin 4) :
    rowCentered x i j - means (rowCentered x) j =
      x i j - avg (x i) - means x j + avg (means x) := by
  unfold rowCentered means avg
  rw [Finset.sum_sub_distrib, ← Finset.sum_div, ← Finset.sum_div,
    Finset.sum_comm (f := fun i j => x i j)]
  ring

def ssError (x : Fin 8 → Fin 4 → K) : K :=
  ∑ j, ∑ i, (rowCentered x i j - means (rowCentered x) j)^2

def fRatio (x : Fin 8 → Fin 4 → K) : K := (ssFilter x / 3) / (ssError x / 21)

theorem ssError_le (x : Fin 8 → Fin 4 → K)
    (h : ∀ i j, 0 ≤ x i j ∧ x i j ≤ 1) : ssError x ≤ 8 := by
  calc
    _ ≤ ∑ j, ∑ i, (rowCentered x i j - 0)^2 := by
      apply Finset.sum_le_sum
      intro j _
      exact center_le (by decide : 0 < 8) (fun i => rowCentered x i j) 0
    _ = ∑ i, ∑ j, (rowCentered x i j)^2 := by
      simp only [sub_zero]
      rw [Finset.sum_comm]
    _ ≤ ∑ i, ∑ j, (x i j - 1 / 2)^2 := by
      apply Finset.sum_le_sum
      intro i _
      exact center_le (by decide : 0 < 4) (x i) (1 / 2)
    _ ≤ ∑ _i : Fin 8, ∑ _j : Fin 4, (1 / 4 : K) := by
      apply Finset.sum_le_sum
      intro i _
      apply Finset.sum_le_sum
      intro j _
      obtain ⟨hl, hu⟩ := h i j
      nlinarith [mul_nonneg hl (sub_nonneg.mpr hu)]
    _ = 8 := by simp

theorem four_lower (a b c d m : K) :
    6 * ((b + c + d) / 3 - a)^2 ≤
      8 * ((a - m)^2 + ((b - m)^2 + ((c - m)^2 + (d - m)^2))) := by
  nlinarith only [sq_nonneg (a + b + c + d - 4 * m),
    sq_nonneg (b - c), sq_nonneg (c - d), sq_nonneg (b - d)]

theorem ssFilter_ge (x : Fin 8 → Fin 4 → K) :
    6 * delta x ^ 2 ≤ ssFilter x := by
  unfold ssFilter delta
  simp only [Fin.sum_univ_succ, Finset.univ_eq_empty, Finset.sum_empty, add_zero]
  exact four_lower _ _ _ _ _

theorem f_lower (x : Fin 8 → Fin 4 → K)
    (h : ∀ i j, 0 ≤ x i j ∧ x i j ≤ 1) (he : 0 < ssError x) :
    21 / 4 * delta x ^ 2 ≤ fRatio x := by
  unfold fRatio
  apply (le_div_iff₀ (div_pos he (by norm_num : (0 : K) < 21))).mpr
  nlinarith only [ssFilter_ge x,
    mul_nonneg (sq_nonneg (delta x)) (sub_nonneg.mpr (ssError_le x h))]

theorem necessary (x : Fin 8 → Fin 4 → K)
    (h : ∀ i j, 0 ≤ x i j ∧ x i j ≤ 1) (he : 0 < ssError x)
    (hf : fRatio x < 1 / 100) :
    delta x ^ 2 < 1 / 525 ∧ |delta x| < 437 / 10000 := by
  have hs : delta x ^ 2 < 1 / 525 := by linarith only [f_lower x h he, hf]
  refine ⟨hs, abs_lt.mpr ⟨?_, ?_⟩⟩
  · nlinarith only [hs, sq_nonneg (delta x + 437 / 10000)]
  · nlinarith only [hs, sq_nonneg (delta x - 437 / 10000)]

end ShannonExact.Anova
