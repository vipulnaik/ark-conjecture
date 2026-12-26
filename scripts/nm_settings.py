"""nm ladder in other settings: graphs (S_n or A_n on pairs), directed (S_n or A_n on arcs),
3-uniform (S_n on triples). For each cyclic p-group candidate H in G (one generator with
p-power cycle lengths; even permutations only for A_n) it reports the least coordinate orbit
and whether H's congruence, with f constant on G-classes of H-fixed sets ("iso"), forces matched
endpoints. G-classes are computed by brute force over G with numpy, so n <= 8.
Usage: nm_settings.py SETTING N_MIN N_MAX [MAXT]   SETTING in pairs, apairs, arcs, aarcs, triples"""
import sys, itertools
import numpy as np
from nm_ladder import cyclic_candidates, feasible_mismatched, primes_upto

def coords(setting, n):
    if setting in ("pairs", "apairs"): return list(itertools.combinations(range(n), 2))
    if setting in ("arcs", "aarcs"): return list(itertools.permutations(range(n), 2))
    if setting == "triples": return list(itertools.combinations(range(n), 3))

def act(setting, g, c):
    im = tuple(g[x] for x in c)
    return im if setting in ("arcs", "aarcs") else tuple(sorted(im))

def is_even(g):
    seen, s = set(), 0
    for i in range(len(g)):
        if i in seen: continue
        j, L = i, 0
        while j not in seen: seen.add(j); j = g[j]; L += 1
        s += L - 1
    return s % 2 == 0

def run(setting, n, maxt):
    C = coords(setting, n); idx = {c: i for i, c in enumerate(C)}
    alt = setting in ("apairs", "aarcs")
    G = [g for g in itertools.permutations(range(n)) if not alt or is_even(g)]
    out = []
    for p in primes_upto(n):
        for name, gens in cyclic_candidates(n, p):
            g0 = gens[0]
            if alt and not is_even(g0): continue
            # coordinate orbits of <g0>
            seen, orbs = set(), []
            for c in C:
                if c in seen: continue
                o, x = [], c
                while x not in seen: seen.add(x); o.append(idx[x]); x = act(setting, g0, x)
                orbs.append(o)
            t = len(orbs); minorb = min(len(o) for o in orbs)
            if t > maxt:
                out.append((p, name, t, minorb, "skipped")); continue
            omask = [sum(1 << i for i in o) for o in orbs]
            def subset_or(vals):
                A = np.zeros(1, dtype=np.uint64)
                for v in vals: A = np.concatenate([A, A | np.uint64(v)])
                return A
            base = subset_or(omask)
            best = base.copy()
            for g in G:
                perm = [idx[act(setting, g, c)] for c in C]
                img = [sum(1 << perm[i] for i in o) for o in orbs]
                np.minimum(best, subset_or(img), out=best)
            sz = np.array([sum(len(orbs[i]) for i in range(t) if m >> i & 1) for m in range(1 << t)])
            sgn = np.where(sz % 2 == 0, 1, -1)
            full = (1 << t) - 1
            cls = {}
            for m in range(1 << t):
                k = int(best[m]); e = cls.setdefault(k, [0, False, False])
                e[0] += int(sgn[m]); e[1] |= (m == 0); e[2] |= (m == full)
            forced = not feasible_mismatched(p, [(c % p, a, b) for c, a, b in cls.values()])
            out.append((p, name, t, minorb, "FORCES" if forced else "no"))
    return out

if __name__ == "__main__":
    s, a, b = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    maxt = int(sys.argv[4]) if len(sys.argv) > 4 else 16
    for n in range(a, b + 1):
        res = run(s, n, maxt)
        mu = max(r[3] for r in res)
        forcing = [r[1] for r in res if r[4] == "FORCES"]
        skipped = [r[1] for r in res if r[4] == "skipped"]
        print(f"{s} n={n} N={len(coords(s, n))} mu*_nm(cyclic) >= {mu} forcing-at-iso: {forcing or 'none'} skipped: {skipped or 'none'}", flush=True)
        for r in res: print("   ", *r, flush=True)
