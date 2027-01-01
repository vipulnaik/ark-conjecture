#!/usr/bin/env python3
"""linear_ark_42.py -- the q-analogue of graph ARK at n = 4, q = 2, k = 2.
Ground set: the 35 two-dimensional subspaces of F_2^4 (projective lines of PG(3,2)); group GL(4,2) = A8.
The surviving family, if any, is written to outputs/linear_ark_42_P.txt; check it with linear_ark_42_verify.py.
A nontrivial monotone GL-invariant property P that is nonevasive is contractible, so by Oliver every subgroup H
with a normal p-subgroup and cyclic quotient has chi(P^H) = 1, where P^H is the complex on H's orbits on lines.
Variables: x_C over GL-classes C of configurations invariant under some tested H. Equations: chi = 1 per H.
Closure: labelled containment (a union of H-orbits minus one orbit), a subset of true containment, so an
infeasible verdict is still a proof. Nontrivial: the full configuration is not in P.
p-subgroups tested: unipotent radicals of the 8 standard parabolics, a Sylow 3 and its order-3 subgroups,
one cyclic subgroup each of order 5, 7, and one cyclic 2-subgroup per type of element of order 2 or 4. H's with more than MAXORB orbits on lines are skipped; any subset of the conditions is a valid relaxation.
usage: python3 linear_ark_42.py [MAXORB]"""
import sys, os, itertools, numpy as np
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
MAXORB = int(sys.argv[1]) if len(sys.argv) > 1 else 14
# --- GL(4,2) acting on points (nonzero vectors 1..15) and lines
def mul(M, v):                       # M: 4 column vectors (ints); v: int
    r = 0
    for i in range(4):
        if v >> i & 1: r ^= M[i]
    return r
G = []
for cols in itertools.product(range(1, 16), repeat=4):
    span = {0}
    for c in cols: span |= {s ^ c for s in span}
    if len(span) == 16: G.append(tuple(mul(cols, v) for v in range(16)))
assert len(G) == 20160
lines = sorted({frozenset((a, b, a ^ b)) for a in range(1, 16) for b in range(1, 16) if a != b})
L = {l: i for i, l in enumerate(lines)}; assert len(lines) == 35
lperm = np.array([[L[frozenset(g[v] for v in l)] for l in lines] for g in G], dtype=np.int64)
pidx = {g: i for i, g in enumerate(G)}
def comp(g, h): return tuple(g[h[v]] for v in range(16))
def inv(g):
    r = [0] * 16
    for v in range(16): r[g[v]] = v
    return tuple(r)
E_ = tuple(range(16))
def close(gens):
    S = {E_}; fr = [E_]
    while fr:
        nf = []
        for s in fr:
            for g in gens:
                t = comp(g, s)
                if t not in S: S.add(t); nf.append(t)
        fr = nf
    return frozenset(S)
def order(g):
    k, h = 1, g
    while h != E_: h = comp(g, h); k += 1
    return k
# --- p-subgroups: subgroups of a Sylow 2 (unitriangular) and Sylow 3, plus cyclic 5, 7
U = [g for g in G if all(g[1 << i] ^ (1 << i) < (1 << i) for i in range(4))]   # upper unitriangular
assert len(U) == 64
def radical(blocks):                 # unipotent radical of the standard parabolic with these block sizes
    start = []; s = 0
    for k in blocks: start += [s] * k; s += k
    return frozenset(g for g in G if all((g[1 << i] ^ (1 << i)) < (1 << start[i]) for i in range(4)))
COMPS = [c for k in range(1, 5) for c in itertools.product(range(1, 5), repeat=k) if sum(c) == 4]
GENS = {}
def gens_of(H):
    if H not in GENS:
        gs = []; cur = frozenset([E_])
        for h in sorted(H):
            if h not in cur: gs.append(h); cur = close(gs)
        GENS[H] = gs
    return GENS[H]
o3 = next(g for g in G if order(g) == 3)
S3 = next(close([o3, h]) for h in G if order(h) == 3 and comp(o3, h) == comp(h, o3) and h not in close([o3]))
assert len(S3) == 9
P_list = [radical(c) for c in COMPS]                               # orders 1, 8, 8, 16, 32, 32, 32, 64
P_list += [S3] + [close([g]) for g in S3 if g != E_]              # Sylow 3 and its order-3 subgroups
P_list += [close([next(g for g in G if order(g) == p)]) for p in (5, 7)]
def rank_profile(g):                 # ranks of (g - 1)^k on F_2^4, k = 1, 2, 3: a conjugacy invariant of unipotents
    out = []; cur = list(range(16))
    for k in range(3):
        cur = [g[v] ^ v for v in cur] if k == 0 else [g[v] ^ v for v in cur]
        out.append(len(set(cur)))
    return tuple(out)
