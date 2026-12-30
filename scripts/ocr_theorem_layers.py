#!/usr/bin/env python3
"""ocr_theorem_layers.py -- which constraint layer the 2p and 3p theorems use (burnside-ring-view.md §7.1b).

For the theorems' three groups (§7.5: U1, U2, U3 on {0,1} x Z/p; §7.7: U1, U2, U3 on Z/3 x Z/p) the mark
equations sum_C s_H(C) x_C = 1 are set up over the isomorphism classes C of their invariant graphs (nauty
certificates), and tested at the decisive budgets, mu* and the theorem's bound minus 1, under:
  linear       x rational (rank test);
  lattice      x integer (exact Hermite-normal-form test), with the primes l at which the system fails mod l;
  0/1          each class in or out (CP-SAT);
  0/1+closure  plus labelled containment between the groups' invariant graphs (a subset of true embedding,
               so INFEASIBLE stays a proof).
At n = 6 it also checks that the triple plus the regular S_3 is linearly infeasible at 8 (the §7.1a certificate).
usage: python3 ocr_theorem_layers.py   (needs pynauty, ortools, numpy; about a minute)
"""
import itertools
from fractions import Fraction
import numpy as np, pynauty
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)

def frank(rows):
    M = [[Fraction(x) for x in r] for r in rows]; rk = 0
    for c in range(len(M[0]) if M else 0):
        p = next((i for i in range(rk, len(M)) if M[i][c] != 0), None)
        if p is None: continue
        M[rk], M[p] = M[p], M[rk]
        for i in range(len(M)):
            if i != rk and M[i][c] != 0:
                f = M[i][c] / M[rk][c]; M[i] = [a - f * b for a, b in zip(M[i], M[rk])]
        rk += 1
    return rk
def int_solvable(A, b):
    m = len(A); k = len(A[0]) if m else 0; M = [r[:] for r in A]; c0 = 0; piv = []
    for r in range(m):
        if c0 >= k: break
        while True:
            nz = [c for c in range(c0, k) if M[r][c]]
            if not nz: break
            cm = min(nz, key=lambda c: abs(M[r][c]))
            for rr in range(m): M[rr][c0], M[rr][cm] = M[rr][cm], M[rr][c0]
            done = True
            for c in range(c0 + 1, k):
                if M[r][c]:
                    q = M[r][c] // M[r][c0]
                    for rr in range(m): M[rr][c] -= q * M[rr][c0]
                    if M[r][c]: done = False
            if done: break
        if any(M[r][c] for c in range(c0, k)): piv.append((r, c0)); c0 += 1
    y = {}
    for r in range(m):
        s = b[r] - sum(M[r][c] * v for c, v in y.items())
        pc = [c for rr, c in piv if rr == r]
        if pc:
            if s % M[r][pc[0]]: return False
            y[pc[0]] = s // M[r][pc[0]]
        elif s: return False
    return True
def rank_mod(rows, p):
    M = np.array(rows, dtype=np.int64) % p; r = 0
    for c in range(M.shape[1]):
        pv = np.nonzero(M[r:, c])[0]
        if pv.size == 0: continue
        i = r + pv[0]; M[[r, i]] = M[[i, r]]; M[r] = (M[r] * pow(int(M[r, c]), p - 2, p)) % p
        nz = np.nonzero(M[:, c])[0]; nz = nz[nz != r]
        if nz.size: M[nz] = (M[nz] - np.outer(M[nz, c], M[r])) % p
        r += 1
        if r == M.shape[0]: break
    return r
def edge_orbits(gens, n):
    seen = set(); out = []
    for ed in itertools.combinations(range(n), 2):
        if ed in seen: continue
        orb = {ed}; st = [ed]
        while st:
            a, b = st.pop()
            for g in gens:
                x = tuple(sorted((g[a], g[b])))
                if x not in orb: orb.add(x); st.append(x)
        seen |= orb; out.append(frozenset(orb))
    return out
def cert(edges, n):
    adj = {i: [] for i in range(n)}
    for a, b in edges: adj[a].append(b); adj[b].append(a)
    return pynauty.certificate(pynauty.Graph(n, adjacency_dict=adj))
