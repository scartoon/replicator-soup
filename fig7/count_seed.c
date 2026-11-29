// count_seed.c: count live copies of the Figure 4 seed replicator in a cubff checkpoint.
// Build: cc -O2 -o count_seed count_seed.c
// Usage: count_seed CHECKPOINT.dat
// Prints CSV fields: ckpt_epoch,seed_exact,seed_near1,seed_near2,distinct_programs,top_program_count
//   seed_exact : tapes containing the 16 coding bytes of the seed in order, contiguous among coding bytes
//                (non-coding bytes ignored, tape treated as circular) = edit distance 0
//   seed_near1 : tapes whose coding-byte sequence contains the seed within edit distance <= 1 (includes exact)
//   seed_near2 : same, edit distance <= 2 (close descendants)
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
static const char *SEED = "[[{.>]-]]-]>.{[["; // coding bytes of [[{.>]-] ]-]>.{[[ (Agüera y Arcas et al. 2024, Fig. 4)
static int is_op(uint8_t c){ return c && strchr("[]+-.,<>{}", c) != NULL; }
// minimum edit distance between pattern p and any substring of text t (Sellers' algorithm)
static int approx(const char *p, int m, const char *t, int n){
  int prev[64], cur[64];
  for(int i=0;i<=m;i++) prev[i]=i;
  int best=prev[m];
  for(int j=1;j<=n;j++){
    cur[0]=0;
    for(int i=1;i<=m;i++){
      int c=prev[i-1]+(p[i-1]!=t[j-1]);
      if(prev[i]+1<c) c=prev[i]+1;
      if(cur[i-1]+1<c) c=cur[i-1]+1;
      cur[i]=c;
    }
    if(cur[m]<best) best=cur[m];
    memcpy(prev,cur,sizeof(int)*(m+1));
  }
  return best;
}
static int cmp64(const void*a,const void*b){return memcmp(a,b,64);}
int main(int argc,char**argv){
  if(argc<2){fprintf(stderr,"usage: %s ckpt\n",argv[0]);return 2;}
  FILE*f=fopen(argv[1],"rb"); if(!f){perror("open");return 1;}
  uint64_t hdr[3]; if(fread(hdr,8,3,f)!=3){fprintf(stderr,"bad header\n");return 1;}
  uint64_t n=hdr[1];
  uint8_t *soup=malloc(n*64); if(fread(soup,64,n,f)!=n){fprintf(stderr,"short read\n");return 1;}
  int m=strlen(SEED); long ex=0,n1=0,n2=0;
  for(uint64_t k=0;k<n;k++){
    char ops[128]; int L=0;
    for(int i=0;i<64;i++) if(is_op(soup[k*64+i])) ops[L++]=soup[k*64+i];
    if(L<m-2) continue;
    memcpy(ops+L,ops,L); // circular
    int d=approx(SEED,m,ops,2*L-1);
    if(d==0) ex++;
    if(d<=1) n1++;
    if(d<=2) n2++;
  }
  qsort(soup,n,64,cmp64);
  long distinct=0,top=0,run=0;
  for(uint64_t k=0;k<n;k++){
    if(k==0||memcmp(soup+k*64,soup+(k-1)*64,64)){distinct++;run=1;} else run++;
    if(run>top) top=run;
  }
  printf("%llu,%ld,%ld,%ld,%ld,%ld\n",(unsigned long long)hdr[2],ex,n1,n2,distinct,top);
  return 0;
}
