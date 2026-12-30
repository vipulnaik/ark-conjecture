#!/usr/bin/env python3
"""henriksson_size.py -- the size of the counterexample in Henriksson's "A counterexample to the Rivest-Vuillemin
conjecture on monotone Boolean functions" (github.com/ad-he-nx/rivest-vuillemin-lean), which the paper does not
evaluate.  Reads the 475-move certificate from the cloned repo, replays it, and simulates how many ghost/dual pairs
the Lean proof's transfer lemma (Simple.transfer) accumulates; then propagates sizes through Lemma 3 (Realized.ghost
multiplies the ground set by |C| + 1) and Section 5 (m = 6 |V| |I| |H|).  See notes/henriksson-counterexample.md.

Transfer rule (Cuts.lean, Simple.transfer): at the leaf of the witness, a Step in the direction "known family is the
larger one" appends ghost Unit + dual; each dual already in the witness flips the direction.  Words.move_ok uses that
direction for additions and the other for removals.
usage: python3 henriksson_size.py PATH_TO_CLONED_REPO"""
import re, sys, math
src = open(f'{sys.argv[1]}/UP0693/Certificate.lean').read()
init = int(re.search(r'def initial : ℕ := (\d+)', src).group(1))
moves = [(int(a), int(i)) for a, i in re.findall(r'\((\d+), (\d+)\)', src[src.index('def traceData'):src.index('theorem checked')])]
w, kinds = init, []
for a, i in moves:
    s, t = (w >> a) & 1, (w >> (a | 1 << i)) & 1
    assert s == t, 'a move must toggle two sets of equal status'
    kinds.append('rem' if s else 'add'); w ^= (1 << a) | (1 << (a | 1 << i))
assert w == 0, 'the certificate must end at the empty family'
def deltas(kinds):
    p = n = 0
    for k in reversed(kinds):                     # run_ok builds the witness from the last move backwards
        if (k == 'add') ^ p: n += 1; p ^= 1
    return n, p
n, p = deltas(kinds)
print(f'{len(moves)} moves: {kinds.count("add")} additions, {kinds.count("rem")} removals; ghost/dual pairs from the certificate: {n}')
assert p == 1, 'the parity argument below assumes an odd number of duals after the certificate'
# unsuspend: two pairs in front, and its transfer (direction .inl, reached through an odd number of duals) adds one;
# dowker: the first transfer (.inl, even parity) adds none, the second (.inr, even parity) adds one.
total = n + 2 + 1 + 1
u = 30 * (11 + 1) * 2 ** total                     # 30 triangles; one ghost of the 11 points; 'total' ghosts of size 1
print(f'total ghost/dual pairs {total}; ground set of K: u = 30 * 12 * 2^{total} = 2^{math.log2(u):.2f}')
# K is the dual of a doubled family on u coordinates, so |K| >= 2^(u/2 + 1) - 1; |I| = |K|/2 + 1; |H| >= |I|!
ll_m = u / 2 + math.log2(u / 2)                    # log2 log2 m, to leading order, from |H| >= |I|!
print(f'log2 log2 m ~ u/2 + log2(u/2) ~ 2^{math.log2(ll_m):.2f}, so log2 log2 log2 m ~ {math.log2(ll_m):.2f}')
# for comparison: a certificate with all additions before all removals
print('reordered certificate (all additions, then all removals): ghost/dual pairs', deltas(['add'] * kinds.count('add') + ['rem'] * kinds.count('rem'))[0])
