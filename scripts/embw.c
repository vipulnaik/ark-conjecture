/* embw.c -- emb.c's step-limited subgraph-monomorphism search with multiword bitset rows, for n up to 64*W
   (build: gcc -O2 -shared -fPIC -DW=2 -o libembw.so embw.c; rows are W uint64 words per vertex, vertex v -> bit v%64 of word v/64).
   embw_lim(h, g, n, limit): does h embed in g (injective, edges to edges)?  Returns 1 found, 0 none or budget exhausted
   (emb_exhausted tells which).  Used only where a missed embedding is safe (forcing_big.py). */
#include <string.h>
#include <stdint.h>
#ifndef W
#define W 2
#endif
#define MAXN (64*W)
typedef uint64_t row[W];
static row H[MAXN], G[MAXN], cand[MAXN];
static int n, img[MAXN], placed[MAXN];
static row used;
static long budget;
int emb_exhausted = 0;
static int pcr(const uint64_t *r){int s=0; for(int i=0;i<W;i++) s+=__builtin_popcountll(r[i]); return s;}
static int go(int nplaced){
  if(nplaced==n) return 1;
  if(budget==0){ emb_exhausted=1; return 0; } budget--;
  int best=-1, bc=1<<30; row bm;
  for(int v=0; v<n; v++){ if(placed[v]) continue;
    row m; for(int i=0;i<W;i++) m[i]=cand[v][i]&~used[i];
    /* require adjacency to images of placed neighbours */
    for(int w=0; w<n; w++) if(placed[w] && (H[v][w>>6]>>(w&63)&1)){ int c=img[w]; for(int i=0;i<W;i++) m[i]&=G[c][i]; }
    int k=pcr(m); if(!k) return 0; if(k<bc){bc=k; best=v; memcpy(bm,m,sizeof bm);} }
  placed[best]=1;
  for(int i=0;i<W;i++){ uint64_t x=bm[i]; while(x){ int b=__builtin_ctzll(x); x&=x-1; int c=64*i+b;
      img[best]=c; used[i]|=1ull<<b; if(go(nplaced+1)) return 1; used[i]&=~(1ull<<b); if(emb_exhausted) { placed[best]=0; return 0; } } }
  placed[best]=0; img[best]=-1; return 0;
}
int embw_lim(const uint64_t *h, const uint64_t *g, int nn, long limit){
  n=nn; budget=limit; emb_exhausted=0;
  memcpy(H,h,sizeof(row)*n); memcpy(G,g,sizeof(row)*n);
  int dh[MAXN], dg[MAXN];
  for(int v=0;v<n;v++){ dh[v]=pcr(H[v]); dg[v]=pcr(G[v]); img[v]=-1; placed[v]=0; }
  memset(used,0,sizeof used);
  for(int v=0;v<n;v++){ memset(cand[v],0,sizeof(row)); int any=0;
    for(int c=0;c<n;c++) if(dg[c]>=dh[v]){ cand[v][c>>6]|=1ull<<(c&63); any=1; }
    if(!any) return 0; }
  return go(0);
}
/* embw_img: after embw_lim returned 1, the vertex map found (out[v] = image of v), so a caller can check it */
void embw_img(int *out){ for(int v=0; v<n; v++) out[v]=img[v]; }
