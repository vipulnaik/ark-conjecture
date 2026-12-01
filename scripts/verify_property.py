#!/usr/bin/env python3
"""verify_property.py -- test a graph property, given as the down-closure of generator graphs, for Oliver-chi-resistance.

Input: a JSON list of edge lists (the generators) on n vertices.  P = all graphs embedding in some generator.
1. Enumerate P's isomorphism classes by deleting one edge at a time from the generators (pynauty certificates),
   with each class's automorphism group order.
2. Global chi (the trivial group): chi(Delta_P) = sum over nonempty classes of (-1)^(e-1) * n!/|Aut|.
3. For every Oliver class of S_n in tom<n>.txt: chi(Delta_P^H) = sum over nonempty unions S of H-orbitals with the
   union in P of (-1)^(|S|-1); check chi = 1 (exact reading) or chi = 1 mod each top prime.  Groups with more than
   MAXU candidate unions are skipped and listed (the trivial group is handled by step 2).
With NORM=file (lines 'order|[N(H):H]|orbitals', from GAP), each failure also gets W = [N(H):H] and gcd(chi - 1, W):
if every subgroup above H has mark 1, Burnside-ring integrality forces chi(Delta^H) = 1 mod W, so the gcd measures how
close the failure is to that forced residue.
usage: [CHI_N=10] [MAXU=3000000] [NORM=file] python3 verify_property.py GENERATORS.json  -> prints failures and a summary"""
import sys, os, json, math, itertools, time
import pynauty
n = int(os.environ.get('CHI_N', 10)); MAXU = int(os.environ.get('MAXU', 3000000))
gens = json.load(open(sys.argv[1]))
def pg(edges):
    adj = {v: [] for v in range(n)}
    for a, b in edges: adj[a].append(b); adj[b].append(a)
    return pynauty.Graph(n, adjacency_dict=adj)
def cert(edges): return pynauty.certificate(pg(edges))
t0 = time.time()
cls = {}                                    # cert -> (edges, |Aut|)
frontier = []
for g in gens:
    es = tuple(sorted(tuple(sorted(e)) for e in g)); c = cert(es)
    if c not in cls: cls[c] = (len(es), None); frontier.append(es)
while frontier:
    nxt = []
    for es in frontier:
        for i in range(len(es)):
            ch = es[:i] + es[i+1:]
            if not ch: continue
            c = cert(ch)
            if c not in cls: cls[c] = (len(ch), None); nxt.append(ch)
    frontier = nxt
print(f'{len(cls)} nonempty classes in P, max edges {max(e for e, _ in cls.values())} ({time.time()-t0:.0f}s)', flush=True)
# global chi: need |Aut| per class; recompute from a representative
reps = {}
for g in gens: pass
# second pass to get representatives with automorphism orders
seen = set(); frontier = []
for g in gens:
    es = tuple(sorted(tuple(sorted(e)) for e in g)); c = cert(es)
    if c not in seen: seen.add(c); frontier.append(es)
chi = 0; nf = math.factorial(n)
while frontier:
    nxt = []
    for es in frontier:
        aut = pynauty.autgrp(pg(es))[1]
        chi += (-1) ** (len(es) - 1) * round(nf / aut)
        for i in range(len(es)):
            ch = es[:i] + es[i+1:]
            if not ch: continue
            c = cert(ch)
            if c not in seen: seen.add(c); nxt.append(ch)
    frontier = nxt
print(f'global chi (trivial group) = {chi} -> {"ok" if chi == 1 else "FAIL"} ({time.time()-t0:.0f}s)', flush=True)
emax = max(e for e, _ in cls.values())
NORM = {}
if os.environ.get('NORM'):
    for l in open(os.environ['NORM']):
        o, w, ob = l.strip().split('|'); NORM[(int(o), json.dumps(sorted(sorted(map(tuple, x)) for x in json.loads(ob))))] = int(w)
fails, skipped, ok = [], [], 0
for line in open(os.environ.get('CHI_TOM', f'../outputs/tom{n}.txt')):
    p = line.strip().split('|')
    if len(p) < 6: continue
    order = int(p[0])
    if order == 1: continue
    exact = p[2] == 'true'; qs = json.loads(p[3]); orbs = json.loads(p[5])
    sizes = [len(o) for o in orbs]
    # enumerate unions of orbitals with at most emax edges (depth-first, orbitals sorted by size)
    idx = sorted(range(len(orbs)), key=lambda i: sizes[i])
    count = 0; x = 0; aborted = False
    def rec(j, tot, chosen):
        global count, x, aborted
        if aborted: return
        for k in range(j, len(idx)):
            i = idx[k]
            if tot + sizes[i] > emax: break
            S = chosen + [i]; count += 1
            if count > MAXU: aborted = True; return
            es = [(a - 1, b - 1) for t in S for a, b in orbs[t]]
            if cert(es) in cls:
                x += (-1) ** (len(S) - 1)
                rec(k + 1, tot + sizes[i], S)
    rec(0, 0, [])
    if aborted: skipped.append((order, sorted(sizes))); continue
    good = (x == 1) if exact else all((x - 1) % q == 0 for q in qs)
    if good: ok += 1
    else:
        w = NORM.get((order, json.dumps(sorted(sorted(map(tuple, x_)) for x_ in orbs))))
        fails.append((order, 'exact' if exact else f'mod {qs}', sorted(sizes), x) + ((w, math.gcd(x - 1, w)) if w else ()))
print(f'Oliver classes: {ok} pass, {len(fails)} fail, {len(skipped)} skipped (> {MAXU} unions) ({time.time()-t0:.0f}s)')
for f in fails: print('  FAIL', f)
for s in skipped: print('  skipped', s)
