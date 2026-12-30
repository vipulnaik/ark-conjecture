# Long runs that did not finish in the cloud sessions

The session container stops processes after ten minutes in the foreground or thirty in the background. Each run below needs a few GB of RAM and an unknown number of hours. Run from `scripts/`. Prerequisites: python3 with numpy and ortools; pynauty for the forcing scripts; GAP only for writing group element files (step 0).

**Scope.** This file covers the mismatched-endpoints searches and the G\* upper bound. Other heavy runs are documented where their results are used; see *Other long runs* at the end.

**On a laptop.**
- **Keep it awake.** On macOS, prefix runs with `caffeinate -i` (e.g. `caffeinate -i python3 nonevasive_split.py …`). Otherwise sleep suspends the solver. The cube limits are wall-clock, so the time asleep is counted, and cubes come back UNKNOWN.
- **Scratch in /tmp/nonevasive_split.** Per-cube logs and OUT files go there; the ledger in `outputs/` is the record. INFEASIBLE cubes' files are deleted as they settle, and other logs are capped at about 1 MB. Older runs, before the scripts moved to OR-Tools' snake_case API (with `ortools_quiet.py` as a safety net), could leave gigabytes of deprecation warnings there. The directory is safe to delete whenever no split is running: `rm -rf /tmp/nonevasive_split`. A counterexample is always copied next to its ledger first.
- **The orbit-label caches live in /tmp.** They disappear on reboot, and macOS also clears /tmp periodically. Losing them costs a few minutes of setup, not results.
- **Throttling.** Use `nice -n 19` and fewer `--jobs`, as below. Don't use `cpulimit`.
- **Reading a ledger.** Ledgers are append-only, and a rerun adds new rows. A cube's status is its **last** row: an UNKNOWN followed later by INFEASIBLE is settled. The fourth column is seconds used. An UNKNOWN well below `--cube-seconds` means the run was cut short (stopped or killed), not that the cube is hard.
- **Calibration (M5 Air, 16 GB).** On the degree-15 sub-splits a quick cube took 10 s alone, 15 s at 4 jobs and 18–21 s at 6 jobs, against 12–16 s in the cloud. Each job uses about 0.4 GB. So `--jobs 6` gives the most throughput, but each job then runs at about half its solo speed: set `--cube-seconds` about twice what the solving needs, and check the quick-cube times an hour in. If they pass about 30 s, the machine is throttling; drop to `--jobs 4`.

## Remaining runs, in suggested order

All commands run from `scripts/`. The prefix `caffeinate -i nice -n 19` keeps a Mac awake and the desktop responsive; `--jobs 6` is the M5 Air setting (see Calibration). Every split run resumes from its ledger, so rerunning the same command after an interruption, or with a higher `--cube-seconds`, continues where it stopped. Commit the ledgers and logs in `../outputs/` as they grow. The detailed sections below give the background for each run.

**0. Verify Henriksson's Lean proof** (`notes/henriksson-counterexample.md`; not run in the cloud, where a safety check blocked the build). It is outside this repo; it needs elan and a Mathlib cache of a few GB:
```
git clone https://github.com/ad-he-nx/rivest-vuillemin-lean && cd rivest-vuillemin-lean
lake exe cache get && lake build Challenge Solution && python3 scripts/audit.py
```
Success means the build completes and `Solution.lean` prints only `propext`, `Classical.choice` and `Quot.sound` for the three theorems. Record the outcome in the note's status table.

