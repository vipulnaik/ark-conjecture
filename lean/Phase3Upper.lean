/-
# Phase 3, the upper half: a table row as μ\*(n) = B

`Phase3Check`'s three checks, passed at (n, B) with n ≥ 614 and n not a prime power, give
`E6.IsBsafe n B` (`isBsafe_of_check`); with `HypHuppert`, `PartEMu.e6_mu` then gives μ\*(n) = B.

The route: a configuration scoring above B is above the 1/25 line, so it has no D2 part
(`E6.d2_small`, since n ≥ 614), and Proposition 1 (`Prop1Final.prop1`) matches it by one with
≤ 1 class and ≤ 2 foreign parts, every part of size ≥ (n + 3)/5 (`Prop1.part_share`).  Each
such shape is covered by a check, which bounds one of its SAFE terms by B.

* `mu_eq_2759` — **μ\*(2759) = 175813**, the range minimiser, given `HypHuppert`.
* `mu_eq_2183` — μ\*(2183) = 114413.
-/
import Phase3
import Phase3Check

namespace Phase3Upper
open E6 ArkCore E5Assembly PartEMu Part0Mu Phase3Check Prop1Final

/-! ## The computable pieces are faithful -/

theorem ndf_of_prime {r : ℕ} (hr : r.Prime) : ∀ k d, 2 ≤ d → ndf r d k = true := by
  intro k
  induction k with
  | zero => intro d _; rfl
  | succ k ih =>
    intro d hd
    unfold ndf
    by_cases h : r < d * d
    · simp [h]
    · have hdr : d < r := by nlinarith
      have hnd : ¬ d ∣ r := fun hdv => by
        rcases hr.eq_one_or_self_of_dvd d hdv with h1 | h1 <;> omega
      have h0 : r % d ≠ 0 := fun h0 => hnd (Nat.dvd_of_mod_eq_zero h0)
      simp [h, h0, ih (d + 1) (by omega)]

theorem tp_of_prime {r : ℕ} (hr : r.Prime) : tp r = true := by
  unfold tp; simp [hr.two_le, ndf_of_prime hr r 2 le_rfl]

theorem qpart_pow_form (q : ℕ) : ∀ k m, ∃ e, qpart m q k = q ^ e := by
  intro k
  induction k with
  | zero => intro m; exact ⟨0, rfl⟩
  | succ k ih =>
    intro m
    unfold qpart
    split
    · obtain ⟨e, he⟩ := ih (m / q); exact ⟨e + 1, by rw [he, pow_succ, mul_comm]⟩
    · exact ⟨0, rfl⟩

