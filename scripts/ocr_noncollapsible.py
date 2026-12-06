"""ocr_noncollapsible.py -- a certificate that a property's complex is NOT collapsible, and the shape of what blocks it.
U over-approximates the faces any collapse sequence can remove; a face with >= 2 vertices outside U proves non-collapsibility.
Tested (session log §111) on a simplex and a cone over a circle (no certificate) and a circle and a 2-sphere (certified).
usage: python3 ocr_noncollapsible.py SOLUTIONS.jsonl S|A INDEX [INDEX ...]   (pairs, n = 6)"""
# certificate of NON-collapsibility: an over-approximation U of the faces any collapse sequence can ever remove.
# Rule (to a fixpoint): a non-facet face f of K whose cofaces outside U number <= 1 may become free; add f and that coface.
# Invariant: every face removed by an actual collapse sequence lies in U (a free f has <= 1 coface left, so <= 1 outside U;
# facets of K are removed only as the coface of a free face, and are added then).  If a face with >= 2 vertices stays
# outside U, K never collapses to a point.
import json, sys, itertools, collections
N=6; X=list(itertools.combinations(range(N),2)); idx={x:i for i,x in enumerate(X)}
sols=[json.loads(l) for l in open(sys.argv[1]) if l.startswith('{')]; SYM=sys.argv[2]
def even(g): return sum(1 for i in range(N) for j in range(i+1,N) if g[i]>g[j])%2==0
G=[g for g in itertools.permutations(range(N)) if SYM=='S' or even(g)]
for k in map(int, sys.argv[3:]):
    s=sols[k]; maxi=set()
    for M in s['maximal']:
        for g in G: maxi.add(frozenset(idx[tuple(sorted((g[a],g[b])))] for a,b in M))
    faces=set()
    for M in maxi:
        for r in range(1,len(M)+1): faces.update(frozenset(c) for c in itertools.combinations(sorted(M),r))
    cof=collections.defaultdict(set)
    for f in faces:
        for x in f:
            g=f-{x}
            if g: cof[g].add(f)
    U=set(); changed=True
    while changed:
        changed=False
        for f in faces:
            if f in U or not cof[f]: continue
            out=[t for t in cof[f] if t not in U]
            if len(out)<=1:
                U.add(f); U.update(out); changed=True
    keep=[f for f in faces if f not in U]
    sizes=collections.Counter(len(f) for f in keep)
    print(k, f"faces {len(faces)}, possibly removable {len(U)}, never removable {len(keep)} by size {sorted(sizes.items())}",
          "-> NOT COLLAPSIBLE" if any(len(f)>=2 for f in keep) else "-> no certificate")
    # shape of the never-removable core R: facets, and how many R-cofaces its codimension-one faces have
    R=set(keep)
    if not R: continue
    fac=[f for f in R if not any(t in R for t in cof[f])]
    print("   core facets by size", sorted(collections.Counter(len(f) for f in fac).items()))
    top=max(len(f) for f in R)
    d=collections.Counter(sum(1 for t in cof[f] if t in R) for f in R if len(f)==top-1)
    print(f"   size-{top-1} faces of the core: number of core cofaces -> count", sorted(d.items()))
    d2=collections.Counter(sum(1 for t in cof[f] if t in R) for f in R if len(f)==top-2)
    print(f"   size-{top-2} faces: ", sorted(d2.items()))
    # are any core facets chiral graphs?  which A6-classes of 7-edge graphs make up the core
    import networkx as nx
    def even(g): return sum(1 for i in range(N) for j in range(i+1,N) if g[i]>g[j])%2==0
    kinds=collections.Counter()
    for f in fac:
        E=[X[i] for i in f]; Gr=nx.Graph(); Gr.add_nodes_from(range(N)); Gr.add_edges_from(E)
        kinds[(len(f), tuple(sorted((d for _,d in Gr.degree()),reverse=True)), sum(nx.triangles(Gr).values())//3)]+=1
    print("   core facets by (edges, degrees, triangles):", sorted(kinds.items()))
