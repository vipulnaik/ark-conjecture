"""ocr_contractible_structure.py -- structure of the contractible chiral graph properties at n = 6 (oen 7.9, session log 114).
Takes the solutions, the mirror map and the list of contractible representatives (one per mirror pair), and reports:
the classes common to all (core), the variable classes, dependence blocks, closure under Alexander duality and mirror,
the isolated-vertex part, and the hand patterns of chiral variable classes.
usage: python3 ocr_contractible_structure.py ocr_chiral_pairs6.jsonl.gz ocr_chiral_pairs6_mirror.json.gz ocr_chiral_pairs6_contractible.json"""
import json, itertools, numpy as np, collections, networkx as nx
N=6; X=list(itertools.combinations(range(N),2)); m=15; idx={x:i for i,x in enumerate(X)}
def even(g): return sum(1 for i in range(N) for j in range(i+1,N) if g[i]>g[j])%2==0
ALL=np.arange(1<<m)
def image(g):
    o=np.zeros_like(ALL)
    for i,(a,b) in enumerate(X): o|=((ALL>>i)&1)<<idx[tuple(sorted((g[a],g[b])))]
    return o
A=[g for g in itertools.permutations(range(N)) if even(g)]
lab=np.min(np.stack([image(g) for g in A]),axis=0)
labS=np.minimum(lab, lab[image([1,0,2,3,4,5])])
import sys, gzip
op=lambda f: gzip.open(f,'rt') if f.endswith('.gz') else open(f)
sols=[json.loads(l) for l in op(sys.argv[1]) if l.startswith('{')]
mir=json.load(op(sys.argv[2]))
reps=json.load(op(sys.argv[3]))
allc=sorted(set(reps)|{mir[i] for i in reps})
def classes(s):
    reps_=[sum(1<<idx[tuple(e)] for e in M) for M in s['maximal']]
    inP=np.zeros(1<<m,bool)
    for r in reps_: inP|=(ALL & ~r)==0
    return frozenset(np.unique(lab[inP]).tolist())
C={i:classes(sols[i]) for i in allc}
core=frozenset.intersection(*C.values()); union=frozenset.union(*C.values())
var=sorted(union-core)
print(len(allc),"properties; core classes",len(core),"union",len(union),"variable",len(var))
pc=lambda c: bin(c).count('1')
def name(c):
    g=nx.Graph(); g.add_nodes_from(range(N)); g.add_edges_from(X[i] for i in range(m) if c>>i&1)
    chiral = labS[c]!=c or (lab==c).sum()!=(labS==labS[c]).sum()   # class splits under S6
    return f"{pc(c)}e deg{''.join(map(str,sorted((d for _,d in g.degree()),reverse=True)))}{'*' if (labS==labS[c]).sum()!=(lab==c).sum() else ''}"
print("variable classes by edges:", collections.Counter(pc(c) for c in var))
Mx=np.array([[c in C[i] for c in var] for i in allc],dtype=np.int8)
# blocks: connect variable classes whose joint distribution is not a product
nv=len(var); G=nx.Graph(); G.add_nodes_from(range(nv))
for a in range(nv):
    for b in range(a+1,nv):
        pa=Mx[:,a].mean(); pb=Mx[:,b].mean(); pab=(Mx[:,a]&Mx[:,b]).mean()
        if abs(pab-pa*pb)>1e-9: G.add_edge(a,b)
blocks=list(nx.connected_components(G))
print("blocks (pairwise-dependence components):", sorted(len(b) for b in blocks))
prod=1
for b in blocks:
    pats={tuple(Mx[r,sorted(b)]) for r in range(len(allc))}; prod*=len(pats)
    print("  block", len(b), "classes:", sorted(collections.Counter(pc(var[j]) for j in b).items()), "patterns", len(pats))
print("product of block pattern counts:", prod, "vs", len(allc))
full=(1<<m)-1
comp={c: int(lab[full ^ c]) for c in union|set(lab.tolist())}
def dualset(S):     # P* = {G : complement(G) not in P}, as A6 classes
    return frozenset(c for c in set(lab.tolist()) if comp[c] not in S)
