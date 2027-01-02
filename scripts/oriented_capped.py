"""Capped rungs for the oriented model: for each arc cap E, is there a nonempty-beyond-empty S_n-invariant down-set P,
all of whose members have at most E arcs (so strictly nontrivial when E < C(n,2)), passing
  plain:  P contains a nonempty G-fixed member for a Sylow odd p-subgroup, for every odd p <= n
  cong:   W(P) = 0 mod p for every odd prime p <= n
  global: W(P) = 0 ?
W(P) = sum over D in P of (-2)^(C(n,2) - arcs(D)). Usage: N=5 EMAX=4 python3 oriented_capped.py"""
import itertools,os,sys
from oriented_mu_plain import sylow_gens
n=int(os.environ['N']); EMAX=int(os.environ['EMAX'])
pairs=list(itertools.combinations(range(n),2)); m=len(pairs)
perms=list(itertools.permutations(range(n)))
def canon(A): return min(tuple(sorted((p[a],p[b]) for a,b in A)) for p in perms)
# all oriented graphs with <= EMAX arcs, grouped by class
classes={}
for k in range(EMAX+1):
    for S in itertools.combinations(pairs,k):
        for dirs in itertools.product((0,1),repeat=k):
            A=tuple(sorted((a,b) if d==0 else (b,a) for (a,b),d in zip(S,dirs)))
            classes.setdefault(canon(A),[]).append(frozenset(A))
reps=list(classes); K=len(reps); idx={r:i for i,r in enumerate(reps)}
size=[len(classes[r]) for r in reps]; arcsz=[len(r) for r in reps]
below=[set() for _ in range(K)]
for i,r in enumerate(reps):
    for t in range(len(r)): below[i].add(idx[canon(r[:t]+r[t+1:])])
oddp=[p for p in range(3,n+1,2) if all(p%q for q in range(3,p))]
fixedclass={}
for p in oddp:
    gens=sylow_gens(n,p)
    fixedclass[p]=[any(all(frozenset((g[a],g[b]) for a,b in D)==D for g in gens) for D in classes[r]) and arcsz[i]>0 for i,r in enumerate(reps)]
wt=[size[i]*(-2)**(m-arcsz[i]) for i in range(K)]
order=sorted(range(K),key=lambda i:arcsz[i]); e0=idx[()]
best={'plain':None,'cong':None,'global':None}; cnt=[0]
def rec(i,inc,W,emax):
    if i==K:
        cnt[0]+=1
        if len(inc)<2: return
        plain=all(any(fixedclass[p][o] for o in inc) for p in oddp)
        cong=all(W%p==0 for p in oddp)
        for key,ok in (('plain',plain),('cong',cong),('global',W==0)):
            if ok and (best[key] is None or emax<best[key]): best[key]=emax
        return
    o=order[i]
    if o==e0: inc.add(o); rec(i+1,inc,W+wt[o],0); inc.discard(o); return
    rec(i+1,inc,W,emax)
    if below[o]<=inc:
        inc.add(o); rec(i+1,inc,W+wt[o],max(emax,arcsz[o])); inc.discard(o)
rec(0,set(),0,0)
print(f"n={n}, arc cap {EMAX}: {K} classes, {cnt[0]} down-sets; least max-arc count passing each rung: {best}")
