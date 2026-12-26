"""Closed-form first two levels of m(p) for graphs at n = k p, 1 <= k < p, p odd >= 5 (rv-mismatched-endpoints.md
§3a): level p is one class with residue k/2; level 2p has 2C_p (residue k(k-1)/8, if k >= 2), and the 4-regular
circulant classes on one block, residue -k/2 each (floor(q/2) of them, q = (p-1)/2, one fewer if q is even), plus
-k/4 for the half-size orbit when q is even. Prints the prediction p / 2p / >2p and compares with nm_mp output.
Also checks the first level for n = k p + 1 (m(p) = p iff k = 1, 2 or -2 mod p). Usage: nm_level2p.py NMP_OUTPUT"""
import sys, re
def inv(a, p): return pow(a % p, p - 2, p)
def predict(n, p):
    k = n // p; q = (p - 1) // 2
    h = inv(2, p)
    if k == 1 and p == 5: return "forced (the level-2p circulant is K_5)"
    if (1 + k * h) % p == 0: return p
    reach = {1, (1 + k * h) % p}
    A = q // 2 - (1 if q % 2 == 0 else 0)
    for _ in range(A): reach |= {(x - k * h) % p for x in reach}
    if q % 2 == 0: reach |= {(x - k * inv(4, p)) % p for x in reach}
    if k >= 2: reach |= {(x + k * (k - 1) * inv(8, p)) % p for x in reach}
    return 2 * p if 0 in reach else ">2p"
data = {}
for l in open(sys.argv[1]):
    n = int(re.search(r"n=(\d+)", l).group(1))
    for p, v in re.findall(r"m\((\d+)\)=(\d+)", l): data[(n, int(p))] = int(v)
ok = bad = 0
for (n, p), v in sorted(data.items()):
    if p < 5 or n % p or n // p >= p: continue
    pr = predict(n, p)
    good = (pr == v) or (pr == ">2p" and v > 2 * p) or (str(pr).startswith("forced") and v == n * (n - 1) // 2)
    ok += good; bad += not good
    print(f"n={n} p={p} k={n//p}: predicted {pr}, computed {v}{'' if good else '  MISMATCH'}")
print(f"{ok} agree, {bad} disagree")
# n = k p + 1, 1 <= k < p, p odd: first level m(p) = p iff k = 1, 2 or -2 (mod p) (p-cycle k/2, star -k)
ok = bad = 0
for n in range(4, 200):
    for p in range(3, n):
        if any(p % d == 0 for d in range(2, p)) or (n - 1) % p or (n - 1) // p >= p: continue
        k = (n - 1) // p
        if (n, p) not in data and not any(nn == n for nn, _ in data): continue
        v = data.get((n, p), 1)   # values <= 2 are not printed by nm_mp.py
        pred_p = k % p in (1, 2, (p - 2) % p)
        good = (v == p) if pred_p else (v > p)
        ok += good; bad += not good
        print(f"n={n} p={p} k={k} (n = kp + 1): predicted {'p' if pred_p else '> p'}, computed {v}{'' if good else '  MISMATCH'}")
print(f"{ok} agree, {bad} disagree")
