# Long runs that did not finish in the cloud sessions

The session container stops processes after ten minutes in the foreground or thirty in the background. Each run below needs a few GB of RAM and an unknown number of hours. Run from `scripts/`. Prerequisites: python3 with numpy and ortools; pynauty for the forcing scripts; GAP only for writing group element files (step 0).

**Scope.** This file covers the mismatched-endpoints searches, the G\* upper bound, the OCR relaxation layers and linear ARK. Other heavy runs are documented where their results are used; see *Other long runs* at the end. Runs that would need a cloud machine (more cores or RAM than the laptop) are drafted in `CLOUD_RUNS.md`.

**On a laptop.**
- **Keep it awake.** On macOS, prefix runs with `caffeinate -i` (e.g. `caffeinate -i python3 nonevasive_split.py …`). Otherwise sleep suspends the solver. The cube limits are wall-clock, so the time asleep is counted, and cubes come back UNKNOWN.
- **Scratch in /tmp/nonevasive_split.** Per-cube logs and OUT files go there; the ledger in `outputs/` is the record. INFEASIBLE cubes' files are deleted as they settle, and other logs are capped at about 1 MB. Older runs, before the scripts moved to OR-Tools' snake_case API (with `ortools_quiet.py` as a safety net), could leave gigabytes of deprecation warnings there. The directory is safe to delete whenever no split is running: `rm -rf /tmp/nonevasive_split`. A counterexample is always copied next to its ledger first.
- **The orbit-label caches live in /tmp.** They disappear on reboot, and macOS also clears /tmp periodically. Losing them costs a few minutes of setup, not results.
- **Throttling.** Use `nice -n 19` and fewer `--jobs`, as below. Don't use `cpulimit`.
- **Reading a ledger.** Ledgers are append-only, and a rerun adds new rows. A cube's status is its **last** row: an UNKNOWN followed later by INFEASIBLE is settled. The fourth column is seconds used. An UNKNOWN well below `--cube-seconds` means the run was cut short (stopped or killed), not that the cube is hard.
- **Calibration (M5 Air, 16 GB).** On the degree-15 sub-splits a quick cube took 10 s alone, 15 s at 4 jobs and 18–21 s at 6 jobs, against 12–16 s in the cloud. Each job uses about 0.4 GB. So `--jobs 6` gives the most throughput, but each job then runs at about half its solo speed: set `--cube-seconds` about twice what the solving needs, and check the quick-cube times an hour in. If they pass about 30 s, the machine is throttling; drop to `--jobs 4`.

## Remaining runs, in suggested order

All commands run from `scripts/`. The prefix `caffeinate -i nice -n 19` keeps a Mac awake and the desktop responsive; `--jobs 6` is the M5 Air setting (see Calibration). Every split run resumes from its ledger, so rerunning the same command after an interruption, or with a higher `--cube-seconds`, continues where it stopped. Commit the ledgers and logs in `../outputs/` as they grow. The detailed sections below give the background for each run.

**1. G\*(22) upper bound** (`threshold-beyond-mu.md` §10; details under *G\*(22) upper bound* below). The base form is **infeasible at E = 12** (`../outputs/global_chi_circ_22_E12.txt`, about 2 minutes on the laptop), as at 9–11, and so are (a) and (b), the base form plus either optional graph (`../outputs/global_chi_circ_22_E12_a.txt`, `_b.txt`). One next try, now running; each either prints FOUND (G\*(22) = 22; recheck with `verify_global_chi.py`) or "infeasible" for that form:
```
# (c) the base form at E = 13 (about 3.5 times the classes of E = 12); with 8 workers it thrashed, so use 4
CIRC="11:1,2:1;11:1,3:1" WORKERS=4 SOLVER_SECONDS=1e9 caffeinate -i nice -n 19 python3 global_chi_forced.py circ 22 13
```
Save each run's output next to the E = 12 file (for example `> ../outputs/global_chi_circ_22_E12_a.txt`). At E = 13 there are 240,059 free classes, and the divisibility test (`GCDCHECK=1`, seconds) is inconclusive, so only the solve decides. It was still running after an hour on the laptop; give it about 12 hours, then stop.

**2. Graphs at n = 6, mismatched endpoints** (optional; an open cell of `small-numbers.md`). A monolithic search, so no ledger. Give it a bounded first try:
```
SOLVER_SECONDS=3600 caffeinate -i nice -n 19 python3 nonevasive_search.py 6 --parity
```
Expect UNKNOWN: it is the same kind of search that parked PSL(3,2) and the digraphs. The chiral variant adds `--chiral`.

**3. The nm min–max rungs at n = 11, 13, 14** (optional; confirmation only, with expected values 22, 26 and 14):
```
caffeinate -i nice -n 19 python3 nm_crbal.py 11 21 22
caffeinate -i nice -n 19 python3 nm_crbal.py 13 25 26
caffeinate -i nice -n 19 python3 nm_crbal.py 14 13 14
```

