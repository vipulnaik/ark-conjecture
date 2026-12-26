"""Exact m(p) for n = k p + r, r in {0, 1}, 1 <= k < p, p odd >= 5, by the computable rule of
rv-mismatched-endpoints.md §3a. A Sylow p-subgroup P = C_p^k has edge orbits of size p (within a block, and
block-to-fixed-vertex when r = 1) and p^2 (across blocks, never used below L p edges when L < p). So a P-fixed graph
with at most L p edges is a choice, per block, of a set S of difference classes (a circulant) and, if r = 1, whether
the fixed vertex is joined to the block. Its iso class is the multiset of per-block types (S up to the multiplier
group, which acts on each block separately (Turner), and the star bit). Residue of a class = sign x number of
P-fixed members (class-size lemma). m(p) = least level at which 1 plus some residues is 0 mod p.
Usage: nm_blockrule.py P_MAX L_MAX [NMP_OUTPUT to compare]"""
import sys, itertools, re
from collections import Counter
from math import comb, factorial
def rot_orbits(q, size):
    """Orbits of r-subsets of Z/q under rotation (the multiplier group mod +-1 is cyclic of order q)."""
    seen, out = set(), []
    for S in itertools.combinations(range(q), size):
        if S in seen: continue
        orb = {tuple(sorted((x + s) % q for x in S)) for s in range(q)}
        seen |= orb; out.append(len(orb))
    return out   # list of orbit sizes
def m_rule(p, k, r, L, allow_full=False):
    q = (p - 1) // 2
    # block types with c difference classes (c p edges) and star bit b (b p edges): (c, b, orbit index) -> orbit size
    types = []
    for c in range(0, min(L, q) + 1):
        for oi, osz in enumerate(rot_orbits(q, c) if c else [1]):
            for b in ([0, 1] if r == 1 else [0]):
                if c + b == 0 or c + b > L: continue
                if c == q and b == 0 and k == 1 and r == 0 and not allow_full: continue   # K_p = K_n
                types.append(((c, b, oi), c + b, osz))
    reach = {1 % p}
    for level in range(1, L + 1):
        # classes with exactly `level` p edges: multisets of types (at most k blocks used) with total weight = level
        res = []
        def rec(i, left, chosen):
            if left == 0:
                cnt = Counter(chosen); used = sum(cnt.values())
                if used > k: return
                # number of P-fixed members: choose which blocks get which type, times orbit sizes
                ways = factorial(k) // factorial(k - used)
                for t, mlt in cnt.items(): ways //= factorial(mlt)
                for t in chosen: ways *= dict((tt, o) for tt, _, o in types)[t]
                if r == 1 and k * p + 1 == 0: pass
                sign = -1 if (level * p) % 2 else 1
                res.append(sign * ways % p); return
            for j in range(i, len(types)):
                t, w, _ = types[j]
                if w <= left: rec(j, left - w, chosen + [t])
        rec(0, level, [])
        for v in res: reach |= {(x + v) % p for x in reach}
        if 0 in reach: return level * p
    return None
PMAX, L = int(sys.argv[1]), int(sys.argv[2])
data = {}
if len(sys.argv) > 3:
    for l in open(sys.argv[3]):
        n = int(re.search(r"n=(\d+)", l).group(1))
        for p_, v in re.findall(r"m\((\d+)\)=(\d+)", l): data[(n, int(p_))] = int(v)
agree = dis = 0; worst = {}
for p in range(5, PMAX + 1):
    if any(p % d == 0 for d in range(2, p)): continue
    for k in range(1, p):
        for r in (0, 1):
            n = k * p + r; v = m_rule(p, k, r, L)
            if (n, p) in data:
                good = (data[(n, p)] == v) or (v is None and data[(n, p)] in (n * (n - 1) // 2,))
                agree += good; dis += not good
                if not good: print("MISMATCH", n, p, v, data[(n, p)])
            worst[p] = max(worst.get(p, 0), (v or 10 ** 9) // p)
print("agreement with nm_mp:", agree, "agree,", dis, "disagree")
print("largest level m(p)/p over k < p, r in {0,1}:", {p: (w if w < 10 ** 8 else f'>{L}') for p, w in worst.items()})
