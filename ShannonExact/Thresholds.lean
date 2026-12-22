module

public import Std

/-!
# Significance marks in Shannon, Zeng & Wygonski (1998), Tables I–IV
DOI 10.1121/1.423774. This audit is separate from the 1995 Science report.

Inputs: the signed t statistics (hundredths) and printed annotations, in
table order. Each line is a row, in order sentences, vowels, consonants.
The external reference is the NIST/SEMATECH Student t table, df 7,
https://www.itl.nist.gov/div898/handbook/eda/section3/eda3672.htm .
The .975, .995 and .990 quantiles appear as 2.365, 3.499 and 2.998.
We assume those entries are rounded to the nearest .001, and the printed
t values to .01. The code uses inclusive uncertainty bounds. It checks
interval separation, not the derivation of the reference quantiles or
the source observations. All endpoint comparisons use units of 1/10000.
-/

public section

namespace ShannonExact.Thresholds

inductive Mark where
  | a | b | blank | uncertain
  deriving DecidableEq, Repr

abbrev Entry := Int × Mark

def tableI : List Entry := [
  (726,.a), (476,.a), (-21,.blank),
  (877,.a), (333,.b), (-341,.b),
  (85,.blank), (411,.a), (241,.b)]

def tableII : List Entry := [
  (3219,.a), (8371,.a), (224,.blank), (50,.blank),
  (1550,.a), (1049,.a), (-170,.blank), (-317,.a),
  (958,.a), (980,.a), (66,.blank), (122,.blank)]

def tableIII : List Entry := [
  (2224,.a), (2864,.a), (2758,.a), (3144,.a), (2127,.a),
  (977,.a), (926,.a), (1115,.a), (864,.a), (1143,.a),
  (74,.blank), (433,.a), (656,.a), (943,.a), (228,.blank)]

def tableIV : List Entry := [
  (998,.a), (920,.a), (327,.b), (209,.blank), (-541,.a),
  (1633,.a), (977,.a), (96,.blank), (243,.b), (29,.blank),
  (1081,.a), (1035,.a), (314,.b), (229,.blank), (-190,.blank)]

def entries : List Entry := tableI ++ tableII ++ tableIII ++ tableIV

def lower (v : Int) : Nat := v.natAbs * 100 - 50
def upper (v : Int) : Nat := v.natAbs * 100 + 50

/-- Cutoff intervals [23645,23655] and [34985,34995].
    Report the strongest supported grade, or flag any ambiguity. -/
def grade (v : Int) : Mark :=
  if 34995 < lower v then .a
  else if 23655 < lower v ∧ upper v < 34985 then .b
  else if upper v < 23645 then .blank
  else .uncertain

def mismatch (e : Entry) : Bool := decide (grade e.1 ≠ e.2)

theorem table_sizes :
    (tableI.length, tableII.length, tableIII.length, tableIV.length) =
    (9, 12, 15, 15) ∧ entries.length = 51 := by decide

theorem all_classified :
    entries.all (fun e => decide (grade e.1 ≠ Mark.uncertain)) = true := by decide

theorem fifty_matches :
    (entries.filter (fun e => !mismatch e)).length = 50 := by decide

/-- The unique discrepant cell is Table II, row 2, column 4. -/
theorem unique_mismatch :
    entries.filter mismatch = [(-317, .a)] ∧
    tableII[7]? = some (-317, .a) ∧ grade (-317) = .b := by decide

/-- With a pre-specified negative direction, -3.17 clears the one-sided
    1% critical magnitude even at the most conservative endpoints. -/
theorem negative_tail :
    ((-317 : Int) * 100 + 50 < -(29980 + 5)) ∧
    (upper (-317) < 34990 - 5) ∧ (23650 + 5 < lower (-317)) := by decide

/-- Soundness at *any* rational inputs in the specified intervals.
    D is a common positive denominator in 1/10000 units. x denotes the
    true magnitude, c05 and c01 the two-sided critical magnitudes,
    all multiplied by D. D can be arbitrarily large. -/
theorem grade_sound (v : Int) (D x c05 c01 : Nat) (hd : 0 < D)
    (hx : lower v * D ≤ x ∧ x ≤ upper v * D)
    (h05 : 23645 * D ≤ c05 ∧ c05 ≤ 23655 * D)
    (h01 : 34985 * D ≤ c01 ∧ c01 ≤ 34995 * D)
    (hc : grade v ≠ .uncertain) :
    grade v = (if c01 < x then .a else if c05 < x then .b else .blank) := by
  unfold grade at hc ⊢
  split
  · rename_i h
    have hv := Nat.mul_lt_mul_of_pos_right h hd
    rw [ite_eq_left (show c01 < x by omega)]
  · split
    · rename_i h
      have hl := Nat.mul_lt_mul_of_pos_right h.1 hd
      have hu := Nat.mul_lt_mul_of_pos_right h.2 hd
      rw [ite_eq_right (show ¬ c01 < x by omega), ite_eq_left (show c05 < x by omega)]
    · split
      · rename_i h
        have hu := Nat.mul_lt_mul_of_pos_right h hd
        rw [ite_eq_right (show ¬ c01 < x by omega), ite_eq_right (show ¬ c05 < x by omega)]
      · simp_all

/-- The -3.17 cell is below the negative one-sided cutoff at every
    allowed rational input, independently of endpoint rounding. -/
theorem negative_tail_sound (D : Nat) (x c : Int) (hd : 0 < D)
    (hx : -31750 * (D : Int) ≤ x ∧ x ≤ -31650 * (D : Int))
    (hc : 29975 * (D : Int) ≤ c ∧ c ≤ 29985 * (D : Int)) :
    x < -c := by omega

end ShannonExact.Thresholds