**1. Degree 14 under 2⁶:7 = T(14,21)** (the smallest open degree). Resume the WLOG-fixed split, the smaller of the two existing searches. It has 136 of 256 cubes INFEASIBLE and 10 UNKNOWN at 60 s. A short pass first, to see which cubes are quick:
```
caffeinate -i nice -n 19 python3 nonevasive_split.py 14 --group ../outputs/groups/grp_14_21.txt --k 8 --parity \
  --extra-fix 1093:1 --jobs 6 --cube-seconds 600 2>> ../outputs/split14_21.log
```
This resumes `../outputs/split_grp_14_21.txt_k8_fix1093-1.ledger`; the ledger path printed on the first log line should say so. Do not add `--ends`, which would start a different split. Then rerun with `--cube-seconds 7200` for what is still UNKNOWN. If the hard cubes resist, sub-split them as degree 15 was: pass a hard cube's FIX string with `--extra-fix` and a new `--ledger` name. The 15 runs found, at each level, a class whose value 1 kills half the sub-cubes in seconds.

**1b. Degree 14, anti-self-dual only** (a fresh split, the shape that worked at 15). It is possible under T(14,21), T(14,6) and T(14,30), since no 7-set is complement-equivalent to its own complement there. It is impossible under T(14,10) = PSL(3,2), where 336 of the 3,432 7-sets are.
```
SELFDUAL=plain caffeinate -i nice -n 19 python3 nonevasive_split.py 14 --group ../outputs/groups/grp_14_21.txt --k 8 --ends --parity \
  --jobs 6 --cube-seconds 300 --ledger ../outputs/split_grp_14_21.txt_k8_ends_selfdual.ledger 2>> ../outputs/split14_21_selfdual.log
```
Run 1 and 1b one after the other, not side by side, unless `--jobs` is split between them (e.g. 3 + 3).

**1c. Exact collapsibility of the contractible chiral n = 6 complexes** (`notes/henriksson-counterexample.md` §3.2, `notes/orbital-evasiveness-notes.md` §7.9). In the cloud, CP-SAT returned UNKNOWN at 1,500 s on 2 cores. Start with the control, solution 395, which is certified non-collapsible and must come out INFEASIBLE; that tells you whether the encoding can finish at all. Then try solution 393, one of the 156 undecided:
```
for i in 395 393; do
  caffeinate -i nice -n 19 python3 collapse_exact.py ../outputs/ocr_chiral_pairs6.jsonl.gz A $i 14400 8 >> ../outputs/collapse_exact_chiral6.jsonl
done
```
FEASIBLE with `replay_ok: true` on any undecided pair would be a 15-vertex collapsible vertex-homogeneous non-simplex (report it at once). INFEASIBLE proves non-collapsibility. UNKNOWN on the control means the encoding needs strengthening before the other 155 are worth running. This is one job using 8 workers, so run it alone or lower the 8.

**2. Digraphs at n = 4** (S₄ on the 12 arcs): 134 of 140 cubes INFEASIBLE, cubes 134–139 UNKNOWN at 60 s.
```
caffeinate -i nice -n 19 python3 nonevasive_split.py 12 --group ../outputs/groups/grp_arcs4_S4.txt --k 8 --parity \
  --jobs 6 --cube-seconds 3600 2>> ../outputs/split_arcs4_S4.log
```
The command is reconstructed: its first log lines must report `split_grp_arcs4_S4.txt_k8.ledger` and "134 cubes already settled". If they report a different ledger, or 0 settled, stop it: the cube list does not match. For the directed chiral version, use `grp_arcs4_A4.txt` (no ledger yet).

**3. The other minimal survivors at degree 14:** T(14,6) = 2³:7, T(14,10) = PSL(3,2), T(14,30) = PSL(2,13). These are fresh runs, so use `--ends`. Take them one group at a time:
```
for g in 6 10 30; do
  caffeinate -i nice -n 19 python3 nonevasive_split.py 14 --group ../outputs/groups/grp_14_$g.txt --k 8 --ends --parity \
    --jobs 6 --cube-seconds 600 2>> ../outputs/split14_$g.log
done
```
In the committed files T(14,6) is literally a subgroup of T(14,21) (checked). So a counterexample under 2⁶:7 is also one under 2³:7. The converse fails: 2³:7 has the larger search space and can carry a counterexample that 2⁶:7 does not. So run 3 matters if 1 finds nothing.

