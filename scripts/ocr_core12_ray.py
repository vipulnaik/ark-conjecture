#!/usr/bin/env python3
"""ocr_core12_ray.py -- the SA2 Farkas certificate of ocr_core12_cert.py at B = 29, written in link form
(burnside-ring-view.md §7.1b). Each nonzero row of the ray is labelled by the class d it is multiplied by,
so the certificate reads as: "condition on d in P (or d not in P); apply group H's condition above d".
Prints, per multiplier class d: its graph, and the groups and containments used with x_d and with (1 - x_d).
usage: python3 ocr_core12_ray.py   (about a minute)"""
import sys, os, collections, networkx as nx
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'ocr_core12_cert.py')).read()
src = src[:src.index('if RAY:')]
# finer tags: record the multiplier class d and the pair (a, b)
src = src.replace("FAM[0] = ('eq*x', g)", "FAM[0] = ('eq*x', g, d)")
src = src.replace("FAM[0] = ('eq*(1-x)', g); m2 = dict(e)", "FAM[0] = ('eq*(1-x)', g, d); m2 = dict(e)")
src = src.replace("                FAM[0] = ('cl*x',)\n                for a, b in R:              #",
                  "                for a, b in R:              #")
src = src.replace("                    A, Bb = ix[a], ix[b]\n",
                  "                    A, Bb = ix[a], ix[b]; FAM[0] = ('cl*x', a, b, d)\n")
src = src.replace("row(-INF, 0, {y(A, d): 1, y(Bb, d): -1} if y(A, d) != y(Bb, d) else {})",
                  "row(-INF, 0, {y(A, d): 1, y(Bb, d): -1} if y(A, d) != y(Bb, d) else {}); FAM[0] = ('cl*(1-x)', a, b, d)")
exec(src)
B = 29
cols = [c for c in range(len(classes)) if classes[c][1] <= B]
h = solve(B, True, True, keep=True); _, ok, ray = h.getDualRay()
def desc(c):
    g = classes[c][0]; comps = sorted((len(k) for k in nx.connected_components(g) if len(k) > 1), reverse=True)
    degs = sorted((d for _, d in g.degree() if d), reverse=True)
    return f"#{c}: {classes[c][1]} edges, components {comps}, degrees {degs}"
use = collections.defaultdict(lambda: collections.defaultdict(float)); mc = 0
for tg, r in zip(TAGS, ray):
    if abs(r) < 1e-9: continue
    if tg[0] == 'mccormick': mc += 1; continue
    if tg[0] in ('eq*x', 'eq*(1-x)'):
        _, g, d = tg; use[cols[d]][(tg[0], f"group {g} (order {conds[g][1]})")] += abs(r)
    else:
        _, a, b, d = tg; use[cols[d]][(tg[0], f"#{a} ⊇ #{b}")] += abs(r)
print(f"# SA2 ray at B = {B}; {sum(len(v) for v in use.values())} labelled row groups, {mc} McCormick rows")
for d in sorted(use, key=lambda d: -sum(use[d].values())):
    print(f"\nmultiplier {desc(d)}   (total weight {sum(use[d].values()):.3g})")
    for (fam, what), w in sorted(use[d].items()):
        print(f"   {fam:9s} {what:24s} {w:.3g}")
used = {c for d in use for (f, w) in use[d] if f.startswith('cl') for c in map(int, w.replace('#','').split(' ⊇ '))}
print("\n# classes appearing in containment rows:")
for c in sorted(used): print("  ", desc(c))
