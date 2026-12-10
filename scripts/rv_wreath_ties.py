#!/usr/bin/env python3
"""rv_wreath_ties.py -- TIE files (for nonevasive_search.py TIE=FILE) that test structured ansatzes for a counterexample
under 2^{q-1}:q, the even-weight part of C2 wr C_q, acting on 2q points with blocks {i, i+q} (the labelling of
outputs/groups/grp_6_4.txt and grp_10_8.txt).  A subset is described by its block pattern in {0,1,2}^q (how many
points of each block it contains); the group's orbits are the rotation classes of patterns, with the all-1 pattern
(a transversal) split in two by side parity.
  mode counts:  f depends only on (#0, #1, #2) of the pattern (all-1 pattern left free)
  mode reflect: f is invariant under reversing the cyclic order of the blocks (all-1 pattern left free)
usage: python3 rv_wreath_ties.py q counts|reflect > TIEFILE"""
import sys, json, collections
q, mode = int(sys.argv[1]), sys.argv[2]; n = 2 * q; groups = collections.defaultdict(list)
for bits in range(1 << n):
    st = tuple((bits >> i & 1) + (bits >> (i + q) & 1) for i in range(q))
    if all(x == 1 for x in st): continue
    if mode == 'counts': key = (st.count(0), st.count(1), st.count(2))
    else:
        rots = [st[k:] + st[:k] for k in range(q)]; key = min(rots + [tuple(reversed(r)) for r in rots])
    groups[key].append(sum(3 ** i for i in range(n) if bits >> i & 1))
for g in groups.values():
    if len(g) > 1: print(json.dumps(g))
