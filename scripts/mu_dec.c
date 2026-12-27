/* mu*_dec(n): the best value of the coherent decomposition n = F*p^b + r
   (p, r prime, q odd prime | r-1, r !| p^b - 1, r !| F, F >= 1), as certified by
   PartEF / PartE1: safe = min(F*C(c,2), [F>=2: F'*c^2], min(r*q, C(r,2)), F*c*r), c = p^b,
   F' = F (F odd) or F/2 (F even).  q is taken as the largest odd prime factor of r - 1.
   Usage: mu_dec N  -> prints n,mu_dec,F,p,b,q,r */
#include <stdio.h>
#include <stdlib.h>
typedef long long ll;
int main(int argc, char **argv) {
  int N = atoi(argv[1]);
  int *spf = calloc(N + 1, sizeof(int));
  for (int i = 2; i <= N; i++) if (!spf[i]) for (int j = i; j <= N; j += i) if (!spf[j]) spf[j] = i;
  int *lopf = calloc(N + 1, sizeof(int));
  for (int m = 1; m <= N; m++) { int x = m, best = 0; while (x > 1) { int p = spf[x]; if (p != 2 && p > best) best = p; while (x % p == 0) x /= p; } lopf[m] = best; }
  int *pr = malloc(sizeof(int) * (N + 1)); int np = 0;
  for (int i = 3; i <= N; i++) if (spf[i] == i) pr[np++] = i;
  printf("n,mu_dec,F,p,b,q,r\n");
  for (int n = 6; n <= N; n++) {
    ll best = 0; int bF = 0, bp = 0, bb = 0, bq = 0, br = 0;
    for (int k = 0; k < np && pr[k] < n; k++) {
      int r = pr[k]; int Q = lopf[r - 1]; if (!Q) continue;
      int m = n - r; int x = m;
      ll orb = (ll)r * Q; ll pr2 = (ll)r * (r - 1) / 2; if (pr2 < orb) orb = pr2;
      while (x > 1) {
        int p = spf[x]; int v = 0; while (x % p == 0) { x /= p; v++; }
        ll c = 1;
        for (int b = 1; b <= v; b++) {
          c *= p; ll F = m / c;
          if (((c - 1) % r) == 0) continue;
          if ((F % r) == 0) continue;
          ll s = F * (c * (c - 1) / 2);
          if (F >= 2) { ll Fp = (F % 2) ? F : F / 2; ll t = Fp * c * c; if (t < s) s = t; }
          if (orb < s) s = orb;
          ll cr = F * c * r; if (cr < s) s = cr;
          if (s > best) { best = s; bF = F; bp = p; bb = b; bq = Q; br = r; }
        }
      }
    }
    printf("%d,%lld,%d,%d,%d,%d,%d\n", n, best, bF, bp, bb, bq, br);
  }
  return 0;
}
