# Long runs that did not finish in the cloud sessions

The session container stops processes after ten minutes in the foreground or thirty in the background. Each run below needs a few GB of RAM and an unknown number of hours. Run from `scripts/`. Prerequisites: python3 with numpy and ortools; pynauty for the forcing scripts; GAP only for writing group element files (step 0).

**0. Group element files** (any transitive group): `gap -q -c 'NN:=15;; II:=26;; FILE:="grp_15_26.txt";;' group_elements.g`. Then build the labels once: `python3 nonevasive_buildlab.py grp_15_26.txt /tmp/nonevasive_lab_grp_15_26.txt.npy`.

## Rivest–Vuillemin (mismatched endpoints, any transitive group)

Each run reports OPTIMAL (found: a counterexample, written to OUT) or INFEASIBLE (none under that group). Check a found example with `python3 depth_verify.py OUT N points GROUPFILE`.

- **Degree 15**, the two minimal survivors; these two settle degree 15:
  - `SOLVER_SECONDS=1e9 OUT=ce15_26.txt python3 nonevasive_search.py 15 --group grp_15_26.txt --parity`
  - The same for `grp_15_5.txt` (A₅, about 240,000 orbits; the harder of the two).
  - Alternative: `nonevasive_dfs_export.py 15 /tmp/nonevasive_lab_grp_15_26.txt.npy g.bin --points`, then `./nonevasive_dfs g.bin` (compile `nonevasive_dfs.c` with -O2).
- **Degree 14**: T(14,21) = 2⁶:7 (the C₂-family candidate, after A₄ at 6 and 2⁴:5 at 10), then the minimal survivors T(14,6), T(14,10), T(14,30).

## Graph and chiral properties, mismatched endpoints

- **Graphs, n = 6:** `SOLVER_SECONDS=1e9 python3 nonevasive_search.py 6 --parity`. Optionally prefix SELFDUAL=plain (anti-self-dual only).
- **Chiral, n = 6:** the same with `--chiral`.
- **Digraphs and directed chiral, n = 4:** `python3 nonevasive_search.py 4 --arcs --parity`, and the same with `--chiral`.

Record the outcomes in `small-numbers.md` and the relevant note (`monotone-transitive-note.md` §5b for the degree runs, `orbital-evasiveness-notes.md` §7.14 for the graph runs).
