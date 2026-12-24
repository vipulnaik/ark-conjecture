#!/usr/bin/env python3
"""linear_device.py -- the cyclic device for linear ARK at k = 2, q = 2 (notes/linear-ark.md).
For n = 5..NMAX: Singer orbits on the lines of PG(n-1, 2), and how Frobenius x -> x^2 permutes them. The device
credits the Singer group at the least size of a union of Singer orbits fixed by Frobenius-cycling, provided the
cycle lengths make chi = 1 impossible below that (all cycles of a common prime length, no fixed orbit).
Also lists prime exponents p <= 200 with 2^p - 1 composite, marking those with p = 3 (mod 4) and 2p + 1 prime.
usage: python3 linear_device.py [NMAX]   (default 11)"""
import sys, numpy as np, collections
NMAX = int(sys.argv[1]) if len(sys.argv) > 1 else 11
PRIM = {5: 0b100101, 6: 0b1000011, 7: 0b10000011, 8: 0b100011101, 9: 0b1000010001, 10: 0b10000001001, 11: 0b100000000101}
def isprime(x):
    return x > 1 and all(x % d for d in range(2, int(x ** .5) + 1))
print("n  lines    Singer orbit sizes          Frobenius cycle lengths on orbits   device value  (ΓL(1) bound n*m when the extension qualifies)")
for n in range(5, NMAX + 1):
    m = (1 << n) - 1; poly = PRIM[n]
    pw = np.zeros(m, dtype=np.int64); v = 1
    for i in range(m):
        pw[i] = v; v <<= 1
        if v >> n & 1: v ^= poly
    assert len(set(pw.tolist())) == m
    lg = np.zeros(m + 1, dtype=np.int64); lg[pw] = np.arange(m)
    a, b = np.triu_indices(m, 1); a = a + 1; b = b + 1                 # pairs of nonzero elements
    c = a ^ b; keep = (a < b) & (b < c); a, b, c = a[keep], b[keep], c[keep]   # each line once
    L = np.stack([lg[a], lg[b], lg[c]], 1)                            # logs of the 3 points
    def okey(Lg):                                                    # Singer-orbit key: min over rotations
        best = None
        for j in range(3):
            r = np.sort((Lg - Lg[:, j:j + 1]) % m, axis=1)
            k = r[:, 1] * m + r[:, 2]
            best = k if best is None else np.minimum(best, k)
        return best
    K = okey(L); uk, inv_, cnt = np.unique(K, return_inverse=True, return_counts=True)
    FK = okey((L * 2) % m)                                            # Frobenius image
    fmap = dict(zip(K.tolist(), FK.tolist()))
    seen = set(); cyc = []
    for k in uk.tolist():
        if k in seen: continue
        x, l = k, 0
        while True:
            seen.add(x); x = fmap[x]; l += 1
            if x == k: break
        cyc.append((l, int(cnt[np.searchsorted(uk, k)])))
    sizes = collections.Counter(cnt.tolist()); cl = collections.Counter(l for l, _ in cyc)
    lens = sorted(cl)
    good = len(lens) == 1 and isprime(lens[0]) and lens[0] > 1 and len(sizes) == 1
    dev = min(l * s for l, s in cyc) if good else None
    print(f"{n:2d} {len(K):7d}  {dict(sorted(sizes.items()))!s:26s}  {dict(sorted(cl.items()))!s:34s}  "
          f"{dev if dev else 'no (fixed orbit or mixed lengths)':>12}  {'Mersenne prime: extension already counts' if isprime(m) else ''}", flush=True)
print("\n# prime exponents p <= 200 with 2^p - 1 composite (* = p = 3 mod 4 and 2p + 1 prime, so 2p+1 | 2^p - 1):")
def mersenne_prime(p):                                               # Lucas-Lehmer
    if p == 2: return True
    s, M = 4, (1 << p) - 1
    for _ in range(p - 2): s = (s * s - 2) % M
    return s == 0
out = [f"{p}{'*' if p % 4 == 3 and isprime(2 * p + 1) and p > 3 else ''}" for p in range(3, 201) if isprime(p) and not mersenne_prime(p)]
print(" ".join(out))
