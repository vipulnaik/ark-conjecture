import Prop1Final
import TwoForeign

/-!
# `ladder-completeness.md` Proposition 3, assembled

Proposition 3 says: above C(n,2)/25, once a menu configuration reaches
C(n,2)/9, the optimum is attained in the menu. Propositions 1–2 reduce every
configuration above 1/25 to one class and at most two foreign parts
(`Prop1Final.prop1`); the only off-menu survivors are S6 (two foreign parts) and
S11 (one class and two foreign parts), whose SAFE is strictly below C(n,2)/9 and
C(n,2)/16 (`TwoForeign.s6_ceiling_lt`, `s11_ceiling_lt`). So a menu witness
`M` with `pairs n ≤ 9·M.safe` beats every S6 and S11.

The analytic input — that under (BCG-AL) with ε ≤ 0.129 the ceiling-setting menu
shape reaches (1 − ε)·δ₀ > 1/9 (even classes) — is `Sigma`'s territory and enters
here as the hypothesis on `M`. The note's odd-n refinement (only S11, ceiling 1/16,
binds at odd n) is not used: the theorem is stated with the uniform 1/9 threshold.
-/

namespace LadderCompleteness
open E6 ArkCore

/-- The S6 shape: exactly two foreign parts of different primes. -/
def IsS6 (C : Config) : Prop :=
  ∃ r1 t1 r2 t2, C.parts.Perm [.fr r1 t1, .fr r2 t2] ∧ r1 < r2

/-- The S11 shape: one class and two foreign parts of different primes. -/
def IsS11 (C : Config) : Prop :=
  ∃ F c d r1 t1 r2 t2, C.parts.Perm [.pc F c d, .fr r1 t1, .fr r2 t2] ∧ r1 < r2

/-- Off-menu shapes fall strictly below C(n,2)/9. -/
theorem offmenu_lt (C : Config) (hC : GAdm C) (h : IsS6 C ∨ IsS11 C) :
    9 * C.safe < pairs C.n := by
  rcases h with ⟨r1, t1, r2, t2, hp, hr⟩ | ⟨F, c, d, r1, t1, r2, t2, hp, hr⟩
  · exact TwoForeign.s6_ceiling_lt C hC hp hr
  · have := TwoForeign.s11_ceiling_lt C hC hp hr; omega

/-- **Proposition 3, assembled.** Given a menu witness `M` at n reaching C(n,2)/9,
every Fo-free admissible configuration above C(n,2)/25 is dominated by an
admissible configuration of Proposition 1's shape that is neither S6 nor S11. -/
theorem prop3 (n : ℕ) (M : Config) (hM : GAdm M) (hMf : M.FoFree) (hMn : M.n = n)
    (hMmenu : ¬ (IsS6 M ∨ IsS11 M)) (hM9 : pairs n ≤ 9 * M.safe)
    (C : Config) (hC : GAdm C) (hfo : C.FoFree) (hCn : C.n = n)
    (habove : pairs C.n ≤ 25 * C.safe) :
    ∃ C' : Config, GAdm C' ∧ C'.FoFree ∧ C'.n = n ∧ C.safe ≤ C'.safe ∧
      ¬ (IsS6 C' ∨ IsS11 C') := by
  obtain ⟨C', g, f, hn, hs, -⟩ := Prop1Final.prop1 C hC hfo habove
  by_cases hoff : IsS6 C' ∨ IsS11 C'
  · have hlt := offmenu_lt C' g hoff
    rw [hn, hCn] at hlt
    exact ⟨M, hM, hMf, hMn, by omega, hMmenu⟩
  · exact ⟨C', g, f, hn.trans hCn, hs, hoff⟩

end LadderCompleteness
