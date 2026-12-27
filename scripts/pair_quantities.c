/* Numerical study of the pair quantities at box ratio C = 2 (decomposition-value.md §7) and of
   rFirst.  For each n in a sample and each y on a geometric grid with 4 <= y, 8y <= n:
     p-box: primes p in (y, 2y], p !| n;  q-box: primes q in (2y, 4y];
     (p,q) good: some prime r in [n/4, n/2] with r = n (mod p), r = 1 (mod q).
   Prints the good fraction f(y) (exhaustive if <= MAXPAIRS pairs, else a deterministic sample),
   and rFirst(alpha, K; n) for K = 8, alpha = 1/2: the largest prime factor P of n - r over primes
   r in [n/8, n - n/8] whose r - 1 has an odd prime factor >= (n/8)^alpha, with r !| P - 1 and
   r !| (n - r)/P.  Usage: pair_quantities NMAX n1 n2 ... */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
typedef long long ll;
static int *spf; static int NMAX;
static int isprime(ll x) { return x >= 2 && x <= NMAX && spf[x] == x; }
static ll inv(ll a, ll m) { ll t = 0, nt = 1, r = m, nr = a % m; while (nr) { ll q = r / nr, tmp;
  tmp = t - q * nt; t = nt; nt = tmp; tmp = r - q * nr; r = nr; nr = tmp; } return t < 0 ? t + m : t; }
#define MAXPAIRS 4000000LL
int main(int argc, char **argv) {
  NMAX = atoi(argv[1]);
  spf = calloc(NMAX + 1, sizeof(int));
  for (int i = 2; i <= NMAX; i++) if (!spf[i]) for (ll j = i; j <= NMAX; j += i) if (!spf[j]) spf[j] = i;
  int *pr = malloc(sizeof(int) * 700000); int np = 0;
  for (int i = 2; i <= NMAX; i++) if (spf[i] == i) pr[np++] = i;
  printf("kind,n,y,pairs,checked,good_fraction\n");
  for (int a = 2; a < argc; a++) {
    ll n = atoll(argv[a]);
    for (double yd = 4; 8 * yd <= n; yd *= 1.15) {
      ll y = (ll)yd;
      /* collect boxes */
      int ps = 0, pe = 0, qs = 0, qe = 0;
      while (ps < np && pr[ps] <= y) ps++; pe = ps; while (pe < np && pr[pe] <= 2 * y) pe++;
      qs = pe; qe = qs; while (qe < np && pr[qe] <= 4 * y) qe++;
      ll nP = 0; for (int i = ps; i < pe; i++) if (n % pr[i]) nP++;
      ll nQ = qe - qs; ll pairs = nP * nQ; if (!pairs) continue;
      ll step = pairs > MAXPAIRS ? pairs / MAXPAIRS + 1 : 1;
      ll idx = 0, checked = 0, good = 0;
      for (int i = ps; i < pe; i++) { ll p = pr[i]; if (n % p == 0) continue;
        for (int j = qs; j < qe; j++, idx++) { if (idx % step) continue; ll q = pr[j]; checked++;
          ll m = p * q;
          /* a = 1 + q * t with 1 + q t = n mod p */
          ll t = ((n - 1) % p + p) % p * inv(q % p, p) % p; ll res = (1 + q * t) % m;
          ll lo = (n + 3) / 4; ll r = lo + ((res - lo % m) % m + m) % m;
          int ok = 0; for (; 2 * r <= n; r += m) if (isprime(r)) { ok = 1; break; }
          good += ok; } }
      printf("pair,%lld,%lld,%lld,%lld,%.6f\n", n, y, pairs, checked, (double)good / checked);
    }
    /* rFirst, K = 8, alpha = 1/2 */
    ll best = 0; double qmin = sqrt((double)n / 8);
    for (int i = 0; i < np && pr[i] <= n - n / 8; i++) { ll r = pr[i]; if (8 * r < n) continue;
      ll x = r - 1, Q = 0; while (x > 1) { ll s = spf[x]; if (s != 2 && s > Q) Q = s; while (x % s == 0) x /= s; }
      if (Q < qmin) continue;
      ll m = n - r, P = 0; x = m; while (x > 1) { ll s = spf[x]; if (s > P) P = s; while (x % s == 0) x /= s; }
      if (P <= best) continue; if ((P - 1) % r == 0) continue; if ((m / P) % r == 0) continue;
      best = P; }
    printf("rfirst,%lld,%lld,0,0,%.6f\n", n, best, best ? log((double)best) / log((double)n) : 0);
  }
  return 0;
}
