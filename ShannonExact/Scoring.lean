module

public import Std

/-!
An exact check of one possible scoring model for the paired t statistic in
Shannon, Zeng & Wygonski (1998), Table II.  This is not a test of the 1995 data.

For eight paired differences dᵢ, put S = |∑dᵢ|, Q = ∑dᵢ², D = 8Q − S².
A nonconstant vector has D > 0 and t² = 7S²/D. Integral differences imply
Q ≡ S (mod 2), hence D + S² ≡ 8S (mod 16). If each score is an integer
between 0 and 100, S ≤ 800. No claim is made about the actual scoring key.
-/

public section

namespace ShannonExact.Scoring

/-- Half-up rounding of |t| to 83.71: 16741/200 ≤ |t| < 16743/200,
    with denominators cleared after squaring. -/
def Rounds8371 (s d : Nat) : Prop :=
  16741^2 * d ≤ 280000 * (s*s) ∧ 280000 * (s*s) < 16743^2 * d

/-- Truncation of |t| to 83.71: 8371/100 ≤ |t| < 8372/100. -/
def Truncates8371 (s d : Nat) : Prop :=
  8371^2 * d ≤ 70000 * (s*s) ∧ 70000 * (s*s) < 8372^2 * d

private def checkSum (s : Nat) : Bool :=
  let num := 280000 * (s*s)
  let lo := num / 16743^2
  let hi := num / 16741^2
  decide (hi ≤ lo ∨ (hi = lo + 1 ∧
    ((hi + s*s) % 16 ≠ (8*s) % 16 ∨ (s = 620 ∧ hi = 384))))

set_option maxRecDepth 4096 in
set_option maxHeartbeats 2000000 in
private theorem checkAll : (List.range 801).all checkSum = true := by
  decide +kernel

/-- Under the stated necessary integer-score constraints, a rounded 83.71
    forces S = 620, i.e. an absolute mean difference of 77.5 points. -/
theorem rounded_unique (s d : Nat) (hs : s ≤ 800) (_hd : 0 < d)
    (hp : (d + s*s) % 16 = (8*s) % 16) (hr : Rounds8371 s d) :
    s = 620 ∧ d = 384 := by
  have hc := List.all_eq_true.mp checkAll s (List.mem_range.mpr (by omega))
  simp only [checkSum, decide_eq_true_eq] at hc
  unfold Rounds8371 at hr
  have hl : 280000 * (s*s) / 16743^2 < d := by
    apply (Nat.div_lt_iff_lt_mul (by decide : 0 < 16743^2)).mpr
    rw [Nat.mul_comm d]
    exact hr.2
  have hu : d ≤ 280000 * (s*s) / 16741^2 := by
    apply (Nat.le_div_iff_mul_le (by decide : 0 < 16741^2)).mpr
    rw [Nat.mul_comm d]
    exact hr.1
  rcases hc with h | ⟨h, he⟩
  · exact False.elim (Nat.not_le.mpr hl (Nat.le_trans hu h))
  · have heq : 280000 * (s*s) / 16741^2 = d := by
      exact Nat.le_antisymm (h ▸ Nat.succ_le_of_lt hl) hu
    rw [heq] at he
    exact he.resolve_left (fun hn => hn hp)

/-- A concrete nonnegative vector of paired differences with given sum
    and (integer) dispersion numerator. -/
def Realizes (cap : Nat) (xs : List Nat) (s d : Nat) : Prop :=
  xs.length = 8 ∧ xs.all (· ≤ cap) = true ∧ xs.sum = s ∧
  8 * (xs.map (fun x => x*x)).sum = d + s*s ∧ 0 < d

theorem rounding_witness :
    Realizes 100 [76,76,76,76,76,77,80,83] 620 384 ∧ Rounds8371 620 384 := by
  unfold Realizes Rounds8371
  decide +kernel

/-- With truncation instead of rounding, a mean difference of 89.5 is possible. -/
theorem truncation_witness :
    Realizes 100 [87,88,88,88,88,89,92,96] 716 512 ∧
    Truncates8371 716 512 ∧ ¬ Rounds8371 716 512 ∧ 716 * 2 = 8 * 179 := by
  unfold Realizes Truncates8371 Rounds8371
  decide +kernel

/-- A hypothetical 204-word scoring rule, with absolute difference of means
    strictly between 91.23 and 91.24 percentage points. -/
theorem denominator_witness :
    Realizes 204 [182,183,183,183,184,185,188,201] 1489 2215 ∧
    Rounds8371 1489 2215 ∧ 9123 * (8 * 204) < 10000 * 1489 ∧
    10000 * 1489 < 9124 * (8 * 204) := by
  unfold Realizes Rounds8371
  decide +kernel


private theorem sumFacts (xs : List Int) (hc : ∀ x ∈ xs, -100 ≤ x ∧ x ≤ 100) :
    xs.sum.natAbs ≤ 100 * xs.length ∧
    (xs.map (fun x => x*x)).sum % 2 = xs.sum % 2 := by
  induction xs with
  | nil => decide
  | cons a xs ih =>
    have ha := hc a (by simp)
    have ⟨hb, hp⟩ := ih (fun x hx => hc x (by simp [hx]))
    simp only [List.length_cons, List.sum_cons, List.map_cons]
    constructor
    · omega
    · have ha2 : (a*a) % 2 = a % 2 := by
        rw [Int.mul_emod]
        have h : a % 2 = 0 ∨ a % 2 = 1 := by omega
        rcases h with h | h <;> rw [h] <;> decide
      omega

/-- The same implication, now for actual signed integer differences.
    The relation specifying d uses exact integer arithmetic. -/
theorem signed_rounded_unique (xs : List Int) (hn : xs.length = 8)
    (hc : ∀ x ∈ xs, -100 ≤ x ∧ x ≤ 100) (d : Nat) (hd : 0 < d)
    (hdisp : 8 * (xs.map (fun x => x*x)).sum =
      (d : Int) + (↑(xs.sum.natAbs * xs.sum.natAbs) : Int))
    (hr : Rounds8371 xs.sum.natAbs d) :
    xs.sum.natAbs = 620 ∧ d = 384 := by
  have ⟨hb, hp⟩ := sumFacts xs hc
  rw [hn] at hb
  apply rounded_unique _ d hb hd _ hr
  omega

end ShannonExact.Scoring
