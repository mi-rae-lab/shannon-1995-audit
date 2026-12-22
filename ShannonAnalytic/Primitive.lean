module

public import ShannonAnalytic.Base

/-!
# A common primitive for the two reference integrals

The recurrence is defined on rational functions of a real variable. Its
derivative and limit are proved below. All finite coefficients reduce in Lean.
-/
open Filter Topology
@[expose] public section
namespace ShannonAnalytic
noncomputable section

/-- Primitive of (1 + y²)⁻⁽ⁿ⁺¹⁾, with the constant chosen to vanish at zero. -/
def J : ℕ → ℝ → ℝ
  | 0 => Real.arctan
  | n+1 => fun y =>
    ((2*(n:ℝ)+1) * J n y + y / (1+y^2)^(n+1)) / (2*(n:ℝ)+2)

/-- Limiting coefficient of π/2 in J. -/
def weight : ℕ → ℝ
  | 0 => 1
  | n+1 => (2*(n:ℝ)+1) * weight n / (2*(n:ℝ)+2)

theorem J_zero (n : ℕ) : J n 0 = 0 := by
  induction n with
  | zero => exact Real.arctan_zero
  | succ n ih => simp [J, ih]

private theorem deriv_step (n : ℕ) (x : ℝ) :
    ((2*(n:ℝ)+1) * (1 / (1+x^2)^(n+1)) +
      ((1+x^2)^(n+1) - x * (((n:ℝ)+1) * (1+x^2)^n * (2*x))) /
      ((1+x^2)^(n+1))^2) / (2*(n:ℝ)+2) =
    1 / (1+x^2)^(n+1+1) := by
  have hz : 0 < 1 + x^2 := by positivity
  rw [pow_succ _ (n+1), pow_succ _ n]
  field_simp
  ring

theorem J_deriv (n : ℕ) (x : ℝ) :
    HasDerivAt (J n) (1 / (1+x^2)^(n+1)) x := by
  induction n with
  | zero => simpa [J] using Real.hasDerivAt_arctan x
  | succ n ih =>
    have hz : HasDerivAt (fun t : ℝ => 1 + t^2) (2*x) x := by
      simpa using (hasDerivAt_pow 2 x).const_add (1:ℝ)
    have hquot := (hasDerivAt_id' x).fun_div (hz.pow (n+1))
      (by simp only [Pi.pow_apply]; positivity)
    have h := ((ih.const_mul (2*(n:ℝ)+1)).add hquot).div_const (2*(n:ℝ)+2)
    rw [← deriv_step n x]
    simpa only [Nat.cast_add, Nat.cast_one, Nat.add_sub_cancel, one_mul, J, Pi.add_apply, Pi.pow_apply] using h

theorem vanishing (n : ℕ) :
    Tendsto (fun x : ℝ => x / (1+x^2)^(n+1)) atTop (𝓝 0) := by
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds
    (tendsto_inv_atTop_zero (𝕜 := ℝ)) ?_ ?_
  · filter_upwards [eventually_gt_atTop (0:ℝ)] with x hx
    exact div_nonneg hx.le (by positivity)
  · filter_upwards [eventually_gt_atTop (0:ℝ)] with x hx
    rw [← one_div, div_le_div_iff₀ (by positivity) hx, one_mul, ← sq]
    exact le_trans (le_add_of_nonneg_left zero_le_one)
      (le_self_pow₀ (le_add_of_nonneg_right (sq_nonneg x)) (Nat.succ_ne_zero n))

theorem J_limit (n : ℕ) :
    Tendsto (J n) atTop (𝓝 (weight n * (Real.pi / 2))) := by
  induction n with
  | zero =>
    rw [weight, one_mul, J]
    exact Real.tendsto_arctan_atTop.mono_right nhdsWithin_le_nhds
  | succ n ih =>
    have h := ((ih.const_mul (2*(n:ℝ)+1)).add (vanishing n)).div_const (2*(n:ℝ)+2)
    rw [add_zero] at h
    rw [weight, J, show (2*(n:ℝ)+1)*weight n/(2*(n:ℝ)+2)*(Real.pi/2) =
        (2*(n:ℝ)+1)*(weight n*(Real.pi/2))/(2*(n:ℝ)+2) by ring]
    exact h

theorem primitiveF (y : ℝ) :
    (∫ u in (0:ℝ)..y, u^2 / (1+u^2)^12) = J 10 y - J 11 y := by
  have hd (u : ℝ) : HasDerivAt (fun x => J 10 x - J 11 x) (u^2 / (1+u^2)^12) u := by
    have h := (J_deriv 10 u).sub (J_deriv 11 u)
    have heq : u^2 / (1+u^2)^12 =
        1 / (1+u^2)^(10+1) - 1 / (1+u^2)^(11+1) := by
      have hpos : 0 < 1 + u^2 := by positivity
      field_simp
      ring
    rw [heq]
    exact h
  have hc : Continuous (fun u : ℝ => u^2 / (1+u^2)^12) := by
    exact Continuous.div (by fun_prop) (by fun_prop) (fun u => by positivity)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (fun u _ => hd u)
    (hc.intervalIntegrable 0 y)]
  simp only [J_zero, sub_zero]

theorem primitiveT (y : ℝ) :
    (∫ u in (0:ℝ)..y, 1 / (1+u^2)^4) = J 3 y := by
  have hc : Continuous (fun u : ℝ => 1 / (1+u^2)^4) := by
    exact Continuous.div (by fun_prop) (by fun_prop) (fun u => by positivity)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (f := J 3)
    (fun u _ => J_deriv 3 u) (hc.intervalIntegrable 0 y), J_zero, sub_zero]

theorem weightF : weight 10 - weight 11 = 4199/524288 := by norm_num [weight]
theorem weightT : weight 3 = 5/16 := by norm_num [weight]

set_option maxHeartbeats 1600000 in
/-- The large rational factor used in v1.1.0 follows from the recurrence. -/
theorem f_coefficient {y : ℝ} (hy : y^2 = 1/700) :
    J 10 y - J 11 y = (4199/524288) *
      (Real.arctan y - (462029512702912387446352152817402900 /
        491168317888233427831341145731662553) * y) := by
  norm_num [J, hy]
  ring

theorem t_coefficient {y : ℝ} (hy : y^2 = 100489/70000) :
    J 3 y = (5/16) * (Real.arctan y +
      (8323557015410000 / 14866555105920507) * y) := by
  norm_num [J, hy]
  ring

end
end ShannonAnalytic
