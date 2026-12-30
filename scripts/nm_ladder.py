#!/usr/bin/env python3
"""The non-monotone (nm) ladder for graph properties on n vertices.

f is an S_n-invariant function on graphs (edge sets) with f(empty) = 1. Non-evasive f is
balanced (sum_S (-1)^|S| f(S) = 0), and for every p-subgroup H of S_n
    sum over H-fixed edge sets S of (-1)^|S| f(S) = 0 (mod p).
H-fixed edge sets are unions of H's orbits on pairs. This script asks, per candidate H and per
fusion level, whether some f with f(empty) = 1 and f(K_n) = 0 (mismatched endpoints) satisfies
the congruence; if not, that rung forces matched endpoints.

Fusion levels (f is constant on each class of H-fixed sets):
  none : every fixed set is its own class
  N    : orbits of the normaliser N_{S_n}(H) on fixed sets            (n <= 8)
  Nstar: orbits of the stabiliser of H's orbit partition on pairs      (n <= 8)
  iso  : isomorphism classes of the fixed graphs (pynauty)
Also: mu*_nm candidates (max over H of min orbit size on pairs), the simultaneous (min-max,
"nm-CR") verdict over all candidate H, and global balance alone, both for n <= 7.

Candidate H: the cyclic group of every cycle type whose cycles have p-power length, and the
Sylow p-subgroup of every Young subgroup prod S_{p^k_i} (n = sum p^k_i). Not every p-subgroup
up to conjugacy; groups with more than MAXT orbits on pairs are skipped and reported.

Usage: nm_ladder.py N_MIN N_MAX
"""
import itertools, math, sys
from collections import defaultdict
import pynauty

import os
MAXT = int(os.environ.get('NM_MAXT', '22'))


def primes_upto(n):
    return [p for p in range(2, n + 1) if all(p % d for d in range(2, int(p ** .5) + 1))]


def pairs(n):
    return [(i, j) for i in range(n) for j in range(i + 1, n)]


def perm_from_cycles(n, cycles):
    g = list(range(n))
    for c in cycles:
        for a, b in zip(c, c[1:] + c[:1]):
            g[a] = b
    return tuple(g)


def cyclic_candidates(n, p):
    """One generator per multiset of p-power cycle lengths (>1), fixed points elsewhere."""
    lens = []
    q = p
    while q <= n:
        lens.append(q)
        q *= p
    out = []
    def rec(rem, start, acc):
        if acc:
            pts, cyc = 0, []
            for L in acc:
                cyc.append(list(range(pts, pts + L)))
                pts += L
            out.append(("C" + "+".join(map(str, acc)), [perm_from_cycles(n, cyc)]))
        for i in range(start, len(lens)):
            if lens[i] <= rem:
                rec(rem - lens[i], i, acc + [lens[i]])
    rec(n, 0, [])
    return out


