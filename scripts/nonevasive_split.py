#!/usr/bin/env python3
"""nonevasive_split.py -- cube-and-conquer driver for nonevasive_search.py: split the search for a non-evasive
f with f(empty) = 1, f(X) = 0 (mismatched endpoints) into 2^K sub-problems ("cubes") by fixing f on the K complete-set
classes with the most extreme sizes (closest to empty or full, other than the endpoints themselves), and solve each
cube as its own nonevasive_search.py job.

Why: one monolithic CP-SAT search gives no usable progress measure, cannot be resumed, and shares its workers across
one search.  Cubes give progress (k of 2^K settled), resumability, and one job per core.

LEDGER (the resume point).  One line per settled cube, appended and flushed as each finishes:
    <cube index> <FIX string> <status> <seconds>
Rerunning the same command skips every cube already in the ledger with status INFEASIBLE or OPTIMAL; it runs the
never-attempted cubes first and then retries the UNKNOWN ones (time limit hit), with the --cube-seconds in force, so
raise --cube-seconds when only UNKNOWN cubes remain.  The ledger lives in outputs/ by default (commit it: it is the
resume point); per-cube logs and OUT files go to /tmp/nonevasive_split/ (scratch), and a counterexample is copied next
to the ledger.  Per-cube files of INFEASIBLE cubes are deleted as soon as the ledger has the row, and any other
per-cube log over 5 MB is cut to its last 1 MB.  Kill the driver at any time (Ctrl-C): running cubes
are lost, settled ones are kept.  The cube list depends only on the group and K, so keep K fixed across reruns.
VERDICT: any cube OPTIMAL -> a counterexample exists (that job's OUT file holds it; check with depth_verify.py);
all 2^K cubes INFEASIBLE -> no counterexample under this group.

--extra-fix code:v,... adds fixed values to every cube (for a WLOG normalisation, or to sub-split one hard cube by
  passing its FIX string from a ledger; classes fixed there are never split on).  It is part of the ledger name
  (hashed when long).
--ends fixes f = 1 on singletons and 0 on co-singletons (forced: D >= sensitivity, G transitive), so no cube is wasted
  on them; recommended for every new run.  --order middle splits on the classes closest to half size instead.
  Both change the cube list, so they are part of the ledger name.
--probe runs no search: each cube gets a root-refutation test (presolve, propagation, root LP) and the result goes to
  <ledger>.probe, with a comparison against the ledger if one exists. It predicted the easy/hard split exactly where
  tested, but it is NOT cheaper than a short solving pass: the root LP costs about 45 s per cube at digraphs n = 4 and
  60-80 s at A5 on 15 points (more than the full solve there), and each probe holds the whole model in memory.
  For planning a run, a short pilot pass (--cube-seconds 30-60) is the cheaper tool; --only i,j,... probes given cubes.
usage: python3 nonevasive_split.py N --group GROUPFILE [--probe] [--parity] [--k K] [--extra-fix F] [--jobs J] [--cube-seconds S] [--ledger FILE]
  defaults: K = 8, J = number of cores, S = 3600, ledger = ../outputs/split_<groupfile basename>_k<K>.ledger."""
import sys, os, time, subprocess, itertools, argparse
import numpy as np
from concurrent.futures import ThreadPoolExecutor, as_completed
ap = argparse.ArgumentParser(); ap.add_argument('N', type=int); ap.add_argument('--group', required=True)
ap.add_argument('--parity', action='store_true'); ap.add_argument('--k', type=int, default=8)
ap.add_argument('--jobs', type=int, default=os.cpu_count() or 2); ap.add_argument('--cube-seconds', type=float, default=3600)
ap.add_argument('--ledger'); ap.add_argument('--extra-fix', default='', help='code:v,... fixed in every cube (a WLOG choice)')
ap.add_argument('--ends', action='store_true', help='fix f(singleton) = 1 and f(co-singleton) = 0 (forced by sensitivity, G transitive) and split on other classes')
ap.add_argument('--only', default='', help='with --probe: probe only these cube indices (comma-separated)')
ap.add_argument('--probe', action='store_true', help='only test each cube for refutation at the root (presolve, propagation, LP relaxation): a cheap prediction of the easy/hard split; writes <ledger>.probe, not the ledger')
ap.add_argument('--order', choices=['extreme', 'middle'], default='extreme', help='split classes: most extreme sizes first (default) or closest to half first')
a = ap.parse_args()
HERE = os.path.dirname(os.path.abspath(__file__)); SEARCH = os.path.join(HERE, 'nonevasive_search.py')
import hashlib
NAME = f'split_{os.path.basename(a.group)}_k{a.k}' + ('_ends' if a.ends else '') + ('_middle' if a.order == 'middle' else '') + (('_fix' + a.extra_fix.replace(':', '-').replace(',', '_')) if a.extra_fix and len(a.extra_fix) < 40 else ('_fix' + hashlib.sha1(a.extra_fix.encode()).hexdigest()[:10] if a.extra_fix else ''))
LEDGER = a.ledger or os.path.join(HERE, '..', 'outputs', NAME + '.ledger')        # committed: it is the resume point
LDIR = os.path.join('/tmp', 'nonevasive_split', os.path.basename(LEDGER) + '.d'); os.makedirs(LDIR, exist_ok=True)   # per-cube logs: scratch
if os.path.exists(os.path.join(LDIR, 'STOP')):   # a STOP left by an interrupted run would stop every new job within 5 s
    os.remove(os.path.join(LDIR, 'STOP'))
