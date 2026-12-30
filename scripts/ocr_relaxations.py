#!/usr/bin/env python3
"""ocr_relaxations.py -- which constraint carries the M*_OCR jump (burnside-ring-view.md §7.1a).

The OCR system for budget B: one variable x_C per graph class C with e(C) <= B, and for each p-by-cyclic
(trivial-top Oliver) group H the mark equation  sum_C s_H(C) x_C = 1, where s_H(C) counts the H-invariant
labelled copies of C with sign (-1)^(#H-orbits of edges - 1).  The full problem adds x_C in {0,1} and closure
of the property under subgraphs.  Three relaxations, each weaker than the next:
  linear      x rational: decided by rank([A|1]) vs rank(A).  An infeasible system has a certificate
              lambda with  sum_H lambda_H s_H(C) = 0 for every small C  and  sum_H lambda_H = 1.
  0/1         x_C in {0,1}, no closure.
  full        0/1 with closure (the repo's burnside_ocr.py at n = 6, forcing10.py at n = 10).

n = 6 (self-contained, no GAP; about 3 min, most of it enumerating the 1,455 subgroups of S_6):
  rebuilds the 56 classes and 39 p-by-cyclic ones, reproduces M*_OCR(6) = 9 and the per-group maximum 6,
  then reports the 0/1-without-closure, integer-lattice and rational thresholds, the sizes of minimal
  rationally infeasible subsystems, and one four-group certificate, checked on every small class.
n = 10 (--n10; needs pynauty and ../outputs/tom10.txt; run from scripts/): exports forcing10.py's CAP-500 system
  at B = 20 and 21 (no embedding relations), then tests the rational relaxation of the exact-reading
  equations (rank mod 2^31 - 1), the mod-l relaxations, and 0/1 without closure.
usage: python3 ocr_relaxations.py [--n10]   -> prints; tee to ../outputs/ocr_relaxations.txt
"""
import itertools, collections, sys, random, os, pickle
from fractions import Fraction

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