def sylow_block_gens(base, p, k):
    """Generators of a Sylow p-subgroup of S_{p^k} on points base..base+p^k-1 (base-p digits)."""
    gens = []
    m = p ** k
    for j in range(k):
        for prefix in range(p ** j):
            g = {}
            for x in range(m):
                digits = [(x // p ** i) % p for i in range(k)]
                pre = sum(digits[i] * p ** i for i in range(j))
                if pre == prefix:
                    digits[j] = (digits[j] + 1) % p
                y = sum(d * p ** i for i, d in enumerate(digits))
                g[base + x] = base + y
            gens.append(g)
    return gens


def young_sylow_candidates(n, p):
    out = []
    pw = []
    q = p
    while q <= n:
        pw.append(q)
        q *= p
    def rec(rem, start, acc):
        if acc:
            gens, base = [], 0
            for L in acc:
                k = round(math.log(L, p))
                for g in sylow_block_gens(base, p, k):
                    full = list(range(n))
                    for a, b in g.items():
                        full[a] = b
                    gens.append(tuple(full))
                base += L
            out.append(("Syl" + "+".join(map(str, acc)), gens))
        for i in range(start, len(pw)):
            if pw[i] <= rem:
                rec(rem - pw[i], i, acc + [pw[i]])
    rec(n, 0, [])
    return out


def edge_orbits(n, gens):
    E = pairs(n)
    idx = {e: i for i, e in enumerate(E)}
    parent = list(range(len(E)))
    def find(a):
        while parent[a] != a:
            parent[a] = parent[parent[a]]
            a = parent[a]
        return a
    for g in gens:
        for i, (a, b) in enumerate(E):
            x, y = sorted((g[a], g[b]))
            ra, rb = find(i), find(idx[(x, y)])
            if ra != rb:
                parent[ra] = rb
    groups = defaultdict(list)
    for i in range(len(E)):
        groups[find(i)].append(i)
    return list(groups.values()), E, idx


def canon(n, E, edgeset):
    adj = {v: [] for v in range(n)}
    for i in edgeset:
        a, b = E[i]
        adj[a].append(b)
        adj[b].append(a)
    g = pynauty.Graph(n, adjacency_dict=adj)
    return pynauty.certificate(g)


def group_elements(n, gens):
    ident = tuple(range(n))
    seen = {ident}
    frontier = [ident]
    while frontier:
        new = []
        for h in frontier:
            for g in gens:
                c = tuple(g[h[i]] for i in range(n))
                if c not in seen:
                    seen.add(c)
                    new.append(c)
        frontier = new
    return seen


def feasible_mismatched(p, classes):
    """classes: list of (residue contribution mod p if f = 1, is_empty, is_full).
    Is there f with f(empty)=1, f(full)=0 and total = 0 mod p?"""
    reach = {0}
    for c, is_empty, is_full in classes:
        if is_empty:
            reach = {(r + c) % p for r in reach}
        elif is_full:
            continue
        else:
            reach = reach | {(r + c) % p for r in reach}
    return 0 in reach


def analyse(n, name, p, gens, do_N):
    orbs, E, idx = edge_orbits(n, gens)
    t = len(orbs)
    minorb = min(len(o) for o in orbs)
    res = {"name": name, "p": p, "t": t, "minorb": minorb}
    if t > MAXT:
        res["skipped"] = True
        return res
    full = (1 << t) - 1
    osz = [len(o) for o in orbs]
    def size(m):
        return sum(osz[i] for i in range(t) if m >> i & 1)
    def members(m):
        s = []
        for i in range(t):
            if m >> i & 1:
                s.extend(orbs[i])
        return s
    def sgn(m):
        return 1 if size(m) % 2 == 0 else -1
    # none
    cl = [(sgn(m) % p, m == 0, m == full) for m in range(1 << t)]
    res["none"] = feasible_mismatched(p, cl)
    # iso
    byc = defaultdict(lambda: [0, False, False])
    for m in range(1 << t):
        c = byc[canon(n, E, members(m))]
        c[0] += sgn(m)
        c[1] = c[1] or m == 0
        c[2] = c[2] or m == full
    cl = [(c % p, e0, e1) for c, e0, e1 in byc.values()]
    res["iso"] = feasible_mismatched(p, cl)
    res["iso_classes"] = len(byc)
    if do_N:
        H = group_elements(n, gens)
        orb_of = {}
        for oi, o in enumerate(orbs):
            for e in o:
                orb_of[e] = oi
        Nmasks, Nsmasks = [], []
        for g in itertools.permutations(range(n)):
            ginv = [0] * n
            for i, x in enumerate(g):
                ginv[x] = i
            # action on pairs
            img = [idx[tuple(sorted((g[a], g[b])))] for (a, b) in E]
            # N*: maps orbits to orbits
            ok = True
            omap = {}
            for oi, o in enumerate(orbs):
                tgt = {orb_of[img[e]] for e in o}
                if len(tgt) != 1:
                    ok = False
                    break
                omap[oi] = tgt.pop()
            if not ok:
                continue
            Nsmasks.append(omap)
            # N: g H g^-1 = H
            if all(tuple(g[h[ginv[i]]] for i in range(n)) in H for h in gens):
                Nmasks.append(omap)
        for key, maps in (("N", Nmasks), ("Nstar", Nsmasks)):
            seen = {}
            cls = []
            for m in range(1 << t):
                if m in seen:
                    continue
                orbit = set()
                for om in maps:
                    mm = 0
                    for i in range(t):
                        if m >> i & 1:
                            mm |= 1 << om[i]
                    orbit.add(mm)
                for mm in orbit:
                    seen[mm] = True
                c = sum(sgn(mm) for mm in orbit) % p
                cls.append((c, 0 in orbit, full in orbit))
            res[key] = feasible_mismatched(p, cls)
            res[key + "_classes"] = len(cls)
    return res


def global_and_cr(n, cands):
    """All graphs on n vertices by iso class; global balance and simultaneous congruences."""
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
    empty = canon(n, E, [])
    fullc = canon(n, E, list(range(N)))
    keys = list(cls)
    # global balance: subset sum
    weights = [(-1) ** cls[k][1] * cls[k][0] for k in keys]
    off = sum(abs(w) for w in weights)
    reach = 1 << off  # value 0 at bit off
    base = 0
    for k, w in zip(keys, weights):
        if k == empty:
            base += w
        elif k == fullc:
            continue
        else:
            reach |= (reach << w) if w > 0 else (reach >> -w)
    target = off - base
    bal = target >= 0 and (reach >> target) & 1 == 1
    # simultaneous congruences (plus balance, optional) by CP-SAT
    out = {"classes": len(keys), "balance_feasible": bool(bal)}
    for with_bal in (False, True):
        m = cp_model.CpModel()
        x = {k: m.new_bool_var("") for k in keys}
        m.add(x[empty] == 1)
        m.add(x[fullc] == 0)
        for name, p, gens in cands:
            orbs, _, _ = edge_orbits(n, gens)
            t = len(orbs)
            if t > MAXT:
                continue
            coef = defaultdict(int)
            for mask in range(1 << t):
                s = []
                for i in range(t):
                    if mask >> i & 1:
                        s.extend(orbs[i])
                coef[canon(n, E, s)] += (-1) ** len(s)
            kv = m.new_int_var(-(1 << t), 1 << t, "")
            m.add(sum(c * x[k] for k, c in coef.items()) == p * kv)
        if with_bal:
            m.add(sum(w * x[k] for k, w in zip(keys, weights)) == 0)
        sol = cp_model.CpSolver()
        sol.parameters.max_time_in_seconds = 300
        st = sol.solve(m)
        out["cr" + ("+bal" if with_bal else "")] = sol.status_name(st)
    return out


def main():
    nmin, nmax = int(sys.argv[1]), int(sys.argv[2])
    for n in range(nmin, nmax + 1):
        print(f"=== n = {n} (N = {n*(n-1)//2}) ===", flush=True)
        cands = []
        for p in primes_upto(n):
            for name, gens in cyclic_candidates(n, p) + young_sylow_candidates(n, p):
                cands.append((name, p, gens))
        best = (0, None)
        for name, p, gens in cands:
            r = analyse(n, name, p, gens, do_N=(n <= 8))
            if r["minorb"] > best[0]:
                best = (r["minorb"], f"{name} (p={p})")
            if r.get("skipped"):
                print(f"  p={p} {name:16s} t={r['t']:3d} minorb={r['minorb']:3d} skipped (t > {MAXT})")
                continue
            def v(k):
                return "-" if k not in r else ("mismatch-feasible" if r[k] else "FORCES")
            extra = ""
            if "N" in r:
                extra = f" N={v('N')}[{r['N_classes']}] N*={v('Nstar')}[{r['Nstar_classes']}]"
            print(f"  p={p} {name:16s} t={r['t']:3d} minorb={r['minorb']:3d} none={v('none')}"
                  f"{extra} iso={v('iso')}[{r['iso_classes']}]", flush=True)
        print(f"  mu*_nm candidate max: {best[0]} via {best[1]}")
        if n <= 7:
            g = global_and_cr(n, cands)
            print(f"  all {g['classes']} classes: global balance alone "
                  f"{'mismatch-feasible' if g['balance_feasible'] else 'FORCES'}; "
                  f"simultaneous congruences: {g['cr']}; with balance: {g['cr+bal']}", flush=True)


if __name__ == "__main__":
    main()
