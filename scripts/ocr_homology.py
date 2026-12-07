#!/usr/bin/env python3
"""ocr_homology.py -- reduced homology of the complexes of properties found by ocr_small.py.

Reads ocr_small.py's JSON lines (each with the maximal members, as lists of ground elements), rebuilds the complex as
the down-closure of the maximal members, and computes reduced Betti numbers over F_2, F_3, F_5, F_7 and F_p for a large prime (each prime only while all earlier ones vanish, unless --full)
p = 1000003 (a stand-in for Q: equal to the rational Betti numbers unless p divides a torsion coefficient, which
is not expected at these sizes but is not excluded).  Z-acyclic implies all three vanish; vanishing over F_2, F_3 and
F_p is necessary, not sufficient.
The maximal members are class representatives, so each is first closed under the symmetry group (S_n or A_n).
(--f2c: F_2 ranks by the compiled f2rank.c; sparse column reduction by default for odd primes, --dense for the old dense ranks; --q3: odd primes 3 and the large p only;
 --f2only: F_2 only, as a fast filter: Z-acyclic, and so non-evasive, needs F_2-acyclic.)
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

def rank_sparse(cols, p):
    """rank over F_p of a sparse matrix given as columns {row: value}: standard column reduction on the lowest row"""
    piv = {}; r = 0
    for c in cols:
        c = {k: v % p for k, v in c.items() if v % p}
        while c:
            low = max(c)
            if low not in piv:
                inv = pow(c[low], p - 2, p); piv[low] = {k: (v * inv) % p for k, v in c.items()}; r += 1; break
            q = piv[low]; a = c[low]
            for k, v in q.items():
                w = (c.get(k, 0) - a * v) % p
                if w: c[k] = w
                else: c.pop(k, None)
    return r

def betti_sparse(faces_by_dim, p):
    D = max(faces_by_dim); ranks = {}
    for d in range(0, D + 1):
        idx = {f: i for i, f in enumerate(faces_by_dim[d - 1])}
        cols = [{idx[f[:k] + f[k + 1:]]: (-1) ** k for k in range(len(f))} for f in faces_by_dim[d]]
        ranks[d] = rank_sparse(cols, p)
    return [len(faces_by_dim[d]) - ranks.get(d, 0) - ranks.get(d + 1, 0) for d in range(-1, D + 1)]

def betti_f2c(faces_by_dim):
    """F_2 Betti numbers via the compiled f2rank (built on first use next to this script, or in /tmp)"""
    import subprocess, os
    exe = os.environ.get('F2RANK', '/tmp/f2rank')
    if not os.path.exists(exe):
        subprocess.check_call(['gcc', '-O2', '-o', exe, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'f2rank.c')])
    D = max(faces_by_dim); lines = []
    for d in range(0, D + 1):
        idx = {f: i for i, f in enumerate(faces_by_dim[d - 1])}
        lines.append(f"{d} {len(faces_by_dim[d])} {len(faces_by_dim[d - 1])}")
        for f in faces_by_dim[d]:
            lines.append(str(len(f)) + ' ' + ' '.join(str(idx[f[:k] + f[k + 1:]]) for k in range(len(f))))
    out = subprocess.run([exe], input='\n'.join(lines) + '\n', capture_output=True, text=True, check=True).stdout
    ranks = {int(a): int(b) for a, b in (l.split() for l in out.strip().split('\n'))}
    return [len(faces_by_dim[d]) - ranks.get(d, 0) - ranks.get(d + 1, 0) for d in range(-1, D + 1)]

def betti(faces_by_dim, p):
    if SPARSE: return betti_sparse(faces_by_dim, p)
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

SPARSE = True
if __name__ == '__main__':
    FLAGS = [a for a in sys.argv if a.startswith('--')]; sys.argv = [a for a in sys.argv if not a.startswith('--')]
    sols = [json.loads(l) for l in open(sys.argv[1]) if l.startswith('{')]
    N, ACT, SYM = int(sys.argv[2]), sys.argv[3], sys.argv[4]
    LIMIT = int(sys.argv[5]) if len(sys.argv) > 5 else len(sols)
    FULL = '--full' in FLAGS
    F2ONLY = '--f2only' in FLAGS
    F2C = '--f2c' in FLAGS
    QONLY = '--qonly' in FLAGS   # one rank mod 1000003 only (a proxy for Q: zero there implies Q-acyclic)
    SPARSE = '--dense' not in FLAGS
    PRIMES = (3, 1000003) if '--q3' in FLAGS else (3, 5, 7, 1000003)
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
        if QONLY:
            b = betti(fb, 1000003); out['b1000003'] = b if any(b) else 0
            print(json.dumps(out), flush=True); continue
        b = betti_f2c(fb) if F2C else betti_f2(fb); out['b2'] = b if any(b) else 0
        if not F2ONLY and (FULL or not any(b)):          # odd primes only while every earlier prime vanishes (or all, on request)
            for p in PRIMES:
                b = betti(fb, p); out[f'b{p}'] = b if any(b) else 0
                if any(b) and not FULL: break
        print(json.dumps(out), flush=True)
