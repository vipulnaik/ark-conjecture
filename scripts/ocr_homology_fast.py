#!/usr/bin/env python3
"""ocr_homology_fast.py -- F_2 Betti numbers of ocr_small.py properties, for ground sets up to ~22 elements, in numpy.
The property's member set is built on the whole cube 2^|X| at once: mark the orbits of the maximal members (S_n or
A_n orbits, by images of all group elements), then take the down-closure by a superset-OR pass over the |X| bits.
Boundary matrices go to f2rank.c in binary.  Same output as ocr_homology.py --f2only (index, f-vector, b2), except that a property with more than half of all
subsets is replaced by its Alexander dual ("dual": true; reduced Betti numbers reindexed, b_i(P) = b_{|X|-i-3}(P*),
so acyclicity is unaffected and the f-vector and Betti numbers shown are the dual's).
usage: [SKIP=done.json] python3 ocr_homology_fast.py SOLUTIONS.jsonl N pairs|arcs|triples S|A [START STRIDE]"""
import sys, json, itertools, os, subprocess
import numpy as np
F, N, ACT, SYM = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4]
START = int(sys.argv[5]) if len(sys.argv) > 5 else 0; STRIDE = int(sys.argv[6]) if len(sys.argv) > 6 else 1
X = {'pairs': list(itertools.combinations(range(N), 2)), 'arcs': list(itertools.permutations(range(N), 2)),
     'triples': list(itertools.combinations(range(N), 3))}[ACT]
m = len(X); idx = {x: i for i, x in enumerate(X)}
def img(g, x):
    y = tuple(g[v] for v in x); return y if ACT == 'arcs' else tuple(sorted(y))
G = [g for g in itertools.permutations(range(N)) if SYM == 'S' or sum(1 for i in range(N) for j in range(i + 1, N) if g[i] > g[j]) % 2 == 0]
PX = [[idx[img(g, x)] for x in X] for g in G]
pc = np.zeros(1 << m, dtype=np.int8)
for i in range(m): pc += ((np.arange(1 << m) >> i) & 1).astype(np.int8)
exe = os.environ.get('F2RANK', '/tmp/f2rank')
if not os.path.exists(exe):
    subprocess.check_call(['gcc', '-O2', '-o', exe, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'f2rank.c')])
SKIP = set(json.load(open(os.environ['SKIP']))) if 'SKIP' in os.environ else set()   # indices already computed
for k, line in enumerate(l for l in open(F) if l.startswith('{')):
    if k < START or (k - START) % STRIDE or k in SKIP: continue
    s = json.loads(line); mark = np.zeros(1 << m, dtype=bool)
    for M in s['maximal']:
        for p in PX: mark[sum(1 << p[idx[tuple(e)]] for e in M)] = True
    for i in range(m):                      # down-closure: x is in P if x + bit i is
        b = 1 << i; a = mark.reshape(-1, 2 * b); a[:, :b] |= a[:, b:]
    dual = bool(mark.sum() > (1 << (m - 1)))
    if dual:      # Alexander dual {sigma : X - sigma not in P}: much smaller here, and F_2-acyclic iff P is
        mark = ~mark[((1 << m) - 1) ^ np.arange(1 << m)]
    faces = np.nonzero(mark)[0]; D = int(pc[faces].max()) - 1
    pos = np.full(1 << m, -1, dtype=np.int64); byd = {}
    for d in range(-1, D + 1):
        fd = faces[pc[faces] == d + 1]; byd[d] = fd; pos[fd] = np.arange(len(fd))
    buf = []
    for d in range(0, D + 1):
        fd = byd[d]; k1 = d + 1
        cols = np.zeros((len(fd), k1), dtype=np.int32); c = np.zeros(len(fd), dtype=np.int64)
        for i in range(m):
            has = (fd >> i) & 1 == 1
            cols[has, c[has]] = pos[fd[has] & ~(1 << i)]; c[has] += 1
        hdr = np.array([d, len(fd), len(byd[d - 1])], dtype=np.int32)
        body = np.hstack([np.full((len(fd), 1), k1, dtype=np.int32), cols])
        buf.append(hdr.tobytes()); buf.append(body.tobytes())
    out = subprocess.run([exe, '-b'], input=b''.join(buf), capture_output=True, check=True).stdout.decode()
    ranks = {int(a): int(b) for a, b in (l.split() for l in out.strip().split('\n'))}
    fv = [len(byd[d]) for d in range(-1, D + 1)]
    b2 = [fv[d + 1] - ranks.get(d, 0) - ranks.get(d + 1, 0) for d in range(-1, D + 1)]
    print(json.dumps({'i': k, 'f': fv, 'b2': b2 if any(b2) else 0, 'dual': dual}), flush=True)
