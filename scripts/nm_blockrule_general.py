"""The block rule for every prime p dividing n(n - 1), any cofactor (rv-mismatched-endpoints.md §3a). Since m(p)
does not depend on the p-group used, take H = C_{p^a}^m acting on m blocks of size p^a (plus the fixed vertex when
p^a || n - 1), with p^a || n or n - 1 and p not dividing m. Every H-fixed graph then has a multiple of p^a edges.
The graphs p^{a-1} Cay(Z_p, S) on a block, with a star bit, reproduce the prime case with k replaced by m and every
edge count multiplied by p^{a-1}, so m(p) <= p^{a-1} * m_rule(p, m, r) (an upper bound; for a = 1 it is exact).
Compares with nm_mp output. Usage: nm_blockrule_general.py NMP_OUTPUT [L]"""
import sys, re
sys.argv_saved = list(sys.argv); sys.argv = ["x", "5", "3"]
exec(open("nm_blockrule.py").read().split("PMAX, L =")[0])
sys.argv = sys.argv_saved
L = int(sys.argv[2]) if len(sys.argv) > 2 else 4
data = {}
for l in open(sys.argv[1]):
    n = int(re.search(r"n=(\d+)", l).group(1))
    for p_, v in re.findall(r"m\((\d+)\)=(\d+)", l): data[(n, int(p_))] = int(v)
ok = bad = 0
for (n, p), v in sorted(data.items()):
    if p < 3: continue
    for r in (0, 1):
        x = n - r; a = 0
        while x % p == 0: x //= p; a += 1
        if a == 0: continue
        mm = x; pa = p ** a
        val = m_rule(p, mm, r, L, allow_full=(a >= 2))   # p^{a-1} K_p on a block is not K_n when a >= 2
        bound = None if val is None else val // p * pa
        exact_claim = (a == 1)
        if bound is None:
            good = v == n * (n - 1) // 2
        else:
            good = (v == bound) if exact_claim else (v <= bound)
        ok += good; bad += not good
        print(f"n={n} p={p} p^a={pa} m={mm} r={r}: rule {'=' if exact_claim else '<='} {bound}, computed {v}{'' if good else '  MISMATCH'}")
print(f"{ok} agree, {bad} disagree")
# Scan for the uniform bound m(p) <= 3 p^a at small p: the rule depends on the cofactor m only through m mod p
# (falling factorials mod p), so representatives m = residue + p cover every m > p; m < p is nm_blockrule.py's scan.
worst = {}
for p in (3, 5, 7, 11, 13, 17, 19, 23):
    for res in range(1, p):
        for r in (0, 1):
            v = m_rule(p, res + p, r, L, allow_full=True)
            worst[p] = max(worst.get(p, 0), v // p if v else 99)
print("largest level over residues m mod p, m > p (both r):", worst)
