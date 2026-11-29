/-
# Phase 3: the finite family check behind a table row's upper half

Computable checks, kernel-decided at a given (n, B).  `Phase3.lean` proves that passing them
(with n ≥ 614 and n not a prime power) gives `E6.IsBsafe n B`.  Every check is over-permissive
— it admits candidates no admissible configuration has — so passing it is the stronger fact.

* `tp` — trial-division primality (`tp_of_prime`: every prime passes).
* `qpart m q` — the q-part of m (`dvd_qpart`: q^f ∣ m ⇒ q^f ∣ qpart m q).
* `ppB` — prime-power test (`ppB_pow`: every p^b with p prime, b ≥ 1, passes).
* `check1` — a class alone, F ≥ 2 blocks: F·C(c,2) or the within-class cross term ≤ B.
* `check2` — a class beside one foreign prime r ≥ (n+3)/5, F ≤ 15, n − r = F·c with c a prime
  power: the class's terms ≤ B, or every twist of r scores ≤ B.
* `check3` — two foreign primes r < r', both ≥ (n+3)/5, r + r' ≤ n: every common-q twist pair
  has one side ≤ B.
-/
import ArkCore

namespace Phase3Check
open ArkCore

/-- No divisor of r in [d, √r], scanning at most `k` candidates. -/
def ndf (r d : Nat) : Nat → Bool
  | 0 => true
  | k + 1 => if r < d * d then true else (r % d != 0 && ndf r (d + 1) k)

def tp (r : Nat) : Bool := 2 ≤ r && ndf r 2 r

/-- The largest power of q dividing m (for q ≥ 2, m ≥ 1, fuel ≥ log_q m). -/
def qpart (m q : Nat) : Nat → Nat
  | 0 => 1
  | k + 1 => if 0 < m && m % q == 0 then q * qpart (m / q) q k else 1

/-- The least divisor ≥ d of m, or m if none up to √m. -/
def firstDiv (m d : Nat) : Nat → Nat
  | 0 => m
  | k + 1 => if m < d * d then m else if m % d == 0 then d else firstDiv m (d + 1) k

def ppB (m : Nat) : Bool := 2 ≤ m && qpart m (firstDiv m 2 m) m == m

/-- A foreign block r at the full q-part of its twist. -/
def frBound (r q : Nat) : Nat := orb r (qpart (r - 1) q (r - 1)) false

/-- The within-class cross term, for F ≥ 2. -/
def k0 (F c : Nat) : Nat := (if F % 2 = 1 then F else F / 2) * c * c

/-- The smaller of a class's own SAFE terms. -/
def pcmin (F c : Nat) : Nat := if 2 ≤ F then min (F * pairs c) (k0 F c) else F * pairs c

def share (n : Nat) : Nat := (n + 3 + 4) / 5

def check1 (n B : Nat) : Bool :=
  (List.range (n + 1)).all fun F => !(2 ≤ F && n % F == 0) || decide (pcmin F (n / F) ≤ B)

/-- Every twist of the foreign block r scores ≤ B: t = 1 gives ≤ r, t = q^f gives ≤ frBound. -/
def twAll (r B : Nat) : Bool :=
  decide (r ≤ B) && (List.range r).all fun d => !(tp d && (r - 1) % d == 0) || decide (frBound r d ≤ B)

def check2 (n B : Nat) : Bool :=
  (List.range (n + 1)).all fun r =>
    !(share n ≤ r && r + share n ≤ n && tp r) || twAll r B ||
      (List.range 16).all fun F =>
        !(1 ≤ F && (n - r) % F == 0 && ppB ((n - r) / F)) || decide (pcmin F ((n - r) / F) ≤ B)

def pairOK (r r' B : Nat) : Bool :=
  decide (r ≤ B) && decide (r' ≤ B) &&
    (List.range (Nat.gcd (r - 1) (r' - 1) + 1)).all fun d =>
      !(tp d && (r - 1) % d == 0 && (r' - 1) % d == 0) || decide (min (frBound r d) (frBound r' d) ≤ B)

def primesIn (n : Nat) : List Nat := (List.range (n + 1)).filter fun r => share n ≤ r && tp r

def check3 (n B : Nat) : Bool :=
  let ps := primesIn n
  ps.all fun r => ps.all fun r' => !(r < r' && (r + r' == n || r + r' + share n ≤ n)) || pairOK r r' B

/-! ## The rows, kernel-checked -/

set_option maxRecDepth 100000 in
/-- n = 2759, B = 175813 (about 40 s in the kernel). -/
theorem checks_2759 :
    check1 2759 175813 = true ∧ check2 2759 175813 = true ∧ check3 2759 175813 = true :=
  ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩

set_option maxRecDepth 100000 in
/-- n = 2183, B = 114413. -/
theorem checks_2183 :
    check1 2183 114413 = true ∧ check2 2183 114413 = true ∧ check3 2183 114413 = true :=
  ⟨by decide +kernel, by decide +kernel, by decide +kernel⟩

end Phase3Check