def prim(p): return next(g for g in range(2, p) if len({pow(g, k, p) for k in range(1, p)}) == p - 1)
def groups_2p(p, with_dihedral=False):
    n = 2 * p; v = lambda e, x: e * p + x % p; lam = prim(p); I = lambda f: tuple(f(j // p, j % p) for j in range(n))
    G = {"U1": [I(lambda e, x: v(e, x + 1)), I(lambda e, x: v(1 - e, x)), I(lambda e, x: v(e, lam * lam * x))],
         "U2": [I(lambda e, x: v(0, x + 1) if e == 0 else v(e, x)), I(lambda e, x: v(1, x + 1) if e == 1 else v(e, x)),
                I(lambda e, x: v(1 - e, lam * x))],
         "U3": [I(lambda e, x: v(e, x + 1)), tuple(p if i == 0 else 0 if i == p else i for i in range(n))]}
    if with_dihedral:
        G["D_2p reg"] = [tuple(((x % p) + 1) % p + p * (x // p) for x in range(n)),
                         tuple(((-(x % p)) % p) + p * (1 - x // p) for x in range(n))]
    return G
def groups_3p(p):
    n = 3 * p; v = lambda i, x: (i % 3) * p + x % p; lam = prim(p); vv = 0; t = p - 1
    while t % 3 == 0: vv += 1; t //= 3
    I = lambda f: tuple(f(j // p, j % p) for j in range(n))
    return ({"U1": [I(lambda i, x: v(i + 1, x)), I(lambda i, x: v(i, x + 1)), I(lambda i, x: v(i, pow(lam, 3 ** vv, p) * x))],
             "U2": [I(lambda i, x, b=b: v(i, x + 1) if i == b else v(i, x)) for b in range(3)] + [I(lambda i, x: v(i + 1, lam * x))],
             "U3": [I(lambda i, x: v(i + 1, x) if x == 0 else v(i, x)), I(lambda i, x: v(i, x + 1))]}, vv)
def system(G, n, Bmax):
    data = {}; cls = {}; esz = {}; lab = {}
    for name, gens in G.items():
        orbs = edge_orbits(gens, n); vals = {}
        for k in range(1, len(orbs) + 1):
            for S in itertools.combinations(orbs, k):
                ed = [x for o in S for x in o]
                if len(ed) > Bmax or len(ed) >= n * (n - 1) // 2: continue
                c = cert(ed, n)
                if c not in cls: cls[c] = len(cls); esz[cls[c]] = len(ed); lab[cls[c]] = []
                lab[cls[c]].append(frozenset(ed)); vals[cls[c]] = vals.get(cls[c], 0) + (-1) ** (k - 1)
        data[name] = vals
    C = list(esz)
    emb = [(a, b) for a in C for b in C if a != b and esz[b] < esz[a] and any(sb <= sa for sa in lab[a] for sb in lab[b])]
    return data, esz, emb
def verdicts(data, esz, emb, B):
    cols = [c for c in esz if esz[c] <= B]; A = [[data[nm].get(c, 0) for c in cols] for nm in data]
    out = {"linear": frank(A) == frank([r + [1] for r in A]), "lattice": int_solvable(A, [1] * len(A))}
    for kind in ("0/1", "0/1+closure"):
        md = cp_model.CpModel(); x = {c: md.new_bool_var('') for c in cols}
        for nm in data: md.add(sum(data[nm].get(c, 0) * x[c] for c in cols) == 1)
        if kind == "0/1+closure":
            for a, b in emb:
                if a in x and b in x: md.add_implication(x[a], x[b])
        s = cp_model.CpSolver(); s.parameters.max_time_in_seconds = 60
        out[kind] = s.solve(md) in (cp_model.OPTIMAL, cp_model.FEASIBLE)
    bad = [l for l in (2, 3, 5, 7, 11, 13) if rank_mod([r + [1] for r in A], l) > rank_mod(A, l)] if not out["lattice"] else []
    return out, bad
fmt = lambda o: ", ".join(f"{k} {'feas' if v else 'INF'}" for k, v in o.items())
print("2p theorem (bound p^2 = mu* + p):")
for p in (3, 7, 11, 19, 23):
    d, e, em = system(groups_2p(p), 2 * p, p * p - 1); o, bad = verdicts(d, e, em, p * p - 1)
    print(f"  n = {2*p}, at {p*p-1}: {fmt(o)}" + (f"; lattice fails mod {bad}" if bad else ""))
d, e, em = system(groups_2p(3, True), 6, 8)
print(f"  n = 6 with the regular S_3 added, at 8: linear {'feas' if verdicts(d, e, em, 8)[0]['linear'] else 'INF'}")
print("3p theorem (bound 3p(p+1)/2 = mu* + 3p):")
for p in (5, 7, 11, 13, 17, 19):
    G, vv = groups_3p(p); B = 3 * p * (p + 1) // 2 - 1
    d, e, em = system(G, 3 * p, B); o, bad = verdicts(d, e, em, B)
    print(f"  n = {3*p} (3^{vv} || p - 1), at {B}: {fmt(o)}" + (f"; lattice fails mod {bad}" if bad else ""))
