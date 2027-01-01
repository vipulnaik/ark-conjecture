#!/usr/bin/env python3
"""forcing_exact.py -- the full Oliver-chi system at small n, with every class and the global chi.

Unlike forcing_gen.py, there is no CAP and no closure budget: one 0/1 variable for EVERY isomorphism class of
subsets of the ground set (pairs or arcs) with at most B elements, generated upward from the empty set by
one-element additions (pynauty certificates).  Constraints:
  - down-closure: "in P implies child in P" for every one-element deletion;
  - every Oliver class H of the table (including the trivial group): chi(Delta_P^H) = 1, or = 1 mod each top prime.
    For a nontrivial H the sum runs over unions of H-orbits of size <= B, as in forcing_gen.py.  For the trivial
    group it is the global chi, sum over classes c in P of (-1)^(|c|-1) * n!/|Aut(c)|, which counts every labelled
    member of P.
So INFEASIBLE at B is M*_OCR > B exactly for this ground set, and feasible at B means M*_OCR <= B holds for the
conditions of these Oliver classes (the whole Oliver condition when the table is complete, as S_n's is).
MODE=ntop keeps only the nontrivial-top congruences, with the primes read from NTOP_PRIMES (a JSON list aligned
with the TOM rows, e.g. outputs/tom6_arcs_ntop_primes.json); the trivial group is dropped. MODE=cyc keeps only chi = 1
on the nontrivial cyclic rows named by CYCLIC_ROWS (e.g. outputs/tom6_arcs_cyclic.json).
usage: [MODE=full|ntop] [GLOBAL=full|mod|none] [SOLVER_SECONDS=t] [SOLUTION=FILE] python3 forcing_exact.py TOMFILE N ACTION B
  (ACTION: pairs | arcs)
GLOBAL=mod relaxes the trivial group's equation to "= 1 mod n!", over the NON-RIGID classes only.  A rigid class
(trivial automorphism group) enters no fixed complex except the global one, with weight +-n!, so this is implied by
the full system: INFEASIBLE under mod is still a proof.  GLOBAL=none drops the trivial group entirely (also a
relaxation).  SOLUTION=FILE writes the classes of a feasible solution, one edge list per line.  FIX=FILE fixes
every non-rigid class to its value in such a file and leaves the rigid ones free: the completion step after GLOBAL=mod.
appends one line to ../outputs/forcing_exact_<ACTION><N>.txt"""
import sys, json, time, math, itertools
import pynauty
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)

TOM, N, ACT, B = sys.argv[1], int(sys.argv[2]), sys.argv[3], int(sys.argv[4])
import os
GLOBAL = os.environ.get('GLOBAL', 'full'); SECS = float(os.environ.get('SOLVER_SECONDS', 6000))
assert ACT in ('pairs', 'arcs')
t0 = time.time()
GROUND = list(itertools.permutations(range(N), 2)) if ACT == 'arcs' else list(itertools.combinations(range(N), 2))


def pg(es):
    adj = {v: [] for v in range(N)}
    for a, b in es:
        adj[a].append(b)
        if ACT == 'pairs': adj[b].append(a)
    return pynauty.Graph(N, directed=(ACT == 'arcs'), adjacency_dict=adj)


def cert(es): return (len(es), pynauty.certificate(pg(es)))


# all classes with at most B elements, upward from the empty set
cls = {}; reps = []
level = [()]
for size in range(1, B + 1):
    nxt = []
    for es in level:
        s = set(es)
        for e in GROUND:
            if e in s: continue
            ch = tuple(sorted(es + (e,)))
            c = cert(ch)
            if c not in cls: cls[c] = len(reps); reps.append(ch); nxt.append(ch)
    level = nxt
K = len(reps)
print(f'{K} classes with 1..{B} elements ({time.time()-t0:.0f}s)', flush=True)

M = cp_model.CpModel()
X = [M.new_bool_var('') for _ in range(K)]
nimp = 0
for k, es in enumerate(reps):
    for i in range(len(es)):
        ch = es[:i] + es[i + 1:]
        if ch:
            M.add_implication(X[k], X[cls[cert(ch)]]); nimp += 1
print(f'{nimp} deletion links ({time.time()-t0:.0f}s)', flush=True)


def count(sz):
    dp = [0] * (B + 1); dp[0] = 1
    for s in sz:
        for v in range(B, s - 1, -1): dp[v] += dp[v - s]
    return sum(dp) - 1


