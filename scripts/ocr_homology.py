#!/usr/bin/env python3
"""ocr_homology.py -- reduced homology of the complexes of properties found by ocr_small.py.

Reads ocr_small.py's JSON lines (each with the maximal members, as lists of ground elements), rebuilds the complex as
the down-closure of the maximal members, and computes reduced Betti numbers over F_2, F_3, F_5, F_7 and F_p for a large prime (each prime only while all earlier ones vanish, unless --full)
p = 1000003 (a stand-in for Q: equal to the rational Betti numbers unless p divides a torsion coefficient, which
is not expected at these sizes but is not excluded).  Z-acyclic implies all three vanish; vanishing over F_2, F_3 and
F_p is necessary, not sufficient.
The maximal members are class representatives, so each is first closed under the symmetry group (S_n or A_n).
(--f2only: F_2 only, as a fast filter: Z-acyclic, and so non-evasive, needs F_2-acyclic.)
usage: python3 ocr_homology.py SOLUTIONS.jsonl N pairs|arcs|triples S|A [LIMIT [START [STRIDE]]]   (STRIDE: only indices = START mod STRIDE)  -> one line per property: index, f-vector, Betti numbers"""
import sys, json, itertools
import numpy as np

def rank_mod(M, p):
    try:
        import flint
        r, c = M.shape
        if r == 0 or c == 0: return 0
        return flint.nmod_mat(r, c, [int(x) % p for x in M.ravel()], p).rank()
    except ImportError:
        return rank_mod_np(M, p)

def rank_mod_np(M, p):
    M = M.copy() % p; r = 0; rows, cols = M.shape
    for c in range(cols):
        piv = None
        for i in range(r, rows):
            if M[i, c]: piv = i; break
        if piv is None: continue
        M[[r, piv]] = M[[piv, r]]
        inv = pow(int(M[r, c]), p - 2, p); M[r] = (M[r] * inv) % p
        nz = np.nonzero(M[:, c])[0]
        for i in nz:
            if i != r: M[i] = (M[i] - M[i, c] * M[r]) % p
        r += 1
        if r == rows: break
    return r

def rank_f2(cols):
    """rank over F_2 of a matrix given as a list of column bitmasks (python ints)"""
    piv = {}; r = 0
    for c in cols:
        while c:
            h = c.bit_length() - 1
            if h in piv: c ^= piv[h]
            else: piv[h] = c; r += 1; break
    return r

def betti_f2(faces_by_dim):
    D = max(faces_by_dim); ranks = {}
    for d in range(0, D + 1):
        idx = {f: i for i, f in enumerate(faces_by_dim[d - 1])}
        cols = []
        for f in faces_by_dim[d]:
            m = 0
            for k in range(len(f)): m |= 1 << idx[f[:k] + f[k + 1:]]
            cols.append(m)
        ranks[d] = rank_f2(cols)
    return [len(faces_by_dim[d]) - ranks.get(d, 0) - ranks.get(d + 1, 0) for d in range(-1, D + 1)]

def betti(faces_by_dim, p):
    """reduced Betti numbers; faces_by_dim[d] = sorted tuples of size d+1; includes the empty face as dim -1"""
    D = max(faces_by_dim); ranks = {}
    for d in range(0, D + 1):
        rowsF = faces_by_dim[d - 1]; colsF = faces_by_dim[d]
        idx = {f: i for i, f in enumerate(rowsF)}
        M = np.zeros((len(rowsF), len(colsF)), dtype=np.int64)
        for j, f in enumerate(colsF):
            for k in range(len(f)):
                M[idx[f[:k] + f[k + 1:]], j] = (-1) ** k
        ranks[d] = rank_mod(M, p)
    return [len(faces_by_dim[d]) - ranks.get(d, 0) - ranks.get(d + 1, 0) for d in range(-1, D + 1)]

if __name__ == '__main__':
    sols = [json.loads(l) for l in open(sys.argv[1]) if l.startswith('{')]
    N, ACT, SYM = int(sys.argv[2]), sys.argv[3], sys.argv[4]
    LIMIT = int(sys.argv[5]) if len(sys.argv) > 5 else len(sols)
    FULL = '--full' in sys.argv
    F2ONLY = '--f2only' in sys.argv
    STRIDE = int(sys.argv[7]) if len(sys.argv) > 7 else 0
    X = {'pairs': list(itertools.combinations(range(N), 2)), 'arcs': list(itertools.permutations(range(N), 2)),
         'triples': list(itertools.combinations(range(N), 3))}[ACT]
    gi = {x: i for i, x in enumerate(X)}
    def even(g): return sum(1 for i in range(N) for j in range(i + 1, N) if g[i] > g[j]) % 2 == 0
    G = [g for g in itertools.permutations(range(N)) if SYM == 'S' or even(g)]
    def img(g, x):
        y = tuple(g[v] for v in x); return y if ACT == 'arcs' else tuple(sorted(y))
    START = int(sys.argv[6]) if len(sys.argv) > 6 else 0
    for k, s in enumerate(sols[:LIMIT]):
        if k < START or (STRIDE and k % STRIDE != START % STRIDE): continue
        maxi = set()
        for M in s['maximal']:
            for g in G: maxi.add(tuple(sorted(gi[img(g, tuple(e))] for e in M)))
        faces = set()
        for v in maxi:
            for r in range(len(v) + 1):
                faces.update(itertools.combinations(v, r))
        fb = {}
        for f in faces: fb.setdefault(len(f) - 1, []).append(f)
        for d in fb: fb[d].sort()
        out = {'i': k, 'f': [len(fb[d]) for d in sorted(fb)]}
        b = betti_f2(fb); out['b2'] = b if any(b) else 0
        if not F2ONLY and (FULL or not any(b)):          # odd primes only while every earlier prime vanishes (or all, on request)
            for p in (3, 5, 7, 1000003):
                b = betti(fb, p); out[f'b{p}'] = b if any(b) else 0
                if any(b) and not FULL: break
        print(json.dumps(out), flush=True)
