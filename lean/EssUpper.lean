import EssLimits

/-!
# `arithmetic-of-density.md` §4.6: the upper bound δ(n) ≤ C_i·n/(n − 1), Steps 1–4

Theorem 4.6 bounds every one-class-plus-one-foreign configuration by its class
ceiling `Sigma.capCol i`, off an exceptional set of size O(N/log N). This file
proves the four steps that are not counting arguments.

* `cap_pointwise` (Step 1): for every class share `s ∈ [0, 1]`,
  `min (s²/F) (η(1 − s)²) ≤ capF F η`, so every configuration of the shape is
  bounded by the cap, and not only the balanced one.
* `capF_mono`: `capF F η ≤ capF F' η'` whenever `F' ≤ F` and `F·η ≤ F'·η'`.
* `capF_ge8` (Step 2): for `F ≥ 8` and `η ≤ 1`, `capF F η < 7 − 4√3 ≤ capCol i`.
* `eta_le` (Step 3): the foreign efficiency `max (1/u) (L/(2^(v−1)·u))` is at most
  `max (ηbar v t) (1/11)` unless `u ≤ 9`, or `u` is a power of 3 with `v ≤ 4`.
* `table` (Step 4): for every residue `n` and unit `c` mod 48, every `1 ≤ F ≤ 7`,
  and `r ≡ n − F·c` coprime to 6, `capF F (1/dOf r) ≤ capCol (n mod 12)`. Here
  `1/dOf r = max (ηbar v t) (1/11)`, with `v` read from `r mod 16` (and capped at 4)
  and `t = [3 ∣ r − 1]`. The proof is a `decide` that every case is either
  dominated by the class's own `(F0, η0)` or one of nine explicit exceptions,
  followed by one surd estimate per exception.

Not here:
* the link between `v₂(r − 1)` and `r mod 16`, which is that `dOf` caps `v` at 4;
* Step 5's counting lemma, which needs Brun–Titchmarsh.
-/

namespace EssUpper
open Real

/-! ## Step 1: the pointwise cap bound -/

theorem cap_pointwise (F : ℕ) (hF : 0 < F) (η s : ℝ) (hη : 0 ≤ η) (hs0 : 0 ≤ s)
    (hs1 : s ≤ 1) : min (s ^ 2 / F) (η * (1 - s) ^ 2) ≤ Ark.capF F η := by
  unfold Ark.capF
  set k := √((F : ℝ) * η) with hkdef
  have hF' : (0 : ℝ) < F := by exact_mod_cast hF
  have hk : 0 ≤ k := sqrt_nonneg _
  have hk2 : k ^ 2 = F * η := sq_sqrt (by positivity)
  have hd : 0 < (1 + k) ^ 2 := by positivity
  rcases le_or_gt (s * (1 + k)) k with h | h
  · apply min_le_of_left_le
    rw [div_le_div_iff₀ hF' hd]
    have h0 : 0 ≤ s * (1 + k) := by positivity
    have : (s * (1 + k)) ^ 2 ≤ k ^ 2 := pow_le_pow_left₀ h0 h 2
    nlinarith
  · apply min_le_of_right_le
    rw [le_div_iff₀ hd]
    have h1 : 0 ≤ (1 - s) * (1 + k) := by nlinarith
    have h2 : (1 - s) * (1 + k) ≤ 1 := by nlinarith
    have h3 : ((1 - s) * (1 + k)) ^ 2 ≤ 1 := by nlinarith
    nlinarith [mul_le_mul_of_nonneg_left h3 hη]

/-! ## Monotonicity and surd estimates -/

theorem capF_mono (F F' : ℕ) (hF' : 0 < F') (hFF : F' ≤ F) (η η' : ℝ) (hη : 0 ≤ η)
    (hη' : 0 ≤ η') (h : (F : ℝ) * η ≤ F' * η') : Ark.capF F η ≤ Ark.capF F' η' := by
  have hF : 0 < F := lt_of_lt_of_le hF' hFF
  have hFr : (0 : ℝ) < F := by exact_mod_cast hF
  have hF'r : (0 : ℝ) < F' := by exact_mod_cast hF'
  have hFF' : (F' : ℝ) ≤ F := by exact_mod_cast hFF
  set u := √((F : ℝ) * η)
  set u' := √((F' : ℝ) * η')
  have hu : 0 ≤ u := sqrt_nonneg _
  have hu' : 0 ≤ u' := sqrt_nonneg _
  have hu2 : u ^ 2 = F * η := sq_sqrt (by positivity)
  have hu2' : u' ^ 2 = F' * η' := sq_sqrt (by positivity)
  have huu : u ≤ u' := sqrt_le_sqrt h
  have e1 : Ark.capF F η = (u / (1 + u)) ^ 2 / F := by
    rw [Ark.capF_of_sqrt F η u hu hu2, div_pow, div_div, hu2]; field_simp
  have e2 : Ark.capF F' η' = (u' / (1 + u')) ^ 2 / F' := by
    rw [Ark.capF_of_sqrt F' η' u' hu' hu2', div_pow, div_div, hu2']; field_simp
  have hq : u / (1 + u) ≤ u' / (1 + u') := by
    rw [div_le_div_iff₀ (by positivity) (by positivity)]; nlinarith
  have hq0 : 0 ≤ u / (1 + u) := by positivity
  rw [e1, e2]
  calc (u / (1 + u)) ^ 2 / F ≤ (u' / (1 + u')) ^ 2 / F := by gcongr
    _ ≤ (u' / (1 + u')) ^ 2 / F' := by gcongr