**Done: Sherali–Adams on the n = 12 core.** Level 2 gives 30, level 3 (full and mixed) 33, and closure 36 (`burnside-ring-view.md` §7.1b). Level 4 would be the next question, but at B = 36 it is far beyond laptop memory at this encoding (degree-4 monomials on 75 classes, times every row).

The rest (the lower OCR layers on the full S₁₂ list, B′(10) with GAP, the A₅ orbit complexes, and *Other long runs* at the end) are documented options, not needed for the write-up.

**Reading the verdict line.** "COUNTEREXAMPLE FOUND" means the counterexample is copied next to the ledger. Check it with `python3 verify_points_depth.py OUT N GROUPFILE` (points) or `python3 depth_verify.py OUT n arcs S` (arcs; slow at 12 arcs), then report it. "NO COUNTEREXAMPLE under this group" means every cube is INFEASIBLE. "UNDECIDED" means rerun with a higher `--cube-seconds`.

## Parked and on hold

Each entry says why it stopped and what would be needed to resume.

**Linear ARK at (4, 2, 2): on hold.** Round 3's near-full family passed every tested H ≠ 1 but failed H = 1: χ(P) = −20,159, exactly one regular GL-orbit off (`notes/linear-ark.md`). The solver cannot impose χ(P) = 1 yet; the note lists three ways to add it. Do not rerun `linear_ark_42.py` until one is chosen: it now skips the appended H = 1 condition and would likely return another family of the same kind.

**Exact collapsibility of the contractible chiral n = 6 complexes: parked.** The control, solution 395 (certified non-collapsible, so it must come out INFEASIBLE), returned **UNKNOWN at 14,400 s on 8 workers** on the laptop (13,023 faces, 74,505 candidate pairs; `../outputs/collapse_exact_chiral6.jsonl`), as it had at 1,500 s in the cloud. The encoding cannot finish even where the answer is known, so 393 and the other 155 undecided pairs are not worth running with it. Revisit only with a stronger encoding, for example symmetry-breaking under the complex's automorphisms, or a certificate-based (discrete Morse) formulation instead of the plain acyclic-matching one.

**Digraphs at n = 4: parked** (`notes/rv-mismatched-endpoints.md`). The K = 8 split finished at 204 INFEASIBLE and 52 UNKNOWN of 256. Only 64 cubes are live, and 52 of those stay open: cube times are bimodal (about 2 s, or beyond 3,600 s), and no small conjunction isolates the hard ones. Do not sub-split; revisit only with a different method. The directed chiral version (`grp_arcs4_A4.txt`, no ledger yet) is untried. It is likely harder: A₄ has half as many elements as S₄ on the same 12 arcs, so there are more classes. A short run at `--cube-seconds 60` would show whether it has the same shape.

**A₅ at degree 15 = T(15,5): parked** (`notes/rv-mismatched-endpoints.md` §4). In the anti-self-dual split, 242 of 256 cubes are INFEASIBLE (each in 28–40 s), and the 14 others stayed UNKNOWN at 60 s and again at 600 s. The timing is bimodal with a high threshold. Do not raise the limit again; revisit only with a different method. A first step would be to check whether the 12 paired cubes (indices summing to 255) are equivalent under anti-self-duality, which would halve the hard set.

**Degree 14 under PSL(3,2): parked.** Splitting did not converge (`notes/rv-mismatched-endpoints.md` §4): 12 of 256 cubes open at 1,800 s, then 48 of 256 sub-cubes in region B at 30 s, then 60 of 76 in its piece C1 at 600 s, with INFEASIBLE sub-cubes settling in about 5 s and the rest timing out. Degree 14 is settled, so this matters only for which groups carry counterexamples. Do not resume the sub-splits. Revisit only with a different method, such as the complete χ conditions for PSL(3,2)'s subgroups or a search organised around its 7:3 subgroup.

## Setup

**0. Group element files.** The ones needed below are committed in `outputs/groups/grp_N_I.txt` (every element of TransitiveGroup(N, I), 0-based, one per line). For any other group, run `gap -q -c 'NN:=15;; II:=26;;' group_elements.g`, which writes `../outputs/groups/grp_15_26.txt`. The searches build their orbit labels on first use and cache them in /tmp, about 115 MB at 15 coordinates and not committed. `nonevasive_buildlab.py` does the same step on its own.

## Monitoring, stopping, resuming

