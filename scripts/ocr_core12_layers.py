#!/usr/bin/env python3
"""ocr_core12_layers.py -- which relaxation layer the n = 12 forcing core needs (burnside-ring-view.md §7.1b).
Builds the B = 35 core of check_core.py (outputs/check_core12.txt) from the committed S12 emission
outputs/n12/groups_out_12_tom.txt, converted to check_core's input format (tag P<p> or 0 = trivial top = exact
reading; otherwise mod-q readings at the listed primes; pairs in lexicographic order). The conversion reproduces
check_core12.txt exactly: 10 lines, 75 classes, 977 containments, infeasible at 35. It keeps only
the 9 lines with an exact reading (EXACT_ONLY; still infeasible at 35). Classes, coefficients and the exact SAT
containment relation come from check_core.py's own code, run unchanged with B = 35. A class's coefficient does not
depend on B, so restricting the columns to e(C) <= B gives the system at each smaller budget.
For each B it reports: linear (Q), lattice (Z, exact HNF; obstructing primes), 0/1, 0/1 + exact closure (CP-SAT).
usage: python3 ocr_core12_layers.py   (about a minute)"""
import sys, os, io, contextlib, itertools, json, re, tempfile
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
from fractions import Fraction
import numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'ocr_theorem_layers.py')).read()
exec(src[src.index('def frank'):src.index('def edge_orbits')])          # frank, int_solvable, rank_mod
core = open(os.path.join(HERE, 'check_core.py')).read()
core = core[:core.index('h = highspy.Highs()')]                         # stop before its own MILP
SIGS = ['12:6,6,6,12,12,12,12', '18:3,3,6,6,6,6,18,18', '24:6,6,6,24,24', '27:3,9,27,27',
        '36:6,6,9,9,18,18', '48:6,12,24,24']
PAIRS = list(itertools.combinations(range(1, 13), 2))
tmp = tempfile.NamedTemporaryFile('w', suffix='.txt', delete=False)
for l in open(os.path.join(HERE, '..', 'outputs', 'n12', 'groups_out_12_tom.txt')):
    key, desc, tag, lab = l.strip().split('|'); orbs = {}
    for pr, c in zip(PAIRS, lab.split(',')): orbs.setdefault(c, []).append(list(pr))
    exact = tag == '0' or tag.startswith('P')
    tmp.write(f"{re.search(r'order (\d+)', desc).group(1)}|{key}|{'true' if exact else 'false'}|"
              f"{json.dumps([] if exact else [int(q) for q in tag.split('+')])}|{desc}|{json.dumps(list(orbs.values()))}\n")
tmp.close()
os.environ['EXACT_ONLY'] = '1'
sys.argv = ['check_core.py', tmp.name, '12', '35'] + SIGS
g = {'__name__': 'core'}
with contextlib.redirect_stdout(io.StringIO()) as log: exec(core, g)
conds, classes, rel = g['conds'], g['classes'], g['rel']
print(f"# {len(conds)} exact-reading groups, orders {sorted(c[1] for c in conds)}; {len(classes)} classes; "
      f"{len(rel)} exact containments")
def layers(B):
    cols = [c for c in range(len(classes)) if classes[c][1] <= B]
    A = [[t.get(c, 0) for c in cols] for *_, t in conds]
    out = {'linear': frank(A) == frank([r + [1] for r in A]), 'lattice': int_solvable(A, [1] * len(A))}
    for kind in ('0/1', '0/1+closure'):
        m = cp_model.CpModel(); x = {c: m.new_bool_var('') for c in cols}
        for *_, t in conds: m.add(sum(v * x[c] for c, v in t.items() if c in x) == 1)
        if kind == '0/1+closure':
            for a, b in rel:
                if a in x and b in x: m.add_implication(x[a], x[b])
        s = cp_model.CpSolver(); s.parameters.max_time_in_seconds = 120
        out[kind] = s.solve(m) in (cp_model.OPTIMAL, cp_model.FEASIBLE)
    bad = [] if out['lattice'] or not out['linear'] else [l for l in (2, 3, 5, 7, 11, 13) if rank_mod([r + [1] for r in A], l) > rank_mod(A, l)]
    return out, bad
first = {}
for B in range(6, 36):
    o, bad = layers(B)
    for k, v in o.items():
        if not v: first[k] = B + 1          # last infeasible budget + 1
    print(f"B = {B}: " + ", ".join(f"{k} {'feas' if v else 'INF'}" for k, v in o.items()) + (f"; lattice fails mod {bad}" if bad else ""))
print("# least budget each layer allows on this core (one more than the largest infeasible B tested):", first)
