"""nonevasive_counting6.py -- counting necessary conditions for a non-evasive graph property at n = 6 with f(empty) = 1,
f(K6) = 0: exact balance on every required subcube (root; both halves along the first query, WLOG edge {0,1}; optionally a guessed
second level, adjacent (a) or disjoint (d) to the first edge) and the fixed-point congruence mod p for every cyclic p-subgroup
preserving that subcube.  usage: [SELFDUAL=1] python3 nonevasive_counting6.py [0:a|0:d] [1:a|1:d]   (session log 119)"""
# necessary conditions for a non-evasive graph property at n = 6 with f(empty) = 1, f(K6) = 0:
# for each REQUIRED subcube (root; both halves along the first query, WLOG edge {0,1}; optionally a guessed second level):
# exact balance, and for every cyclic p-subgroup <g> preserving the subcube, the fixed-point congruence mod p
import json, itertools, numpy as np, sys
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
N=6; X=list(itertools.combinations(range(N),2)); m=15; idx={x:i for i,x in enumerate(X)}
ALL=np.arange(1<<m)
def pimg(g): return [idx[tuple(sorted((g[a],g[b])))] for a,b in X]
def image(p):
    o=np.zeros_like(ALL)
    for i,j in enumerate(p): o|=((ALL>>i)&1)<<j
    return o
perms=list(itertools.permutations(range(N)))
lab=np.min(np.stack([image(pimg(g)) for g in perms]),axis=0)
cls,ci=np.unique(lab,return_inverse=True); K=len(cls)
sign=np.where(np.array([bin(x).count('1') for x in range(1<<m)])%2==0,1,-1)
def order(g):
    k=1; h=list(g)
    while h!=list(range(N)): h=[g[x] for x in h]; k+=1
    return k
def ppow(o):
    for p in (2,3,5):
        x=o
        while x%p==0: x//=p
        if x==1 and o>1: return p
    return None
M=cp_model.CpModel(); f=[M.new_bool_var('') for _ in range(K)]
M.add(f[ci[0]]==1); M.add(f[ci[(1<<m)-1]]==0)
import os
if os.environ.get('SELFDUAL'):   # anti-self-dual: f(complement) = 1 - f  (session log 129)
    for x in range(1<<m): M.add(f[ci[x]] + f[ci[((1<<m)-1)^x]] == 1)
def require(fixed0, fixed1, tag):
    # subcube: edges in fixed0 absent, fixed1 present, rest free
    F0=sum(1<<i for i in fixed0); F1=sum(1<<i for i in fixed1)
    xs=ALL[((ALL & F0)==0) & ((ALL & F1)==F1)]
    coef=np.bincount(ci[xs],weights=sign[xs],minlength=K).astype(int)
    M.add(sum(int(coef[k])*f[k] for k in range(K) if coef[k])==0)
    n=1; seen=set()
    for g in perms:
        p=ppow(order(g))
        if not p: continue
        pg=pimg(g)
        if any(pg[i] not in fixed0 for i in fixed0) or any(pg[i] not in fixed1 for i in fixed1): continue
        key=frozenset(tuple(x) for x in [pg])
        im=image(pg); fx=xs[im[xs]==xs]
        c=np.bincount(ci[fx],weights=sign[fx],minlength=K).astype(int)
        t=tuple(c)
        if t in seen: continue
        seen.add(t)
        z=M.new_int_var(-10**6,10**6,''); M.add(sum(int(c[k])*f[k] for k in range(K) if c[k])==p*z); n+=1
    return n
e=idx[(0,1)]
tot=require([],[], 'root')+require([e],[], 'half0')+require([],[e],'half1')
# optional second level guess: argv like "A:a B:d" = first query in half0 is adjacent ('a') or disjoint ('d') edge, etc.
for spec in sys.argv[1:]:
    side,kind=spec.split(':')
    e2=idx[(1,2)] if kind=='a' else idx[(2,3)]
    base0=[e] if side=='0' else []; base1=[e] if side=='1' else []
    tot+=require(base0+[e2],base1,'g')+require(base0,base1+[e2],'g')
S=cp_model.CpSolver(); S.parameters.max_time_in_seconds=900; S.parameters.num_workers=2; st=S.solve(M)
print(sys.argv[1:], tot, "constraints:", S.status_name(st))
