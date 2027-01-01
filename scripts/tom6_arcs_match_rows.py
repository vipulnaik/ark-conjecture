#!/usr/bin/env python3
"""tom6_arcs_match_rows.py -- nontrivial-top primes and cyclicity for the rows of outputs/tom6_arcs.txt.

The rows are matched to outputs/oliver_classes_S6.txt (which has generators) by (order, canonical arc-orbit partition);
rows sharing a key get the union of their primes (same orbits, so same chi). Writes outputs/tom6_arcs_ntop_primes.json
and outputs/tom6_arcs_cyclic.json for forcing_exact.py MODE=ntop|cyc."""
import json, itertools
src=open(__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)),'ocr_small.py')).read(); ns={'N':6,'json':json}
exec(src[src.index("def pgroup_elems"):src.index("ngroups = 0")], ns)
A=[l.strip().split('|') for l in open(''+__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)),'..','outputs','')+'oliver_classes_S6.txt')]
B=[l.strip().split('|') for l in open(''+__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)),'..','outputs','')+'tom6_arcs.txt')]
arcs=list(itertools.permutations(range(6),2)); perms=list(itertools.permutations(range(6)))
def canon(orbs):
    best=None
    for p in perms:
        c=tuple(sorted(tuple(sorted((p[x],p[y]) for x,y in o)) for o in orbs))
        if best is None or c<best: best=c
    return best
def arc_orbits(gl):
    K=ns['pgroup_elems'](gl); seen=set(); out=[]
    for a in arcs:
        if a in seen: continue
        o=frozenset((g[a[0]],g[a[1]]) for g in K); seen|=o; out.append(o)
    return out
ca={}
def cyc(a):
    K=ns['pgroup_elems'](json.loads(a[3])); return any(ns['p_ord'](g)==int(a[0]) for g in K)
ca={}
cc={}
for a in A:
    k=(int(a[0]),canon(arc_orbits(json.loads(a[3]))))
    ca.setdefault(k,[]).append(tuple(ns['ntop_primes'](json.loads(a[3])))); cc.setdefault(k,[]).append(cyc(a))
out=[]; amb=0; miss=0
for b in B:
    key=(int(b[0]),canon([[(x-1,y-1) for x,y in o] for o in json.loads(b[5])]))
    v=ca.get(key)
    if not v: miss+=1; out.append(None); continue
    if len(set(v))>1: amb+=1
    out.append(sorted(set(q for w in v for q in w)))
print("unmatched",miss,"ambiguous",amb)
json.dump(out, open(''+__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)),'..','outputs','')+'tom6_arcs_ntop_primes.json','w'))
cy=[]
for b in B:
    key=(int(b[0]),canon([[(x-1,y-1) for x,y in o] for o in json.loads(b[5])]))
    cy.append(any(cc[key]))
print('cyclic rows:',sum(cy),' ambiguous cyclicity keys:',sum(1 for v in cc.values() if len(set(v))>1))
json.dump(cy, open(''+__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)),'..','outputs','')+'tom6_arcs_cyclic.json','w'))