MODE = os.environ.get('MODE', 'full')      # full | ntop (needs NTOP_PRIMES=JSON) | cyc (needs CYCLIC_ROWS=JSON)
NTOP = json.load(open(os.environ['NTOP_PRIMES'])) if MODE == 'ntop' else None
CYC = json.load(open(os.environ['CYCLIC_ROWS'])) if MODE == 'cyc' else None   # JSON booleans aligned with TOM rows
row = -1
ngroups = 0
for line in open(TOM):
    p = line.strip().split('|')
    if len(p) < 6: continue
    order, exact, qs = int(p[0]), p[2] == 'true', json.loads(p[3])
    row += 1
    if MODE == 'ntop':                      # nontrivial-top congruences only; the trivial group dropped
        if order == 1: continue
        qs = NTOP[row]; exact = False
        if not qs: continue
    if MODE == 'cyc':                       # chi = 1 on the nontrivial cyclic classes only
        if order == 1 or not CYC[row]: continue
        exact = True
    terms = {}
    if order == 1:                          # global chi, weighted by labelled counts
        if GLOBAL == 'none': continue
        nf = math.factorial(N)
        for k, es in enumerate(reps):
            w = nf // pynauty.autgrp(pg(es))[1].__round__()
            if GLOBAL == 'mod' and w == nf: continue          # rigid: a multiple of n!
            terms[k] = (-1) ** (len(es) - 1) * w
        if GLOBAL == 'mod':
            z = M.new_int_var(-10 ** 12, 10 ** 12, ''); M.add(sum(v * X[k] for k, v in terms.items()) == 1 + nf * z)
            ngroups += 1; continue
    else:
        orbs = [[tuple(x - 1 for x in e) if ACT == 'arcs' else tuple(sorted(x - 1 for x in e)) for e in o]
                for o in json.loads(p[5])]
        sz = [len(o) for o in orbs]; idx = sorted(range(len(orbs)), key=lambda i: sz[i])

        def rec(j, tot, S):
            for kk in range(j, len(idx)):
                i = idx[kk]
                if tot + sz[i] > B: break
                T = S + [i]
                k = cls[cert(tuple(sorted(e for t in T for e in orbs[t])))]
                terms[k] = terms.get(k, 0) + (-1) ** (len(T) - 1)
                rec(kk + 1, tot + sz[i], T)
        rec(0, 0, [])
    chi = sum(v * X[k] for k, v in terms.items() if v)
    if exact: M.add(chi == 1)
    else:
        for q in qs:
            z = M.new_int_var(-10 ** 12, 10 ** 12, ''); M.add(chi == 1 + q * z)
    ngroups += 1
print(f'{ngroups} groups ({time.time()-t0:.0f}s)', flush=True)
if 'FIX' in os.environ:                    # fix every NON-RIGID class to its value in a previous SOLUTION file
    chosen = {cls[cert(tuple(tuple(e) for e in json.loads(l)))] for l in open(os.environ['FIX'])}
    nf = math.factorial(N); nfix = 0
    for k, es in enumerate(reps):
        if nf // pynauty.autgrp(pg(es))[1].__round__() != nf:
            M.add(X[k] == (1 if k in chosen else 0)); nfix += 1
        else: M.add_hint(X[k], 1 if k in chosen else 0)
    print(f'FIX: {nfix} non-rigid classes fixed, {K - nfix} rigid ones free', flush=True)
S = cp_model.CpSolver(); S.parameters.max_time_in_seconds = SECS; S.parameters.num_workers = 2
st = S.solve(M)
verdict = {cp_model.INFEASIBLE: 'INFEASIBLE', cp_model.OPTIMAL: 'feasible', cp_model.FEASIBLE: 'feasible'}.get(st, S.status_name(st))
line = f"n={N} {ACT} B={B} exact: {ngroups} groups (MODE={MODE}, GLOBAL={GLOBAL if MODE == 'full' else 'dropped'}{', FIX' if 'FIX' in os.environ else ''}), {B} budget, {K} classes, {nimp} deletion links -> {verdict} ({time.time()-t0:.0f}s)"
print(line)
if verdict == 'feasible' and 'SOLUTION' in os.environ:
    with open(os.environ['SOLUTION'], 'w') as f:
        for k, es in enumerate(reps):
            if S.value(X[k]): f.write(json.dumps(es) + '\n')
open(f'../outputs/forcing_exact_{ACT}{N}.txt', 'a').write(line + '\n')
