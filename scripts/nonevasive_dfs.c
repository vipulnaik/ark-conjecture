/* nonevasive_dfs.c -- exhaustive search for non-evasive graph properties with f(empty) = 1, f(K_n) = 0 (mismatched endpoints,
   up to negation), or with --matched for nontrivial ones with f(empty) = f(K_n) = 1 (a control).  oen 7.14, session log 119-120.

   Input: nonevasive_dfs_export.py's FILE (orbits of partial graphs with their children; classes of complete graphs) and
   FILE.parity (required subcubes: orbit id and signed-count row each).
   Depth-first over the class values f[c] in {0, 1}, unknown = -1.  Per orbit r a three-valued summary:
       can1(r) / can0(r): some completion makes f constantly 1 / 0 on r's subcube;
       ne(r): r's subcube can be non-evasive: can1 or can0, or some unknown edge whose two children can both be.
   ne over-approximates (children treated independently), so ne(r) = false at a required subcube is a sound prune; at a
   complete assignment it is exact.  The summaries are maintained incrementally: changing f[c] touches only the leaf orbit
   of class c and propagates to parents while values change (children have smaller indices than parents).
   Second prune: each required subcube must be parity-balanced; interval bounds on its signed sum are kept.
   Every complete assignment reached is reported (with --all, all of them).
   build: gcc -O2 -o nonevasive_dfs nonevasive_dfs.c
   --selfdual (with FILE.comp from the exporter) restricts to anti-self-dual f: f(complement) = 1 - f.
   PROGRESS: every 30 s a timestamped heartbeat on stderr: nodes, rate, current depth, and a rough "explored" fraction (the
   current branch path read as a binary fraction; it ignores pruning, so it is only a monotone progress indicator).
   CHECKPOINT/RESUME: with --ckpt CK the current branch path is written to CK every 60 s (atomically: CK.tmp then rename),
   and on SIGINT/SIGTERM (Ctrl-C, kill) before exiting.  Reissuing the same command with --ckpt CK resumes at that node:
   the search order is deterministic, so the node's subtree is redone and every earlier branch is skipped; nothing is
   missed.  Delete CK to start over.  FOUND lines are flushed as they appear.
   usage: ./nonevasive_dfs FILE [--matched] [--all] [--weight] [--selfdual] [--ckpt CK]
          (--weight: classes with the largest parity weights first) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <signal.h>
#include <time.h>
#include <unistd.h>
static int K, C, root, cE, cF, *edges, *kk, *leafc, **ch, *leafof, *npar, **par, R, *rorb, **prow;
static signed char *fv; static unsigned char *c1, *c0, *ne;
static long nodes = 0, found = 0, *pmin, *pmax; static int matched = 0, all = 0, *order, selfdual = 0, *comp;
static int *heap, hn; static unsigned char *inq;
/* progress / checkpoint state: cur[b] = value being explored at the b-th branching level (b < C) */
static int *cur, nb = 0, *rpath, rlen = 0, resuming = 0; static const char *ckpt = 0; static long nodes0 = 0;
static volatile sig_atomic_t stop = 0; static long stopat = 0; static time_t t0, tlast, tck;
static void onsig(int s){ (void)s; stop = 1; }
static void stamp(FILE *o){ time_t t = time(0); char b[32]; strftime(b, sizeof b, "%Y-%m-%d %H:%M:%S", localtime(&t)); fprintf(o, "[%s] ", b); }
static void save_ckpt(void){
  if (!ckpt) return;
  char tmp[4200]; snprintf(tmp, sizeof tmp, "%s.tmp", ckpt); FILE *o = fopen(tmp, "w"); if (!o) return;
  fprintf(o, "%ld %d", nodes, nb); for (int b = 0; b < nb; b++) fprintf(o, " %d", cur[b]); fprintf(o, "\n"); fclose(o); rename(tmp, ckpt);
}
static double explored(void){ double x = 0, w = 0.5; for (int b = 0; b < nb && b < 50; b++, w /= 2) x += cur[b] * w; return x; }
static void heartbeat(int t){
  time_t now = time(0);
  if (now - tlast >= 30) { tlast = now; double el = difftime(now, t0);
    stamp(stderr); fprintf(stderr, "%ld nodes (%.0f/s this run), depth %d, branch level %d, explored ~%.6f, found %ld\n",
      nodes, el > 0 ? (nodes - nodes0) / el : 0.0, t, nb, explored(), found); fflush(stderr); }
  if (ckpt && now - tck >= 60) { tck = now; save_ckpt(); }
}
static void push(int r){ if (inq[r]) return; inq[r] = 1; int i = hn++; heap[i] = r;
  while (i > 0) { int p = (i - 1) / 2; if (heap[p] <= heap[i]) break; int t = heap[p]; heap[p] = heap[i]; heap[i] = t; i = p; } }
