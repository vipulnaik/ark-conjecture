"""nonevasive_buildlab.py -- memory-lean builder of the restriction-orbit labels that nonevasive_search.py --group
reads (int32 arithmetic; about 1 GB at 15 coordinates).  The labels are a derived cache (115 MB at 15 coordinates), so
they live in /tmp, not the repo; by default the file is the one nonevasive_search.py looks for.
  python3 nonevasive_buildlab.py ../outputs/groups/grp_15_26.txt [LABFILE]"""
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
import os
out = sys.argv[2] if len(sys.argv) > 2 else f'/tmp/nonevasive_lab_{os.path.basename(sys.argv[1])}.npy'
np.save(out, lab.astype(np.int64)); print('wrote', out)
print('orbits', len(np.unique(lab)))
