"""Check the closed formula for mu*_nm(n) (rv-mismatched-endpoints.md §3a) against brute force
over cyclic p-groups of every cycle type, for graph properties. The formula's upper bound covers
all p-groups (proved); this checks the lower-bound side and the arithmetic. Usage: nm_mu_formula.py NMAX"""
import sys
from itertools import combinations
def primes(n): return [p for p in range(2,n+1) if all(p%d for d in range(2,p))]
def nu(p,m):
    k=0
    while m%p==0: m//=p; k+=1
    return k
def formula(n):
    best=1
    for f in (0,1):
        m=n-f
        for p in primes(m):
            k=nu(p,m)
            if k: best=max(best, p**k if p>2 else 2**(k-1))
    return best
def parts(m,p,maxpart):
    if m==0: yield []; return
    q=1
    while q*p<=min(m,maxpart): q*=p
    while q>=1:
        for r in parts(m-q,p,q): yield [q]+r
        q//=p
def least_orbit(n,cycles):
    perm=[];s=0
    for c in cycles:
        perm+= [s+(i+1)%c for i in range(c)]; s+=c
    seen=set();best=None
    for e in combinations(range(n),2):
        if e in seen: continue
        orb=set();x=e
        while x not in orb:
            orb.add(x); a,b=perm[x[0]],perm[x[1]]; x=(min(a,b),max(a,b))
        seen|=orb; best=len(orb) if best is None else min(best,len(orb))
    return best
N=int(sys.argv[1])
for n in range(3,N+1):
    bf=max(least_orbit(n,c) for p in primes(n) for c in parts(n,p,n) if max(c)>1)
    print(n,formula(n),bf,"ok" if bf==formula(n) else "MISMATCH",flush=True)
