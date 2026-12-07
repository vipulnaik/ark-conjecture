"""nonevasive_buildlab.py -- memory-lean builder of the restriction-orbit labels that nonevasive_search.py --group
reads (int32 arithmetic; about 1 GB at 15 coordinates).  Writes the file nonevasive_search.py looks for by default:
  python3 nonevasive_buildlab.py GROUPFILE /tmp/nonevasive_lab_$(basename GROUPFILE).npy"""
import sys, ast, numpy as np, os
G=[list(ast.literal_eval(l)) for l in open(sys.argv[1]) if l.strip()]; m=len(G[0]); T=3**m
R=np.arange(T,dtype=np.int32); dig=[]
x=R.copy()
for i in range(m): dig.append((x%3).astype(np.int8)); x//=3
del x
lab=R.copy(); del R
P3=[3**i for i in range(m)]
for g in G:
    img=np.zeros(T,dtype=np.int32)
    for i in range(m): img+=dig[i].astype(np.int32)*np.int32(P3[g[i]])
    np.minimum(lab,img,out=lab)
np.save(sys.argv[2], lab.astype(np.int64))
print('orbits', len(np.unique(lab)))
