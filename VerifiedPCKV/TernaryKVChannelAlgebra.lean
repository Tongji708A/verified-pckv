import Mathlib.Data.Real.Basic
import Mathlib.Tactic.Ring

namespace VerifiedPCKV.TernaryKVChannelAlgebra

/-- Sampled users emit `+1` with probability `a`, `-1` with probability `b`,
and `0` with probability `1 - a - b`. Unsampled users emit `+1` and `-1`
each with probability `p`, and `0` with probability `1 - 2 * p`.
Both ternary distributions are probability distributions. -/
theorem sampled_and_nonsampled_ternary_distributions_sum_to_one (a b p : ℝ) :
    (a + b + (1 - a - b) : ℝ) = 1 ∧ (p + p + (1 - 2 * p) : ℝ) = 1 := by
  constructor <;> ring

/-- For a key sampled as `+1` by `nPos` users and as `-1` by `nNeg` users,
and left unsampled by `nAbs` users, the expected `+1` and `-1` report counts
are `E_plus` and `E_minus`. Unsampled users emit symmetric background `+1`
and `-1` each with probability `p`. That common `nAbs * p` term cancels
identically in the signed difference. -/
theorem symmetric_background_noise_cancels_in_signed_difference
    (nPos nNeg nAbs a b p : ℝ) :
    let E_plus := nPos * a + nNeg * b + nAbs * p
    let E_minus := nPos * b + nNeg * a + nAbs * p
    E_plus - E_minus = (a - b) * (nPos - nNeg) := by
  dsimp
  ring

/-- Equal `+1` and `-1` sample counts make the signed expectation difference
identically zero. Symmetric background mass `nAbs * p` still cancels. -/
theorem balanced_sample_counts_yield_zero_signed_difference
    (n nAbs a b p : ℝ) :
    let E_plus := n * a + n * b + nAbs * p
    let E_minus := n * b + n * a + nAbs * p
    E_plus - E_minus = 0 := by
  dsimp
  ring

end VerifiedPCKV.TernaryKVChannelAlgebra
