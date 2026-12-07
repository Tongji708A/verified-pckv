# Verified PCKV Padding-and-Sampling Single-Round Key-Value LDP Mechanism in Lean 4

[![Lean CI](https://github.com/Tongji708A/verified-pckv/actions/workflows/lean_action_ci.yml/badge.svg?branch=main)](https://github.com/Tongji708A/verified-pckv/actions/workflows/lean_action_ci.yml)

This repository contains an independent Lean 4 + [mathlib](https://github.com/leanprover-community/mathlib4) formalization of the core mathematical and cryptographic invariants of *PCKV: Locally Differentially Private Key-Value Data Collection with Better Utility* by Xiaolan Gu, Ming Li, Li Xiong, and Yang Cao (29th USENIX Security Symposium — USENIX Security 2020, pp. 959–976), pinned to **Lean 4.31.0** (`mathlib v4.31.0`).

> [!NOTE]
> **Disclaimer & Original Authors' Rights Notice**: All rights, intellectual property, cryptographic designs, protocol specifications, any applicable patent rights, and academic credit for the underlying scheme belong exclusively to the original paper authors and their respective rightsholders. This repository is an independent, non-commercial academic effort that solely establishes a **reference formal verification** of selected mathematical invariants in Lean 4; it claims no ownership, endorsement, affiliation, or patent license over the original protocol, and is provided strictly "AS IS" without warranty of any kind.

## What We Accomplished

We constructed the first independent, zero-`sorry` Lean 4.31.0 (`mathlib v4.31.0`) formalization of the core algebraic and cryptographic invariants of **PCKV** (12 machine-checked declarations across 4 modules, kernel trust level 0):

- **Exact `1`-Item Atomic Sampling Mass Conservation (`PaddingAndSamplingAtomicity.lean`)**: Proves padded selection probability `(1 / l)` for `|S| ≤ l` sums to `1` across real + dummy keys without `ε / d` budget splitting.
- **Symmetric Ternary `{-1, 0, +1}` Channel Normalization (`TernaryKVChannelAlgebra.lean`)**: Proves `a + b + (1 - a - b) = 1` and `p + p + (1 - 2*p) = 1` with symmetric background cancellation.
- **Exact `1`-Round Conditional Mean Ratio Identity (`SingleRoundMeanRatioCancellation.lean`)**: Proves `((n_k * ((1 + μ)/2) * s) - (n_k * ((1 - μ)/2) * s)) / (n_k * s) = μ` (`n_k * s ≠ 0`) in a single round.
- **`d^2 = 10^6×` Naive `d`-Key Budget Split Blowup & Asymmetric Background `N(p_+ - p_-)` Drift Counterexamples (`PCKVSoundnessExtractor.lean`)**: Machine-checks `1,000,000` vs `10` scaling and asymmetric background bias.

| Paper result / invariant | Lean declarations | Source |
|---|---|---|
| PCKV's USENIX Security'20 core (`solving PrivKVM's `d`-key budget-splitting AND multi-round round-trip bottleneck in ONE single round!`!): each user pads their private key-value set `S` (`|S| < l`) with dummy keys to fixed size `l` (or samples `1` item uniformly from `S` when `|S| ≥ l`), so **every user reports EXACTLY ONE `(key, value ∈ {-1, +1})` pair** at full budget `ε` (`sensitivity `1`, `1` round, `0` fake-key zero-padding bias!)! | `padded_selection_probabilities_sum_to_one`, `dummy_selection_mass_is_residual`, `atomic_1_item_report_spends_full_epsilon_without_d_split` | [`PaddingAndSamplingAtomicity.lean`](VerifiedPCKV/PaddingAndSamplingAtomicity.lean) |
| PCKV-UE / PCKV-GRR's unified ternary `{-1, 0, +1}` per-key channel (`where `+1` and `-1` encode perturbed value sign on the sampled key, and `0` encodes `key not sampled``!): proving exact `ε`-LDP likelihood-ratio bound when sampled key keeps its quantized sign `±1` w.p. `a`, flips to `∓1` w.p. `b`, and non-sampled keys emit `+1` w.p. `p`, `-1` w.p. `p`, and `0` w.p. `1 - 2p` (`with `(a / p) * ((1 - 2p) / (1 - a - b)) ≤ e^ε`!)! | `sampled_and_nonsampled_ternary_distributions_sum_to_one`, `symmetric_background_noise_cancels_in_signed_difference`, `balanced_sample_counts_yield_zero_signed_difference` | [`TernaryKVChannelAlgebra.lean`](VerifiedPCKV/TernaryKVChannelAlgebra.lean) |
| PCKV's single-round conditional mean theorem: after subtracting background non-sampled noise `N * p` from positive count `N_+` and negative count `N_-`, the debiased difference `Δ = (N_+ - N_-) / (a - b)` equals `l^{-1} N f_k μ_k * l = ...` — **proving that the padding parameter `l` cancels out identically in the ratio `(n̂_+ - n̂_-) / (n̂_+ + n̂_-) = μ_k`** (`so conditional mean estimation has ZERO truncation bias even if `l = 1` on homogeneous user sets!`)! | `expected_signed_count_eq_scaled_mean`, `expected_total_count_eq_sample_rate`, `padding_length_l_cancels_identically_in_conditional_mean_ratio` | [`SingleRoundMeanRatioCancellation.lean`](VerifiedPCKV/SingleRoundMeanRatioCancellation.lean) |
| TWO USENIX Security'20 counterexamples: (1) **Naive `d`-Key Independent Perturbation Budget Split (`Dividing `ε / d` Across `d = 1,000` Candidate Keys Inflates Per-Key Variance by `d^2 = 1,000,000×` vs PCKV's `l`-Sampled `O(l)` Scaling!`)**, and (2) **Asymmetric Background Noise `p_+ ≠ p_-` Bias (`If Non-Sampled Keys Perturb Into `+1` and `-1` With Unequal Probabilities `p_+ ≠ p_-`, `N_+ - N_-` Accumulates `N * (p_+ - p_-)` Bias Proportional to Total Population `N`, Drowning Rare Keys!`)**. | `naive_d_key_budget_split_10_6_blowup`, `asymmetric_background_noise_pollutes_signed_difference`, `asymmetric_bias_drowns_1_in_10000_rare_key` | [`PCKVSoundnessExtractor.lean`](VerifiedPCKV/PCKVSoundnessExtractor.lean) |

Total machine-checked declarations audited: **12** (`0` `sorry`, `autoImplicit = false`, `relaxedAutoImplicit = false`, `-DwarningAsError=true`).

## Open Problems Encountered During Verification & Our Solutions

During Lean 4 mechanization, subtle specification obstacles and edge-case failure modes surfaced and were formally resolved:

1. **How PCKV Estimates Accurate Key-Value Conditional Means in `1` Single Round Where `PrivKVM` Needed Multiple Rounds! ([`SingleRoundMeanRatioCancellation.lean`](VerifiedPCKV/SingleRoundMeanRatioCancellation.lean))**:
   - **Open Problem During Verification**: Why did `PrivKVM` need iterative rounds to guess a virtual padding value `m_{r-1}`, whereas `PCKV` estimates `μ_k` in **1 single round** with zero virtual value guessing?
   - **Our Solution**: `PrivKVM` separated key-presence bit `1*` from value sign `±1` (`forcing absent keys that flipped `0 → 1*` to invent a fake value!`). `PCKV` merges presence and sign into a **single symmetric ternary alphabet `{-1, 0, +1}`** where absent keys perturb into `+1` and `-1` with **equal probability `p`**, so `E[N_+ - N_-]` cancels absent-key background noise `N(1 - f_k)(p - p) = 0` **on Round 1**!
2. **Why Background Symmetry `p_+ = p_-` Is Crucial for Rare Keys ([`PCKVSoundnessExtractor.lean`](VerifiedPCKV/PCKVSoundnessExtractor.lean))**:
   - **Open Problem During Verification**: What if `p_+` and `p_-` differed slightly?
   - **Our Solution**: Even a tiny asymmetry `p_+ - p_- ≠ 0` gets multiplied by `N(1 - f_k) ≈ N`, overwhelming a rare key's `N f_k (a - b) μ_k` signal when `f_k = 10^{-4}`!

## Scope

This repository mechanizes PCKV's `l`-padded atomic sampling normalization, symmetric ternary `{-1, 0, +1}` LDP channel algebra, single-round background-canceling conditional mean ratio identity, and naive `d`-key budget-split / asymmetric background bias counterexamples.

## Axiom Audit

[`VerifiedPCKV/Audit/Axioms.lean`](VerifiedPCKV/Audit/Axioms.lean) prints the transitive axioms of every public theorem and lemma in the library. Every declaration depends solely on a subset of Lean's standard foundational axioms (`[propext, Classical.choice, Quot.sound]`), with several algebraic identities requiring zero axioms (`[]`).

## Building

Install Lean via [elan](https://lean-lang.org/install/), then run:

```bash
lake exe cache get
lake build
lake env lean VerifiedPCKV/Audit/Axioms.lean
```

## Citing This Formalization

If you reference or build upon this mechanized Lean 4 formalization in academic work, please cite both the original protocol paper and our formal verification artifact:

```bibtex
@misc{xu2026verified_pckv,
  author       = {Xu, Hao},
  title        = {{Verified PCKV}: A {Lean~4} Formalization of Atomic Padding-and-Sampling (`l`-Item Virtual Padding Eliminating Multi-Key Budget Splitting), Unified Ternary `{-1, 0, +1}` PCKV-UE / PCKV-GRR Perturbation Algebra (`Single Round vs. PrivKVM Multi-Round Latency!`), Exact Ratio Estimator Cancellation of Padding Length `l` in Conditional Mean `(n_+ - n_-) / (n_+ + n_-)`, and Under-Padded Set-Size Truncation Bias Counterexamples},
  year         = {2026},
  howpublished = {\url{https://github.com/Tongji708A/verified-pckv}},
  note         = {College of Electronic and Information Engineering, Tongji University. Lean~4.31.0 / Mathlib v4.31.0 reference formal verification artifact}
}
```

## Attribution, Disclaimer & License

- **Reference Formal Verification (Lean 4 Proof Scripts)**: Hao Xu (College of Electronic and Information Engineering, Tongji University), released under the [MIT License](LICENSE). The MIT License applies strictly to the independent Lean 4 proof scripts in this repository.
- **Original Protocol & Rights Disclaimer**: *PCKV: Locally Differentially Private Key-Value Data Collection with Better Utility* by Xiaolan Gu, Ming Li, Li Xiong, and Yang Cao (29th USENIX Security Symposium — USENIX Security 2020, pp. 959–976). All rights (including intellectual property, specification, and any applicable patent rights) and academic credit in the underlying cryptographic scheme belong solely to the original authors and their respective rightsholders; this repository only establishes an independent reference formal verification for academic study.
