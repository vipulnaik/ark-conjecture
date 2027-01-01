#!/usr/bin/env python3
"""nonevasive_search.py -- is there a non-evasive graph property on n vertices with f(empty) != f(K_n)?  (n = 6; oen 7.14)

Exact search over ALL graph properties (monotone or not) at n = 6, as a SAT model over the S_n-orbits of partial graphs
(restrictions: each of the 15 pairs absent, present or unknown).  Per restriction orbit r with k unknown pairs:
  one(r) / zero(r): f is constantly 1 / 0 on the subcube (via one fixed unknown pair: both children);
  E(r) ("evasive on r": every decision tree needs all k queries): E = true if k = 0; otherwise
        E(r) <=> not one(r) and not zero(r) and, for every unknown pair i, E(r with i absent) or E(r with i present).
Unknowns f: one per isomorphism class of complete graphs.  Constraint: not E(root), and f(empty) != f(K_n)
(--matched instead asks for f(empty) = f(K_n) and f nontrivial, as a control: Adamaszek-type examples exist at 5).
Orbit labels come from an S_n-minimum over all images of the base-3 codes (lab.npy, built here if absent).
(SOLVER_SECONDS=t sets the solver time limit.  --parity adds, for every restriction, 'non-evasive on this subcube => balanced on it': redundant, prunes hard.)
--group FILE: any permutation group on N coordinates (all elements listed, 0-based); N is then the degree.
--chiral uses A_n in place of S_n; --arcs uses ordered pairs (digraph properties).  Both added in session log 126.
FIX="code:v,..." fixes f on the classes of the given complete restrictions (base-3 codes); BUILDONLY=1 builds the
orbit labels and exits.  Both are used by nonevasive_split.py.
SENS=1 adds, for every complete class x, 'f(x + e_i) = f(x) for some i' (non-evasive => sensitivity < m): redundant, may prune.
TIE=FILE (one JSON list of base-3 codes per line) forces f equal on those classes: for structured sub-searches.
Progress goes to stderr with timestamps (see SOLVING below); results to stdout.  WORKERS=k, QUIET=1.
usage: python3 nonevasive_search.py N [--matched] [--chiral] [--arcs] [--group FILE] [--lab FILE] [--parity]"""
import sys, itertools, os, time
import numpy as np
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)

N = int(sys.argv[1]); ARCS = '--arcs' in sys.argv; CHIRAL = '--chiral' in sys.argv
X = list(itertools.permutations(range(N), 2)) if ARCS else list(itertools.combinations(range(N), 2)); m = len(X); idx = {x: i for i, x in enumerate(X)}
def img_of(g, a, b): return (g[a], g[b]) if ARCS else tuple(sorted((g[a], g[b])))
def even(g): return sum(1 for i in range(N) for j in range(i + 1, N) if g[i] > g[j]) % 2 == 0
GFILE = sys.argv[sys.argv.index('--group') + 1] if '--group' in sys.argv else None
GROUP = [] if GFILE else [g for g in itertools.permutations(range(N)) if not CHIRAL or even(g)]
if GFILE:   # an arbitrary permutation group on N coordinates: every element, one per line as 0-based images
    import ast
    GROUP = [list(ast.literal_eval(l)) for l in open(GFILE) if l.strip()]
    X = list(range(N)); m = N; idx = {x: i for i, x in enumerate(X)}
LAB = sys.argv[sys.argv.index('--lab') + 1] if '--lab' in sys.argv else (f"/tmp/nonevasive_lab_{os.path.basename(GFILE)}.npy" if GFILE else f"/tmp/nonevasive_lab{N}{'a' if ARCS else ''}{'c' if CHIRAL else ''}.npy")
P3 = np.array([3 ** i for i in range(m)], dtype=np.int64); T = 3 ** m; t0 = time.time()
def log(msg):   # timestamped progress on stderr (stdout keeps only results)
    print(time.strftime('[%Y-%m-%d %H:%M:%S] ') + f'(+{time.time() - t0:.0f}s) ' + msg, file=sys.stderr, flush=True)
