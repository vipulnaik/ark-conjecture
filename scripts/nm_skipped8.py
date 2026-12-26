"""The 20 subgroups of a Sylow 2-subgroup of S_8 with more than 16 orbits on pairs, which
nm_values.py skips: per-group values at the no-fusion and iso levels, with MAXT = 22."""
import sys; sys.path.insert(0, '.')
import nm_ladder
nm_ladder.MAXT=22
from nm_ladder import young_sylow_candidates, group_elements, edge_orbits
from nm_exhaustive import subgroups
from nm_values import levels
n=8
name,gens=max(young_sylow_candidates(n,2),key=lambda c:len(group_elements(n,c[1])))
for H in subgroups(n,gens):
    if len(H)==1: continue
    o,_,_=edge_orbits(n,list(H))
    if len(o)<=16: continue
    r=levels(n,2,list(H),do_N=False)
    print(len(o),len(H),"none",r.get("none"),"iso",r.get("iso"),flush=True)
