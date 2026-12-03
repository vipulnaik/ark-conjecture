# check_proof18.py -- checks every graph fact used in the hand proof of M*_OCR(18) >= 81 from the five-group field core (burnside-ring-view.md 7.9, session log 109). Input: outputs/core18_field_pool.txt (min_core.py pool, n = 18, B = 80). Output: outputs/check_proof18.txt
import os, json, networkx as nx, itertools
rows={int(l.split('|')[0]): json.loads(l.strip().split('|')[5]) for l in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'outputs', 'core18_field_pool.txt'))}
O=rows[54]; V=range(1,19)
def G(*ids, src=O):
    g=nx.Graph(); g.add_nodes_from(V)
    for i in ids: g.add_edges_from(map(tuple,src[i]))
    return g
halves=None
# halves = components of orbit 0 (2 x K_{3,3,3})
halves=[set(c) for c in nx.connected_components(G(0))]
cross=lambda g: all((a in halves[0])!=(b in halves[0]) for a,b in g.edges())
print("C5 = 2K9:", nx.is_isomorphic(G(0,1), nx.disjoint_union(nx.complete_graph(9),nx.complete_graph(9))))
print("orbits 2,3,4 cross the halves:", cross(G(2)), cross(G(3)), cross(G(4)))
print("C14 = 3K6:", nx.is_isomorphic(G(1,2,4), nx.disjoint_union_all([nx.complete_graph(6)]*3)))
pm=lambda g: len(nx.max_weight_matching(g,maxcardinality=True))==9
print("perfect matchings in C10 (1,4), C14 (1,2,4):", pm(G(1,4)), pm(G(1,2,4)))
print("orbit 2 is a perfect matching:", pm(G(2)) and G(2).number_of_edges()==9)
print("C13 = K_{9,9} minus a perfect matching:", cross(G(3,4)) and G(3,4).number_of_edges()==72)
for name,ids in [("C11",(2,3)),("C12",(2,4))]:
    g=G(*ids); comp=nx.Graph(); comp.add_edges_from((a,b) for a in halves[0] for b in halves[1] if not g.has_edge(a,b))
    print(name, "cross, and its K_{9,9}-complement has a perfect matching:", cross(g), len(nx.max_weight_matching(comp,maxcardinality=True))==9)
print("C0, C1 inside 2K9 literally:", set(G(0).edges())<=set(G(0,1).edges()), set(G(1).edges())<=set(G(0,1).edges()))
# 1728 and 108 and 288 orbit identifications
for k in (108,1728,288,10368):
    print(k, [len(o) for o in rows[k]])
print("1728 orbit1 iso C10:", nx.is_isomorphic(G(1,src=rows[1728]), G(1,4)), " 288 orbit2 iso C13:", nx.is_isomorphic(G(2,src=rows[288]),G(3,4)))
print("108 orbits 1,2,3 iso C1,C2,C4:", [nx.is_isomorphic(G(i,src=rows[108]),G(j)) for i,j in [(1,1),(2,2),(3,4)]])
print("108 unions (1,2),(1,3),(2,3),(1,2,3) iso C8,C10,C12,C14:", [nx.is_isomorphic(G(*a,src=rows[108]),G(*b)) for a,b in [((1,2),(1,2)),((1,3),(1,4)),((2,3),(2,4)),((1,2,3),(1,2,4))]])
print("1728 union (1,2) iso C14:", nx.is_isomorphic(G(1,2,src=rows[1728]), G(1,2,4)))
