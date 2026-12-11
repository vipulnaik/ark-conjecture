"""split_cube_symmetry.py -- are the open cubes of a split ledger related by the normaliser N(G) (coset representatives
N/G in outputs/groups/norm_15_26_mod_G.txt, from GAP's Normalizer) or by complement-and-negate?  Cubes in one orbit
are equivalent, so only one needs solving.  Written for T(15,26) and its K = 10 ledger; needs the cached orbit labels."""
import numpy as np, ast
m=15; lab=np.load('/tmp/nonevasive_lab_grp_15_26.txt.npy', mmap_mode='r')
T=[ast.literal_eval(l) for l in open('/home/claude/ark-conjecture/outputs/groups/norm_15_26_mod_G.txt')]
def code(bits): return sum(3**i for i in range(m) if bits>>i&1)
def bits_of(c):
    b=0
    for i in range(m):
        if (c//3**i)%3==1: b|=1<<i
    return b
def cls(bits): return int(lab[code(bits)])
L=open('/home/claude/ark-conjecture/outputs/split_grp_15_26.txt_k10.ledger').read().split('\n')
fix={}
for l in L:
    p=l.split()
    if p: fix[int(p[0])]={cls(bits_of(int(kv.split(':')[0]))):int(kv.split(':')[1]) for kv in p[1].split(',')}
def apply(n, F, comp):
    out={}
    for c,v in F.items():
        b=bits_of(c); nb=0
        for i in range(m):
            if b>>i&1: nb|=1<<n[i]
        if comp: nb=((1<<m)-1)^nb; v=1-v
        out[cls(nb)]=v
    return out
cubes=[707,711,739,743]
for a in cubes:
    rel=[]
    for b in cubes:
        hits=[(k,comp) for k,n in enumerate(T) for comp in (0,1) if apply(n,fix[a],comp)==fix[b]]
        rel.append((b, len(hits), sorted({c for _,c in hits})))
    print(a, rel)
# also: is the whole 1024-cube list closed, and how many cube orbits are there among the 1024?
