#!/usr/bin/env python3
"""petersen_groups.py -- the Oliver classes of S_10 (outputs/tom10.txt) for which some labelled Petersen graph is a union of
orbitals.  Writes /tmp/tom10_pet.txt: the CAP-500 battery at B = 24, plus every Petersen-invariant class with at most
25,000 invariant graphs of at most 24 edges, for use as FORCING_TOM with solution_named.py.  Prints (battery, extra) counts."""
import json, itertools, networkx as nx, os, sys
os.environ['CHI_N']='10'; sys.argv=['x']; sys.path.insert(0,'.')
import chi_level10 as C
B = 24
E=list(itertools.combinations(range(10),2)); EI={e:i for i,e in enumerate(E)}
def mask(edges):
    m=0
    for a,b in edges: m|=1<<EI[(min(a,b),max(a,b))]
    return m
pe=list(nx.petersen_graph().edges())
copies={mask([(q[a],q[b]) for a,b in pe]) for q in itertools.permutations(range(10))}
out=open('/tmp/tom10_pet.txt','w'); n=0; extra=0
for l in open('../outputs/tom10.txt'):
    p=l.strip().split('|')
    if len(p)<6: continue
    orbs=json.loads(p[5]); sz=[len(o) for o in orbs]; c=C.count(sz,B)
    if c<=500: out.write(l); n+=1; continue
    if c>25000: continue
    om=[mask([(a-1,b-1) for a,b in o]) for o in orbs]
    if any(all((o&cp)==0 or (o&cp)==o for o in om) for cp in copies):
        out.write(l); extra+=1
print(n, extra)