log(f'start: N={N}, {m} coordinates, group of {len(GROUP)} elements' + (f' from {GFILE}' if GFILE else '') + f'; labels {LAB}')
if os.path.exists(LAB): lab = np.load(LAB)
else:
    dig = []; x = np.arange(T, dtype=np.int32)          # int32 throughout: 3^15 < 2^31
    for i in range(m): dig.append((x % 3).astype(np.int8)); x //= 3
    lab = np.arange(T, dtype=np.int32); del x
    log(f'building orbit labels over 3^{m} = {T} restrictions (cached afterwards)'); tl = time.time()
    for gi, g in enumerate(GROUP):
        if time.time() - tl > 30: tl = time.time(); el = tl - t0; log(f'  labels: {gi}/{len(GROUP)} group elements, eta {el / gi * (len(GROUP) - gi):.0f}s')
        p = g if GFILE else [idx[img_of(g, a, b)] for a, b in X]
        img = np.zeros(T, dtype=np.int32)
        for i in range(m): img += dig[i].astype(np.int32) * np.int32(3 ** p[i])
        np.minimum(lab, img, out=lab)
    lab = lab.astype(np.int64)
    np.save(LAB, lab)
if os.environ.get('BUILDONLY'): log('BUILDONLY: labels ready, exiting'); sys.exit(0)
reps = np.unique(lab); pos = {int(r): k for k, r in enumerate(reps)}
print(f"n={N}: {len(reps)} restriction orbits ({time.time()-t0:.0f}s)", flush=True)
def digits(r): return [(r // 3 ** i) % 3 for i in range(m)]
M = cp_model.CpModel(); K = len(reps)
E = [M.new_bool_var('') for _ in range(K)]; ONE = [M.new_bool_var('') for _ in range(K)]; ZERO = [M.new_bool_var('') for _ in range(K)]
fvar = {}
for k, r in enumerate(reps):
    r = int(r); d = digits(r); free = [i for i in range(m) if d[i] == 2]
    if not free:
        M.add(E[k] == 1); M.add(ONE[k] + ZERO[k] == 1); fvar[r] = ONE[k]; continue
    ch = [(pos[int(lab[r - 2 * 3 ** i])], pos[int(lab[r - 3 ** i])]) for i in free]
    a, b = ch[0]
    M.add_bool_and([ONE[a], ONE[b]]).only_enforce_if(ONE[k]); M.add_bool_or([ONE[a].negated(), ONE[b].negated(), ONE[k]])
    M.add_bool_and([ZERO[a], ZERO[b]]).only_enforce_if(ZERO[k]); M.add_bool_or([ZERO[a].negated(), ZERO[b].negated(), ZERO[k]])
    lits = [ONE[k].negated(), ZERO[k].negated()]
    for a, b in ch:
        o = M.new_bool_var(''); M.add_bool_or([E[a], E[b]]).only_enforce_if(o); M.add_implication(E[a], o); M.add_implication(E[b], o)
        lits.append(o)
    M.add_bool_and(lits).only_enforce_if(E[k]); M.add_bool_or([l.negated() for l in lits] + [E[k]])
root = pos[int(lab[T - 1])]; M.add(E[root] == 0)
if '--parity' in sys.argv:
    # redundant but strong: a subcube on which f is non-evasive is balanced, sum of (-1)^|x| f(x) over it = 0
    gcls = {}   # complete-graph orbit -> f variable index
    cmask = np.array([int(lab[sum(((c >> i) & 1) * 3 ** i for i in range(m))]) for c in range(1 << m)], dtype=np.int64)
    pcs = np.array([bin(c).count('1') for c in range(1 << m)])
    added = 0
    tl = time.time()
    for k, r in enumerate(reps):
        if time.time() - tl > 30: tl = time.time(); log(f'  parity: {k}/{len(reps)} orbits, {added} constraints so far')
        r = int(r); d = digits(r); free = [i for i in range(m) if d[i] == 2]
        if not free: continue
        base = sum(1 << i for i in range(m) if d[i] == 1)
        sub = np.zeros(1, dtype=np.int64)
        for i in free: sub = np.concatenate([sub, sub | (1 << i)])
        xs = base | sub
        cl, w = np.unique(cmask[xs], return_counts=False, return_inverse=True)
        coef = np.bincount(w, weights=np.where(pcs[xs] % 2 == 0, 1, -1)).astype(int)
        terms = [(int(c), fvar[int(cl[j])]) for j, c in enumerate(coef) if c]
        if terms:
            M.add(sum(c * v for c, v in terms) == 0).only_enforce_if(E[k].negated()); added += 1
    print(f"   parity constraints: {added} ({time.time()-t0:.0f}s)", flush=True)
empty, full = fvar[int(lab[0])], fvar[int(lab[(T - 1) // 2])]   # all digits 0 / all digits 1
if '--matched' in sys.argv:
    M.add(empty == full); M.add(ONE[root] == 0); M.add(ZERO[root] == 0)
else:
    M.add(empty == 1); M.add(full == 0)   # WLOG: negation f -> 1 - f preserves evasiveness and swaps the two cases
if os.environ.get('TIE'):   # TIE=FILE: each line a list of complete-restriction codes whose classes must share one f value
    import json
    for line in open(os.environ['TIE']):
        cs = json.loads(line)
        for c in cs[1:]: M.add(fvar[int(lab[cs[0]])] == fvar[int(lab[c])])
if os.environ.get('FIX'):   # FIX="code:value,code:value": fix f on complete-restriction classes (nonevasive_split.py's cubes)
    for kv in os.environ['FIX'].split(','):
        c, v = kv.split(':'); M.add(fvar[int(lab[int(c)])] == int(v))
# optional shape conditions (session log 127): SELFDUAL=plain|twist asks f(complement(x)) = 1 - f(x), the complement
# composed with a fixed transposition for "twist" (an odd map, so it swaps the two hands of each chiral class).
# MINONES=1 minimises the number of labelled members of the 1-set; MINVIOL=1 the number of down-closure violations
# among labelled sets (both by class weights).  COUNT=k enumerates solutions (num_workers 1) and reports how many, up to k; OUTALL=FILE appends each one.
def code(bits): return int(lab[sum(3 ** i for i in range(m) if bits >> i & 1)])
if os.environ.get('SENS'):   # redundant: D >= sensitivity, so non-evasive => no point is sensitive to every coordinate
    nsens = 0
    for r, v in list(fvar.items()):
        bits = sum(1 << i for i in range(m) if (r // 3 ** i) % 3 == 1)
        same = []
        for i in range(m):
            u = fvar[code(bits ^ (1 << i))]; z = M.new_bool_var('')     # z -> f(x + e_i) == f(x)
            M.add(u == v).only_enforce_if(z); same.append(z)
        M.add_bool_or(same); nsens += 1
    log(f'SENS: {nsens} sensitivity clauses (one per complete class)')
if 'SELFDUAL' in os.environ:
    tw = list(range(N)); tw[0], tw[1] = 1, 0
    perm = [idx[img_of(tw, a, b)] for a, b in X] if os.environ['SELFDUAL'] == 'twist' else list(range(m))
    for r, v in fvar.items():
        bits = sum(1 << i for i in range(m) if (r // 3 ** i) % 3 == 1)
        cb = sum(1 << perm[i] for i in range(m) if not bits >> i & 1)
        M.add(v + fvar[code(cb)] == 1)
if 'MINONES' in os.environ or 'MINVIOL' in os.environ:
    allb = {}
    for x in range(1 << m): c = code(x); allb[c] = allb.get(c, 0) + 1
    if 'MINONES' in os.environ: M.minimize(sum(w * fvar[c] for c, w in allb.items()))
    else:
        terms = []
        for r, v in fvar.items():
            bits = sum(1 << i for i in range(m) if (r // 3 ** i) % 3 == 1)
            for i in range(m):
                if bits >> i & 1:
                    u = fvar[code(bits & ~(1 << i))]; z = M.new_bool_var(''); M.add_bool_and([v, u.negated()]).only_enforce_if(z)
                    M.add_bool_or([v.negated(), u, z]); terms.append(allb[r] * z)
        M.minimize(sum(terms))
# SOLVING.  Progress: CP-SAT's own search log is forwarded to stderr with timestamps (QUIET=1 turns it off), and a
# heartbeat line appears every 60 s regardless.  WORKERS (default: all cores) sets the parallel workers.
# Interrupting: Ctrl-C (SIGINT) is caught by CP-SAT itself, which stops the search cleanly at its next check (during
# presolve this can take a minute); the run then reports UNKNOWN.  Python signal handlers cannot run while the solver
# holds the main thread, so for a remote or scripted stop create the file named by STOPFILE (default
# ./nonevasive_search.stop): a watcher thread checks for it every 5 s and stops the search the same way.  CP-SAT cannot
# save its search state, so a rerun starts the search afresh; only the orbit labels are cached (the rest of the setup
# takes seconds).  For a resumable exhaustive search use nonevasive_dfs.c --ckpt instead.
import threading
S = cp_model.CpSolver(); S.parameters.max_time_in_seconds = float(os.environ.get('SOLVER_SECONDS', 3000))
S.parameters.num_workers = int(os.environ.get('WORKERS', os.cpu_count() or 2))
if os.environ.get('PROBE'):   # PROBE=1: root refutation only (presolve, root propagation, root LP relaxation), no search.
    # INFEASIBLE then means the cube is refuted at the root; UNKNOWN means it would need branching. Used by
    # nonevasive_split.py --probe to predict which cubes are easy before solving them.
    S.parameters.num_workers = 1; S.parameters.linearization_level = 2; S.parameters.max_number_of_conflicts = 0
if not os.environ.get('QUIET'):
    S.parameters.log_search_progress = True; S.parameters.log_to_stdout = False
    S.log_callback = lambda line: line.strip() and log('cp-sat: ' + line.rstrip())
STOPFILE = os.environ.get('STOPFILE', 'nonevasive_search.stop'); _stopped = []; _done = threading.Event()
def _watch():
    k = 0
    while not _done.wait(5):
        k += 1
        if os.path.exists(STOPFILE) and not _stopped: _stopped.append(1); log(f'{STOPFILE} found: stopping the search'); S.stop_search()
        if k % 12 == 0: log('heartbeat: still solving')
threading.Thread(target=_watch, daemon=True).start()
log(f'model built: {len(M.proto.variables)} variables, {len(M.proto.constraints)} constraints; solving with {S.parameters.num_workers} workers')
if 'COUNT' in os.environ:
    class CB(cp_model.CpSolverSolutionCallback):
        def __init__(s): super().__init__(); s.n = 0
        def on_solution_callback(s):
            s.n += 1
            if 'OUTALL' in os.environ:   # one line per solution: the 1-set's class representatives
                with open(os.environ['OUTALL'], 'a') as fo:
                    fo.write(repr([[X[i] for i, x in enumerate(digits(r)) if x == 1] for r, v in fvar.items() if s.value(v)]) + '\n')
            if s.n >= int(os.environ['COUNT']): s.stop_search()
    cb = CB(); S.parameters.num_workers = 1; S.parameters.enumerate_all_solutions = True
    st = S.solve(M, cb); print(f"COUNT: {cb.n} solutions found, status {S.status_name(st)}")
else:
    st = S.solve(M)
_done.set()
if _stopped or (S.status_name(st) == 'UNKNOWN' and S.wall_time < S.parameters.max_time_in_seconds - 1):
    log('stopped early (Ctrl-C or STOPFILE): UNKNOWN below means interrupted, not timed out')
print(f"{'matched' if '--matched' in sys.argv else 'mismatched'} endpoints: {S.status_name(st)} ({time.time()-t0:.0f}s)")
if st in (cp_model.OPTIMAL, cp_model.FEASIBLE):
    ones = [r for r, v in fvar.items() if S.value(v)]
    print(f"  property: {len(ones)} of {len(fvar)} isomorphism classes; edge counts of members:",
          sorted(sum(1 for x in digits(r) if x == 1) for r in ones))
    if 'OUT' in os.environ:   # the 1-set as edge lists of class representatives
        with open(os.environ['OUT'], 'w') as fo:
            for r in ones: fo.write(repr([X[i] for i, x in enumerate(digits(r)) if x == 1]) + '\n')
