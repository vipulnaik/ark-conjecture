/* depth_points.c -- exact deterministic decision-tree depth of f : {0,1}^N -> {0,1}, N <= 20, by dynamic programming
   over all 3^N subcubes in base-3 order (digit 0/1 = coordinate fixed, 2 = free; both children of a free digit are
   smaller numbers, so one ascending pass suffices).  Input: a file of 2^N bytes, f(x) at offset x (bit i of x =
   coordinate i).  Memory: 2 * 3^N bytes.  usage: depth_points N FILE.  Written independently of the search code. */
#include <stdio.h>
#include <stdlib.h>
int main(int argc, char **argv) {
  if (argc != 3) { fprintf(stderr, "usage: depth_points N FILE\n"); return 2; }
  int N = atoi(argv[1]); if (N < 1 || N > 20) return 2;
  unsigned char *f = malloc(1u << N); FILE *fp = fopen(argv[2], "rb");
  if (!fp || fread(f, 1, 1u << N, fp) != (1u << N)) { fprintf(stderr, "bad input\n"); return 2; }
  fclose(fp);
  long S = 1, p3[20]; for (int i = 0; i < N; i++) { p3[i] = S; S *= 3; }
  unsigned char *val = malloc(S), *dep = malloc(S);   /* val: 0/1 constant, 2 not constant */
  for (long s = 0; s < S; s++) {
    long t = s; unsigned x = 0; int fr = -1;
    for (int i = 0; i < N; i++) { int d = t % 3; t /= 3; if (d == 1) x |= 1u << i; if (d == 2 && fr < 0) fr = i; }
    if (fr < 0) { val[s] = f[x] ? 1 : 0; dep[s] = 0; continue; }
    long a = s - 2 * p3[fr], b = s - p3[fr];
    if (val[a] < 2 && val[a] == val[b]) { val[s] = val[a]; dep[s] = 0; continue; }
    val[s] = 2; int best = 255; t = s;
    for (int i = 0; i < N; i++) { int d = t % 3; t /= 3; if (d != 2) continue;
      long c0 = s - 2 * p3[i], c1 = s - p3[i]; int m = dep[c0] > dep[c1] ? dep[c0] : dep[c1];
      if (m + 1 < best) best = m + 1; }
    dep[s] = best;
  }
  printf("D = %d of N = %d (%s)\n", dep[S - 1], N, dep[S - 1] < N ? "non-evasive" : "evasive");
  return 0;
}