static int pop(void){ int r = heap[0]; heap[0] = heap[--hn]; int i = 0;
  for (;;) { int a = 2 * i + 1, b = a + 1, s = i; if (a < hn && heap[a] < heap[s]) s = a; if (b < hn && heap[b] < heap[s]) s = b;
    if (s == i) break;
    int t = heap[s]; heap[s] = heap[i]; heap[i] = t; i = s; }
  inq[r] = 0; return r; }
static void recompute(int r){
  unsigned char o1 = c1[r], o0 = c0[r], on = ne[r];
  if (kk[r] == 0) { int v = fv[leafc[r]]; c1[r] = v != 0; c0[r] = v != 1; ne[r] = 0; }
  else { int a = ch[r][0], b = ch[r][1];
    c1[r] = c1[a] && c1[b]; c0[r] = c0[a] && c0[b];
    unsigned char x = c1[r] || c0[r];
    for (int i = 0; !x && i < kk[r]; i++) x = ne[ch[r][2*i]] && ne[ch[r][2*i+1]];
    ne[r] = x; }
  if (o1 != c1[r] || o0 != c0[r] || on != ne[r]) for (int j = 0; j < npar[r]; j++) push(par[r][j]);
}
static void propagate(int c){ push(leafof[c]); while (hn) recompute(pop()); }
static void setv(int c, int v){
  for (int j = 0; j < R; j++) { long w = prow[j][c];
    if (fv[c] < 0) { if (w > 0) pmax[j] -= w; else pmin[j] -= w; } else if (fv[c] == 1) { pmin[j] -= w; pmax[j] -= w; }
    if (v < 0) { if (w > 0) pmax[j] += w; else pmin[j] += w; } else if (v == 1) { pmin[j] += w; pmax[j] += w; } }
  fv[c] = v; propagate(c);
}
static int ok(void){
  for (int j = 0; j < R; j++) if (pmin[j] > 0 || pmax[j] < 0 || !ne[rorb[j]]) return 0;
  return 1;
}
static void dfs(int t){
  nodes++;
  if ((nodes & 0xfff) == 0) heartbeat(t);
  if (stopat && nodes == stopat) stop = 1;               /* --stopat N: simulate an interrupt (resume testing) */
  if (stop) { save_ckpt(); stamp(stderr); fprintf(stderr, "interrupted at %ld nodes%s\n", nodes, ckpt ? "; checkpoint written, rerun with the same --ckpt to resume" : " (no --ckpt: not resumable)"); fflush(stdout); exit(2); }
  if (!ok()) return;
  if (t == C) {
    if (matched && (c1[root] || c0[root])) return;     /* nontrivial */
    found++;
    printf("FOUND (exact: ne(root) = %d): members", ne[root]);
    for (int c = 0; c < C; c++) if (fv[c]) printf(" %d", c);
    printf("  (edge counts:"); for (int c = 0; c < C; c++) if (fv[c]) printf(" %d", edges[c]); printf(")\n"); fflush(stdout);
    if (!all) { printf("done: %ld nodes (stopped at first)\n", nodes); exit(0); }
    return;
  }
  int c = order[t];
  if (fv[c] >= 0) { dfs(t + 1); return; }
  int b = nb++, v0 = 0;                             /* branching level b */
  if (resuming) { if (b < rlen) v0 = rpath[b]; if (b + 1 >= rlen) resuming = 0; }
  if (selfdual) {                                   /* f(complement) = 1 - f */
    int d = comp[c];
    for (int v = v0; v <= 1; v++) { cur[b] = v; setv(c, v); setv(d, 1 - v); dfs(t + 1); }
    setv(c, -1); setv(d, -1); nb--; return;
  }
  for (int v = v0; v <= 1; v++) { cur[b] = v; setv(c, v); dfs(t + 1); }
  setv(c, -1); nb--;
}
int main(int argc, char **argv){
  int byweight = 0;
  for (int i = 2; i < argc; i++) { if (!strcmp(argv[i], "--matched")) matched = 1; if (!strcmp(argv[i], "--all")) all = 1;
    if (!strcmp(argv[i], "--weight")) byweight = 1;
    if (!strcmp(argv[i], "--selfdual")) selfdual = 1;
    if (!strcmp(argv[i], "--ckpt") && i + 1 < argc) ckpt = argv[++i];
    if (!strcmp(argv[i], "--stopat") && i + 1 < argc) stopat = atol(argv[++i]); }
  FILE *f = fopen(argv[1], "rb"); int hdr[5]; if (!f || fread(hdr, 4, 5, f) != 5) return 1;
  K = hdr[0]; C = hdr[1]; root = hdr[2]; cE = hdr[3]; cF = hdr[4];
  edges = malloc(4 * C); if (fread(edges, 4, C, f) != (size_t)C) return 1;
  kk = malloc(4 * K); leafc = malloc(4 * K); ch = malloc(sizeof(int*) * K); leafof = malloc(4 * C);
  for (int r = 0; r < K; r++) {
    if (fread(&kk[r], 4, 1, f) != 1) return 1;
    if (kk[r] == 0) { if (fread(&leafc[r], 4, 1, f) != 1) return 1; ch[r] = 0; leafof[leafc[r]] = r; }
    else { ch[r] = malloc(8 * kk[r]); if (fread(ch[r], 4, 2 * kk[r], f) != (size_t)(2 * kk[r])) return 1; }
  }
  npar = calloc(K, 4); par = malloc(sizeof(int*) * K);
  for (int r = 0; r < K; r++) for (int i = 0; i < 2 * kk[r]; i++) npar[ch[r][i]]++;
  for (int r = 0; r < K; r++) { par[r] = malloc(4 * (npar[r] + 1)); npar[r] = 0; }
  for (int r = 0; r < K; r++) for (int i = 0; i < 2 * kk[r]; i++) { int c = ch[r][i];
    int dup = 0; for (int j = 0; j < npar[c]; j++) if (par[c][j] == r) dup = 1; if (!dup) par[c][npar[c]++] = r; }
  { char pn[4096]; snprintf(pn, sizeof pn, "%s.parity", argv[1]); FILE *g = fopen(pn, "rb");
    if (!g || fread(&R, 4, 1, g) != 1) return 1;
    rorb = malloc(4 * R); prow = malloc(sizeof(int*) * R); pmin = calloc(R, sizeof(long)); pmax = calloc(R, sizeof(long));
    for (int j = 0; j < R; j++) { prow[j] = malloc(4 * C);
      if (fread(&rorb[j], 4, 1, g) != 1 || fread(prow[j], 4, C, g) != (size_t)C) return 1;
      for (int c = 0; c < C; c++) { if (prow[j][c] > 0) pmax[j] += prow[j][c]; else pmin[j] += prow[j][c]; } } }
  if (selfdual) { char cn[4096]; snprintf(cn, sizeof cn, "%s.comp", argv[1]); FILE *g = fopen(cn, "rb"); comp = malloc(4 * C);
    if (!g || fread(comp, 4, C, g) != (size_t)C) return 1; }
  fv = malloc(C); memset(fv, -1, C); c1 = malloc(K); c0 = malloc(K); ne = malloc(K);
  heap = malloc(4 * K); inq = calloc(K, 1); hn = 0;
  for (int r = 0; r < K; r++) { c1[r] = c0[r] = ne[r] = 0; }
  for (int r = 0; r < K; r++) recompute(r);           /* initial pass in index order */
  while (hn) recompute(pop());
  int mtot = 0; for (int c = 0; c < C; c++) if (edges[c] > mtot) mtot = edges[c];
  order = malloc(4 * C); for (int c = 0; c < C; c++) order[c] = c;
  long *key = malloc(sizeof(long) * C);
  for (int c = 0; c < C; c++) { key[c] = abs(2 * edges[c] - mtot);
    if (byweight) { key[c] = 0; for (int j = 0; j < R; j++) key[c] += abs(prow[j][c]); } }
  for (int i = 0; i < C; i++) for (int j = i + 1; j < C; j++) if (key[order[j]] > key[order[i]]) { int t = order[i]; order[i] = order[j]; order[j] = t; }
  if (matched) { setv(cE, 1); setv(cF, 1); } else { setv(cE, 1); setv(cF, 0); }
  cur = calloc(C + 1, sizeof(int)); rpath = calloc(C + 1, sizeof(int));
  if (ckpt) { FILE *g = fopen(ckpt, "r");
    if (g) { if (fscanf(g, "%ld %d", &nodes0, &rlen) == 2) { for (int b = 0; b < rlen; b++) if (fscanf(g, "%d", &rpath[b]) != 1) return 1;
        nodes = nodes0; resuming = rlen > 0; stamp(stderr); fprintf(stderr, "resuming from %s: branch level %d, %ld nodes so far\n", ckpt, rlen, nodes0); }
      fclose(g); } }
  signal(SIGINT, onsig); signal(SIGTERM, onsig); t0 = tlast = tck = time(0);
  stamp(stderr); fprintf(stderr, "start: %d orbits, %d classes, %d required subcubes%s\n", K, C, R, selfdual ? ", selfdual" : ""); fflush(stderr);
  dfs(0);
  if (ckpt) remove(ckpt);
  printf("done: %ld nodes, %ld found (%s; %d required subcubes)\n", nodes, found,
         matched ? "matched, f(empty) = f(K) = 1" : "mismatched, f(empty) = 1, f(K) = 0", R);
  return 0;
}
