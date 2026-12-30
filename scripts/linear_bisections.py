#!/usr/bin/env python3
"""linear_bisections.py -- the 35 lines of PG(3,2) versus the 35 bisections of 8 points.

Builds the skew-lines graph on the lines of PG(3,2) and the "odd intersection" graph on
bisections {A, B} of {0..7} (|A| = |B| = 4; adjacent when |A ∩ C| is odd). Checks that
they are isomorphic and computes both automorphism groups with nauty. If both have
order 40320 = |S8|, the GL(4,2) ≅ A8 action on lines is the restriction of S8 acting
on bisections, so S8-invariant bisection families are GL(4,2)-invariant line families.
"""
import itertools, pynauty, networkx as nx
vec=[v for v in range(1,16)]
lines=set()
for a,b in itertools.combinations(vec,2): lines.add(frozenset({a,b,a^b}))
lines=sorted(lines,key=sorted)
def graph(V,adj):
    G=nx.Graph(); G.add_nodes_from(range(len(V)))
    for i,j in itertools.combinations(range(len(V)),2):
        if adj(V[i],V[j]): G.add_edge(i,j)
    return G
L=graph(lines,lambda x,y: not (x&y))
bis=[]
for A in itertools.combinations(range(8),4):
    if 0 in A: bis.append(frozenset(A))
B=graph(bis,lambda x,y: len(x&y)%2==1)
def aut(G):
    g=pynauty.Graph(G.number_of_nodes(),adjacency_dict={v:list(G[v]) for v in G})
    gen,o1,o2,orb,no=pynauty.autgrp(g); return round(o1*10**o2)
for name,G in (("skew lines",L),("odd bisections",B)):
    d=sorted(set(dict(G.degree()).values()))
    print(f"{name}: {G.number_of_nodes()} vertices, degrees {d}, |Aut| = {aut(G)}")
print("isomorphic:", nx.is_isomorphic(L,B))
