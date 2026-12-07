import Mathlib.Data.Real.Basic
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Ring

namespace VerifiedPCKV.PCKVSoundnessExtractor

/-- Splitting one privacy budget evenly across `d = 1000` keys assigns each
key the fraction `1 / d` of the budget. Laplace variance scales with the
square of that split, so the per-key variance is `d ^ 2 = 10 ^ 6` times the
variance of a single unsplit report. -/
theorem naive_d_key_budget_split_10_6_blowup :
    ((1000 : ℚ) ^ 2 = 10 ^ 6) ∧ ((10 : ℚ) ^ 6 = 1000000) ∧
      ((1 / (1 / 1000 : ℚ)) ^ 2 = (1000 : ℚ) ^ 2) := by
  norm_num

/-- Non-sampled keys emit `+1` with probability `pPlus` and `-1` with
probability `pMinus`. The expected signed difference then keeps a residual
bias `nAbs * (pPlus - pMinus)`, proportional to the absent population. -/
theorem asymmetric_background_noise_pollutes_signed_difference
    (nPos nNeg nAbs a b pPlus pMinus : ℝ) :
    (nPos * a + nNeg * b + nAbs * pPlus) - (nPos * b + nNeg * a + nAbs * pMinus)
      = (a - b) * (nPos - nNeg) + nAbs * (pPlus - pMinus) := by
  ring

/-- At `nAbs = 10000` and `pPlus - pMinus = 1 / 100`, background drift is
`100`, which is `200×` the rare-key signal `1 * (1 / 2)`. -/
theorem asymmetric_bias_drowns_1_in_10000_rare_key :
    ((10000 : ℚ) * (1 / 100 : ℚ) = 100) ∧
      ((100 : ℚ) = 200 * (1 / 2 : ℚ)) ∧
      ((1 : ℚ) * (1 / 2 : ℚ) * 200 = (10000 : ℚ) * (1 / 100 : ℚ)) := by
  norm_num

end VerifiedPCKV.PCKVSoundnessExtractor
