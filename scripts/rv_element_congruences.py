"""rv_element_congruences.py -- for a transitive group (element list), test each element of prime order q ALONE: does its
fixed-set congruence  sum over <g>-fixed S of (-1)^|S| f(S) = 0 (mod q), with f constant on G-classes, f(empty) = 1,
f(X) = 0, admit a solution?  (The "fusion" test of rv-mismatched-endpoints.md §3: it fails to separate groups.)
usage: python3 rv_element_congruences.py GROUPFILE"""
# For each transitive group (element list), and each element g of prime order q (up to conjugacy, by cycle type
# + fixed-set class signature), test whether g's congruence ALONE admits mismatched endpoints:
#   sum over g-fixed sets S of (-1)^|S| f(S) = 0 (mod q), f constant on G-classes, f(empty)=1, f(X)=0.
# Report, for each q-element, the G-classes of its proper nonempty fixed sets with their multiplicities.
import sys, ast, itertools
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
G=[tuple(ast.literal_eval(l)) for l in open(sys.argv[1])]; n=len(G[0])
def order(g):
    h=g; o=1
    while h!=tuple(range(n)): h=tuple(g[x] for x in h); o+=1
    return o
def canon(S): return min(tuple(sorted(g[x] for x in S)) for g in G)
seen=set(); out=[]
for g in G:
    o=order(g)
    if o<2 or any(o%d==0 for d in range(2,o)): continue      # prime order only
    # orbits of g
    orbs=[]; vis=set()
    for x in range(n):
        if x in vis: continue
        o_=[x]; vis.add(x); y=g[x]
        while y!=x: o_.append(y); vis.add(y); y=g[y]
        orbs.append(o_)
    data={}
    for r in range(1,len(orbs)):
        for c in itertools.combinations(range(len(orbs)),r):
            S=frozenset(x for i in c for x in orbs[i]); k=canon(S)
            data.setdefault(k,[0,len(S)%2]); data[k][0]+=1
    sig=(o,tuple(sorted(len(x) for x in orbs)),tuple(sorted((v[0],v[1]) for v in data.values())))
    if sig in seen: continue
    seen.add(sig)
    M=cp_model.CpModel(); f={k:M.new_bool_var('') for k in data}; z=M.new_int_var(-10**6,10**6,'')
    fX = 0; sX = (-1)**n
    M.add(1 + sum(((-1) if v[1] else 1)*v[0]*f[k] for k,v in data.items()) + 0 == o*z)  # f(X)=0
    S_=cp_model.CpSolver(); st=S_.status_name(S_.solve(M))
    pairs=sorted((v[0], 'odd' if v[1] else 'even', len(k)) for k,v in data.items())
    out.append((o, sorted(len(x) for x in orbs), st in ('OPTIMAL','FEASIBLE'), pairs))
for o,cyc,ok,pairs in out:
    print(f'  order {o} cycle type {cyc}: mismatched allowed by this congruence: {ok}; fixed-set classes (count, parity, size): {pairs}')
