#!/usr/bin/env python3
"""verify_points_depth.py -- independent check of a counterexample found by nonevasive_split.py / nonevasive_search.py
on points.  Reads the OUT file (one class representative per line, a list of 0-based points) and a group file (every
element, one per line), and checks: the group is closed under composition and transitive; the closure of the
representatives is G-invariant; f(empty), f(full), anti-self-duality; then the exact decision-tree depth via
depth_points.c (compiled on first use).  Shares no code with the search.  Controls: OR (D = N) and a dictator (D = 1).
usage: python3 verify_points_depth.py OUT N GROUPFILE"""
import sys, ast, os, subprocess, tempfile
OUT, N, GF = sys.argv[1], int(sys.argv[2]), sys.argv[3]
here = os.path.dirname(os.path.abspath(__file__)); exe = os.path.join(tempfile.gettempdir(), 'depth_points')
if not os.path.exists(exe):
    subprocess.run(['gcc', '-O2', '-o', exe, os.path.join(here, 'depth_points.c')], check=True)
G = [tuple(ast.literal_eval(l)) for l in open(GF) if l.strip()]
S = set(G); full = (1 << N) - 1
assert all(sorted(g) == list(range(N)) for g in G), 'not permutations'
assert all(tuple(a[b[i]] for i in range(N)) in S for a in G for b in G), 'not closed under composition'
assert len({g[0] for g in G}) == N, 'not transitive'
f = bytearray(1 << N)
for l in open(OUT):
    if l.strip():
        r = ast.literal_eval(l)
        for g in G: f[sum(1 << g[e] for e in r)] = 1
img = lambda g, x: sum(1 << g[i] for i in range(N) if x >> i & 1)
inv = all(f[img(g, x)] == f[x] for g in G for x in range(1 << N) if f[x])
print(f'group: order {len(G)}, closed, transitive on {N} points')
print(f'f: {sum(f)} members, G-invariant={inv}, f(empty)={f[0]}, f(full)={f[full]}, '
      f'anti-self-dual={all(f[x] != f[full ^ x] for x in range(1 << N))}')
def depth(tab):
    with tempfile.NamedTemporaryFile(delete=False) as t: t.write(tab); name = t.name
    r = subprocess.run([exe, str(N), name], capture_output=True, text=True, check=True).stdout.strip(); os.unlink(name); return r
print('control OR:      ', depth(bytes(1 if x else 0 for x in range(1 << N))))
print('control dictator:', depth(bytes(x & 1 for x in range(1 << N))))
print('f:               ', depth(bytes(f)))