theorem dvd_qpart {q : ℕ} (hq : 2 ≤ q) : ∀ f m k, 0 < m → f ≤ k → q ^ f ∣ m → q ^ f ∣ qpart m q k := by
  intro f
  induction f with
  | zero => intro m k _ _ _; simp
  | succ f ih =>
    intro m k hm hfk hdv
    obtain ⟨k, rfl⟩ : ∃ k', k = k' + 1 := ⟨k - 1, by omega⟩
    have hqm : q ∣ m := (dvd_pow_self q (by omega)).trans hdv
    have hmod : m % q = 0 := Nat.mod_eq_zero_of_dvd hqm
    have hmq : 0 < m / q := Nat.div_pos (Nat.le_of_dvd hm hqm) (by omega)
    have hdv' : q ^ f ∣ m / q := Nat.dvd_div_of_mul_dvd (by rw [← pow_succ']; exact hdv)
    unfold qpart
    simp only [hm, hmod, decide_true, beq_self_eq_true, Bool.and_self, ite_true]
    rw [pow_succ']
    exact mul_dvd_mul_left q (ih (m / q) k hmq (by omega) hdv')

theorem pow_mod_two {q f : ℕ} (hf : 1 ≤ f) : q ^ f % 2 = q % 2 := by
  rw [Nat.pow_mod]
  rcases Nat.mod_two_eq_zero_or_one q with h | h <;> rw [h]
  · simp [zero_pow (show f ≠ 0 by omega)]
  · simp

theorem orb_mono {r t T : ℕ} (htT : t ≤ T) (hpar : t % 2 = T % 2) :
    orb r t false ≤ orb r T false := by
  unfold orb
  simp only [Bool.false_eq_true, false_or]
  apply min_le_min_right
  by_cases h : t % 2 = 0
  · have h' : T % 2 = 0 := by omega
    simp only [h, h', ite_true]; exact Nat.div_le_div_right (Nat.mul_le_mul_left r htT)
  · have h' : ¬ T % 2 = 0 := by omega
    simp only [h, h', ite_false]; exact Nat.mul_le_mul_left r htT

/-- A twist q^f (f ≥ 1) of a foreign block r scores at most `frBound r q`. -/
theorem orb_le_frBound {r q f : ℕ} (hq : 2 ≤ q) (hr : 2 ≤ r) (hf : 1 ≤ f) (hdv : q ^ f ∣ r - 1) :
    orb r (q ^ f) false ≤ frBound r q := by
  unfold frBound
  obtain ⟨e, he⟩ := qpart_pow_form q (r - 1) (r - 1)
  have hle : q ^ f ≤ r - 1 := Nat.le_of_dvd (by omega) hdv
  have hfk : f ≤ r - 1 := le_trans (Nat.lt_pow_self (by omega)).le hle
  have hd := dvd_qpart (by omega) f (r - 1) (r - 1) (by omega) hfk hdv
  rw [he] at hd ⊢
  have he1 : 1 ≤ e := by
    by_contra h0
    have : e = 0 := by omega
    rw [this, pow_zero, Nat.dvd_one] at hd
    have := Nat.one_lt_pow (by omega : f ≠ 0) (by omega : 1 < q)
    omega
  exact orb_mono (Nat.le_of_dvd (by positivity) hd) (by rw [pow_mod_two hf, pow_mod_two he1])

theorem qpart_pow {p : ℕ} (hp : 2 ≤ p) : ∀ b k, b ≤ k → qpart (p ^ b) p k = p ^ b := by
  intro b
  induction b with
  | zero =>
    intro k _
    cases k with
    | zero => rfl
    | succ k =>
      unfold qpart
      have : (1 : ℕ) % p = 1 := Nat.mod_eq_of_lt (by omega)
      simp [this]
  | succ b ih =>
    intro k hk
    obtain ⟨k, rfl⟩ : ∃ k', k = k' + 1 := ⟨k - 1, by omega⟩
    unfold qpart
    have hpos : 0 < p ^ (b + 1) := by positivity
    have hmod : p ^ (b + 1) % p = 0 := Nat.mod_eq_zero_of_dvd (dvd_pow_self p (by omega))
    have hdiv : p ^ (b + 1) / p = p ^ b := by
      rw [pow_succ]; exact Nat.mul_div_cancel _ (by omega)
    simp only [hpos, hmod, decide_true, beq_self_eq_true, Bool.and_self, ite_true, hdiv]
    rw [ih k (by omega), pow_succ, mul_comm]

theorem firstDiv_pow {p b : ℕ} (hp : p.Prime) (hb : 1 ≤ b) :
    ∀ k d, 2 ≤ d → d ≤ p → p < d + k → firstDiv (p ^ b) d k = p := by
  intro k
  induction k with
  | zero => intro d _ hdp hk; omega
  | succ k ih =>
    intro d hd hdp hk
    unfold firstDiv
    by_cases h1 : p ^ b < d * d
    · simp only [h1, ite_true]
      have : b < 2 := by
        by_contra h2
        have : p ^ 2 ≤ p ^ b := Nat.pow_le_pow_right hp.pos (by omega)
        have : d * d ≤ p ^ 2 := by rw [sq]; exact Nat.mul_le_mul hdp hdp
        omega
      have : b = 1 := by omega
      subst this; simp
    · simp only [h1, ite_false]
      by_cases h2 : p ^ b % d = 0
      · simp only [h2, beq_self_eq_true, ite_true]
        obtain ⟨i, hi, hdi⟩ := (Nat.dvd_prime_pow hp).1 (Nat.dvd_of_mod_eq_zero h2)
        have : 1 ≤ i := by
          by_contra h0; have : i = 0 := by omega
          subst this; simp at hdi; omega
        have : p ≤ d := by
          rw [hdi]; exact le_trans (le_of_eq (pow_one p).symm) (Nat.pow_le_pow_right hp.pos this)
        omega
      · have hne : d ≠ p := by
          rintro rfl
          exact h2 (Nat.mod_eq_zero_of_dvd (dvd_pow_self d (by omega)))
        have : (p ^ b % d == 0) = false := by simp [h2]
        simp only [this, Bool.false_eq_true, ite_false]
        exact ih (d + 1) (by omega) (by omega) (by omega)

theorem ppB_pow {p b : ℕ} (hp : p.Prime) (hb : 1 ≤ b) : ppB (p ^ b) = true := by
  have h2 : 2 ≤ p ^ b := le_trans hp.two_le (by simpa using Nat.pow_le_pow_right hp.pos hb)
  have hlt : p < 2 + p ^ b := by
    have : p ≤ p ^ b := by simpa using Nat.pow_le_pow_right hp.pos hb
    omega
  unfold ppB
  rw [firstDiv_pow hp hb (p ^ b) 2 le_rfl hp.two_le hlt,
    qpart_pow hp.two_le b (p ^ b) (Nat.lt_pow_self (by have := hp.two_le; omega)).le]
  simp [h2]

/-! ## Reading SAFE terms off a configuration -/

theorem safe_le_pcmin {C : Config} {F c d : ℕ} (hx : CPart.pc F c d ∈ C.parts) :
    C.safe ≤ pcmin F c := by
  have h1 : C.safe ≤ F * pairs c := safe_le_term C hx (by simp [CPart.safeTerms, Part.terms])
  unfold pcmin
  split
  · rename_i h2
    have h3 : C.safe ≤ k0 F c :=
      safe_le_term C hx (by simp [CPart.safeTerms, Part.terms, h2, k0])
    exact le_min h1 h3
  · exact h1

/-- A foreign part of an admissible configuration: SAFE ≤ r when t = 1, else ≤ frBound r q. -/
theorem safe_le_fr {C : Config} (hC : GAdm C) {r t : ℕ} (hx : CPart.fr r t ∈ C.parts) :
    C.safe ≤ r ∨ ∃ f, 1 ≤ f ∧ t = C.q ^ f ∧ C.q ^ f ∣ r - 1 ∧ C.safe ≤ frBound r C.q := by
  obtain ⟨hr, -, ht, f, hf⟩ := hC.2.2.1 _ hx
  have hs : C.safe ≤ orb r t false := safe_le_term C hx (by simp [CPart.safeTerms])
  rcases Nat.eq_zero_or_pos f with h0 | hf1
  · left
    subst h0
    rw [hf, pow_zero] at hs
    exact hs.trans (by unfold orb; simp)
  · right
    refine ⟨f, hf1, hf, hf ▸ ht, ?_⟩
    rw [hf] at hs ht
    exact hs.trans (orb_le_frBound hC.2.1.two_le hr.two_le hf1 ht)

/-! ## The shape analysis -/

theorem perm_split (l : List CPart) (h : ∀ F r t, CPart.fo F r t ∉ l) :
    l.Perm (l.filter isPc ++ l.filter isFr) := by
  have hp := (List.filter_append_perm isPc l).symm
  have he : l.filter (fun x => !isPc x) = l.filter isFr := by
    apply List.filter_congr
    intro x hx
    cases x with
    | pc _ _ _ => rfl
    | fr _ _ => rfl
    | fo F r t => exact absurd hx (h F r t)
  rw [he] at hp; exact hp

theorem mem_pc {x : CPart} (h : isPc x = true) : ∃ F c d, x = .pc F c d := by
  cases x with
  | pc F c d => exact ⟨F, c, d, rfl⟩
  | _ => simp [isPc] at h

theorem mem_fr {x : CPart} (h : isFr x = true) : ∃ r t, x = .fr r t := by
  cases x with
  | fr r t => exact ⟨r, t, rfl⟩
  | _ => simp [isFr] at h

/-- **The upper half from the checks.** -/
theorem isBsafe_of_check {n B : ℕ} (hn : 614 ≤ n) (hnpp : ∀ p b, p.Prime → p ^ b ≠ n)
    (hw : ∃ C, GAdm C ∧ C.n = n ∧ C.safe = B) (hab : pairs n < 25 * B)
    (h1 : check1 n B = true) (h2 : check2 n B = true) (h3 : check3 n B = true) :
    IsBsafe n B := by
  refine ⟨hw, fun C hC hCn => ?_⟩
  by_contra hgt
  rw [not_le] at hgt
  have habove : pairs C.n < 25 * C.safe := by rw [hCn]; omega
  have hfo : C.FoFree := by
    intro F r t hx
    obtain ⟨hb, hFr⟩ := safe_le_bnd C hx
    obtain ⟨hF2, hrP, -, -, -⟩ := hC.2.2.1 _ hx
    have hlt : pairs C.n < 25 * bnd F r C.n := lt_of_lt_of_le habove (Nat.mul_le_mul_left 25 hb)
    obtain ⟨-, -, h614⟩ := d2_small hF2 hrP.two_le hFr (bnd_le_bnd0 F r C.n) hlt.le
    omega
  obtain ⟨D, g, f, hn', hs, hc, hr, -, hF15⟩ := prop1 C hC hfo habove.le
  have above' : pairs D.n < 25 * D.safe := by rw [hn']; omega
  have hB : B < D.safe := lt_of_lt_of_le hgt hs
  have hDn : D.n = n := by rw [hn', hCn]
  have hsh : ∀ x ∈ D.parts, share n ≤ x.sizeC := fun x hx => by
    have := Prop1.part_share D hx above'; rw [hDn] at this; unfold share; omega
  have hperm := perm_split D.parts f
  have hsum : n = ((D.parts.filter isPc).map CPart.sizeC).sum +
      ((D.parts.filter isFr).map CPart.sizeC).sum := by
    rw [← hDn, Config.n, Config.sizes, (hperm.map CPart.sizeC).sum_eq, List.map_append,
      List.sum_append]
  have hlen := length_split D.parts f
  -- the foreign list of D, for distinctness
  have hnd := g.2.2.2
  -- the class, if any
  have class_bound : ∀ F c d, CPart.pc F c d ∈ D.parts → ∃ b, 1 ≤ b ∧ c = D.p ^ b ∧ 1 ≤ F := by
    intro F c d hx
    obtain ⟨hF, ⟨b, hb, hc⟩, -⟩ := g.2.2.1 _ hx
    exact ⟨b, hb, hc, hF⟩
  match hPm : D.parts.filter isPc, hRm : D.parts.filter isFr with
  | [], [] =>
    rw [hPm, hRm] at hsum; simp at hsum; omega
  | [x], [] =>
    rw [hPm, hRm] at hsum
    obtain ⟨F, c, d, rfl⟩ := mem_pc (List.of_mem_filter (show x ∈ D.parts.filter isPc by rw [hPm]; simp))
    have hx : CPart.pc F c d ∈ D.parts := List.mem_of_mem_filter (show _ ∈ D.parts.filter isPc by rw [hPm]; simp)
    obtain ⟨b, hb, hcb, hF⟩ := class_bound F c d hx
    simp [CPart.sizeC] at hsum
    rcases Nat.lt_or_ge F 2 with hF2 | hF2
    · have : F = 1 := by omega
      subst this
      exact hnpp D.p b g.1 (by rw [← hcb]; omega)
    · have hFn : F ≤ n := by rw [hsum]; exact Nat.le_mul_of_pos_right F (by
        rw [hcb]; exact pow_pos g.1.pos b)
      have := List.all_eq_true.mp h1 F (List.mem_range.mpr (by omega))
      have hmod : n % F = 0 := by rw [hsum]; simp
      have hdiv : n / F = c := by rw [hsum]; exact Nat.mul_div_cancel_left c (by omega)
      simp [hF2, hmod, hdiv] at this
      exact absurd (le_trans (safe_le_pcmin hx) this) (by omega)
  | [], [y] =>
    rw [hPm, hRm] at hsum
    obtain ⟨r, t, rfl⟩ := mem_fr (List.of_mem_filter (show y ∈ D.parts.filter isFr by rw [hRm]; simp))
    have hy : CPart.fr r t ∈ D.parts := List.mem_of_mem_filter (show _ ∈ D.parts.filter isFr by rw [hRm]; simp)
    obtain ⟨hrP, -⟩ := g.2.2.1 _ hy
    simp [CPart.sizeC] at hsum
    exact hnpp r 1 hrP (by rw [pow_one]; omega)
  | [x], [y] =>
    rw [hPm, hRm] at hsum hlen
    simp only [List.length_cons, List.length_nil] at hlen
    obtain ⟨F, c, d, rfl⟩ := mem_pc (List.of_mem_filter (show x ∈ D.parts.filter isPc by rw [hPm]; simp))
    obtain ⟨r, t, rfl⟩ := mem_fr (List.of_mem_filter (show y ∈ D.parts.filter isFr by rw [hRm]; simp))
    have hx : CPart.pc F c d ∈ D.parts := List.mem_of_mem_filter (show _ ∈ D.parts.filter isPc by rw [hPm]; simp)
    have hy : CPart.fr r t ∈ D.parts := List.mem_of_mem_filter (show _ ∈ D.parts.filter isFr by rw [hRm]; simp)
    obtain ⟨b, hb, hcb, hF⟩ := class_bound F c d hx
    obtain ⟨hrP, -⟩ := g.2.2.1 _ hy
    have hF15' : F ≤ 15 := hF15 F c d hx (by omega)
    have hsx := hsh _ hx
    have hsy := hsh _ hy
    simp only [CPart.sizeC] at hsx hsy
    simp [CPart.sizeC] at hsum
    have := List.all_eq_true.mp h2 r (List.mem_range.mpr (by omega))
    have hcond : (share n ≤ r && r + share n ≤ n && tp r) = true := by
      simp [hsy, tp_of_prime hrP]; omega
    rw [hcond] at this
    simp only [Bool.not_true, Bool.false_or, Bool.or_eq_true] at this
    rcases this with htw | hcls
    · -- every twist of r is ≤ B
      unfold twAll at htw
      simp only [Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, List.mem_range] at htw
      obtain ⟨hrB, hall⟩ := htw
      rcases safe_le_fr g hy with h0 | ⟨f, hf1, -, hdv, hle⟩
      · omega
      · have hq := g.2.1
        have hqd' : D.q ∣ r - 1 := (dvd_pow_self D.q (by omega)).trans hdv
        have hr2 := hrP.two_le
        have hqle : D.q ≤ r - 1 := Nat.le_of_dvd (by omega) hqd'
        have hqr : D.q < r := by omega
        have := hall D.q hqr
        have hqd : (r - 1) % D.q = 0 := Nat.mod_eq_zero_of_dvd ((dvd_pow_self D.q (by omega)).trans hdv)
        simp [tp_of_prime hq, hqd] at this
        omega
    · simp only [List.all_eq_true, List.mem_range] at hcls
      have := hcls F (by omega)
      have hmod : (n - r) % F = 0 := by rw [show n - r = F * c by omega]; simp
      have hdiv : (n - r) / F = c := by
        rw [show n - r = F * c by omega]; exact Nat.mul_div_cancel_left c (by omega)
      have hpp : ppB c = true := by rw [hcb]; exact ppB_pow g.1 hb
      simp [hF, hmod, hdiv, hpp] at this
      exact absurd (le_trans (safe_le_pcmin hx) this) (by omega)
  | P', [y, z] =>
    obtain ⟨r, t, rfl⟩ := mem_fr (List.of_mem_filter (show y ∈ D.parts.filter isFr by rw [hRm]; simp))
    obtain ⟨r', t', rfl⟩ := mem_fr (List.of_mem_filter (show z ∈ D.parts.filter isFr by rw [hRm]; simp))
    have hy : CPart.fr r t ∈ D.parts := List.mem_of_mem_filter (show _ ∈ D.parts.filter isFr by rw [hRm]; simp)
    have hz : CPart.fr r' t' ∈ D.parts := List.mem_of_mem_filter (show _ ∈ D.parts.filter isFr by rw [hRm]; simp)
    obtain ⟨hrP, -⟩ := g.2.2.1 _ hy
    obtain ⟨hrP', -⟩ := g.2.2.1 _ hz
    have hsy := hsh _ hy
    have hsz := hsh _ hz
    simp only [CPart.sizeC] at hsy hsz
    -- distinct primes
    have hne : r ≠ r' := by
      intro he
      subst he
      have hfp := foreign_perm hperm
      have hnd' := hfp.nodup_iff.mp hnd
      rw [List.filterMap_append] at hnd'
      rw [hRm] at hnd'
      have := (List.nodup_append.mp hnd').2.1
      simp at this
    -- the class part's size
    have hPsz : P'.length ≤ 1 := by have := hc; rw [hPm] at this; exact this
    have hsumP : (P'.map CPart.sizeC).sum = 0 ∨ share n ≤ (P'.map CPart.sizeC).sum := by
      match P', hPsz with
      | [], _ => left; rfl
      | [x], _ =>
        right
        have hx : x ∈ D.parts := List.mem_of_mem_filter (show _ ∈ D.parts.filter isPc by rw [hPm]; simp)
        simpa using hsh x hx
    rw [hPm, hRm] at hsum
    simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil, CPart.sizeC] at hsum
    -- the pair check, in sorted order
    have key : ∀ a a' ta ta', CPart.fr a ta ∈ D.parts → CPart.fr a' ta' ∈ D.parts → a < a' →
        a.Prime → a'.Prime → share n ≤ a → share n ≤ a' →
        (a + a' = n ∨ a + a' + share n ≤ n) → D.safe ≤ B := by
      intro a a' ta ta' ha ha' hlt hap hap' hsa hsa' hsum'
      have hin : ∀ x, x.Prime → share n ≤ x → x ≤ n → x ∈ primesIn n := by
        intro x hx hs hxn
        simp [primesIn, List.mem_filter, List.mem_range, hs, tp_of_prime hx]; omega
      have hpair := List.all_eq_true.mp (List.all_eq_true.mp h3 a (hin a hap hsa (by omega)))
        a' (hin a' hap' hsa' (by omega))
      have hcond : (a < a' && (a + a' == n || a + a' + share n ≤ n)) = true := by
        rcases hsum' with h | h <;> simp [hlt, h]
      rw [hcond] at hpair
      simp only [Bool.not_true, Bool.false_or] at hpair
      unfold pairOK at hpair
      simp only [Bool.and_eq_true, decide_eq_true_eq, List.all_eq_true, List.mem_range] at hpair
      obtain ⟨⟨haB, ha'B⟩, hall⟩ := hpair
      rcases safe_le_fr g ha with h0 | ⟨f, hf1, -, hdv, hle⟩
      · omega
      rcases safe_le_fr g ha' with h0' | ⟨f', hf1', -, hdv', hle'⟩
      · omega
      have hq := g.2.1
      have hqa : D.q ∣ a - 1 := (dvd_pow_self D.q (by omega)).trans hdv
      have hqa' : D.q ∣ a' - 1 := (dvd_pow_self D.q (by omega)).trans hdv'
      have hqg : D.q < Nat.gcd (a - 1) (a' - 1) + 1 := by
        have := Nat.le_of_dvd (Nat.gcd_pos_of_pos_left _ (by have := hap.two_le; omega))
          (Nat.dvd_gcd hqa hqa')
        omega
      have := hall D.q hqg
      simp [tp_of_prime hq, Nat.mod_eq_zero_of_dvd hqa, Nat.mod_eq_zero_of_dvd hqa'] at this
      omega
    rcases Nat.lt_or_gt_of_ne hne with hlt | hlt
    · exact absurd (key r r' t t' hy hz hlt hrP hrP' hsy hsz (by omega)) (by omega)
    · exact absurd (key r' r t' t hz hy hlt hrP' hrP hsz hsy (by omega)) (by omega)
  | _ :: _ :: _, _ =>
    have := hc; rw [hPm] at this; simp at this
  | _, _ :: _ :: _ :: _ =>
    have := hr; rw [hRm] at this; simp at this

/-! ## The rows -/

theorem not_pp_2759 : ∀ p b, p.Prime → p ^ b ≠ 2759 := by
  intro p b hp h
  have h31 : (31 : ℕ) ∣ p ^ b := by rw [h]; norm_num
  have h89 : (89 : ℕ) ∣ p ^ b := by rw [h]; norm_num
  have e1 := (Nat.prime_dvd_prime_iff_eq (by norm_num) hp).1 ((by norm_num : (31 : ℕ).Prime).dvd_of_dvd_pow h31)
  have e2 := (Nat.prime_dvd_prime_iff_eq (by norm_num) hp).1 ((by norm_num : (89 : ℕ).Prime).dvd_of_dvd_pow h89)
  omega

theorem not_pp_2183 : ∀ p b, p.Prime → p ^ b ≠ 2183 := by
  intro p b hp h
  have h37 : (37 : ℕ) ∣ p ^ b := by rw [h]; norm_num
  have h59 : (59 : ℕ) ∣ p ^ b := by rw [h]; norm_num
  have e1 := (Nat.prime_dvd_prime_iff_eq (by norm_num) hp).1 ((by norm_num : (37 : ℕ).Prime).dvd_of_dvd_pow h37)
  have e2 := (Nat.prime_dvd_prime_iff_eq (by norm_num) hp).1 ((by norm_num : (59 : ℕ).Prime).dvd_of_dvd_pow h59)
  omega

set_option maxRecDepth 100000 in
theorem isBsafe_2759 : IsBsafe 2759 175813 := by
  refine isBsafe_of_check (by norm_num) not_pp_2759 ?_ (by norm_num [pairs]) checks_2759.1
    checks_2759.2.1 checks_2759.2.2
  refine ⟨Phase3.cfg2 653 11 2 1 1453 121, gadm_of_admB (by decide +kernel), ?_, by decide +kernel⟩
  rw [Phase3.cfg2_n]; norm_num

set_option maxRecDepth 100000 in
theorem isBsafe_2183 : IsBsafe 2183 114413 := by
  refine isBsafe_of_check (by norm_num) not_pp_2183 ?_ (by norm_num [pairs]) checks_2183.1
    checks_2183.2.1 checks_2183.2.2
  refine ⟨Phase3.cfg2 251 13 6 1 677 169, gadm_of_admB (by decide +kernel), ?_, by decide +kernel⟩
  rw [Phase3.cfg2_n]; norm_num

/-- **μ\*(2759) = 175813**, the minimum of the computed range, given `HypHuppert`. -/
theorem mu_eq_2759 (HH : Part0Fr.HypHuppert) : muStar 2759 = 175813 :=
  (e6_mu HH 2759 175813 (by norm_num) isBsafe_2759 (by norm_num [pairs])).2

/-- μ\*(2183) = 114413, given `HypHuppert`. -/
theorem mu_eq_2183 (HH : Part0Fr.HypHuppert) : muStar 2183 = 114413 :=
  (e6_mu HH 2183 114413 (by norm_num) isBsafe_2183 (by norm_num [pairs])).2

end Phase3Upper
