#!/usr/bin/env python3
"""iso1plus_step4b.py -- §6.3a, Step 4 at n = 20 (two blocks of 10): the cone bound
min over isomorphism classes I and N*-types T in I of total(T) + |orbital|, against C(20,2)/4.
"""
import itertools, random
exec(open(__file__.replace(__file__.split('/')[-1],'iso1plus_step4.py')).read().split("random.seed(11); hits=0")[0])
def types_of(orbs,n): return nstar_types(orbs,n)
random.seed(3)
# degree-10 solvable transitive inner groups: AGL(1,5) wr C2 and C2 wr AGL(1,5)
inner1=wreath(agl1(5),2,[(1,0)]); inner2=wreath([(1,0)],5,agl1(5))
n=20; worst=0; cnt=0; crossiso=0
for inner in (inner1,inner2):
    W=wreath(inner,2,[(1,0)])
    for _ in range(700):
        G=gen([rand_elem(W,60) for _ in range(random.choice([2,3]))],n,cap=300000)
        if G is None or len({g[0] for g in G})<n: continue
        orbs=orbitals(G,n); cnt+=1
        cl=[cert(n,[tuple(e) for e in o]) for o in orbs]
        ty=types_of(orbs,n)
        B0=set(range(10)); intra=lambda o: all((p<=B0) or not (p&B0) for p in o)
        if any(intra(orbs[i]) and not intra(orbs[j]) and cl[i]==cl[j] for i in range(len(orbs)) for j in range(len(orbs))): crossiso+=1
        best=None
        for c in set(cl):
            I=[i for i in range(len(orbs)) if cl[i]==c]
            for t in set(ty[i] for i in I):
                T=[i for i in I if ty[i]==t]
                v=sum(len(orbs[i]) for i in T)+(0 if len(T)==len(I) else len(orbs[I[0]]))
                best=v if best is None else min(best,v)
        worst=max(worst,best)
        if best>=0.25*190: print("BOUND FAILS",len(G),[len(o) for o in orbs],best,flush=True)
print("n=20 transitive groups",cnt,"with an intra orbital isomorphic to a cross one",crossiso,"largest cone bound",worst,"vs 0.25*C(20,2)=47.5")