**4. A₅ at degree 15 = T(15,5)** (optional: which groups carry counterexamples, not the status of 15). An anti-self-dual split first:
```
SELFDUAL=plain caffeinate -i nice -n 19 python3 nonevasive_split.py 15 --group ../outputs/groups/grp_15_5.txt --k 8 --ends --parity \
  --jobs 6 --cube-seconds 300 --ledger ../outputs/split_grp_15_5.txt_k8_ends_selfdual.ledger 2>> ../outputs/split15_5.log
```
About 240,000 orbits, so the first run builds a larger /tmp label cache (a few minutes).

**5. The other runs below,** each with its command in its section:
- graph and chiral properties at n = 6;
- the nm min–max rungs at n = 11, 13, 14;
- the G\*(22) upper bound;
- the OCR relaxation layers and the A₅ orbit complexes;
- linear ARK at (4, 2, 2);
- *Other long runs* at the end (the n = 10 forcing CSP, the 10⁶ tables, the GAP reruns).

**Reading the verdict line.** "COUNTEREXAMPLE FOUND" means the counterexample is copied next to the ledger. Check it with `python3 verify_points_depth.py OUT N GROUPFILE` (points) or `python3 depth_verify.py OUT n arcs S` (arcs; slow at 12 arcs), then report it. "NO COUNTEREXAMPLE under this group" means every cube is INFEASIBLE. "UNDECIDED" means rerun with a higher `--cube-seconds`.

## Setup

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

**Degree 15: settled.** The anti-self-dual sub-split of cube 227 found a counterexample under 3⁴:5 (`../outputs/split_grp_15_26.txt_k8_ends_selfdual_cube227_hard_k8_cube113.out`). Check it with `python3 verify_points_depth.py OUT 15 ../outputs/groups/grp_15_26.txt` (about 10 s; output in `../outputs/rv15_26_counterexample_verify.txt`). The remaining 3⁴:5 runs would only look for further examples, so they are optional. Their ledgers are the resume points if wanted:
- the general K = 10 split, `split_grp_15_26.txt_k10.ledger`: cubes 707, 711, 739 and 743, each with 120 open sub-cubes in its Pass B ledger (`…_cube<c>_hard_k8.ledger`), all in the branch 265720 = 620014 = 0;
- the anti-self-dual cube 199, `…_k8_ends_selfdual_cube199_hard_k8.ledger`: 30 of 256 open at 150 s.

Each split was made with `nonevasive_split.py` and `--extra-fix` carrying the parent cube's FIX string from its ledger; the session logs and git history of this file have the exact commands.
- **A₅ at degree 15** (`grp_15_5.txt`, about 240,000 orbits): not yet attempted. Its only use now is the question of which groups carry counterexamples (the minimal-survivor pattern predicts it does). Start with an anti-self-dual split, the shape that worked for 3⁴:5: `SELFDUAL=plain python3 nonevasive_split.py 15 --group ../outputs/groups/grp_15_5.txt --k 8 --ends --parity --jobs 6 --cube-seconds 300 2>> ../outputs/split15_5.log`.
- Verdict line on stdout: "NO COUNTEREXAMPLE under this group" (all cubes INFEASIBLE), "COUNTEREXAMPLE FOUND" (copied next to the ledger), or "UNDECIDED" (rerun, raising --cube-seconds).

**Degree 14.** First T(14,21) = 2⁶:7, the C₂-family candidate after A₄ at 6 and 2⁴:5 at 10. In its K = 8 split, cubes 0–135 are INFEASIBLE and 136–255 are the hard part. The ledger has reached cube 163: 28 of 136–163 are open, at short limits, and the rest have not been tried. To continue:
`python3 nonevasive_split.py 14 --group ../outputs/groups/grp_14_21.txt --k 8 --parity --jobs 4 --cube-seconds 7200 2>> ../outputs/split14_21.log`