**Memory and swap.** Memory can bind before time does. Check it early in any long run, especially the CP-SAT ones, whose memory grows roughly linearly with the number of workers: each worker copies the model and keeps its own learned clauses and LP state.
- *Reading `vm_stat 5` on a Mac.* The first row is cumulative since boot; read the 5-second rows after it. **Swap traffic is the `swapins` and `swapouts` columns**, not `pageout`, which counts file-backed pages only. Pages are 16 KB.
  - Tens of thousands of swapins and swapouts per interval means thrashing: the working set does not fit in RAM, and the run is spending most of its time waiting for pages.
  - A few hundred or fewer is fine, even if a lot of swap is *in use*. Idle pages parked in swap (often left over from an earlier run) cost nothing until touched.
  - Heavy `comprs`/`dcomprs` traffic, the compressor, is the early stage of the same pressure.
- *What to do.* Stop and restart with fewer workers (`WORKERS=4`, then `2`). A CP-SAT run cannot be resumed, so the restart loses the time spent, but a thrashing run can easily take many times longer than one that fits.
- *Observed.* The G\*(22) solve at E = 13 with 8 workers held about 14 GB of RAM and 34 GB of swap, swapping at about 200–280 MB/s each way. Restarted with `WORKERS=4`, swap traffic fell to under 100 pages per interval. Other memory limits met so far: full Sherali–Adams level 3 at n = 12 (11.6M rows) does not fit in 7 GB; each `--probe` process at A₅ on 15 points holds the whole model, so two at once ran out in 7 GB.

**Plan a split with a short pilot pass.** Cube times have come in two shapes. *Bimodal*: easy cubes in seconds, the rest beyond any limit (PSL(3,2) at degree 14, digraphs at n = 4). *Unimodal*: every settled cube takes about the same time (A₅ at degree 15 under anti-self-duality: 28–40 s). A first pass at `--cube-seconds 30`–`60` shows which, and how large the hard set is, before committing long limits. `--probe` (root refutation: presolve, propagation and the root LP) predicted the split exactly where tested: 44 of 44 live digraph cubes, and 5 of 5 A₅ cubes that did not run out of memory. So the easy cubes are those refuted at the root, a Sherali–Adams-level-1 phenomenon. But the probe costs as much as a pilot pass, or more, so it is a diagnostic, not a shortcut.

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
  - **The split run under S₄ is parked;** see *Parked and on hold* above. The A₄ version (`grp_arcs4_A4.txt`) is untried.

- **The nm min–max rungs at n = 11, 13, 14:** `python3 nm_crbal.py 11 21 22`, `python3 nm_crbal.py 13 25 26`, `python3 nm_crbal.py 14 13 14`. The expected values are 22, 26 and 14, which equal μ\*_{nm,iso}. The cost is the class enumeration: hundreds of thousands of classes. (n = 10 is done: 10.)

Record the outcomes in `small-numbers.md` and the relevant note (`monotone-transitive-note.md` §5b for the degree runs, `orbital-evasiveness-notes.md` §7.14 for the graph runs).

## G\*(22) upper bound (`threshold-beyond-mu.md` §10)

Look for a χ = 1 property containing C₁₁(1,2) and C₁₁(1,3), plus a family D of graphs with at most 12 edges:

`CIRC="11:1,2:1;11:1,3:1" SOLVER_SECONDS=1e9 python3 global_chi_forced.py circ 22 12`

Enumerating the classes takes about 4 minutes. The solve was UNKNOWN at 420 s in the cloud; E ≤ 11 is infeasible. A FOUND line gives G\*(22) = 22; recheck it with `verify_global_chi.py`.

## OCR relaxation layers and the bisection family (`burnside-ring-view.md` §§7.1b, 7.9)

Added 2026-12-23, after exploratory runs in the cloud.
1. **Sherali–Adams level 3 on the n = 12 core** (`burnside-ring-view.md` §7.1b). Level 2 reaches 30. `ocr_core12_cert.py --level=L` is now a generic builder, checked against SA2. The question is whether level 3 reaches 36, the closure-layer value: INFEASIBLE at B = 35 means it does. Two runs, cheaper first:
   ```
   caffeinate -i nice -n 19 python3 ocr_core12_cert.py --level=3 --cl-level=2 --B=35 --B=34 --B=33 --B=32 --B=31 > ../outputs/ocr_core12_sa3_mixed.txt 2>&1
   caffeinate -i nice -n 19 python3 ocr_core12_cert.py --level=3 --B=35 > ../outputs/ocr_core12_sa3.txt 2>&1
   ```
   - *The mixed one* (level 2 on containments) is about 800,000 rows. It is infeasible at 30, so it is at least 31; the listed budgets find its exact value, stopping at the first feasible one. In the cloud, B = 30 took about 4 minutes and B = 35 ran past 30.
   - *The full one* is 11.6 million rows at B = 35 and needs well over 7 GB. Watch memory, and stop it if the machine starts swapping hard.
   - Either prints one line per budget. If full SA3 is infeasible at 35, extract the certificate as `--ray` does for SA2 (that needs extending to level 3).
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
