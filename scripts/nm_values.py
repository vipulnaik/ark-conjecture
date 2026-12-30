#!/usr/bin/env python3
"""Values of the nm ladder's projections for graphs on n vertices (n small).

For a p-subgroup H and a fusion level X (none, N, N*, iso), m_X(H) is the least e_max of an f
with f(empty) = 1 that is constant on the X-classes of H-fixed sets and satisfies H's
congruence; it is C(n,2) when every such f has f(K_n) = 1 (H forces matched endpoints).
mu*_{nm,X}(n) = max over H. Coarser fusion gives a stronger rung, so
    mu*_nm <= mu_none <= mu_N <= mu_N* <= mu_iso.
mu*_nm itself is max over H of the least H-orbit on pairs. The min-max values (all
congruences at once; also with exact global balance) are computed for n <= 7.
H runs over every nontrivial subgroup of a Sylow p-subgroup of S_n, for every p.

Usage: nm_values.py n [MAXT]
"""
import itertools, sys
from collections import defaultdict
import nm_ladder
from nm_ladder import primes_upto, young_sylow_candidates, group_elements, edge_orbits, canon, pairs
from nm_exhaustive import subgroups


def threshold(p, classes, N):
    """classes: (residue, size, is_empty, is_full). Least s such that some choice of
    non-empty classes of size <= s (full allowed only at s = N) gives 1 + sum = 0 mod p."""
    mids = sorted((sz, c) for c, sz, e0, e1 in classes if not e0)
    reach = {1 % p}
    for sz, c in mids:
        reach = reach | {(r + c) % p for r in reach}
        if 0 in reach:
            return sz
    return None


def levels(n, p, gens, do_N):
    orbs, E, idx = edge_orbits(n, gens)
    t = len(orbs)
    N = len(E)
    out = {"minorb": min(len(o) for o in orbs), "t": t}
    if t > nm_ladder.MAXT:
        return out
    osz = [len(o) for o in orbs]
    full = (1 << t) - 1
    size = [sum(osz[i] for i in range(t) if m >> i & 1) for m in range(1 << t)]
    sgn = [1 if s % 2 == 0 else -1 for s in size]
    def mem(m):
        s = []
        for i in range(t):
            if m >> i & 1:
                s.extend(orbs[i])
        return s
    out["none"] = threshold(p, [(sgn[m] % p, size[m], m == 0, m == full) for m in range(1 << t)], N)
    byc = defaultdict(list)
    for m in range(1 << t):
        byc[canon(n, E, mem(m))].append(m)
    out["iso"] = threshold(p, [(sum(sgn[m] for m in ms) % p, size[ms[0]], 0 in ms, full in ms)
                               for ms in byc.values()], N)
    if do_N:
        H = group_elements(n, gens)
        orb_of = {e: oi for oi, o in enumerate(orbs) for e in o}
        maps = {"N": [], "Nstar": []}
        for g in itertools.permutations(range(n)):
            img = [idx[tuple(sorted((g[a], g[b])))] for (a, b) in E]
            om = {}
            ok = True
            for oi, o in enumerate(orbs):
                tg = {orb_of[img[e]] for e in o}
                if len(tg) != 1:
                    ok = False
                    break
                om[oi] = tg.pop()
            if not ok:
                continue
            maps["Nstar"].append(om)
            ginv = [0] * n
            for i, x in enumerate(g):
                ginv[x] = i
            if all(tuple(g[h[ginv[i]]] for i in range(n)) in H for h in gens):
                maps["N"].append(om)
        for key, ms_ in maps.items():
            seen = set()
            cls = []
            for m in range(1 << t):
                if m in seen:
                    continue
                orb = set()
                for om in ms_:
                    orb.add(sum(1 << om[i] for i in range(t) if m >> i & 1))
                seen |= orb
                cls.append((sum(sgn[x] for x in orb) % p, size[m], 0 in orb, full in orb))
            out[key] = threshold(p, cls, N)
    return out


def minmax(n, allH, with_bal):
    from ortools.sat.python import cp_model
    import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
    E = pairs(n)
    N = len(E)
    cls = {}
    for mask in range(1 << N):
        s = [i for i in range(N) if mask >> i & 1]
        c = canon(n, E, s)
        if c not in cls:
            cls[c] = [0, len(s)]
        cls[c][0] += 1
    empty, fullc = canon(n, E, []), canon(n, E, list(range(N)))
    keys = list(cls)
    cons = []
    for p, gens in allH:
        orbs, _, _ = edge_orbits(n, gens)
        t = len(orbs)
        if t > nm_ladder.MAXT:
            continue
        coef = defaultdict(int)
        for mask in range(1 << t):
            s = []
            for i in range(t):
                if mask >> i & 1:
                    s.extend(orbs[i])
            coef[canon(n, E, s)] += (-1) ** len(s)
        cons.append((p, dict(coef), t))
    for s_max in range(1, N + 1):
        m = cp_model.CpModel()
        x = {k: m.new_bool_var("") for k in keys}
        m.add(x[empty] == 1)
        for k in keys:
            if cls[k][1] > s_max:
                m.add(x[k] == 0)
        for p, coef, t in cons:
            kv = m.new_int_var(-(1 << t), 1 << t, "")
            m.add(sum(c * x[k] for k, c in coef.items()) == p * kv)
        if with_bal:
            m.add(sum((-1) ** cls[k][1] * cls[k][0] * x[k] for k in keys) == 0)
        sol = cp_model.CpSolver()
        sol.parameters.max_time_in_seconds = 120
        st = sol.solve(m)
        if sol.status_name(st) in ("OPTIMAL", "FEASIBLE"):
            return s_max
        if sol.status_name(st) == "UNKNOWN":
            return f">={s_max} (timeout)"
    return N


def main():
    n = int(sys.argv[1])
    nm_ladder.MAXT = int(sys.argv[2]) if len(sys.argv) > 2 else 16
    N = n * (n - 1) // 2
    best = defaultdict(int)
    skipped = 0
    allH = []
    for p in primes_upto(n):
        name, gens = max(young_sylow_candidates(n, p), key=lambda c: len(group_elements(n, c[1])))
        for H in subgroups(n, gens):
            if len(H) == 1:
                continue
            r = levels(n, p, list(H), do_N=(n <= 7))
            best["nm"] = max(best["nm"], r["minorb"])
            if "none" not in r:
                skipped += 1
                continue
            allH.append((p, list(H)))
            for k in ("none", "N", "Nstar", "iso"):
                if k in r:
                    best[k] = max(best[k], N if r[k] is None else r[k])
    row = {k: best.get(k, "-") for k in ("nm", "none", "N", "Nstar", "iso")}
    if n <= 7:
        row["cr"] = minmax(n, allH, False)
        row["cr+bal"] = minmax(n, allH, True)
    print(f"n={n} N={N} skipped={skipped} " + " ".join(f"{k}={v}" for k, v in row.items()), flush=True)


if __name__ == "__main__":
    main()