types = {}
for g in G:
    if order(g) in (2, 4): types.setdefault((order(g), rank_profile(g)), g)
P_list += [close([g]) for g in types.values()]
P_list = list(dict.fromkeys(P_list))
print(f"# p-subgroup reps: {len(P_list)}", flush=True)
# --- H = <P, g>, g normalising P; keep orbit partitions of lines with <= MAXORB orbits
def orbits(gens):
    par = list(range(35))
    def f(a):
        while par[a] != a: par[a] = par[par[a]]; a = par[a]
        return a
    for g in gens:
        row = lperm[pidx[g]]
        for a in range(35): par[f(a)] = f(int(row[a]))
    d = {}
    for a in range(35): d.setdefault(f(a), []).append(a)
    return tuple(sorted(tuple(v) for v in d.values()))
parts = set()
for P in P_list:
    pg = gens_of(P) if len(P) > 1 else []
    for g in G:
        gi = inv(g)
        if all(comp(comp(g, x), gi) in P for x in pg):
            o = orbits(pg + [g])
            if len(o) <= MAXORB: parts.add(o)
print(f"# orbit partitions (H with <= {MAXORB} orbits): {len(parts)}", flush=True)
# --- canonical class of a configuration (35-bit mask) under GL(4,2)
T = np.zeros((20160, 5, 128), dtype=np.int64)
for c in range(5):
    for v in range(128):
        bits = [7 * c + i for i in range(7) if v >> i & 1 and 7 * c + i < 35]
        T[:, c, v] = sum((np.int64(1) << lperm[:, b]) for b in bits) if bits else 0
import pickle
CC = '/tmp/linear_ark_42_canon.pkl'         # canonical forms cached between rounds (not committed)
canon_cache = pickle.load(open(CC, 'rb')) if os.path.exists(CC) else {}
def canon(m):
    if m not in canon_cache:
        img = np.zeros(20160, dtype=np.int64)
        for c in range(5): img |= T[:, c, (m >> 7 * c) & 127]
        canon_cache[m] = int(img.min())
    return canon_cache[m]
cls = {}; conds = []; rel = set()
def cid(m):
    k = canon(m)
    if k not in cls: cls[k] = len(cls)
    return cls[k]
FULL = (1 << 35) - 1
EXF = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'outputs', 'linear_ark_42_extra.txt')
if os.path.exists(EXF):                # conditions from earlier verifier rounds (counterexample-guided)
    import ast
    ex = [ast.literal_eval(l) for l in open(EXF) if l.strip()]
    print(f"# added {len(ex)} partitions from earlier verifier rounds", flush=True)
# conjugate H give identical conditions; keep one partition per conjugacy invariant (dropping conditions is sound)
seen = {}
for o in parts:
    ms = [sum(1 << a for a in orb) for orb in o]
    key = (tuple(sorted(canon(m) for m in ms)), tuple(sorted(canon(a | b) for a, b in itertools.combinations(ms, 2))))
    seen.setdefault(key, o)
parts = list(seen.values())
if os.path.exists(EXF):              # verifier-found conditions: kept, but one per conjugacy invariant
    seenx = {}
    for o in ex:
        ms = [sum(1 << a for a in orb) for orb in o]
        seenx.setdefault((tuple(sorted(canon(m) for m in ms)), tuple(sorted(canon(a | b) for a, b in itertools.combinations(ms, 2)))), o)
    XMAX = int(os.environ.get('MAX_EXTRA_ORBITS', 23))   # a condition costs 2^r subsets; H = 1 (r = 35) is out of reach here
    big = [o for o in seenx.values() if len(o) > XMAX]
    if big: print(f"# skipped {len(big)} verifier conditions with more than {XMAX} orbits (orbit counts {sorted(len(o) for o in big)})", flush=True)
    parts += [o for o in seenx.values() if o not in parts and len(o) <= XMAX]
    print(f"# verifier conditions kept after their own dedupe: {len(seenx)}", flush=True)
