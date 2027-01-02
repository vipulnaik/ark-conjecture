# Cloud runs: a draft plan

*Status: a draft, not yet tried. Written to decide whether a short-lived cloud machine is worth using, and to make the first attempt routine if it is. Nothing here has been run on a cloud instance.*

**Why a cloud machine at all.** Three things the laptop cannot give: more cores for embarrassingly parallel work, more RAM for models that swap (see `LONG_RUNS.md`, *Memory and swap*), and a run independent of the laptop. The machine exists only for the run and is terminated afterwards.

**Principles.**
- **No credentials on the instance.** It never holds Git credentials, API keys or anything that can write elsewhere. Code goes in by an anonymous HTTPS clone of the public repository, or by copying a tarball up if that is ever not possible. Results come out by `scp`/`rsync` **initiated from the laptop**, which pulls the files down. The instance only needs the SSH key it was launched with.
- **Everything is rehearsed small first.** Each job has a *rehearsal*: the same script, the same commands, on a small case and a small instance, run end to end, including retrieval of the outputs. Only then the real run.
- **Pin the commit.** Clone at the exact commit the laptop has, so the results are attributable to a known state of the code.
- **Checkpoints and logs live in one directory,** `~/run/`, so that retrieval is one command, and a resumed run finds its checkpoints.

---

## 1. The candidate jobs, in order of value

| job | why the cloud helps | decisive outcome | readiness |
|---|---|---|---|
| **n = 10 CSP on the full TOM battery** (`consume_gap.py`; `notes/small-degree-computation.md` §8.2a) | stage 3 is about 2.6 million independent VF2 tests: CPU-bound, parallel, with checkpoints. About 27 h on 8 cores, about 7.6 h on 32 (the note's cost model) | **UNSAT means ARK holds at n = 10.** SAT is more likely, given that every earlier solution died only to the global χ, but it is still a clean fact on the full battery | ready: the script exists, resumes from `ckpt_*.pkl`, and has `--estimate-only` |
| **Linear ARK at (4, 2, 2) with χ(P) = 1 imposed** (`notes/linear-ark.md`, option (a)) | all about 1.7 million GL(4,2)-classes in the model: memory-bound | INFEASIBLE proves (4, 2, 2) for the tested subgroups | needs code first (class enumeration over all configurations, plus the global-χ row) |
| **Sherali–Adams level 4 at n = 12, mixed** (`ocr_core12_cert.py --level=4 --cl-level=2`; `notes/burnside-ring-view.md` §7.1b) | roughly 20 million rows by a rough count: memory-bound | whether degree 4 reaches the closure value 36 | the generic builder already takes `--level=4`; untested at that level |

Not worth the cloud: the parked splits (their hard cubes look exponentially hard, so more cores help only linearly), exact collapsibility (the encoding is the limit), and G\*(22) (it fits on the laptop with `WORKERS=4`).

---

## 2. The instance

- **Type.** Compute-optimised, about 32 vCPUs and 64 GB RAM for the CSP; memory-optimised, 64–128 GB, for the two memory-bound jobs. Check current prices before launching; a day is typically tens of dollars. A **spot** instance is cheaper and suits the CSP, which resumes from its checkpoints. It does not suit a single long CP-SAT or HiGHS solve, which cannot resume.
- **Image.** A recent Ubuntu LTS. Python 3.11 or later.
- **Disk.** 50 GB is ample for these jobs.
- **Network.** Inbound SSH from your IP only. No other ports.
- **Rehearsal instance.** A small general-purpose instance (2–4 vCPU) is enough for every rehearsal below.

---

## 3. Bootstrap (run on the instance after the first SSH login)

```
# on the instance
sudo apt-get update -y && sudo apt-get install -y python3-pip python3-venv git tmux htop
python3 -m venv ~/venv && . ~/venv/bin/activate
pip install ortools highspy networkx numpy

COMMIT=<the commit hash from `git rev-parse HEAD` on the laptop>
git clone https://github.com/vipulnaik/ark-conjecture.git ~/ark && cd ~/ark && git checkout -q "$COMMIT"
cd scripts && python3 independent_checks.py | tail -1        # expect "68 checks passed."
mkdir -p ~/run
```
If the independent checks do not pass, stop: the environment differs from the laptop's in some way that matters.

---

## 4. Running a job

Always under `tmux`, so that the job survives a dropped SSH connection, and always writing into `~/run/`:
```
tmux new -s job          # detach with Ctrl-b d; reattach with: tmux attach -t job
. ~/venv/bin/activate && cd ~/run
<the job's command, with output to ~/run/...>
```

**Monitoring from the laptop.**
```
ssh INSTANCE 'tail -3 ~/run/*.log; free -g; uptime'
```
On Linux, thrashing shows in `vmstat 5` as sustained nonzero `si`/`so` columns (swap-in and swap-out per second). Sustained high values mean too little RAM, as described in `LONG_RUNS.md`, *Memory and swap*. If the machine has no swap configured, an oversized job is killed instead, and `dmesg` shows the OOM killer.

---

## 5. Retrieval, from the laptop

```
# on the laptop, from the repo root
rsync -av INSTANCE:~/run/ outputs/cloud/<job-name>/
```
Then review, and commit on the laptop as for any other run. Nothing is ever pushed from the instance.

**Teardown checklist.**
1. Retrieve `~/run/` and check the files opened on the laptop. The final log line should be there.
2. Terminate the instance, and delete any attached volume and snapshot.
3. Check the console shows nothing still running or billed.

---

## 6. Job details

### 6.1 The n = 10 CSP on the full TOM battery

*Inputs:* `outputs/n10/groups_out_10_tom.txt` (242 conditions, V = 3,782). The checkpoints `ckpt_groups.pkl`, `ckpt_catalog.pkl` and `ckpt_order.pkl` are written to the working directory, hence `cd ~/run`.

**Rehearsal** (small instance, about 10 minutes): stages 1–2 and the stage-3 inference only, then the projected time.
```
cd ~/run && python3 ~/ark/scripts/consume_gap.py --infile ~/ark/outputs/n10/groups_out_10_tom.txt --procs 2 --estimate-only 2>&1 | tee estimate.log
```
Then retrieve `~/run/` to the laptop (§5) and check the log. This rehearses every step except the long VF2 stage. For a rehearsal of stage 3 itself, run the same command without `--estimate-only` on a small battery, `--maxt 6` (far fewer conditions), and let it finish.

**Real run** (32 vCPU):
```
cd ~/run && python3 ~/ark/scripts/consume_gap.py --infile ~/ark/outputs/n10/groups_out_10_tom.txt --procs 32 --batch 8192 --verify 600 2>&1 | tee csp10.log
```
The batch of 8192 follows §8.2a's cost model, and `--verify 600` re-decides 600 random pairs by VF2 as a check on the inference layers. On a spot interruption, rerun the same command in the same directory: it resumes from the checkpoints. **Reading the verdict:**
- *UNSAT* on the full battery means ARK holds at n = 10. That would need the independent checks of `small-degree-computation.md` §4 before being called a theorem.
- *SAT* means a solution to test against the global χ, which the battery does not include.

### 6.2 Linear ARK with χ(P) = 1, and 6.3 SA level 4

Not ready. Each needs code, or a first test at small size, on the laptop before a cloud run makes sense. When they are ready, they follow §§3–5 unchanged, with a rehearsal at a small budget (for SA level 4, `--B=20` first).
