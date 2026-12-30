"""rv_counting_degree.py -- necessary COUNTING conditions for a Rivest-Vuillemin counterexample (a non-evasive f with
f(empty) = 1, f(X) = 0, invariant under a transitive group G of degree n), for every transitive group in a
rv_counting_degree.g list.  Variables: f on the G-orbits of subsets.  Constraints: signed count 0 on the whole cube
and on both halves along point 0 (WLOG, G transitive); for every cyclic p-subgroup <g>, signed count of the <g>-fixed
sets = 0 mod p, on the whole cube and (conjugated to fix point 0) on each half.  INFEASIBLE proves that G admits no
counterexample; OPTIMAL (feasible) decides nothing.  Output per group: id, order, number of classes, number of
constraints, verdict.  usage: python3 rv_counting_degree.py N GROUPLIST"""
import ast, sys, numpy as np
from ortools.sat.python import cp_model
import ortools_quiet  # noqa: F401  (stops OR-Tools' per-call deprecation flood; see the module)
import sys
n=int(sys.argv[1]); F=(1<<n)-1; ALL=np.arange(1<<n)
pc=np.array([bin(x).count('1') for x in range(1<<n)]); sgn=np.where(pc%2==0,1,-1)
def img(p):
    o=np.zeros_like(ALL)
    for i,j in enumerate(p): o|=((ALL>>i)&1)<<j
    return o
def compose(a,b): return [b[a[i]] for i in range(n)]   # first a then b
res=[]
for line in open(sys.argv[2]):
    i,order,gens,cyc=line.strip().split('|'); gens=ast.literal_eval(gens); cyc=ast.literal_eval(cyc)
    # orbits of G on subsets via union-find style min-label iteration
    lab=ALL.copy(); ims=[img(g) for g in gens]
    while True:
        new=lab.copy()
        for im in ims: np.minimum(new, new[im], out=new); 
        # propagate both directions
        for im in ims:
            t=np.empty_like(new); t[im]=new; np.minimum(new,t,out=new)
        if (new==lab).all(): break
        lab=new
    # relabel to class ids by repeated pointer jumping
    for _ in range(40): lab=lab[lab]
    cls,ci=np.unique(lab,return_inverse=True); K=len(cls)
    # transversal: element mapping j -> 0
    trans={0:list(range(n))}; frontier=[0]
    while frontier:
        nf=[]
        for j in frontier:
            for g in gens:
                k=g[j]
                if k not in trans: trans[k]=compose(g, trans[j]) if False else None; nf.append(k)
        frontier=nf
    # simpler: build perms mapping 0 -> j, then invert
    to={0:list(range(n))}; frontier=[0]
    while frontier:
        nf=[]
        for j in frontier:
            for g in gens:
                h=compose(to[j],g)   # 0 -> j -> g(j)
                k=h[0]
                if k not in to: to[k]=h; nf.append(k)
        frontier=nf
    M=cp_model.CpModel(); f=[M.new_bool_var('') for _ in range(K)]
    M.add(f[ci[0]]==1); M.add(f[ci[F]]==0)
    def lin(mask, w):
        co=np.bincount(ci[mask], weights=w[mask], minlength=K).astype(int)
        return sum(int(c)*f[k] for k,c in enumerate(co) if c)
    def cong(expr, p):
        z=M.new_int_var(-10**6,10**6,''); M.add(expr==p*z)
    full=np.ones(1<<n,bool); h0=(ALL&1)==0; h1=~h0
    for mask in (full,h0,h1): M.add(lin(mask,sgn)==0)
    ncon=3
    for g in cyc:
        o=1; h=g[:]
        while h!=list(range(n)): h=[g[x] for x in h]; o+=1
        p=[q for q in (2,3,5,7,11,13) if o%q==0][0]
        fix = img(g)==ALL
        cong(lin(fix,sgn),p); ncon+=1
        fixed=[j for j in range(n) if g[j]==j]
        if fixed:
            j=fixed[0]; t=to[j]                      # t: 0 -> j ; conjugate g' = t g t^-1 fixes 0
            tinv=[0]*n
            for a,b in enumerate(t): tinv[b]=a
            g2=[tinv[g[t[x]]] for x in range(n)]
            assert g2[0]==0
            fx=img(g2)==ALL
            for hm in (h0,h1): cong(lin(fx&hm,sgn),p); ncon+=1
    S=cp_model.CpSolver(); S.parameters.max_time_in_seconds=60; S.parameters.num_workers=2
    st=S.status_name(S.solve(M))
    res.append((int(i),int(order),K,ncon,st)); print(i,order,K,ncon,st,flush=True)
