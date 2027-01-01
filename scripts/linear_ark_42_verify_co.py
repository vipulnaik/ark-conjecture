#!/usr/bin/env python3
"""linear_ark_42_verify_co.py -- the verifier of linear_ark_42_verify.py, computed from the complement.

For a near-full surviving family P (almost every configuration of lines is in P), enumerating P is hopeless:
it holds most of the 2^35 configurations. But for any H with r orbits, the sum over all nonempty H-invariant X
of (-1)^(#orbits(X) - 1) is 1. So
    chi(P^H) = 1 - sum over nonempty H-invariant X NOT in P of (-1)^(#orbits(X) - 1),
and the non-members are few: they form an up-set, so they are enumerated top-down from the full set, removing
one orbit at a time and stopping at members. X is in P iff X lies inside some GL-image of a maximal class
listed in outputs/linear_ark_42_P.txt (exact test against all those images).

Same tested H as linear_ark_42_verify.py (no orbit limit, H = 1 included); the same output conventions:
violating partitions with <= VERIFY_CUT orbits (default 17) are appended to outputs/linear_ark_42_extra.txt.
Env JOBS (default 1) spreads partitions over processes; each violation is printed as soon as it is found. Env MAX_ORBITS (default 35) checks only partitions with at most that many orbits. Env MAX_NONMEMBERS (default 3e6) skips a partition whose non-member count passes that, reporting it as SKIPPED
rather than guessing. Env PARTITIONS=FILE checks the partitions listed there instead (nothing is appended then).
usage: VERIFY_CUT=35 python3 linear_ark_42_verify_co.py [P_FILE]"""
import sys, os, time, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__))
src = open(os.path.join(HERE, 'linear_ark_42.py')).read()
PF = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '..', 'outputs', 'linear_ark_42_P.txt')
sys.argv = ['linear_ark_42.py', '35']
exec(src[:src.index('parts = set()')])
exec(src[src.index('# --- canonical class'):src.index('cls = {}; conds')])
def imgs(mm):
    img = np.zeros(20160, dtype=np.int64)
    for c in range(5): img |= T[:, c, (mm >> 7 * c) & 127]
    return img
maxl = [int(l) for l in open(PF) if l.strip() and not l.startswith('#')]
print(f"# family: {len(maxl)} maximal classes", flush=True)
MASKS = np.array(maxl, dtype=np.int64)
def in_P(xs):                       # xs: array of masks -> bool array: some GL-image of X lies inside a maximal class
    out = np.zeros(len(xs), dtype=bool)
    for i, x in enumerate(xs):
        im = imgs(int(x)); key = int(im.min())   # canonical form: membership depends only on the GL-class
        if key not in MEMO: MEMO[key] = bool(((im[:, None] & ~MASKS[None, :]) == 0).any())
        out[i] = MEMO[key]
    return out
MEMO = {}
allp = {}
for P in P_list:
    pg = gens_of(P) if len(P) > 1 else []
    for g in G:
        gi = inv(g)
        if all(comp(comp(g, xx), gi) in P for xx in pg):
            o = orbits(pg + [g]); allp.setdefault(o, pg + [g])
PARTS = os.environ.get('PARTITIONS')           # optional file of partitions (repr per line) to check instead
if PARTS:
    import ast
    allp = {ast.literal_eval(l): None for l in open(PARTS) if l.strip() and not l.startswith('#')}
    print(f"# partitions from {PARTS}", flush=True)
print(f"# tested H: {len(allp)} distinct orbit partitions", flush=True)
CUT = int(os.environ.get('VERIFY_CUT', 17)); CAP = int(float(os.environ.get('MAX_NONMEMBERS', 3e6)))
maxsz = max(bin(m).count('1') for m in maxl)
def chi_of(o):                       # returns (r, chi or None if skipped, o)
    ms = [sum(1 << a for a in orb) for orb in o]; r = len(o)
    full = (1 << r) - 1; level = {full}; s = 0; seen = 0
    while level:                                   # level: orbit-index masks of non-members with a fixed orbit count
        k = bin(next(iter(level))).count('1')
        s += (-1) ** (k - 1) * len(level); seen += len(level)
        if seen > CAP: return (r, None, o)
        cand = set()
        for u in level:
            v = u
            while v:
                b = v & -v; v ^= b; w = u ^ b
                if w: cand.add(w)
        cand = list(cand)
        lines = np.array([sum(ms[i] for i in range(r) if w >> i & 1) for w in cand], dtype=np.int64)
        big = np.array([bin(int(x)).count('1') > maxsz for x in lines], dtype=bool)
        member = np.zeros(len(cand), dtype=bool)
        small = np.where(~big)[0]
        if len(small): member[small] = in_P(lines[small])
        level = {cand[i] for i in range(len(cand)) if not member[i]}
    return (r, 1 - s, o)
MAXR = int(os.environ.get('MAX_ORBITS', 35)); JOBS = int(os.environ.get('JOBS', 1))
todo = [o for o in sorted(allp, key=len) if len(o) <= MAXR]
bad = []; chis = {}; skipped = []; t0 = time.time()
if JOBS > 1:
    import multiprocessing as mp
    it = mp.get_context('fork').Pool(JOBS).imap_unordered(chi_of, todo, chunksize=4)
else:
    it = map(chi_of, todo)
for idx, (r, chi, o) in enumerate(it):
    if chi is None:
        skipped.append((r, o)); print(f"# SKIPPED a {r}-orbit partition: more than {CAP} non-members", flush=True)
    else:
        chis[r] = chis.get(r, set()) | {chi}
        if chi != 1:
            bad.append((r, chi, o)); print(f"# VIOLATION: {r} orbits, chi = {chi}: {o!r}", flush=True)
    if idx % 50 == 0: print(f"# {idx + 1}/{len(todo)} partitions, {time.time() - t0:.0f}s", flush=True)
nchk = sum(1 for o in allp if len(o) <= MAXR)
print(f"# violations: {len(bad)} of {nchk - len(skipped)} checked partitions ({len(skipped)} skipped; {len(allp) - nchk} above MAX_ORBITS)", flush=True)
print("# chi values by number of H-orbits:", {r: sorted(v) for r, v in sorted(chis.items())})
if skipped: print("# skipped orbit counts:", sorted(r for r, o in skipped))
EX = os.path.join(HERE, '..', 'outputs', 'linear_ark_42_extra.txt')
old = [l for l in open(EX)] if os.path.exists(EX) else []
new = [repr(o) + "\n" for r, chi, o in bad if r <= CUT and repr(o) + "\n" not in old]
if PF == os.path.join(HERE, '..', 'outputs', 'linear_ark_42_P.txt') and not PARTS:
    open(EX, 'a').writelines(new)
    print(f"# appended {len(new)} violating partitions with <= {CUT} orbits to outputs/linear_ark_42_extra.txt")
else:
    print(f"# (P file given explicitly: nothing appended; {len(new)} would be)")
