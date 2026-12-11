# Long runs that did not finish in the cloud sessions

The session container stops processes after ten minutes in the foreground or thirty in the background. Each run below needs a few GB of RAM and an unknown number of hours. Run from `scripts/`. Prerequisites: python3 with numpy and ortools; pynauty for the forcing scripts; GAP only for writing group element files (step 0).

**0. Group element files.** The ones needed below are committed in `outputs/groups/grp_N_I.txt` (every element of TransitiveGroup(N, I), 0-based, one per line). For any other group, run `gap -q -c 'NN:=15;; II:=26;;' group_elements.g`, which writes `../outputs/groups/grp_15_26.txt`. The searches build their orbit labels on first use and cache them in /tmp, about 115 MB at 15 coordinates and not committed. `nonevasive_buildlab.py` does the same step on its own.

## Monitoring, stopping, resuming

There are two kinds of search, and they behave differently.

**`nonevasive_search.py` (CP-SAT).**
- **Progress.** Timestamped lines go to stderr: setup phases, CP-SAT's own search log, and a heartbeat every 60 s. Results go to stdout. `QUIET=1` drops the solver log.
- **Cores.** `WORKERS=k` sets the worker count; the default is all cores.
- **Stopping.** Ctrl-C, or `touch nonevasive_search.stop` (`STOPFILE` overrides the name), stops it cleanly with status UNKNOWN. During presolve the stop can take a minute.
- **Not resumable.** CP-SAT has no saved search state, so a rerun starts the search over. Setup takes seconds, since the orbit labels are cached in /tmp.

**`nonevasive_dfs.c` (exhaustive depth-first).**
- **Resumable.** `--ckpt CK` saves the current branch path every 60 s, and on Ctrl-C or kill. Rerunning the same command resumes there: the search order is fixed, so the subtree in progress is redone and nothing is missed.
- **Progress.** A heartbeat every 30 s gives nodes, rate, depth, and an "explored" fraction. That fraction is the branch path read as binary digits; it ignores pruning, so it only shows monotone progress, not a time estimate.
- **Found solutions** are printed to stdout and flushed at once. One found just before an interrupt may be printed again after resuming.

## Rivest–Vuillemin (mismatched endpoints, any transitive group)

OPTIMAL or FOUND means a counterexample, written to OUT or printed; INFEASIBLE or "0 found" means none under that group. Check a counterexample with `python3 depth_verify.py OUT N points GROUPFILE`.

**Splitter options for fresh runs.** Add `--ends`. It fixes f = 1 on singletons and 0 on co-singletons, which the sensitivity bound forces (see `notes/rv-mismatched-endpoints.md` §3). Without it, three quarters of the cubes are trivially infeasible. Keep the default `--order extreme`: in a 4.5-minute test on 2⁶:7 with K = 6, extreme order settled 8 cubes and middle order (classes of half size) none. Existing ledgers were made without `--ends`, so resume them without it.

**Degree 15, recommended: split into cubes** (`nonevasive_split.py`). Each cube fixes f on the 10 most extreme complete-set classes and runs as its own single-worker CP-SAT job, in parallel. Settled cubes go to a ledger in outputs/, which is the resume point, so commit it.
- To finish 3⁴:5, where 1,020 of 1,024 cubes are INFEASIBLE and only cubes 707, 711, 739 and 743 remain (each over 250 s):
  `python3 nonevasive_split.py 15 --group ../outputs/groups/grp_15_26.txt --k 10 --parity --jobs 4 --cube-seconds 14400 2>> ../outputs/split15_26.log`
  Keep `--k 10` so the cube list matches. Only the four open cubes run. A FOUND there is a counterexample; four INFEASIBLEs settle 3⁴:5.
  **Update:** the 4-hour run ended with all four still UNKNOWN (14,413 s each). They are being **sub-split**: `--extra-fix` takes a cube's FIX string from the ledger, and classes fixed there are never split on again.

  **Pass A, the quick half.** Split each hard cube on 6 more classes with a short limit. The sub-cubes with the size-12 class 265720 = 1 die in about 25 s; the others come back UNKNOWN, and Pass B covers them. Done: 127 of the 128 quick sub-cubes are INFEASIBLE. The exception, cube 707's #43, was cut short by an abort; rerunning cube 707 retries it.
  ```
  for c in 707 711 739 743; do
    F=$(awk -v c=$c '$1==c{print $2; exit}' ../outputs/split_grp_15_26.txt_k10.ledger)
    python3 nonevasive_split.py 15 --group ../outputs/groups/grp_15_26.txt --k 6 --parity --cube-seconds 120 \
      --extra-fix "$F" --ledger ../outputs/split_grp_15_26.txt_k10_cube${c}_k6.ledger 2>> ../outputs/split15_sub.log
  done
  ```

  **Pass B, the hard branch.** Fix 265720 = 0 and split on 8 more classes. So far, a sub-cube is quick (INFEASIBLE in about 25 s) exactly when the size-12 class 620014 is 1; with 620014 = 0 it outlasts 600 s. Cube 707's run at 15:12 on 2026-12-10 was spoiled by a stale STOP file (fixed in `nonevasive_split.py`), so rerun cube 707 first. It retries its UNKNOWNs.
  ```
  for c in 707 711 739 743; do
    F=$(awk -v c=$c '$1==c{print $2; exit}' ../outputs/split_grp_15_26.txt_k10.ledger)
    python3 nonevasive_split.py 15 --group ../outputs/groups/grp_15_26.txt --k 8 --parity --cube-seconds 600 \
      --extra-fix "$F,265720:0" --ledger ../outputs/split_grp_15_26.txt_k10_cube${c}_hard_k8.ledger 2>> ../outputs/split15_hard.log
  done
  ```
  **Cube c is settled** when its Pass A odd sub-cubes are all INFEASIBLE and its Pass B run reports "NO COUNTEREXAMPLE". The Pass B branch (265720 = 0) contains all of Pass A's even sub-cubes.
  Logs go to `../outputs/` directly, so they can be committed with the ledgers. To keep the laptop responsive, use `nice -n 19` and fewer `--jobs`, not `cpulimit`: the cube limits are wall-clock, so throttling the solver jobs would turn real results into UNKNOWN.

