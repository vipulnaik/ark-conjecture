#!/usr/bin/env python3
"""min_core.py -- how small can an infeasible set of groups be?  (burnside-ring-view.md 7.1, the Helly number)

Builds forcing10.py's system at budget B (same CAP, same classes and embeddings), then
  1. extracts R minimal infeasible cores, each by an assumption core followed by deletion in a random order;
  2. takes the union of those cores as a pool, and checks every subset of the pool of size 2, 3, ... in turn,
     stopping at the first size with an infeasible subset.
The result is the minimum core size WITHIN THE POOL: an upper bound on the true minimum, and a lower bound on it
only relative to the pool.  With R = 0 no cores are extracted and the whole table is the pool: run it on the pool file written by a first
run (FORCING_TOM=/tmp/min_core_pool_<N>_<B>.txt) so that each subset test solves a small system; this is the same
test, since embeddings are added transitively and classes used by no pool group constrain nothing.
usage: [FORCING_N=..] [FORCING_TOM=..] python3 min_core.py B CAP R [SEED]"""
import sys, random, itertools, time
B, CAP, R = int(sys.argv[1]), int(sys.argv[2]), int(sys.argv[3]); SEED = int(sys.argv[4]) if len(sys.argv) > 4 else 1
sys.argv = [sys.argv[0], str(B), str(CAP)]
src = open('forcing10.py').read(); src = src[:src.index("CORE = '--core' in sys_argv")]
exec(src)
A = []
for exact, qs, terms in conds:
    a = M.NewBoolVar(''); A.append(a)
    chi = sum(v * X[k] for k, v in terms.items())
    if exact: M.Add(chi == 1).OnlyEnforceIf(a)
    else:
        for q in qs:
            z = M.NewIntVar(-10**6, 10**6, ''); M.Add(chi == 1 + q * z).OnlyEnforceIf(a)
def infeasible(sub, tl=120):
    M.ClearAssumptions(); M.AddAssumptions([A[i] for i in sub])
    S = cp_model.CpSolver(); S.parameters.max_time_in_seconds = tl; S.parameters.num_workers = 2
    st = S.Solve(M)
    return st == cp_model.INFEASIBLE, S
def sig(i): return (rows[i][0], sorted(len(o) for o in rows[i][3]))
import os
random.seed(SEED); t0 = time.time()
ok, S = infeasible(range(len(A)), 600); assert ok
cores = [] if R else [list(range(len(A)))]
for r in range(R):
    order = list(range(len(A))); random.shuffle(order)
    ok, S = infeasible(order, 600)
    core = [i for i in order if A[i].Index() in set(S.SufficientAssumptionsForInfeasibility())]
    random.shuffle(core)
    for i in list(core):
        t = [j for j in core if j != i]
        if infeasible(t)[0]: core = t
    cores.append(sorted(core)); print(f'core {r}: {len(core)} groups {[sig(i) for i in sorted(core)]} ({time.time()-t0:.0f}s)', flush=True)
pool = sorted(set(i for c in cores for i in c))
with open(f'/tmp/min_core_pool_{N}_{B}.txt', 'w') as f:      # the pool as a tom file, for a fast second stage
    for i in pool:
        o, ex, qs, ob = rows[i]
        f.write(f"{o}|false|{'true' if ex else 'false'}|{json.dumps(qs).replace(' ', '')}|[]|{json.dumps(ob).replace(' ', '')}\n")
print(f'pool: {len(pool)} groups', flush=True)
for k in range(2, len(pool) + 1):
    n_tried = 0
    for sub in itertools.combinations(pool, k):
        n_tried += 1
        if infeasible(sub, 30)[0]:
            print(f'MINIMUM within pool: {k} groups {[sig(i) for i in sub]} (after {n_tried} subsets of size {k}, {time.time()-t0:.0f}s)', flush=True)
            sys.exit(0)
    print(f'no infeasible subset of size {k} in the pool ({n_tried} checked, {time.time()-t0:.0f}s)', flush=True)
