"""nm ladder for G = Z/12 acting regularly on 12 points (Illies's invariance group). Every quantity
is a min over G-invariant f with f(empty)=1 of e_max(f) (largest true set), under: a single p-subgroup's
congruence (no fusion, or G-fusion; in an abelian G the N, N* and iso levels all equal G-fusion), all at once
(CR), + exact balance, + balance on both halves at point 0. Also reports whether matched endpoints is
forced at each rung and Illies's own e_max. Usage: nm_z12.py"""
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
N = 12; FULL = (1 << N) - 1
rot = lambda m, k: ((m << k) | (m >> (N - k))) & FULL
cls = {}
for m in range(1 << N): cls.setdefault(min(rot(m, k) for k in range(N)), []).append(m)
keys = sorted(cls); cid = {}
for i, k in enumerate(keys):
    for m in cls[k]: cid[m] = i
size = [bin(k).count("1") for k in keys]
sgn = lambda m: -1 if bin(m).count("1") % 2 else 1
subs = {2: [6], 4: [3], 3: [4]}   # p-subgroups: <6> = C2, <3> = C4, <4> = C3, as (p, generator)
H = [("C2", 2, 6), ("C4", 2, 3), ("C3", 3, 4)]
fixed = {nm: [m for m in range(1 << N) if rot(m, g) == m] for nm, p, g in H}
def solve(groups, fusion=True, bal=False, halves=False, mismatched=False):
    M = cp_model.CpModel()
    if fusion: x = [M.new_bool_var("") for _ in keys]; f = lambda m: x[cid[m]]
    else:
        x = {m: M.new_bool_var("") for nm in groups for m in fixed[nm]}; f = lambda m: x[m]
    M.add(f(0) == 1)
    if mismatched: M.add(f(FULL) == 0)
    E = M.new_int_var(0, N, "E")
    dom = range(len(keys)) if fusion else x
    for i in dom:
        s = size[i] if fusion else bin(i).count("1")
        M.add(E >= s).only_enforce_if(x[i])
    for nm in groups:
        p = {"C2": 2, "C4": 2, "C3": 3}[nm]
        k = M.new_int_var(-5000, 5000, ""); M.add(sum(sgn(m) * f(m) for m in fixed[nm]) == p * k)
    if bal: M.add(sum(sgn(m) * f(m) for m in range(1 << N)) == 0)
    if halves:
        for b in (0, 1): M.add(sum(sgn(m) * f(m) for m in range(1 << N) if m & 1 == b) == 0)
    M.minimize(E); S = cp_model.CpSolver(); S.parameters.max_time_in_seconds = 120; S.parameters.num_workers = 2
    r = S.solve(M)
    return S.value(E) if r in (cp_model.OPTIMAL,) else ("infeasible" if r == cp_model.INFEASIBLE else "unknown")
print("Z/12 regular on 12 points:", len(keys), "orbits of subsets")
print("least orbit on points: C2 2, C4 4, C3 3, so mu*_nm = 4 (from C4)")
for nm, p, g in H:
    print(nm, "no fusion:", solve([nm], fusion=False), " G-fusion:", solve([nm]), " mismatched possible at G-fusion:", solve([nm], mismatched=True) != "infeasible")
allH = [h[0] for h in H]
print("CR:", solve(allH), " mismatched:", solve(allH, mismatched=True))
print("CR+bal:", solve(allH, bal=True), " mismatched:", solve(allH, bal=True, mismatched=True))
print("CR+bal+halves:", solve(allH, bal=True, halves=True), " mismatched:", solve(allH, bal=True, halves=True, mismatched=True))
