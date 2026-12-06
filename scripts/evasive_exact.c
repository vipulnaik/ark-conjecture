/* evasive_exact.c -- exact decision-tree depth D(f) of Boolean functions on m <= 16 variables, by DP over all 3^m restrictions (digit 2 = free).
   Reads truth tables (2^m bytes each) from stdin until EOF; prints "t D(f) = d of m -> evasive | NON-EVASIVE" per table.
   r0, r1 have smaller base-3 indices than r, so one increasing pass suffices.  build: gcc -O2 -o evasive_exact evasive_exact.c
   usage: python3 ocr_truth_tables.py ... | ./evasive_exact m */
#include <stdio.h>
#include <stdlib.h>
int main(int argc,char**argv){
  int m=atoi(argv[1]); long N2=1L<<m, N3=1; for(int i=0;i<m;i++) N3*=3;
  unsigned char *f=malloc(N2); int t=0; unsigned char *dep0=0; while(fread(f,1,N2,stdin)==(size_t)N2){
  unsigned char *dep=malloc(N3), *lo=malloc(N3), *hi=malloc(N3); long p3[20]; p3[0]=1; for(int i=1;i<=m;i++) p3[i]=p3[i-1]*3;
  for(long r=0;r<N3;r++){
    long x=r; int fe=-1; long bits=0;
    for(int i=0;i<m;i++){ int d=x%3; x/=3; if(d==2){ if(fe<0) fe=i; } else if(d==1) bits|=1L<<i; }
    if(fe<0){ lo[r]=hi[r]=f[bits]; dep[r]=0; continue; }
    long r0=r-2*p3[fe], r1=r-p3[fe];
    lo[r]=lo[r0]<lo[r1]?lo[r0]:lo[r1]; hi[r]=hi[r0]>hi[r1]?hi[r0]:hi[r1];
    if(lo[r]==hi[r]){ dep[r]=0; continue; }
    int best=99; long y=r;
    for(int i=0;i<m;i++){ int d=y%3; y/=3; if(d!=2) continue;
      long a=r-2*p3[i], b=r-p3[i]; int dd=1+(dep[a]>dep[b]?dep[a]:dep[b]); if(dd<best) best=dd; }
    dep[r]=best;
  }
  printf("%d D(f) = %d of %d -> %s\n", t++, dep[N3-1], m, dep[N3-1]==m?"evasive":"NON-EVASIVE"); fflush(stdout); free(dep); free(lo); free(hi); }
  return 0;
}
