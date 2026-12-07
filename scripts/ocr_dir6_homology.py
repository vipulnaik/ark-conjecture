"""ocr_dir6_homology.py -- F_2 Betti numbers of the directed n = 6 OCR solution (outputs/ocr_dir6_e12_solution.jsonl.gz,
unzipped to /tmp/q/sol_full.txt), via f2rank -b.  Session log 125."""
import sys, json, itertools, numpy as np, subprocess, struct, time

N=6; X=list(itertools.permutations(range(N),2)); idx={x:i for i,x in enumerate(X)}; m=30
reps=[tuple(tuple(e) for e in json.loads(l)) for l in open('/tmp/q/sol_full.txt')]
mem=set()
for g in itertools.permutations(range(N)):
    for r in reps: mem.add(sum(1<<idx[(g[a],g[b])] for a,b in r))
mem.add(0)
by={}
for x in mem: by.setdefault(bin(x).count('1'),[]).append(x)
for k in by: by[k].sort()
pos={k:{x:i for i,x in enumerate(v)} for k,v in by.items()}
D=max(by); out=bytearray()
for d in range(1,D+1):
    cols=by[d]; rows=pos[d-1]
    out+=struct.pack('3i',d,len(cols),len(rows))
    for x in cols:
        r=sorted(rows[x&~(1<<i)] for i in range(m) if x>>i&1)
        out+=struct.pack(f'{len(r)+1}i',len(r),*r)
t=time.time()
res=subprocess.run(['/home/claude/ark-conjecture/scripts/f2rank','-b'],input=bytes(out),capture_output=True,timeout=560)
rk={int(a):int(b) for a,b in (l.split() for l in res.stdout.decode().split('\n') if l.strip())}
f=[len(by[k]) for k in range(D+1)]
betti=[f[k]-rk.get(k,0)-rk.get(k+1,0) for k in range(D+1)]
print('f',f); print('reduced F2 Betti by size (size k = dim k-1):',betti, f'{time.time()-t:.0f}s')
