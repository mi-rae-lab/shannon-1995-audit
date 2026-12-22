module

public import ShannonAnalytic.Grades
public import ShannonAnalytic.SharpCritical

/-!
# Statement of the principal result in terms of real probability mass

The probability is that of an upper ray for the normalized density on
the positive half-line, with no free survival function.
-/
public section
namespace ShannonAnalytic

theorem literalF {x : ℝ} (hx : 0 ≤ x) (h : x < 1/100) :
    99858396016493309182/100000000000000000000 < fLaw.real (Set.Ioi x) ∧
    ¬ (fLaw.real (Set.Ioi x) ≤ 1/100) :=
  ⟨printedTailPrecise h, not_le_of_gt (fNonrejection hx h).2⟩

theorem uniqueT05 :
    ∃! c : ℝ, tTwo c = 1/20 ∧
      2364624251592/1000000000000 < c ∧ c < 2364624251593/1000000000000 :=
  tUnique (by norm_num) (by norm_num) tSharp05Bracket

theorem uniqueT01 :
    ∃! c : ℝ, tTwo c = 1/100 ∧
      3499483297350/1000000000000 < c ∧ c < 3499483297351/1000000000000 :=
  tUnique (by norm_num) (by norm_num) tSharp01Bracket

theorem uniqueTOneSided01 :
    ∃! c : ℝ, tTwo c / 2 = 1/100 ∧
      2997951566868/1000000000000 < c ∧ c < 2997951566869/1000000000000 := by
  have he : ∀ c, tTwo c / 2 = 1/100 ↔ tTwo c = 1/50 := by
    intro c
    constructor <;> intro h <;> linarith
  simp only [he]
  exact tUnique (by norm_num) (by norm_num) tSharp02Bracket

end ShannonAnalytic