t0 = time.time()
def log(msg): print(time.strftime('[%Y-%m-%d %H:%M:%S] ') + f'(+{time.time() - t0:.0f}s) ' + msg, file=sys.stderr, flush=True)
LAB = f"/tmp/nonevasive_lab_{os.path.basename(a.group)}.npy"
if not os.path.exists(LAB):
    log('building orbit labels'); subprocess.run([sys.executable, SEARCH, str(a.N), '--group', a.group], env={**os.environ, 'BUILDONLY': '1'}, check=True)
lab = np.load(LAB, mmap_mode='r'); m = a.N
# complete restrictions (digits 0/1) -> classes; one representative code per class, with its subset size
seen = {}
for bits in range(1 << m):
    code = sum(3 ** i for i in range(m) if bits >> i & 1); c = int(lab[code])
    if c not in seen: seen[c] = (code, bin(bits).count('1'))
cls = [v for v in seen.values() if v[1] not in (0, m)]
if a.ends:   # sensitivity: no point of a non-evasive f is sensitive to all m coordinates, so with G transitive
             # f(singleton) = f(empty) = 1 and f(co-singleton) = f(X) = 0; fix them and keep them out of the split
    ends = [f'{c}:1' for c, s_ in cls if s_ == 1] + [f'{c}:0' for c, s_ in cls if s_ == m - 1]
    a.extra_fix = ','.join(([a.extra_fix] if a.extra_fix else []) + ends)
    cls = [v for v in cls if v[1] not in (1, m - 1)]
if a.extra_fix:   # never split on a class that is already fixed in every cube (sub-splitting a hard cube)
    fixed = {int(lab[int(kv.split(':')[0])]) for kv in a.extra_fix.split(',')}
    cls = [v for v in cls if int(lab[v[0]]) not in fixed]
sign = -1 if a.order == 'extreme' else 1
cls.sort(key=lambda v: (sign * abs(2 * v[1] - m), v[0]))   # deterministic order
chosen = cls[:a.k]; K = len(chosen)
cubes = [','.join(f'{code}:{bit}' for (code, _), bit in zip(chosen, bits)) for bits in itertools.product((0, 1), repeat=K)]
log(f'{len(seen)} complete classes; splitting on {K} of sizes {[s for _, s in chosen]} -> {len(cubes)} cubes; ledger {LEDGER}')
if a.probe:   # prediction only: root refutation for every cube, written to a separate file; the ledger is untouched
    PROBE = LEDGER + '.probe'
    def probe(i):
        env = {**os.environ, 'FIX': cubes[i] + (',' + a.extra_fix if a.extra_fix else ''), 'SOLVER_SECONDS': str(a.cube_seconds),
               'WORKERS': '1', 'QUIET': '1', 'PROBE': '1', 'OUT': os.path.join(LDIR, f'probe{i}.out')}
        ts = time.time()
        r = subprocess.run([sys.executable, SEARCH, str(a.N), '--group', a.group] + (['--parity'] if a.parity else []),
                           env=env, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL, text=True)
        st = 'ERROR'
        for line in r.stdout.splitlines():
            if 'endpoints:' in line: st = line.split('endpoints:')[1].split()[0]
        return i, st, time.time() - ts
    res = {}
    if a.only: PROBE += '.only'
    with open(PROBE, 'w') as pf, ThreadPoolExecutor(a.jobs) as ex:
        sel = [int(x) for x in a.only.split(',')] if a.only else range(len(cubes))
        for fu in as_completed([ex.submit(probe, i) for i in sel]):
            i, st, dt = fu.result(); res[i] = st; pf.write(f'{i} {cubes[i]} {"ROOT-REFUTED" if st == "INFEASIBLE" else "NEEDS-SEARCH" if st == "UNKNOWN" else st} {dt:.0f}\n'); pf.flush()
    nref = sum(v == 'INFEASIBLE' for v in res.values())
    log(f'probe: {nref} of {len(res)} probed cubes refuted at the root, {len(res) - nref} need search; written to {PROBE}')
    if os.path.exists(LEDGER):   # compare with the ledger where both exist
        led = {}
        for line in open(LEDGER):
            p = line.split()
            if len(p) >= 3: led[int(p[0])] = p[2]
        from collections import Counter
        tag = lambda s: "root" if s == "INFEASIBLE" else "search" if s == "UNKNOWN" else s   # ERROR (e.g. killed) kept apart
        log('probe vs ledger: ' + str(dict(Counter((tag(res[i]), led[i]) for i in led if i in res))))
    sys.exit(0)
