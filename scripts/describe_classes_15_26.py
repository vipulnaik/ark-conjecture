"""describe_classes_15_26.py -- block patterns of the complete-set classes used in the degree-15 splits: T(15,26) = 3^4:5
acts on 5 blocks of 3 points (the orbits of its normal 3^4), cycled by the 5-element.  Prints each class code with its
size and its block pattern in cycle order."""
import ast, itertools, collections
G=[ast.literal_eval(l) for l in open('/home/claude/ark-conjecture/outputs/groups/grp_15_26.txt')]
n=15
def order(g):
    h=g[:];o=1
    while h!=list(range(n)): h=[g[x] for x in h]; o+=1
    return o
N3=[g for g in G if order(g)<=3]   # 3^4 = elements of order 1 or 3
blocks=sorted({frozenset(g[i] for g in N3) for i in range(n)},key=min)
print('blocks', [sorted(b) for b in blocks], 'normal 3-subgroup size', len(N3))
# coordinates: block index, position within block via a translation that generates the cycle
c5=[g for g in G if order(g)==5][0]
def bits_of(c): return [i for i in range(n) if (c//3**i)%3==1]
bl={x:k for k,b in enumerate(blocks) for x in b}
def pattern(S):
    cnt=[0]*5
    for x in S: cnt[bl[x]]+=1
    return cnt
# block cyclic order under c5
order_b=[0]; 
while len(order_b)<5: order_b.append(bl[c5[min(blocks[order_b[-1]])]])
print('block cycle order under a 5-element', order_b)
for code in (247,253,271,325,59293,265720,620014,777478,790600,244,2371801,2391484,1,4,10,13,31):
    S=bits_of(code)
    p=pattern(S); p=[p[b] for b in order_b]
    print(code, len(S), 'pattern(in cycle order)', p)