allclasses=set(lab.tolist())
selfdual=sum(1 for i in allc if dualset(C[i])==C[i]); closed=sum(1 for i in allc if dualset(C[i]) in set(C.values()))
print("self-dual (P = P*):", selfdual, " dual also in the family:", closed)
print("variable set closed under complement:", all(comp[c] in var for c in var))
cnts=collections.Counter(sum(1 for c in var if c in C[i]) for i in allc); print("variable classes per property:", cnts)
pairs={frozenset((c,comp[c])) for c in var}
print("complement pairs among variables:", len(pairs), "self-complementary:", sum(1 for p in pairs if len(p)==1))
ex=collections.Counter(tuple(sorted(int(c in C[i]) for c in p)) for i in allc for p in pairs if len(p)==2)
print("per property and complement pair, (in?) patterns:", ex)
core_desc=collections.Counter(pc(c) for c in core); print("core by edges:", sorted(core_desc.items()))
print("core = all classes with <= k edges?", [ (k, all((c in core) for c in allclasses if pc(c)<=k)) for k in range(1,7)])
inv={v:k for k,v in C.items()}
def mirrorset(S):
    mem=np.isin(lab,list(S)); return frozenset(np.unique(lab[image([1,0,2,3,4,5])[mem]]).tolist())
orb=set(); sizes=collections.Counter()
for i in allc:
    if i in orb: continue
    O={C[i]}; fr=[C[i]]
    while fr:
        S=fr.pop()
        for T in (dualset(S), mirrorset(S)):
            if T not in O: O.add(T); fr.append(T)
    sizes[len(O)]+=1; orb|={inv[S] for S in O}
print("orbits under <mirror, Alexander dual>:", sizes)
# down-set count of the variable poset (relative to the core): how many down-closed families lie between core and union?
def desc(c):
    g=nx.Graph(); g.add_nodes_from(range(N)); g.add_edges_from(X[i] for i in range(m) if c>>i&1)
    split=(labS==labS[c]).sum()!=(lab==c).sum()
    comps=sorted((len(k) for k in nx.connected_components(g) if len(k)>1),reverse=True)
    return f"{pc(c)}e deg{''.join(map(str,sorted((d for _,d in g.degree()),reverse=True)))} comps{comps} tri{sum(nx.triangles(g).values())//3}{' CHIRAL' if split else ''}"
print("core classes with >= 6 edges:"); [print("  ",desc(c)) for c in sorted(core,key=pc) if pc(c)>=6]
print("variable classes with <= 6 edges, and how often in:"); [print("  ",desc(c), sum(c in C[i] for i in allc)) for c in sorted(var,key=pc) if pc(c)<=6]
iso=lambda c: any(all(not (c>>idx[tuple(sorted((v,w)))] & 1) for w in range(N) if w!=v) for v in range(N))
isoclasses={c for c in allclasses if iso(c)}
print("isolated-vertex classes:", len(isoclasses), " all in core:", isoclasses<=core, " variables spanning:", all(not iso(c) for c in var))
sp_core=[c for c in core if not iso(c)]
print("core spanning classes:", len(sp_core), sorted(collections.Counter(pc(c) for c in sp_core).items()))
print("spanning classes in each property:", collections.Counter(sum(1 for c in C[i] if not iso(c)) for i in allc).most_common(6))
allspan=[c for c in allclasses if not iso(c)]; print("spanning classes in total:", len(allspan))
# variable classes grouped by S6-class: hands
byS=collections.defaultdict(list)
for c in var: byS[int(labS[c])].append(c)
hands=[v for v in byS.values() if len(v)==2]; single=[v for v in byS.values() if len(v)==1]
print("variable S6-classes:", len(byS), " split into two hands:", len(hands), " achiral:", len(single))
pat=collections.Counter(tuple(sorted(int(c in C[i]) for c in h)) for i in allc for h in hands)
print("hand patterns per property and chiral pair (in?):", pat)
# how many properties are determined by their achiral part?
ach=collections.Counter(tuple(int(v[0] in C[i]) for v in single) for i in allc)
print("distinct achiral-part patterns:", len(ach), "; properties per achiral pattern:", collections.Counter(ach.values()))
