/* f2rank.c -- ranks over F_2 of simplicial boundary matrices, by standard column reduction (sparse columns as sorted
   index arrays, pivot = largest index).  Input on stdin: for each dimension d = 1..D, a line "d ncols nrows" followed
   by ncols lines "k i_1 ... i_k" (the row indices of a column).  Output: one line "d rank" per block.
   With -b the same numbers are read as raw int32.
   build: gcc -O2 -o f2rank f2rank.c   (used by ocr_homology.py --f2c) */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct { int n, cap; int *a; } col;
static void symdiff(col *x, const col *y, int *buf){   /* x ^= y, both sorted */
  int i=0,j=0,k=0;
  while(i<x->n && j<y->n){ if(x->a[i]<y->a[j]) buf[k++]=x->a[i++]; else if(x->a[i]>y->a[j]) buf[k++]=y->a[j++]; else {i++;j++;} }
  while(i<x->n) buf[k++]=x->a[i++]; while(j<y->n) buf[k++]=y->a[j++];
  if(k>x->cap){ x->cap=k*2; x->a=realloc(x->a,sizeof(int)*x->cap); }
  memcpy(x->a,buf,sizeof(int)*k); x->n=k;
}
static int cmp(const void*a,const void*b){ return *(int*)a-*(int*)b; }
static int rdint(FILE *f, int bin, int *x){ return bin ? (int)fread(x,sizeof(int),1,f) : scanf("%d",x); }
int main(int argc, char **argv){
  int d, nc, nr, bin = argc > 1 && !strcmp(argv[1], "-b");   /* -b: binary int32 input, same layout */
  while(rdint(stdin,bin,&d)==1 && rdint(stdin,bin,&nc)==1 && rdint(stdin,bin,&nr)==1){
    col *C=calloc(nc,sizeof(col)); int *piv=malloc(sizeof(int)*(nr>0?nr:1)); for(int i=0;i<nr;i++) piv[i]=-1;
    int *buf=malloc(sizeof(int)*(nr+8)); long rank=0;
    for(int c=0;c<nc;c++){ int k; if(rdint(stdin,bin,&k)!=1) return 1; C[c].n=k; C[c].cap=k>4?k:4; C[c].a=malloc(sizeof(int)*C[c].cap);
      for(int t=0;t<k;t++) if(rdint(stdin,bin,&C[c].a[t])!=1) return 1; qsort(C[c].a,k,sizeof(int),cmp);
      while(C[c].n){ int low=C[c].a[C[c].n-1]; if(piv[low]<0){ piv[low]=c; rank++; break; } symdiff(&C[c],&C[piv[low]],buf); }
    }
    printf("%d %ld\n",d,rank); fflush(stdout);
    for(int c=0;c<nc;c++) free(C[c].a); free(C); free(piv); free(buf);
  }
  return 0;
}