def n6():
    from ortools.sat.python import cp_model
    import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
    N = 6; P = list(itertools.permutations(range(N))); e = tuple(range(N))
    mul = lambda a, b: tuple(a[b[i]] for i in range(N))
    def close(gens):
        S = {e}; fr = [e]
        while fr:
            nf = []
            for x in fr:
                for g in gens:
                    y = mul(g, x)
                    if y not in S: S.add(y); nf.append(y)
            fr = nf
        return frozenset(S)
    subs = {frozenset([e]): []}; queue = [frozenset([e])]
    while queue:
        H = queue.pop(); gH = subs[H]; seen = set(); reps = []
        for g in P:
            if g in seen: continue
            for h in H: seen.add(mul(g, h))
            if g not in H: reps.append(g)
        for g in reps:
            K = close(gH + [g])
            if K not in subs: subs[K] = gH + [g]; queue.append(K)
    E = list(itertools.combinations(range(N), 2)); m = len(E); eix = {x: i for i, x in enumerate(E)}
    actE = lambda h, x: tuple(sorted((h[x[0]], h[x[1]])))
    def orbs(H, objs, act):
        seen = set(); out = []
        for o in objs:
            if o in seen: continue
            s = {act(h, o) for h in H}; seen |= s; out.append(s)
        return out
    def ctype(g):
        seen = set(); c = []
        for i in range(N):
            if i in seen: continue
            j = i; l = 0
            while j not in seen: seen.add(j); j = g[j]; l += 1
            c.append(l)
        return tuple(sorted(c))
    def inv(H):
        return (len(H), tuple(sorted(collections.Counter(ctype(g) for g in H).items())),
                tuple(sorted(len(o) for o in orbs(H, range(N), lambda h, x: h[x]))),
                tuple(sorted(len(o) for o in orbs(H, E, actE))),
                tuple(sorted(len(o) for o in orbs(H, list(itertools.combinations(range(N), 3)),
                                                    lambda h, t: tuple(sorted(h[x] for x in t))))))
    classes = collections.defaultdict(list)
    for H in subs: classes[inv(H)].append(H)
    print(f"n = 6: {len(subs)} subgroups of S_6 in {len(classes)} classes (separated by invariants)")
    eperm = [[eix[tuple(sorted((p[u], p[v])))] for u, v in E] for p in P]
    cid = [-1] * (1 << m); reps = []
    for mask in range(1 << m):
        if cid[mask] >= 0: continue
        k = len(reps); reps.append((mask, bin(mask).count('1')))
        for pe in eperm: cid[sum(1 << pe[i] for i in range(m) if mask >> i & 1)] = k
    K = len(reps)
    def is_pbc(H):
        n = len(H)
        if n == 1: return True
        for p in (2, 3, 5):
            if n % p: continue
            pk = max(p ** a for a in range(10) if n % (p ** a) == 0)
            syl = [S for S in subs if S <= H and len(S) == pk]
            O = frozenset.intersection(*syl)
            if any(close(subs[O] + [g]) == H for g in H): return True
        return False
    pbc = []
    for key, cl in classes.items():
        H = cl[0]
        if not is_pbc(H): continue
        eo = [sum(1 << eix[x] for x in o) for o in orbs(H, E, actE)]
        s = collections.Counter()
        for r in range(1, len(eo) + 1):
            for S in itertools.combinations(eo, r): s[cid[sum(S)]] += (-1) ** (r - 1)
        pbc.append((f"order {len(H)}, point orbits {list(key[2])}, edge orbits {list(key[3])}", [s[k] for k in range(K)]))
    print(f"   {K} graph classes; {len(pbc)} p-by-cyclic classes")
    empty = min(range(K), key=lambda k: reps[k][1]); full = max(range(K), key=lambda k: reps[k][1])
    down = [(k, cid[r & ~(1 << i)]) for k, (r, ee) in enumerate(reps) for i in range(m) if r >> i & 1]
    def sat(B, conds, closure=True):
        md = cp_model.CpModel(); x = [md.new_bool_var('') for _ in range(K)]
        md.add(x[full] == 0)
        for k, (r, ee) in enumerate(reps):
            if ee > B: md.add(x[k] == 0)
        if closure:
            for c, d in down:
                if d != empty: md.add_implication(x[c], x[d])
        for mk in conds: md.add(sum(mk[k] * x[k] for k in range(K) if reps[k][1] > 0) == 1)
        sv = cp_model.CpSolver(); sv.parameters.max_time_in_seconds = 60
        return sv.solve(md) in (cp_model.OPTIMAL, cp_model.FEASIBLE)
    marks = [g[1] for g in pbc]
    least = lambda f: next(B for B in range(1, m + 1) if f(B))
    print(f"   full (0/1, closed): M*_OCR(6) = {least(lambda B: sat(B, marks))}; per-group maximum = "
          f"{max(least(lambda B: sat(B, [mk])) for mk in marks)}")
    print(f"   0/1 without closure: {least(lambda B: sat(B, marks, False))}")
    def A_of(B):
        cols = [k for k in range(K) if 0 < reps[k][1] <= B and k != full]
        return cols, [[mk[k] for k in cols] for mk in marks]
    print(f"   integer lattice (x in Z): {least(lambda B: int_solvable(A_of(B)[1], [1] * len(marks)))}")
    for B in (6, 7, 8, 9):
        _, A = A_of(B)
        print(f"   rational, B = {B}: rank A = {frank(A)}, rank [A|1] = {frank([r + [1] for r in A])}")
    for B in (6, 7, 8):
        _, A = A_of(B)
        inf = lambda S: frank([A[i] for i in S]) < frank([A[i] + [1] for i in S])
        small = [S for z in (1, 2, 3) for S in itertools.combinations(range(len(A)), z) if inf(S)]
        sizes = set()
        for t in range(12):
            S = list(range(len(A))); random.seed(t); random.shuffle(S); i = 0
            while i < len(S):
                T = S[:i] + S[i + 1:]
                if inf(T): S = T
                else: i += 1
            sizes.add(len(S))
        print(f"   B = {B}: rationally infeasible subsystems of <= 3 groups: {len(small)}; "
              f"minimal ones found by 12 random descents have sizes {sorted(sizes)}")
    cols, A = A_of(8)
    def certificate(S):
        rows = [[Fraction(A[i][c]) for i in S] for c in range(len(cols))] + [[Fraction(1)] * len(S)]
        Mx = [r + [Fraction(0)] for r in rows]; Mx[-1][-1] = Fraction(1); n = len(S); pv = []; r0 = 0
        for c in range(n):
            p = next((i for i in range(r0, len(Mx)) if Mx[i][c] != 0), None)
            if p is None: continue
            Mx[r0], Mx[p] = Mx[p], Mx[r0]
            for i in range(len(Mx)):
                if i != r0 and Mx[i][c] != 0:
                    f = Mx[i][c] / Mx[r0][c]; Mx[i] = [a - f * b for a, b in zip(Mx[i], Mx[r0])]
            pv.append(c); r0 += 1
        if any(Mx[i][n] != 0 for i in range(r0, len(Mx))): return None
        lam = [Fraction(0)] * n
        for i, c in enumerate(pv): lam[c] = Mx[i][n] / Mx[i][c]
        return lam
    certs = [(S, certificate(S)) for S in itertools.combinations(range(len(A)), 4)]
    certs = [c for c in certs if c[1]]
    S, lam = certs[0]
    assert all(sum(l * A[i][j] for i, l in zip(S, lam)) == 0 for j in range(len(cols))) and sum(lam) == 1
    print(f"   B = 8: {len(certs)} four-group certificates; one, checked on all {len(cols)} classes with <= 8 edges:")
    for i, l in zip(S, lam): print(f"      lambda = {str(l):>5}   {pbc[i][0]}")

