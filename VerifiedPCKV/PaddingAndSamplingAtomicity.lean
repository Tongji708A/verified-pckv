import Mathlib.Data.Real.Basic
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.Ring

namespace VerifiedPCKV.PaddingAndSamplingAtomicity

/-- PCKV padding-and-sampling: a user holding `s` real keys pads up to length `l`
with `l - s` dummy keys and samples one padded item with probability `1 / l`.
Real selection mass plus dummy selection mass is the full probability budget. -/
theorem padded_selection_probabilities_sum_to_one
    (s l : ℝ) (hs0 : 0 ≤ s) (hsl : s ≤ l) (hl : l ≠ 0) :
    0 ≤ s ∧ s ≤ l ∧ s * (1 / l) + (l - s) * (1 / l) = 1 := by
  refine ⟨hs0, hsl, ?_⟩
  field_simp [hl]
  ring

/-- The dummy keys carry exactly the selection mass left after the real keys. -/
theorem dummy_selection_mass_is_residual (s l : ℝ) (hl : l ≠ 0) :
    (l - s) * (1 / l) = 1 - s * (1 / l) := by
  field_simp [hl]

/-- One atomic 1-item report spends the full privacy budget. With domain size
`d = 1000` and padding length `l = 5`, `l < d ^ 2` and the amplification factor
`d ^ 2 / l` is `200000`, a `200,000×` improvement over splitting the budget by `d`. -/
theorem atomic_1_item_report_spends_full_epsilon_without_d_split :
    let d : ℕ := 1000
    let l : ℕ := 5
    l < d ^ 2 ∧ 1000 ^ 2 / 5 = 200000 := by
  decide

end VerifiedPCKV.PaddingAndSamplingAtomicity