- **Anti-self-dual f under 3⁴:5:** 254 of 256 cubes are INFEASIBLE; finish cubes 199 and 227 by resuming their sub-splits:
  ```
  for c in 199 227; do
    F=$(awk -v c=$c '$1==c{print $2; exit}' ../outputs/split_grp_15_26.txt_k8_ends_selfdual.ledger)
    SELFDUAL=plain python3 nonevasive_split.py 15 --group ../outputs/groups/grp_15_26.txt --k 6 --ends --parity --cube-seconds 1800 \
      --extra-fix "$F" --ledger ../outputs/split_grp_15_26.txt_k8_ends_selfdual_cube${c}_k6.ledger 2>> ../outputs/split15_selfdual.log
  done
  ```
- For A₅: the same with `grp_15_5.txt`; consider `--k 12`.
- Verdict line on stdout: "NO COUNTEREXAMPLE under this group" (all cubes INFEASIBLE), "COUNTEREXAMPLE FOUND" (copied next to the ledger), or "UNDECIDED" (rerun, raising --cube-seconds).

**Degree 15, monolithic (not recommended).** A 2 h 22 min 8-worker run on 3⁴:5 stalled; see `outputs/ce15_26.log`. These two minimal survivors settle it.
- **CP-SAT:** `SOLVER_SECONDS=1e9 OUT=ce15_26.txt python3 nonevasive_search.py 15 --group ../outputs/groups/grp_15_26.txt --parity 2> ../outputs/ce15_26.log`
- **Depth-first, resumable.** It needs the cached labels, so run the CP-SAT command once first (Ctrl-C after "model built" is fine):
  - `gcc -O2 -o nonevasive_dfs nonevasive_dfs.c`
  - `python3 nonevasive_dfs_export.py 15 /tmp/nonevasive_lab_grp_15_26.txt.npy g15_26.bin --points`
  - `./nonevasive_dfs g15_26.bin --ckpt g15_26.ck > ../outputs/g15_26.out 2> ../outputs/g15_26.log`
- The same for `grp_15_5` (A₅, about 240,000 orbits; the harder one).
- On a multi-core machine, run CP-SAT and the depth-first search side by side.

**Degree 14.** First T(14,21) = 2⁶:7, the C₂-family candidate after A₄ at 6 and 2⁴:5 at 10. Cubes 0–135 of its K = 8 split are INFEASIBLE; 136–255 are the hard part. To continue:
`python3 nonevasive_split.py 14 --group ../outputs/groups/grp_14_21.txt --k 8 --parity --jobs 4 --cube-seconds 7200 2>> ../outputs/split14_21.log`
Then the minimal survivors T(14,6), T(14,10), T(14,30), the same way.

## Graph and chiral properties, mismatched endpoints

- **Graphs, n = 6:** `SOLVER_SECONDS=1e9 python3 nonevasive_search.py 6 --parity`. Optionally prefix SELFDUAL=plain (anti-self-dual only).
- **Chiral, n = 6:** the same with `--chiral`.
- **Digraphs and directed chiral, n = 4:** `python3 nonevasive_search.py 4 --arcs --parity`, and the same with `--chiral`.

Record the outcomes in `small-numbers.md` and the relevant note (`monotone-transitive-note.md` §5b for the degree runs, `orbital-evasiveness-notes.md` §7.14 for the graph runs).

## G\*(22) upper bound (`threshold-beyond-mu.md` §10)

Look for a χ = 1 property containing C₁₁(1,2) and C₁₁(1,3), plus a family D of graphs with at most 12 edges:

`CIRC="11:1,2:1;11:1,3:1" SOLVER_SECONDS=1e9 python3 global_chi_forced.py circ 22 12`

Enumerating the classes takes about 4 minutes. The solve was UNKNOWN at 420 s in the cloud; E ≤ 11 is infeasible. A FOUND line gives G\*(22) = 22; recheck it with `verify_global_chi.py`.