theorem capF_le_of (F : ℕ) (η s : ℝ) (hs : 0 ≤ s) (h : s ^ 2 ≤ F * η) :
    Ark.capF F η ≤ η / (1 + s) ^ 2 := by
  unfold Ark.capF
  have : s ≤ √((F : ℝ) * η) := Real.le_sqrt_of_sq_le h
  rcases le_or_gt 0 η with hη | hη
  · gcongr
  · have : (0:ℝ) < (1 + s) ^ 2 := by positivity
    have : (0:ℝ) < (1 + √((F : ℝ) * η)) ^ 2 := by positivity
    -- η < 0 forces s² ≤ F·η < 0 unless F = 0; either way both sides compare directly
    have hFη : (F : ℝ) * η ≤ 0 := by
      have : (0:ℝ) ≤ F := by positivity
      nlinarith
    have hs0 : s = 0 := by nlinarith [sq_nonneg s]
    rw [hs0, Real.sqrt_eq_zero'.mpr hFη]

theorem capF_le_inv (F : ℕ) (hF : 0 < F) (η : ℝ) (hη : 0 ≤ η) :
    Ark.capF F η ≤ 1 / F := by
  unfold Ark.capF
  have hFr : (0 : ℝ) < F := by exact_mod_cast hF
  set k := √((F : ℝ) * η)
  have hk : 0 ≤ k := sqrt_nonneg _
  have hk2 : k ^ 2 = F * η := sq_sqrt (by positivity)
  rw [div_le_div_iff₀ (by positivity) hFr]
  nlinarith

/-! ## Step 2: fusion counts F ≥ 8 never reach a ceiling -/

theorem capF_ge8 (F : ℕ) (hF : 8 ≤ F) (η : ℝ) (hη : 0 ≤ η) (hη1 : η ≤ 1)
    (i : Fin 12) : Ark.capF F η < Sigma.capCol i := by
  have hF8 : (8 : ℝ) ≤ F := by exact_mod_cast hF
  have h1 : Ark.capF F η ≤ Ark.capF F 1 :=
    capF_mono F F (by omega) le_rfl η 1 hη zero_le_one (by
      have : (0:ℝ) ≤ F := by positivity
      nlinarith)
  have h2 : Ark.capF F 1 ≤ 1 / (1 + 14/5) ^ 2 :=
    capF_le_of F 1 (14/5) (by norm_num) (by nlinarith)
  have s3 : √3 < 1.732051 := (Real.sqrt_lt' (by norm_num)).mpr (by norm_num)
  have := EssLimits.capCol_min i
  linarith [show (1:ℝ) / (1 + 14/5) ^ 2 < 7 - 4 * 1.732051 by norm_num]

/-! ## Step 3: the foreign efficiency outside two small families -/

/-- `ηbar v t = 2^(1−v) / 3^t`: the congruence-limited efficiency. -/
noncomputable def ηbar (v : ℕ) (t : Bool) : ℝ :=
  2 / 2 ^ v / (if t then 3 else 1)

/-- With `r − 1 = 2^v·u`, `u` odd, and `L` the largest prime power dividing `u`, the
best top prime gives `η = max (1/u) (L/(2^(v−1)·u))` (§3.3.2). Hypotheses on `L`:
it is at most `u`; it equals `u` when `u` is a prime power not divisible by 3; and
when `3 ∣ u`, either `u` is a power of 3 or `3L ≤ u`. -/
theorem eta_le (v u L : ℕ) (hu : 11 ≤ u) (hL : L ≤ u)
    (h3 : 3 ∣ u → (∃ e, u = 3 ^ e) ∨ 3 * L ≤ u)
    (hpow3 : ∀ e, u = 3 ^ e → 5 ≤ v) :
    max (1 / (u : ℝ)) (2 * L / (2 ^ v * u)) ≤ max (ηbar v (3 ∣ u)) (1 / 11) := by
  have hur : (11 : ℝ) ≤ u := by exact_mod_cast hu
  have hu0 : (0 : ℝ) < u := by linarith
  have h2v : (0 : ℝ) < 2 ^ v := by positivity
  apply max_le
  · apply le_max_of_le_right
    rw [div_le_div_iff₀ hu0 (by norm_num)]; linarith
  · by_cases h3u : 3 ∣ u
    · rcases h3 h3u with ⟨e, he⟩ | h3L
      · -- u a power of 3: the branch is at most 2^(1−v) ≤ 1/16
        apply le_max_of_le_right
        have hv5 := hpow3 e he
        have hLr : (L : ℝ) ≤ u := by exact_mod_cast hL
        have h32 : (32 : ℝ) ≤ 2 ^ v := by
          calc (32 : ℝ) = 2 ^ 5 := by norm_num
            _ ≤ 2 ^ v := pow_le_pow_right₀ (by norm_num) hv5
        rw [div_le_div_iff₀ (by positivity) (by norm_num)]
        nlinarith
      · apply le_max_of_le_left
        have h3Lr : 3 * (L : ℝ) ≤ u := by exact_mod_cast h3L
        simp only [ηbar, h3u, decide_true, ↓reduceIte]
        rw [div_div, div_le_div_iff₀ (by positivity) (by positivity)]
        nlinarith
    · apply le_max_of_le_left
      have hLr : (L : ℝ) ≤ u := by exact_mod_cast hL
      simp only [ηbar, h3u, decide_false]
      simp only [Bool.false_eq_true, ↓reduceIte, div_one]
      rw [div_le_div_iff₀ (by positivity) h2v]
      nlinarith

/-! ## Step 4: the congruence table mod 48 -/

/-- `max (ηbar v t) (1/11) = 1 / dOf r`, with `v` read off `r mod 16` and capped
at 4 (so `dOf` gives a lower bound on `v`, which is the direction needed), and
`t = [r ≡ 1 (mod 3)]`. -/
def dOf (r : ℕ) : ℕ :=
  let m := (r + 15) % 16
  let v := if m % 4 = 2 then 1 else if m % 8 = 4 then 2 else if m = 8 then 3 else 4
  min 11 (2 ^ (v - 1) * (if r % 3 = 1 then 3 else 1))

/-- `r ≡ n − F·c (mod 48)`. -/
def rOf (n c F : ℕ) : ℕ := (n + 48 - (F * c) % 48) % 48

/-- The case: `c` a unit mod 48 (coprime to 6), and `r` coprime to 6. -/
def adm (n c F : ℕ) : Bool :=
  c % 2 == 1 && c % 3 != 0 && (rOf n c F) % 2 == 1 && (rOf n c F) % 3 != 0

/-- The class ceiling's `(F0, η0)` with `η0 = 1/dS`. -/
def dS (i : ℕ) : ℕ := Sigma.d0 ⟨i % 12, Nat.mod_lt _ (by norm_num)⟩ / 2
def FS (i : ℕ) : ℕ := Sigma.F0 ⟨i % 12, Nat.mod_lt _ (by norm_num)⟩

/-- 0: dominated by the ceiling's own `(F0, η0)`; 1: `F ≥ 5` in a class with
ceiling 1/4; 9: dominated by the second attainer `(3, 1)` at
classes 2, 8 (§3.3.5); 2–8: the explicit exceptions; 99: unclassified. -/
def tag (i F d : ℕ) : ℕ :=
  if FS i ≤ F ∧ F * dS i ≤ FS i * d then 0
  else if (i = 0 ∨ i = 4 ∨ i = 6 ∨ i = 10) ∧ 5 ≤ F then 1
  else if (i = 2 ∨ i = 8) ∧ 3 ≤ F ∧ F ≤ 3 * d then 9
  else if (i = 3 ∨ i = 7) ∧ F = 4 ∧ d = 1 then 2
  else if (i = 3 ∨ i = 7) ∧ F = 4 ∧ d = 3 then 3
  else if i = 5 ∧ F = 6 ∧ d = 1 then 4
  else if i = 11 ∧ F = 2 ∧ d = 6 then 5
  else if i = 11 ∧ F = 2 ∧ d = 11 then 6
  else if i = 11 ∧ F = 6 ∧ d = 2 then 7
  else if i = 11 ∧ F = 6 ∧ d = 4 then 8
  else 99

def check : Bool :=
  (List.range 48).all fun n => (List.range 48).all fun c => (List.range 7).all fun f =>
    !adm n c (f + 1) || tag (n % 12) (f + 1) (dOf (rOf n c (f + 1))) != 99

theorem check_true : check = true := by decide

theorem tag_ne (n c F : ℕ) (hn : n < 48) (hc : c < 48) (hF1 : 1 ≤ F) (hF7 : F ≤ 7)
    (h : adm n c F = true) : tag (n % 12) F (dOf (rOf n c F)) ≠ 99 := by
  have := check_true
  simp only [check, List.all_eq_true, List.mem_range] at this
  have h' := this n hn c hc (F - 1) (by omega)
  rw [show F - 1 + 1 = F by omega, h] at h'
  simpa using h'

theorem dOf_pos (r : ℕ) : 1 ≤ dOf r := by
  unfold dOf; simp only
  split_ifs <;> simp

theorem capCol_val (i : ℕ) (hi : i < 12) :
    Sigma.capCol ⟨i, hi⟩ = Ark.capF (FS i) (1 / dS i) := by
  rw [← Sigma.cap_table]
  congr 1
  · simp [FS, Nat.mod_eq_of_lt hi]
  · simp only [Sigma.eta0, dS, Nat.mod_eq_of_lt hi]
    interval_cases i <;> simp [Sigma.d0] <;> norm_num

theorem cap31 : Ark.capF 3 1 = (2 - √3) / 2 := by
  rw [Ark.capF_of_sqrt 3 1 (√3) (sqrt_nonneg 3) (by
        rw [sq_sqrt (by norm_num : (0:ℝ) ≤ 3)]; push_cast; ring)]
  have h3 : √3 ^ 2 = 3 := sq_sqrt (by norm_num)
  have h3' : (0:ℝ) ≤ √3 := sqrt_nonneg 3
  field_simp
  nlinarith [h3, h3']

theorem tagged (i : ℕ) (hi : i < 12) (F d : ℕ) (hF : 1 ≤ F) (hd : 1 ≤ d)
    (h : tag i F d ≠ 99) : Ark.capF F (1 / d) ≤ Sigma.capCol ⟨i, hi⟩ := by
  have hdr : (0 : ℝ) < d := by exact_mod_cast hd
  have s3 : √3 < 1.732051 := (Real.sqrt_lt' (by norm_num)).mpr (by norm_num)
  have s6 : √6 < 2.4495 := (Real.sqrt_lt' (by norm_num)).mpr (by norm_num)
  unfold tag at h
  split_ifs at h with h0 h1 h9 h2 h3 h4 h5 h6 h7 h8
  · rw [capCol_val i hi]
    have hdS : 1 ≤ dS i := by unfold dS Sigma.d0; interval_cases i <;> decide
    have hFS : 1 ≤ FS i := by unfold FS Sigma.F0; interval_cases i <;> decide
    apply capF_mono F (FS i) (by omega) h0.1 _ _ (by positivity) (by positivity)
    have hdSr : (0 : ℝ) < dS i := by exact_mod_cast hdS
    have hc : (F : ℝ) * dS i ≤ FS i * d := by exact_mod_cast h0.2
    rw [mul_one_div, mul_one_div, div_le_div_iff₀ hdr hdSr]
    linarith
  · have hF5 : (5 : ℝ) ≤ F := by exact_mod_cast h1.2
    have e : Sigma.capCol ⟨i, hi⟩ = 1 / 4 := by
      rcases h1.1 with rfl | rfl | rfl | rfl <;> simp [Sigma.capCol]
    rw [e]
    have := capF_le_inv F (by omega) (1 / d) (by positivity)
    have : (1 : ℝ) / F ≤ 1 / 5 := by gcongr
    linarith
  · have e : Sigma.capCol ⟨i, hi⟩ = Ark.capF 3 1 := by
      rw [cap31]; rcases h9.1 with rfl | rfl <;> simp [Sigma.capCol]
    rw [e]
    apply capF_mono F 3 (by norm_num) h9.2.1 _ _ (by positivity) (by norm_num)
    have : (F : ℝ) ≤ 3 * d := by exact_mod_cast h9.2.2
    rw [mul_one_div, div_le_iff₀ hdr]; push_cast; linarith
  all_goals first
    | exact absurd rfl h
    | (obtain ⟨hi', rfl, rfl⟩ := h2) | (obtain ⟨hi', rfl, rfl⟩ := h3)
    | (obtain ⟨rfl, rfl, rfl⟩ := h4) | (obtain ⟨rfl, rfl, rfl⟩ := h5)
    | (obtain ⟨rfl, rfl, rfl⟩ := h6) | (obtain ⟨rfl, rfl, rfl⟩ := h7)
    | (obtain ⟨rfl, rfl, rfl⟩ := h8)
  · have e : Sigma.capCol ⟨i, hi⟩ = 1 / 8 := by
      rcases hi' with rfl | rfl <;> simp [Sigma.capCol]
    rw [e]
    have := capF_le_of 4 (1 / (1:ℕ)) 2 (by norm_num) (by norm_num)
    norm_num at this ⊢; linarith
  · have e : Sigma.capCol ⟨i, hi⟩ = 1 / 8 := by
      rcases hi' with rfl | rfl <;> simp [Sigma.capCol]
    rw [e]
    have := capF_le_of 4 (1 / (3:ℕ)) 1 (by norm_num) (by norm_num)
    norm_num at this ⊢; linarith
  · have e : Sigma.capCol ⟨5, hi⟩ = 5 - 2 * √6 := by simp [Sigma.capCol]
    rw [e]
    have := capF_le_of 6 (1 / (1:ℕ)) (12/5) (by norm_num) (by norm_num)
    norm_num at this ⊢; linarith
  · have e : Sigma.capCol ⟨11, hi⟩ = 7 - 4 * √3 := by simp [Sigma.capCol]
    rw [e]
    have := capF_le_of 2 (1 / (6:ℕ)) (57/100) (by norm_num) (by norm_num)
    norm_num at this ⊢; linarith
  · have e : Sigma.capCol ⟨11, hi⟩ = 7 - 4 * √3 := by simp [Sigma.capCol]
    rw [e]
    have := capF_le_of 2 (1 / (11:ℕ)) (2/5) (by norm_num) (by norm_num)
    norm_num at this ⊢; linarith
  · have e : Sigma.capCol ⟨11, hi⟩ = 7 - 4 * √3 := by simp [Sigma.capCol]
    rw [e]
    have := capF_le_of 6 (1 / (2:ℕ)) (173/100) (by norm_num) (by norm_num)
    norm_num at this ⊢; linarith
  · have e : Sigma.capCol ⟨11, hi⟩ = 7 - 4 * √3 := by simp [Sigma.capCol]
    rw [e]
    have := capF_le_of 6 (1 / (4:ℕ)) (6/5) (by norm_num) (by norm_num)
    norm_num at this ⊢; linarith

/-- **Step 4.** For every residue `n` and unit `c` mod 48, and every `1 ≤ F ≤ 7`
with `r ≡ n − F·c` coprime to 6, the cap at the congruence-limited efficiency is
at most the class ceiling. -/
theorem table (n c F : ℕ) (hn : n < 48) (hc : c < 48) (hF1 : 1 ≤ F) (hF7 : F ≤ 7)
    (h : adm n c F = true) :
    Ark.capF F (1 / dOf (rOf n c F)) ≤ Sigma.capCol ⟨n % 12, Nat.mod_lt _ (by norm_num)⟩ :=
  tagged (n % 12) _ F _ hF1 (dOf_pos _) (by
    have := tag_ne n c F hn hc hF1 hF7 h; exact this)

/-! ## Reading `v₂(r − 1)` off `r mod 16`, and one configuration end to end -/

/-- The lower bound on `v₂(r − 1)` that `dOf` reads off `r mod 16`. -/
def vlb (r : ℕ) : ℕ :=
  let m := (r + 15) % 16
  if m % 4 = 2 then 1 else if m % 8 = 4 then 2 else if m = 8 then 3 else 4

theorem dOf_eq (r : ℕ) : dOf r = min 11 (2 ^ (vlb r - 1) * (if r % 3 = 1 then 3 else 1)) := rfl

theorem vlb_mod (r : ℕ) : vlb (r % 48) = vlb r := by
  unfold vlb; simp only
  have : (r % 48 + 15) % 16 = (r + 15) % 16 := by omega
  rw [this]

theorem dOf_mod (r : ℕ) : dOf (r % 48) = dOf r := by
  rw [dOf_eq, dOf_eq, vlb_mod]
  have : r % 48 % 3 = r % 3 := by omega
  rw [this]

/-- For odd `r`, `2^(vlb r)` divides `r − 1`, and `vlb r ≥ 1`. -/
theorem vlb_dvd (r : ℕ) (hr : r % 2 = 1) : 1 ≤ vlb r ∧ 2 ^ vlb r ∣ r - 1 := by
  have key : ∀ k < 16, k % 2 = 0 →
      1 ≤ vlb (k + 1) ∧ 2 ^ vlb (k + 1) ∣ k ∧ 2 ^ vlb (k + 1) ∣ 16 := by decide
  have hk := key ((r - 1) % 16) (Nat.mod_lt _ (by norm_num)) (by omega)
  have hv : vlb ((r - 1) % 16 + 1) = vlb r := by
    unfold vlb; simp only
    have : ((r - 1) % 16 + 1 + 15) % 16 = (r + 15) % 16 := by omega
    rw [this]
  rw [hv] at hk
  refine ⟨hk.1, ?_⟩
  have : r - 1 = 16 * ((r - 1) / 16) + (r - 1) % 16 := (Nat.div_add_mod _ _).symm
  rw [this]
  exact dvd_add (dvd_mul_of_dvd_left hk.2.2 _) hk.2.1

/-- The congruence-limited efficiency at the true `v` is at most the table's
`1/dOf r`: `dOf` uses a lower bound for `v`, and `ηbar` decreases in `v`. -/
theorem ηbar_le_dOf (r v : ℕ) (hr : r % 2 = 1)
    (hvge : vlb r ≤ v) :
    max (ηbar v (r % 3 = 1)) (1 / 11) ≤ 1 / (dOf r : ℝ) := by
  obtain ⟨h1, -⟩ := vlb_dvd r hr
  set w := vlb r
  have h2w : (2 : ℝ) ^ w ≤ 2 ^ v := pow_le_pow_right₀ (by norm_num) hvge
  have hw0 : (0 : ℝ) < 2 ^ w := by positivity
  rw [dOf_eq]
  set t : ℝ := if r % 3 = 1 then 3 else 1 with ht
  have htn : ((if r % 3 = 1 then 3 else 1 : ℕ) : ℝ) = t := by
    rw [ht]; split_ifs <;> simp
  have ht1 : (1 : ℝ) ≤ t := by rw [ht]; split_ifs <;> norm_num
  have hbar : ηbar v (r % 3 = 1) = 2 / 2 ^ v / t := by
    by_cases h : r % 3 = 1 <;> simp [ηbar, ht, h]
  have hpow : (2 : ℝ) ^ w = 2 * 2 ^ (w - 1) := by
    rw [← pow_succ']; congr 1; omega
  have hx : (0 : ℝ) < 2 ^ (w - 1) * t := by positivity
  rcases le_total 11 (2 ^ (w - 1) * (if r % 3 = 1 then 3 else 1)) with hm | hm
  · rw [min_eq_left hm]
    apply max_le _ le_rfl
    rw [hbar]
    have hm' : (11 : ℝ) ≤ 2 ^ (w - 1) * t := by
      rw [← htn]; exact_mod_cast hm
    have : 2 / 2 ^ v / t ≤ 2 / 2 ^ w / t := by gcongr
    calc 2 / 2 ^ v / t ≤ 2 / 2 ^ w / t := this
      _ = 1 / (2 ^ (w - 1) * t) := by rw [hpow]; field_simp
      _ ≤ 1 / 11 := by gcongr
      _ = 1 / ((11 : ℕ) : ℝ) := by norm_num
  · rw [min_eq_right hm]
    push_cast
    rw [← ht]
    apply max_le
    · rw [hbar]
      calc 2 / 2 ^ v / t ≤ 2 / 2 ^ w / t := by gcongr
        _ = 1 / (2 ^ (w - 1) * t) := by rw [hpow]; field_simp
    · have hm' : 2 ^ (w - 1) * t ≤ (11 : ℝ) := by
        rw [← htn]; exact_mod_cast hm
      gcongr

theorem mod3_of_dvd (r : ℕ) (hr : 1 ≤ r) (h : 3 ∣ r - 1) : r % 3 = 1 := by omega
theorem dvd_of_mod3 (r : ℕ) (h : r % 3 = 1) : 3 ∣ r - 1 := by omega
theorem adm_mod (n c F r : ℕ) (hrOf : rOf (n % 48) (c % 48) F = r % 48) (hc2 : c % 2 = 1)
    (hc3 : c % 3 ≠ 0) (hr2 : r % 2 = 1) (hr3 : r % 3 ≠ 0) : adm (n % 48) (c % 48) F = true := by
  simp only [adm, hrOf, Bool.and_eq_true, beq_iff_eq, bne_iff_ne, ne_eq]
  omega

/-- **Steps 1–4 for one configuration.** Take n = F·c + r with 1 ≤ F ≤ 7, both c
and r coprime to 6, and r − 1 = 2^v·u with u odd, where u lies in neither escape
family (u ≥ 11, and u is a power of 3 only if v ≥ 5). Then the two binding
terms, F·c² and η·r², have minimum at most C_{n mod 12}·n². Twice the
configuration's value is at most that minimum, since F·C(c,2) ≤ F·c²/2 and
orb(r, t) ≤ η·C(r,2) ≤ η·r²/2. -/
theorem config_bound (n F c r v u L : ℕ) (hF1 : 1 ≤ F) (hF7 : F ≤ 7) (hn : n = F * c + r)
    (hc2 : c % 2 = 1) (hc3 : c % 3 ≠ 0) (hr2 : r % 2 = 1) (hr3 : r % 3 ≠ 0)
    (hrv : r - 1 = 2 ^ v * u) (hu2 : u % 2 = 1) (hu : 11 ≤ u) (hL : L ≤ u)
    (h3 : 3 ∣ u → (∃ e, u = 3 ^ e) ∨ 3 * L ≤ u) (hpow3 : ∀ e, u = 3 ^ e → 5 ≤ v) :
    min ((F : ℝ) * c ^ 2) (max (1 / (u : ℝ)) (2 * L / (2 ^ v * u)) * r ^ 2) ≤
      Sigma.capCol ⟨n % 12, Nat.mod_lt _ (by norm_num)⟩ * n ^ 2 := by
  set η := max (1 / (u : ℝ)) (2 * L / (2 ^ v * u)) with hηdef
  have hη0 : 0 ≤ η := le_max_of_le_left (by positivity)
  -- v ≥ vlb r
  have hvlb : vlb r ≤ v := by
    obtain ⟨-, hd⟩ := vlb_dvd r hr2
    rw [hrv] at hd
    have hcop : Nat.Coprime (2 ^ vlb r) u :=
      Nat.Coprime.pow_left _ (Nat.coprime_two_left.mpr (Nat.odd_iff.mpr hu2))
    have := hcop.dvd_of_dvd_mul_right hd
    exact (Nat.pow_dvd_pow_iff_le_right (by norm_num)).mp this
  -- 3 ∣ u ↔ r ≡ 1 (mod 3)
  have h3iff : (3 ∣ u) ↔ r % 3 = 1 := by
    have hr1 : 1 ≤ r := by omega
    have hcop3 : Nat.Coprime 3 (2 ^ v) :=
      Nat.Coprime.pow_right _ (by norm_num)
    constructor
    · intro h; have : 3 ∣ r - 1 := by rw [hrv]; exact dvd_mul_of_dvd_right h _
      exact mod3_of_dvd r hr1 this
    · intro h; have : 3 ∣ 2 ^ v * u := by rw [← hrv]; exact dvd_of_mod3 r h
      exact hcop3.dvd_of_dvd_mul_left this
  have hηle : η ≤ 1 / (dOf r : ℝ) := by
    have e1 := eta_le v u L hu hL h3 hpow3
    have e2 := ηbar_le_dOf r v hr2 hvlb
    have : decide (3 ∣ u) = decide (r % 3 = 1) := by simp [h3iff]
    rw [this] at e1
    exact e1.trans e2
  -- the table, at the residues mod 48
  have hrOf : rOf (n % 48) (c % 48) F = r % 48 := by
    unfold rOf
    have hm : F * (c % 48) % 48 = F * c % 48 := by rw [Nat.mul_mod, Nat.mod_mod, ← Nat.mul_mod]
    rw [hm]
    generalize F * c = x at hn
    subst hn; omega
  have hadm : adm (n % 48) (c % 48) F = true := by
    exact adm_mod n c F r hrOf hc2 hc3 hr2 hr3
  have ht := table (n % 48) (c % 48) F (Nat.mod_lt _ (by norm_num)) (Nat.mod_lt _ (by norm_num))
    hF1 hF7 hadm
  rw [hrOf, dOf_mod] at ht
  have hfin : (⟨n % 48 % 12, Nat.mod_lt _ (by norm_num)⟩ : Fin 12) =
      ⟨n % 12, Nat.mod_lt _ (by norm_num)⟩ := Fin.ext (by simp)
  rw [hfin] at ht
  have hcap : Ark.capF F η ≤ Sigma.capCol ⟨n % 12, Nat.mod_lt _ (by norm_num)⟩ :=
    (capF_mono F F (by omega) le_rfl η _ hη0 (by positivity)
      (by gcongr)).trans ht
  -- Step 1 at s = F·c/n
  have hnpos : (0 : ℝ) < n := by
    have : 1 ≤ n := by omega
    exact_mod_cast this
  have hFr : (0 : ℝ) < F := by exact_mod_cast hF1
  have hnr : (n : ℝ) = F * c + r := by exact_mod_cast hn
  set s := (F : ℝ) * c / n with hs
  have hs0 : 0 ≤ s := by positivity
  have hs1 : s ≤ 1 := by
    rw [hs, div_le_one hnpos]; have : (0:ℝ) ≤ r := by positivity
    linarith
  have hp := cap_pointwise F (by omega) η s hη0 hs0 hs1
  have e1 : s ^ 2 / F * n ^ 2 = F * c ^ 2 := by
    rw [hs]; field_simp
  have e2 : η * (1 - s) ^ 2 * n ^ 2 = η * r ^ 2 := by
    rw [hs]; field_simp; rw [hnr]; ring
  have hn2 : (0 : ℝ) ≤ n ^ 2 := by positivity
  calc min ((F : ℝ) * c ^ 2) (η * r ^ 2)
      = min (s ^ 2 / F) (η * (1 - s) ^ 2) * n ^ 2 := by
        rw [min_mul_of_nonneg _ _ hn2, e1, e2]
    _ ≤ Ark.capF F η * n ^ 2 := by gcongr
    _ ≤ Sigma.capCol ⟨n % 12, Nat.mod_lt _ (by norm_num)⟩ * n ^ 2 := by gcongr

end EssUpper
