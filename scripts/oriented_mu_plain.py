"""Oriented plain rung: mu*_or(n) = max over odd p-groups G <= S_n of the least orbit size on unordered pairs.
Any nonempty G-invariant oriented graph contains an arc orbit (odd order => no self-paired orbital), and the
least pair orbit is maximised by a Sylow subgroup (orbits only merge as the group grows). Compare with the formula
'largest odd prime power dividing n or n - 1' (the odd part of the mu*_nm formula)."""
import itertools,sys
def sylow_gens(n,p):
    gens=[]; start=0; N=n; k=0
    digits=[]
    while N: digits.append(N%p); N//=p
    for k in range(len(digits)-1,-1,-1):
        for _ in range(digits[k]):
            size=p**k
            # iterated wreath on [start, start+size): for each level j, cycle the p sub-blocks of size p^j inside the first block of size p^{j+1}
            for j in range(k):
                b=p**j; perm=list(range(n))
                for t in range(p):
                    for s in range(b):
                        perm[start+t*b+s]=start+((t+1)%p)*b+s
                gens.append(perm)
            start+=size
    return gens
def least_pair_orbit(n,gens):
    seen=set(); best=None
    for a,b in itertools.combinations(range(n),2):
        e=frozenset((a,b))
        if e in seen: continue
        orb={e}; stack=[e]
        while stack:
            x=stack.pop()
            for g in gens:
                y=frozenset(g[v] for v in x)
                if y not in orb: orb.add(y); stack.append(y)
        seen|=orb; best=len(orb) if best is None else min(best,len(orb))
    return best if gens else 1
def formula(n):
    def oddpp(m):
        best=1
        for p in range(3,m+1,2):
            if all(p%q for q in range(3,int(p**.5)+1,2)):
                q=p
                while m%q==0: best=max(best,q); q*=p
        return best
    return max(oddpp(n),oddpp(n-1))
primes=lambda N:[p for p in range(3,N+1,2) if all(p%q for q in range(3,int(p**.5)+1,2))]
if __name__=='__main__':
  for n in range(3,int(sys.argv[1])+1):
      vals={p:least_pair_orbit(n,sylow_gens(n,p)) for p in primes(n)}
      best=max(vals.values())
      print(n,best,formula(n),'OK' if best==formula(n) else 'DIFF',vals)