def n10():
    import numpy as np
    from ortools.sat.python import cp_model
    src = open('forcing10.py').read()
    head = src[:src.index("K = len(graphs)")] + "K = len(graphs)\n"
    sys.path.insert(0, os.getcwd())
    def rank_mod(M, p):
        M = M.copy() % p; r = 0
        for c in range(M.shape[1]):
            pv = np.nonzero(M[r:, c])[0]
            if pv.size == 0: continue
            i = r + pv[0]; M[[r, i]] = M[[i, r]]
            M[r] = (M[r] * pow(int(M[r, c]), p - 2, p)) % p
            nz = np.nonzero(M[:, c])[0]; nz = nz[nz != r]
            if nz.size: M[nz] = (M[nz] - np.outer(M[nz, c], M[r])) % p
            r += 1
            if r == M.shape[0]: break
        return r
    for B in (20, 21):
        g = {}; sys.argv = ['forcing10.py', str(B), '500']
        exec(compile(head, 'forcing10-head', 'exec'), g)
        conds, K = g['conds'], g['K']
        def mat(sel):
            M = np.zeros((len(sel), K + 1), dtype=np.int64)
            for r, (ex, qs, terms) in enumerate(sel):
                for k, v in terms.items(): M[r, k] = v
                M[r, K] = 1
            return M
        ex = [c for c in conds if c[0]]; Mx = mat(ex); P0 = 2147483647
        ra, rb = rank_mod(Mx[:, :K], P0), rank_mod(Mx, P0)
        primes = sorted({q for c in conds for q in c[1]} | {2, 3, 5, 7}); bad = []
        for l in primes:
            M = mat(ex + [c for c in conds if not c[0] and l in c[1]])
            if rank_mod(M, l) > rank_mod(M[:, :K], l): bad.append(l)
        md = cp_model.CpModel(); X = [md.new_bool_var('') for _ in range(K)]
        for exact, qs, terms in conds:
            chi = sum(v * X[k] for k, v in terms.items())
            if exact: md.add(chi == 1)
            else:
                for q in qs:
                    z = md.new_int_var(-10**6, 10**6, ''); md.add(chi == 1 + q * z)
        sv = cp_model.CpSolver(); sv.parameters.max_time_in_seconds = 400; sv.parameters.num_workers = 2
        st = sv.status_name(sv.solve(md))
        print(f"n = 10, B = {B} (CAP 500: {len(g['rows'])} groups, {K} classes, {len(ex)} exact): "
              f"rational {'INFEASIBLE' if rb > ra else 'feasible'} (rank {ra} vs {rb}); "
              f"mod-l infeasible at {bad or 'no prime'} of {primes}; 0/1 without closure {st}")

n6()
if '--n10' in sys.argv: n10()