done, tried = {}, set()
if os.path.exists(LEDGER):
    for line in open(LEDGER):
        p = line.split()
        if len(p) < 3: continue
        tried.add(int(p[0]))
        if p[2] in ('INFEASIBLE', 'OPTIMAL'): done[int(p[0])] = p[2]
if any(v == 'OPTIMAL' for v in done.values()): log('ledger already has an OPTIMAL cube: a counterexample exists'); sys.exit(0)
todo = [i for i in range(len(cubes)) if i not in tried] + [i for i in range(len(cubes)) if i in tried and i not in done]
# never-attempted cubes first; cubes that hit the time limit before (UNKNOWN) are retried last
log(f'{len(done)} cubes already settled; {len(todo)} to run with {a.jobs} parallel jobs, {a.cube_seconds:.0f}s each')
def run(i):
    env = {**os.environ, 'FIX': cubes[i] + (',' + a.extra_fix if a.extra_fix else ''), 'SOLVER_SECONDS': str(a.cube_seconds), 'WORKERS': '1', 'QUIET': '1',
           'OUT': os.path.join(LDIR, f'cube{i}.out'), 'STOPFILE': os.path.join(LDIR, 'STOP')}
    ts = time.time()
    with open(os.path.join(LDIR, f'cube{i}.log'), 'w') as lf:
        r = subprocess.run([sys.executable, SEARCH, str(a.N), '--group', a.group] + (['--parity'] if a.parity else []),
                           env=env, stdout=subprocess.PIPE, stderr=lf, text=True)
    st = 'ERROR'
    for line in r.stdout.splitlines():
        if 'endpoints:' in line: st = line.split('endpoints:')[1].split()[0]
    lp = os.path.join(LDIR, f'cube{i}.log')
    if st == 'INFEASIBLE':   # scratch only: the ledger row is the record, so free the disk at once
        for p in (lp, os.path.join(LDIR, f'cube{i}.out')):
            if os.path.exists(p): os.remove(p)
    elif os.path.exists(lp) and os.path.getsize(lp) > 5 * 2 ** 20:   # keep the last 1 MB of a big log
        with open(lp, 'rb') as fh: fh.seek(-2 ** 20, 2); tail = fh.read()
        with open(lp, 'wb') as fh: fh.write(b'[... truncated to the last 1 MB ...]\n' + tail)
    return i, st, time.time() - ts
counts = {'INFEASIBLE': sum(v == 'INFEASIBLE' for v in done.values())}
with open(LEDGER, 'a') as led, ThreadPoolExecutor(a.jobs) as ex:
    futs = [ex.submit(run, i) for i in todo]
    try:
        for fu in as_completed(futs):
            i, st, dt = fu.result(); led.write(f'{i} {cubes[i]} {st} {dt:.0f}\n'); led.flush()
            counts[st] = counts.get(st, 0) + 1
            log(f'cube {i}: {st} ({dt:.0f}s); totals {counts} of {len(cubes)}')
            if st == 'OPTIMAL':
                keep = os.path.splitext(LEDGER)[0] + f'_cube{i}.out'
                import shutil; shutil.copy(os.path.join(LDIR, f'cube{i}.out'), keep)
                log(f'COUNTEREXAMPLE in cube {i}: copied to {keep}; stopping the other jobs')
                open(os.path.join(LDIR, 'STOP'), 'w').close(); break
    except KeyboardInterrupt:
        log('interrupted: touching STOP so running cubes end; settled cubes are in the ledger'); open(os.path.join(LDIR, 'STOP'), 'w').close()
if os.path.exists(os.path.join(LDIR, 'STOP')): os.remove(os.path.join(LDIR, 'STOP'))
n_inf = counts.get('INFEASIBLE', 0)
verdict = ('COUNTEREXAMPLE FOUND' if counts.get('OPTIMAL') else
           'NO COUNTEREXAMPLE under this group (all cubes INFEASIBLE)' if n_inf == len(cubes) else
           f'UNDECIDED: {n_inf} of {len(cubes)} cubes INFEASIBLE; rerun to retry the rest')
print(verdict); log(verdict)