*A second ledger, `split_grp_14_21.txt_k8_fix1093-1.ledger`,* is the same split with the WLOG transversal choice `--extra-fix 1093:1` (session log 19 §138). It has 136 INFEASIBLE, and cubes 136–145 timed out at 60 s, in the same hard region. The ledger name is generated from the flags, so adding `--extra-fix 1093:1` to the command above resumes it. Both ledgers predate `--ends`, so resume them without it. The fixed run is the smaller search and is the one to prefer if only one is continued. Whether the original used `--parity` is not recorded in the ledger name; the command assumes it did, as the unfixed run does.
Then the minimal survivors T(14,6), T(14,10), T(14,30), the same way.

## Graph and chiral properties, mismatched endpoints

- **Graphs, n = 6:** `SOLVER_SECONDS=1e9 python3 nonevasive_search.py 6 --parity`. Optionally prefix SELFDUAL=plain (anti-self-dual only).
- **Chiral, n = 6:** the same with `--chiral`.
- **Digraphs and directed chiral, n = 4:** `python3 nonevasive_search.py 4 --arcs --parity`, and the same with `--chiral`. The monolithic search was UNKNOWN at about 255 s for both S₄ and A₄.
  - **There is also a split run,** with S₄ as a group on the 12 arcs (`outputs/groups/grp_arcs4_S4.txt`; `grp_arcs4_A4.txt` for A₄). Ledger `split_grp_arcs4_S4.txt_k8.ledger`: 134 of 140 INFEASIBLE, with cubes 134–139 UNKNOWN at 60 s (session log 19 §138). Resume with `python3 nonevasive_split.py 12 --group ../outputs/groups/grp_arcs4_S4.txt --k 8 --parity --cube-seconds 3600`. This command is reconstructed from the ledger name and the session log, not copied from the original, so check that its first output line reports the same cube list.

- **The nm min–max rungs at n = 11, 13, 14:** `python3 nm_crbal.py 11 21 22`, `python3 nm_crbal.py 13 25 26`, `python3 nm_crbal.py 14 13 14`. The expected values are 22, 26 and 14, which equal μ\*_{nm,iso}. The cost is the class enumeration: hundreds of thousands of classes. (n = 10 is done: 10.)

Record the outcomes in `small-numbers.md` and the relevant note (`monotone-transitive-note.md` §5b for the degree runs, `orbital-evasiveness-notes.md` §7.14 for the graph runs).

## G\*(22) upper bound (`threshold-beyond-mu.md` §10)

Look for a χ = 1 property containing C₁₁(1,2) and C₁₁(1,3), plus a family D of graphs with at most 12 edges:

`CIRC="11:1,2:1;11:1,3:1" SOLVER_SECONDS=1e9 python3 global_chi_forced.py circ 22 12`

Enumerating the classes takes about 4 minutes. The solve was UNKNOWN at 420 s in the cloud; E ≤ 11 is infeasible. A FOUND line gives G\*(22) = 22; recheck it with `verify_global_chi.py`.

## OCR relaxation layers and the bisection family (`burnside-ring-view.md` §§7.1b, 7.9)

