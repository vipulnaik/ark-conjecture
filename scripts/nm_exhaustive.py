#!/usr/bin/env python3
"""Exhaustive single-group check of the nm ladder at the iso level, for graphs on n vertices.

Every p-subgroup of S_n is conjugate to a subgroup of a Sylow p-subgroup P, and conjugate
groups give the same verdict. So it suffices to run every subgroup of P. Iso fusion is the
coarsest single-group fusion (iso ⊇ N* ⊇ N), so if no subgroup forces matched endpoints at
the iso level, none forces at N or N* either. Subgroups with more than MAXT orbits on pairs
are skipped and counted. At n <= 6 the simultaneous (min-max) check is also rerun with every
subgroup in place of the candidate list.

Usage: nm_exhaustive.py n [MAXT]
"""
import sys
from nm_ladder import (primes_upto, young_sylow_candidates, analyse, group_elements,
                       edge_orbits, global_and_ocr)


def subgroups(n, gens):
    P = group_elements(n, gens)
    ident = tuple(range(n))
    seen = {frozenset([ident])}
    frontier = [frozenset([ident])]
    while frontier:
        new = []
        for H in frontier:
            for g in P:
                if g in H:
                    continue
                K = frozenset(group_elements(n, list(H) + [g]))
                if K not in seen:
                    seen.add(K)
                    new.append(K)
        frontier = new
    return seen


def main():
    n = int(sys.argv[1])
    maxt = int(sys.argv[2]) if len(sys.argv) > 2 else 18
    import nm_ladder
    nm_ladder.MAXT = maxt
    allsubs = []
    for p in primes_upto(n):
        syl = [c for c in young_sylow_candidates(n, p)]
        # the Sylow subgroup of S_n: largest Young block decomposition = base-p digits of n
        name, gens = max(syl, key=lambda c: len(group_elements(n, c[1])))
        subs = subgroups(n, gens)
        forcing, skipped, checked = [], 0, 0
        for H in subs:
            if len(H) == 1:
                continue
            Hg = list(H)
            r = analyse(n, "", p, Hg, do_N=False)
            if r.get("skipped"):
                skipped += 1
                continue
            checked += 1
            allsubs.append(("sub", p, Hg))
            if not r["iso"]:
                forcing.append((len(H), r["t"]))
        print(f"n={n} p={p}: Sylow {name} order {len(group_elements(n, gens))}, "
              f"{len(subs) - 1} nontrivial subgroups, {checked} checked, {skipped} skipped (t > {maxt}); "
              f"forcing at iso: {sorted(forcing) if forcing else 'none'}", flush=True)
    if n <= 6:
        g = global_and_ocr(n, allsubs)
        print(f"n={n} simultaneous over all checked subgroups: {g['ocr']}; with balance: {g['ocr+bal']}")


if __name__ == "__main__":
    main()
