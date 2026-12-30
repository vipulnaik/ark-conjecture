/* collapse_random.c -- random greedy collapses with many restarts, for complexes on at most 16 vertices.
   Input (stdin): lines "NAME F" followed by F face bitmasks (nonempty faces, any order).  For each complex, R
   restarts of: repeatedly pick a uniformly random free face (exactly one codimension-one coface) and collapse it
   with that coface, until none is free.  Reaching a single vertex proves collapsibility (and the collapse is
   printed as a seed); getting stuck proves nothing, since collapses are not confluent.  Prints, per complex, the
   number of successes and the smallest number of faces left.  usage: collapse_random R SEED < faces.txt */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
static uint64_t s; static inline uint64_t rnd(void){ s^=s<<13; s^=s>>7; s^=s<<17; return s; }
int main(int argc,char**argv){
  long R=atol(argv[1]); s=strtoull(argv[2],0,10)|1; char name[256]; int F;
  static int in[1<<16]; static int cnt[1<<16]; static int list[1<<16];
  while(scanf("%255s %d",name,&F)==2){
    int *fm=malloc(sizeof(int)*F); for(int i=0;i<F;i++) scanf("%d",&fm[i]);
    int best=F, succ=0; uint64_t bestseed=0;
    for(long r=0;r<R;r++){
      uint64_t seed=s; memset(in,0,sizeof in);
      for(int i=0;i<F;i++) in[fm[i]]=1;
      int live=F, L=0;
      for(int i=0;i<F;i++){ int f=fm[i],c=0; for(int b=0;b<16;b++) if(!(f>>b&1) && in[f|1<<b]) c++; cnt[f]=c; if(c==1) list[L++]=f; }
      while(L>0){
        int k=rnd()%L, f=list[k]; list[k]=list[--L];
        if(!in[f]||cnt[f]!=1) continue;
        int t=-1; for(int b=0;b<16;b++) if(!(f>>b&1) && in[f|1<<b]){ t=f|1<<b; break; }
        in[f]=0; in[t]=0; live-=2;
        for(int b=0;b<16;b++) if(t>>b&1){ int g=t^(1<<b); if(g && in[g]){ if(--cnt[g]==1) list[L++]=g; } }
        for(int b=0;b<16;b++) if(f>>b&1){ int g=f^(1<<b); if(g && in[g]){ if(--cnt[g]==1) list[L++]=g; } }
      }
      if(live<best){ best=live; bestseed=seed; }
      if(live==1) succ++;
    }
    printf("%s faces %d restarts %ld collapsed %d min_left %d best_seed %llu\n",name,F,R,succ,best,(unsigned long long)bestseed); fflush(stdout);
    free(fm);
  }
  return 0;
}