Added 2026-12-23, after exploratory runs in the cloud.
1. **Sherali–Adams level 3 on the n = 12 core.** Level 2 reaches 30 (`ocr_core12_cert.py --sa`); the question is whether level 3 reaches 36, the closure-layer value. Extend `solve()` with triple products y_{cde}, multiplying each equation and containment by x_d x_e and its three complements. Expect about 55,000 extra variables and a few million rows, so several GB and hours in HiGHS. Infeasible at 35 means degree 3 captures all of the closure gain on this core. If so, extract the Farkas ray as `--ray` does.
2. **The lower layers on the full S₁₂ list.** `ocr_core12_layers.py` runs on the 9-group core only, so its rational, integer and 0/1 thresholds (12, 18, 18) are lower bounds. Rerun `layers()` with every exact-reading line of `outputs/n12/groups_out_12_tom.txt`, plus the mod-q lines as integer slack rows. The cost is the orbital-union enumeration up to 35 edges for 6,211 groups, and the class count, which may reach the tens of thousands. Run 18–35 in descending order, and stop at the first infeasible B for each layer.
3. **B′(10): does forcing reach 100 at n = 20?** This needs GAP. Build a list with soluble transitive groups, `RunPairs(20)` (unfinished in the cloud, past 18,000 groups), Sylow p-subgroups of S₂₀ and their Oliver subgroups up to conjugacy, and three-part products. Then run `forcing10.py` at 99 and descending. The n = 12 core contains 3-groups and two table-of-marks-only groups, so a list without p-subgroups will undershoot, as the calibration in §6 shows (30 against 36 at n = 12).
4. **The A₅ orbit complexes beyond four types** (`monotone-transitive-note.md` §6 item 3a). The 15-point set is exhausted: all 8,191 unions in 18 s, with none passing the link test. Two runs did not finish in the cloud:
   - **20 points (A₅/C₃), all 2¹⁹ − 1 ≈ 524,000 unions:** `python3 orbitsearch.py 3 19 1e9`. Stopped unfinished after 43 min.
   - **30 points (A₅/C₂), k ≤ 6, about 475,000 unions:** `python3 orbitsearch.py 2 6 1e9`. Stopped unfinished after 26 min. k ≤ 10, about 30 million unions, would take days.
   The script prints only at the end, plus one line per complex that is acyclic mod 2, 3 and 5. So run it under `caffeinate -i` and do not read its silence as a hang.

## Linear ARK at (n, q, k) = (4, 2, 2) (`notes/linear-ark.md`)

A counterexample-guided loop. Run from `scripts/`; the canonical-form cache in /tmp makes later rounds cheaper.
1. `SOLVER_SECONDS=1e9 WORKERS=8 python3 linear_ark_42.py 13`. It reads `outputs/linear_ark_42_extra.txt` and adds those conditions. **Status:** round 2 was rerun in the cloud (FEASIBLE in under 40 min at 2,400 s and 4 workers, then refuted by the verifier at 21, 23 and 35 orbits). Round 3, with 51 conditions including 21- and 23-orbit ones, is next; its class enumeration did not finish in about 20 cloud minutes, so expect it to be the slow step. History: In the cloud, round 2 (49 conditions, 15,563 classes) went through 7 exact-closure rounds, then the CP-SAT solve stopped UNKNOWN at its 300 s limit. Raise `max_time_in_seconds`. The closure-violation scan is O(|P| × classes) numpy calls, which is the other slow step.
2. If the solve is INFEASIBLE, stop: every tested condition together forces evasiveness. If it is FEASIBLE, the family is written to `outputs/linear_ark_42_P.txt`; then run `VERIFY_CUT=23 python3 linear_ark_42_verify.py` (about 3 min), which appends violators with at most VERIFY_CUT orbits to the extra file (default 17; round 2's violators needed 23). Go to 1.
3. If a family passes the verifier with no violations, it satisfies every tested χ-condition. Then extend `P_list` to all 2-subgroups up to conjugacy before reading anything into it.

## Other long runs

These are documented with their notes; listed here so a laptop session can find them.
- **The n = 10 forcing CSP** (`small-degree-computation.md`). About 5–30 h depending on cores and the condition set; that note's cost table is the reference.
- **`solvable_table.py` and `mu_exact.py` at 10⁶** (`pending-checks.md` R1 and the cost paragraph). About 3 h each. `solvable_table.py --chunks i/8` gives roughly 25 min pieces.
- **A51** (`pending-checks.md`): the reruns that need GAP. These are the n = 6 marks and generator files, the n = 12/14 Oliver group lists for `forcing10.py`, and `two_p_groups.g` / `three_p_groups.g`. Not long, but blocked in the cloud, which has no GAP, so a laptop with GAP is the natural place for them.
- **R1's routine run** after any new table (`pending-checks.md`), ending with `check_doc_figures.py` and `independent_checks.py`.
