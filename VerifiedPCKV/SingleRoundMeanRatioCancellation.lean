import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

namespace VerifiedPCKV.SingleRoundMeanRatioCancellation

/-- Expected positive and negative replies differ by the conditional mean
scaled by the sampling rate `nk / l`. -/
lemma expected_signed_count_eq_scaled_mean (nk mu l : ℝ) :
    let nPos := (nk / l) * ((1 + mu) / 2)
    let nNeg := (nk / l) * ((1 - mu) / 2)
    nPos - nNeg = (nk / l) * mu := by
  dsimp
  ring

/-- Expected positive and negative replies sum to the sampling rate `nk / l`.
The conditional mean cancels, so padding length is the only remaining scale. -/
lemma expected_total_count_eq_sample_rate (nk mu l : ℝ) :
    let nPos := (nk / l) * ((1 + mu) / 2)
    let nNeg := (nk / l) * ((1 - mu) / 2)
    nPos + nNeg = nk / l := by
  dsimp
  ring

/-- `nk` users hold key `k` with conditional mean `mu` and are sampled with
probability `1 / l`. Channel contrast `s = a - b` scales the signed count
`nPos - nNeg`. Both the contrast and the padding length cancel in the
normalized ratio, which recovers `mu`. -/
theorem padding_length_l_cancels_identically_in_conditional_mean_ratio
    (nk mu l a b : ℝ) (hnk : nk ≠ 0) (hl : l ≠ 0) (hs : a - b ≠ 0) :
    let s := a - b
    let nPos := (nk / l) * ((1 + mu) / 2)
    let nNeg := (nk / l) * ((1 - mu) / 2)
    ((s * (nPos - nNeg)) / s) / (nPos + nNeg) = mu := by
  dsimp
  field_simp [hnk, hl, hs]
  ring

end VerifiedPCKV.SingleRoundMeanRatioCancellation
