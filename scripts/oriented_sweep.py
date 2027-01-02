"""Exhaustive sweep of S_n-invariant monotone decreasing oriented-graph properties
in the ternary query model (each unordered pair: 0 absent, 1 forward i->j (i<j), 2 backward).
For each down-set P of the orbit poset: is it strictly nontrivial (empty in P, no tournament in P),
is it a lift (depends only on underlying graph), and is it evasive (D = C(n,2))?
Usage: N=4 python3 oriented_sweep.py"""
import itertools, os, sys
n=int(os.environ.get('N','4'))
pairs=list(itertools.combinations(range(n),2)); m=len(pairs); pidx={p:k for k,p in enumerate(pairs)}
N3=3**m
def dec(c):
    d=[]
    for _ in range(m): d.append(c%3); c//=3
    return d
def enc(d):
    c=0
    for x in reversed(d): c=c*3+x
    return c
# arcs of a configuration
def arcs(d):
    s=set()
    for k,(i,j) in enumerate(pairs):
        if d[k]==1: s.add((i,j))
        elif d[k]==2: s.add((j,i))
    return s
def fromarcs(s):
    d=[0]*m
    for (a,b) in s:
        i,j=min(a,b),max(a,b); d[pidx[(i,j)]]=1 if a<b else 2
    return enc(d)
perms=list(itertools.permutations(range(n)))
orb=[-1]*N3; reps=[]
for c in range(N3):
    if orb[c]>=0: continue
    A=arcs(dec(c)); o=len(reps); reps.append(c)
    for p in perms: orb[fromarcs({(p[a],p[b]) for a,b in A})]=o
K=len(reps); print(f"n={n}: {N3} configs, {K} orbits")
members=[[] for _ in range(K)]
for c in range(N3): members[orb[c]].append(c)
# orbit poset: cover-ish relation via single arc deletion
below=[set() for _ in range(K)]
for c in range(N3):
    d=dec(c)
    for k in range(m):
        if d[k]:
            e=d[:]; e[k]=0; below[orb[c]].add(orb[enc(e)])
# upward closure lists for down-set enumeration
above=[set() for _ in range(K)]
for o in range(K):
    for b in below[o]: above[b].add(o)
ntie=lambda o: sum(1 for x in dec(reps[o]) if x)
order=sorted(range(K),key=ntie)
tourn={o for o in range(K) if ntie(o)==m}
empty=orb[0]
und=[ tuple(1 if x else 0 for x in dec(reps[o])) for o in range(K)]
# underlying-graph class per orbit (as frozenset of members' underlying codes)
undcls={}
for o in range(K):
    s=set()
    for c in members[o]: s.add(tuple(1 if x else 0 for x in dec(c)))
    undcls[o]=min(s)
# enumerate down-sets (ideals) containing empty, excluding tournaments: recursive include/exclude in order
# partial states: base-4 per pair (3 = unknown). completion masks as python ints over N3 bits
pw=[3**k for k in range(m)]
N4=4**m
def completions_mask():
    masks=[0]*N4
    for s in range(N4):
        ds=[]; t=s
        for _ in range(m): ds.append(t%4); t//=4
        unk=[k for k in range(m) if ds[k]==3]
        base=sum(pw[k]*ds[k] for k in range(m) if ds[k]!=3)
        mk=0
        for vals in itertools.product(range(3),repeat=len(unk)):
            c=base+sum(pw[k]*v for k,v in zip(unk,vals)); mk|=1<<c
        masks[s]=mk
    return masks
masks=completions_mask()
p4=[4**k for k in range(m)]
def depth_lt_full(P):
    memo={}
    def ne(s):  # non-evasive from partial state s
        if s in memo: return memo[s]
        if s%4!=3 and all((s//p4[k])%4!=3 for k in range(m)):
            memo[s]=False; return False   # every pair queried on this path: depth m
        mk=masks[s]; x=mk&P
        if x==0 or x==mk: memo[s]=True; return True
        t=s; r=False
        for k in range(m):
            if t%4==3:
                base=s-3*p4[k]
                if ne(base) and ne(base+p4[k]) and ne(base+2*p4[k]): r=True; break
            t//=4
        memo[s]=r; return r
    return ne(N4-1)
omask=[sum(1<<c for c in members[o]) for o in range(K)]
res={'total':0,'nonev':0,'lift':0,'lift_nonev':0}; examples=[]
sys.setrecursionlimit(10000)
WEAK=os.environ.get('WEAK')=='1'  # control: tournaments allowed, only 'not every tournament in P'
def rec(i,inc):
    if i==K:
        if empty not in inc: return
        if WEAK and tourn<=inc: return
        P=0
        for o in inc: P|=omask[o]
        lift=True
        cls={}
        for o in range(K): cls.setdefault(undcls[o],set()).add(o in inc)
        lift=all(len(v)==1 for v in cls.values())
        ev=not depth_lt_full(P)
        res['total']+=1; res['lift']+=lift
        if not ev:
            res['nonev']+=1; res['lift_nonev']+=lift
            if len(examples)<10: examples.append(sorted(inc))
        return
    o=order[i]
    # exclude
    rec(i+1,inc)
    # include if all below included and not tournament
    if (WEAK or o not in tourn) and below[o]<=inc:
        inc.add(o); rec(i+1,inc); inc.discard(o)
rec(0,set())
print(res)
for ex in examples:
    print([ (ntie(o), sorted(arcs(dec(reps[o])))) for o in ex if ntie(o)>0][-4:])
