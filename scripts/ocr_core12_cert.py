#!/usr/bin/env python3
"""ocr_core12_cert.py -- how much of the n = 12 closure gain survives linearisation (burnside-ring-view.md §7.1b).
Same 9-group B = 35 core as ocr_core12_layers.py (built by its code). For each B it solves, with HiGHS:
  box      : the mark equations with 0 <= x <= 1
  box+cl   : plus x_c <= x_d for every exact containment d < c   (the LP relaxation of 0/1 + closure)
  SA2      : Sherali-Adams level 2 of 0/1 + closure: products y_cd = x_c x_d, McCormick bounds, each equation
             multiplied by x_d and by (1 - x_d), each containment multiplied likewise
and prints the least feasible budget of each. --ray instead prints the row families and groups carrying HiGHS's
Farkas ray for SA2 at B = 29. usage: python3 ocr_core12_cert.py [--sa | --ray]   (SA2 about 2 min)"""
import sys, os, io, contextlib, highspy
SA = '--sa' in sys.argv; RAY = '--ray' in sys.argv
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'ocr_core12_layers.py')).read()
with contextlib.redirect_stdout(io.StringIO()): exec(src[:src.index('def layers')])
INF = highspy.kHighsInf
TAGS = []
def solve(B, closure, sa, keep=False):
    TAGS.clear()
    cols = [c for c in range(len(classes)) if classes[c][1] <= B]; ix = {c: i for i, c in enumerate(cols)}
    R = [(a, b) for a, b in rel if a in ix and b in ix]
    E = [{ix[c]: v for c, v in t.items() if c in ix} for *_, t in conds]
    h = highspy.Highs(); h.setOptionValue('output_flag', False); n = len(cols)
    for _ in cols: h.addVar(0, 1)
    def row(lo, hi, d):
        d = {k: v for k, v in d.items() if v}; h.addRow(lo, hi, len(d), list(d), list(d.values())); TAGS.append(FAM[0])
    FAM = ['eq']
    for g, e in enumerate(E): FAM[0] = ('eq', g); row(1, 1, e)
    if closure:
        FAM[0] = ('cl',)
        for a, b in R: row(-INF, 0, {ix[a]: 1, ix[b]: -1})
    if sa:
        Y = {}
        def y(i, j):
            if i == j: return i
            k = (min(i, j), max(i, j))
            if k not in Y:
                h.addVar(0, 1); Y[k] = n + len(Y); sv = FAM[0]; FAM[0] = ('mccormick',)
                row(-INF, 0, {Y[k]: 1, i: -1}); row(-INF, 0, {Y[k]: 1, j: -1}); row(-1, INF, {Y[k]: 1, i: -1, j: -1}); FAM[0] = sv
            return Y[k]
        for d in range(n):
            for g, e in enumerate(E):       # e(x) * x_d = x_d   and   e(x) * (1 - x_d) = 1 - x_d
                FAM[0] = ('eq*x', g)
                m = {}; 
                for i, v in e.items(): m[y(i, d)] = m.get(y(i, d), 0) + v
                m[d] = m.get(d, 0) - 1; row(0, 0, m)
                FAM[0] = ('eq*(1-x)', g); m2 = dict(e)
                for i, v in e.items(): m2[y(i, d)] = m2.get(y(i, d), 0) - v
                m2[d] = m2.get(d, 0) + 1; row(1, 1, m2)
            if closure:
                FAM[0] = ('cl*x',)
                for a, b in R:              # (x_a - x_b) x_d <= 0  and  (x_a - x_b)(1 - x_d) <= 0
                    A, Bb = ix[a], ix[b]
                    row(-INF, 0, {y(A, d): 1, y(Bb, d): -1} if y(A, d) != y(Bb, d) else {})
                    m = {A: 1, Bb: -1}; m[y(A, d)] = m.get(y(A, d), 0) - 1; m[y(Bb, d)] = m.get(y(Bb, d), 0) + 1; row(-INF, 0, m)
    h.run()
    if keep: return h
    return h.modelStatusToString(h.getModelStatus()) != 'Infeasible'
if RAY:
    import collections
    h = solve(29, True, True, keep=True); _, ok, ray = h.getDualRay(); print('# ray available:', ok)
    w = collections.Counter(); grp = collections.Counter()
    for tg, r in zip(TAGS, ray):
        if abs(r) > 1e-9:
            w[tg[0]] += 1
            if len(tg) > 1: grp[tg[1]] += 1
    print('# SA2 Farkas ray at B = 29, rows with nonzero weight by family:', dict(w))
    print('# rows in model:', len(TAGS), '; nonzero:', sum(w.values()))
    print('# ... by group (index: order):', {g: (conds[g][1], k) for g, k in sorted(grp.items())})
    sys.exit()
modes = [('box', False, False), ('box+cl', True, False)] + ([('SA2', True, True)] if SA else [])
for name, cl, sa in modes:
    feas = [B for B in range(12, 37) if solve(B, cl, sa)]
    print(f"{name}: least feasible B = {feas[0] if feas else '>36'}", flush=True)