print(f"# after conjugacy-invariant dedupe: {len(parts)} partitions, orbit counts {sorted(len(o) for o in parts)}", flush=True)
for o in sorted(parts, key=len):
    masks = [sum(1 << a for a in orb) for orb in o]; r = len(o); terms = {}
    for S in range(1, 1 << r):
        m = 0; k = 0
        for i in range(r):
            if S >> i & 1: m |= masks[i]; k += 1
        c = cid(m); terms[c] = terms.get(c, 0) + (-1) ** (k - 1)
        for i in range(r):
            if S >> i & 1 and k > 1: rel.add((c, cid(m & ~masks[i])))
    conds.append({c: v for c, v in terms.items() if v})
conds = [dict(t) for t in {tuple(sorted(c.items())) for c in conds}]
pickle.dump(canon_cache, open(CC, 'wb'))
print(f"# classes {len(cls)}, distinct conditions {len(conds)}, containments {len(rel)}", flush=True)
m = cp_model.CpModel(); x = {c: m.new_bool_var('') for c in range(len(cls))}
m.add(x[cid(FULL)] == 0)
for t in conds: m.add(sum(v * x[c] for c, v in t.items()) == 1)
for a, b in rel: m.add_implication(x[a], x[b])
# learned exact containments from earlier runs, stored as canonical-mask pairs so they survive restarts
LEARN = os.environ.get('LEARNED', os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'outputs', 'linear_ark_42_learned.txt'))
learned = set()
if os.path.exists(LEARN):
    for l in open(LEARN):
        if l.strip() and not l.startswith('#'):
            u, v = map(int, l.split())
            if u in cls and v in cls: learned.add((cls[u], cls[v]))
    for c, d in learned: m.add_implication(x[c], x[d])
    print(f"# reloaded {len(learned)} learned containments from {LEARN}", flush=True)
OBJ = os.environ.get('OBJECTIVE', 'none')       # none | min | max: steer the solver toward small or large families
if OBJ == 'min': m.minimize(sum(x.values()))
elif OBJ == 'max': m.maximize(sum(x.values()))
def images(mm):
    img = np.zeros(20160, dtype=np.int64)
    for c in range(5): img |= T[:, c, (mm >> 7 * c) & 127]
    return img
rev = {v: k for k, v in cls.items()}; IMG = {}
sz = {c: bin(rev[c]).count('1') for c in range(len(cls))}
def embeds(d, c):                    # some GL-image of class d lies inside class c (exact)
    if d not in IMG: IMG[d] = images(rev[d])
    return bool(((IMG[d] & ~np.int64(rev[c])) == 0).any())
added = 0
for it in range(1, 41):              # lazy exact closure: add violated containments, re-solve
    s = cp_model.CpSolver(); s.parameters.max_time_in_seconds = float(os.environ.get('SOLVER_SECONDS', 300)); s.parameters.num_workers = int(os.environ.get('WORKERS', 2))
    st = s.solve(m)
    if st not in (cp_model.OPTIMAL, cp_model.FEASIBLE): break
    inP = [c for c in range(len(cls)) if s.value(x[c])]
    viol = [(c, d) for c in inP for d in range(len(cls)) if not s.value(x[d]) and sz[d] < sz[c] and embeds(d, c)]
    print(f"# round {it}: {len(inP)} classes in P, {len(viol)} exact-closure violations", flush=True)
    if not viol: break
    with open(LEARN, 'a') as fh:
        for c, d in viol:
            m.add_implication(x[c], x[d]); added += 1
            fh.write(f"{rev[c]} {rev[d]}\n")
print(f"# exact containments added: {added}")
print("# verdict:", s.status_name(st), "(INFEASIBLE = every nontrivial monotone GL(4,2)-invariant property of line sets is evasive)")
if st in (cp_model.OPTIMAL, cp_model.FEASIBLE):
    inP = [c for c in range(len(cls)) if s.value(x[c])]
    print(f"# surviving solution: {len(inP)} classes in P, largest has {max(sz[c] for c in inP)} lines;"
          f" smallest class not in P has {min(sz[c] for c in range(len(cls)) if not s.value(x[c]))} lines")
    maxl0 = [rev[c] for c in inP if not any(c != d and sz[d] > sz[c] and embeds(c, d) for d in inP)]
    open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'outputs', 'linear_ark_42_P.txt'), 'w').write(
        "# maximal classes of the surviving family, as 35-bit masks over the sorted line list (canonical reps)\n"
        + "".join(f"{mm}\n" for mm in sorted(maxl0)))
    print(f"# wrote {len(maxl0)} maximal classes to outputs/linear_ark_42_P.txt")
