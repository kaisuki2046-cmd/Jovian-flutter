// Float32 kernels for the fixed photo graphs. Work in NCHW and keep each
// small input panel private to its worker. No heap, im2col image, or malloc.
#include <wasm_simd128.h>
typedef v128_t V;
#define F(x) wasm_f32x4_splat(x)
#define LD(x) wasm_v128_load(x)
#define ST(x,y) wasm_v128_store(x,y)
#define PLUS(x,y) wasm_f32x4_add(x,y)
#define MUL(x,y) wasm_f32x4_mul(x,y)
#define ZERO F(0)
#define TILE 64
typedef struct {
    int type, w,h,c, ow,oh,m, filter,stride,dilation, flags, reflect;
    float *out,*weight,*bias,*src[6];
    int first;
} Op;
static int min(int i,int j){return i<j?i:j;}
static int max(int i,int j){return i>j?i:j;}
static int mirror(int x,int size){return x<0?-x:x>=size?2*size-2-x:x;}
static float bigger(float a,float b){return a>b?a:b;}
static float relu(float x){return x<0?0:x;}

// 4 output channels by 8 spatial positions. Keep the order of the
// products fixed within 128-wide reductions regardless of thread count.
#define LOAD4(x) V x##0=ZERO,x##1=ZERO
#define MAC4(x,row) { V a=wasm_v128_load32_splat(wa+(row)*lda); \
  x##0=PLUS(x##0,MUL(a,b0)); x##1=PLUS(x##1,MUL(a,b1)); \
    }
#define SAVE4(x,row) { float* dst=cc+(row)*ldc; \
  if(add){x##0=PLUS(LD(dst),x##0); x##1=PLUS(LD(dst+4),x##1); \
  } \
  ST(dst,x##0);ST(dst+4,x##1);}
__attribute__((noinline)) static void product(const float *a, int lda, const float *p, int klen,
                           float *c,int ldc,int m,int n,int add) {
    for(int r=0;r<m;r+=4)for(int x=0;x<n;x+=8){
        const float *pb=p+x,*wa=a+r*lda;
        float *cc=c+r*ldc+x;
        LOAD4(t); LOAD4(u); LOAD4(v); LOAD4(w);
        for(int i=0;i<klen;i++,pb+=TILE,wa++){
            V b0=LD(pb),b1=LD(pb+4);
            MAC4(t,0);MAC4(u,1);MAC4(v,2);MAC4(w,3);
        }
        SAVE4(t,0); SAVE4(u,1); SAVE4(v,2); SAVE4(w,3);
    }
}
static inline void panel(const Op *o, float *p,int y,int x,int n,int k,int count){
    const int w=o->w,h=o->h,f=o->filter,s=o->stride,d=o->dilation;
    const int pad=f/2*d;
    for(int j=0;j<count;j++,p+=TILE){
        int i=k+j, ch=i/(f*f),u=i%f,v=(i/f)%f;
        int sy=y*s+v*d-pad, sx=x*s+u*d-pad;
        const float *row=ch<o->first?o->src[0]+ch*w*h:o->src[1]+(ch-o->first)*w*h;
        if((unsigned)sy>=(unsigned)h){
            if(!o->reflect){__builtin_memset(p,0,TILE*4);continue;}
            sy=mirror(sy,h);
        }
        row+=sy*w;
        if(sx>=0 && sx+(n-1)*s<w){
            if(s==1)__builtin_memcpy(p,row+sx,n*4);
            else for(int z=0;z<n;z++)p[z]=row[sx+2*z];
        }else{
            for(int z=0;z<n;z++){
                int t=sx+s*z;
                p[z]=(unsigned)t<(unsigned)w?row[t]:o->reflect?row[mirror(t,w)]:0;
            }
        }
    }
}
static void section(const Op *o,int tid,int threads,float *p,float *temp,int begin,int end){
    int w=o->ow,h=o->oh,m=o->m,size=w*h,K=o->c*o->filter*o->filter;
    if(!end)end=K;
    for(int y=tid;y<h;y+=threads)for(int x=0;x<w;x+=TILE){
        int n=min(TILE,w-x);
        for(int k=begin;k<end;k+=128){
            int q=min(128,end-k);
            panel(o,p,y,x,n,k-begin+begin%9,q);
            if(m==1){
                for(int j=0;j<n;j+=4){
                    V a=ZERO;
                    for(int z=0;z<q;z++)a=PLUS(a,MUL(F(o->weight[k+z]),LD(p+z*TILE+j)));
                    ST(temp+j,k!=begin?PLUS(a,LD(temp+j)):a);
                }
            }else product(o->weight+k,K,p,q,temp,TILE,m,n,k!=begin);
        }
        for(int r=0;r<m;r++){
            float *dst=o->out+r*size+y*w+x, *t=temp+r*TILE;
            float b=(end==K)?o->bias[r]:0;
            int z=0;
            for(;z+4<=n;z+=4){
                V a=LD(t+z);if(begin)a=PLUS(a,LD(dst+z));a=PLUS(a,F(b));
                ST(dst+z,o->flags==1&&end==K?wasm_f32x4_pmax(a,ZERO):a);
            }
            for(;z<n;z++)dst[z]=o->flags==1?relu(t[z]+b):t[z]+b+(begin?dst[z]:0);
        }
    }
}
static void transpose(const Op *o,int tid,int threads,float *p,float *temp){
    const int w=o->w,h=o->h,m=o->m,c=o->c,ow=w*2,size=w*h;
    for(int y=tid;y<h;y+=threads)for(int x=0;x<w;x+=TILE){
        int n=min(TILE,w-x);
        for(int parity=0;parity<4;parity++){
            int oy=y*2+parity/2,ox=x*2+parity%2;
            for(int dy=1-parity/2;dy<3;dy+=2)for(int dx=1-parity%2;dx<3;dx+=2){
                int sy=(oy+1-dy)/2,sx=(ox+1-dx)/2;
                int start=dy==(1-parity/2)&&dx==(1-parity%2);
                for(int k=0;k<c;k+=128){
                    for(int j=0;j<128;j++){
                        float *t=p+j*TILE;
                        if(sy>=h){__builtin_memset(t,0,TILE*4);continue;}
                        int len=min(n,w-sx);
                        __builtin_memcpy(t,o->src[0]+(k+j)*size+sy*w+sx,len*4);
                        if(len<n)t[len]=0;
                    }
                    product(o->weight+(dy*3+dx)*(m==16?64:m)*c+k,c,p,128,temp,TILE,m,n,!start||k!=0);
                }
            }
            for(int r=0;r<m;r++){
                float *dst=o->out+4*r*size+oy*ow+ox;
                for(int j=0;j<n;j++)dst[2*j]=temp[r*TILE+j]+o->bias[r];
            }
        }
    }
}
// The 7x7 output filter is reduced in groups of 128. A 16-channel
// strip can end part-way through a group. Keep that partial sum separate
// until the next strip to match the unsplit floating point order.
static void finish(const Op *o,int tid,int threads,float *p,int start){
    const int w=o->w,h=o->h;
    for(int y=tid;y<h;y+=threads)for(int x=0;x<w;x+=TILE){
        int n=min(TILE,w-x);
        float *dst=o->out+y*w+x, *carry=dst+w*h;
        for(int k=0;k<16*49;){
            int off=start*49+k,tail=off%128,q=min(128-tail,16*49-k);
            panel(o,p,y,x,n,k,q);
            for(int j=0;j<n;j+=4){
                V a=tail?LD(carry+j):ZERO;
                for(int z=0;z<q;z++)a=PLUS(a,MUL(F(o->weight[off+z]),LD(p+z*TILE+j)));
                if(tail+q==128||off+q==64*49){
                    if(off)a=PLUS(a,LD(dst+j));
                    if(off+q==64*49)a=PLUS(a,F(o->bias[0]));
                    ST(dst+j,a);
                }else ST(carry+j,a);
            }
            k+=q;
        }
    }
}
static float reduce(float *a,int n,float mean,int variance){
    float s=0;
    for(int i=0;i<n;i++){float t=a[i]-mean;s+=variance?t*t:t;}
    return s/n;
}
static void norm(const Op *o,int tid,int threads){
    const int n=o->ow*o->oh;
    for(int r=tid;r<o->m;r+=threads){
        float *a=o->out+r*n;
        float avg=reduce(a,n,0,0),var=reduce(a,n,avg,1);
        float scale=1.f/__builtin_sqrtf(var+1e-5f),delta=-avg*scale;
        for(int j=0;j<n;j+=4){
            V v=PLUS(MUL(LD(a+j),F(scale)),F(delta));
            ST(a+j,(o->flags&1)?wasm_f32x4_pmax(v,ZERO):v);
        }
    }
}
static void other(const Op *o,int tid,int threads){
    int w=o->w,h=o->h,ow=o->ow,oh=o->oh,size=ow*oh;
    for(int i=tid;i<o->m*oh;i+=threads){
        int c=i/oh,y=i%oh;
        float *a=o->src[0]+c*w*h,*dst=o->out+i*ow;
        if(o->type==4){
            float *b=o->src[1]+i*ow;
            for(int j=0;j<ow;j++)dst[j]=a[y*w+j]+b[j];
        }else if(o->type==2){
            for(int j=0;j<ow;j++){
                float *q=a+2*y*w+2*j;
                dst[j]=bigger(bigger(q[0],q[1]),bigger(q[w],q[w+1]));
            }
        }else if(o->type==3){
            float scale=(float)w/ow,sy=(y+.5f)*scale-.5f;
            int iy=(int)__builtin_floorf(sy);
            float v=sy-iy;
            const float *r0=a+max(0,iy)*w,*r1=a+min(h-1,iy+1)*w;
            for(int x=0;x<ow;x++){
                float sx=(x+.5f)*scale-.5f;
                int ix=(int)__builtin_floorf(sx),left=max(ix,0),right=min(ix+1,w-1);
                float u=sx-ix;
                dst[x]=r0[left]*(1-u)*(1-v)+r0[right]*u*(1-v)+r1[left]*(1-u)*v+r1[right]*u*v;
            }
        }else{
            for(int x=0;x<ow;x++){
                float total=0;
                for(int r=0;r<6;r++)total+=o->weight[r]*o->src[r][y*w+x];
                dst[x]=total+o->bias[0];
            }
        }
    }
}
static inline void sync(int *bar,int n){
#ifdef __wasm_atomics__
    int seq=__atomic_load_n(bar+1,__ATOMIC_SEQ_CST);
    if(__atomic_add_fetch(bar,1,__ATOMIC_SEQ_CST)==n){
        __atomic_store_n(bar,0,__ATOMIC_SEQ_CST);
        __atomic_fetch_add(bar+1,1,__ATOMIC_SEQ_CST);
        __builtin_wasm_memory_atomic_notify(bar+1,0x7fffffff);
    }else{
        while(__atomic_load_n(bar+1,__ATOMIC_SEQ_CST)==seq)
            if(__builtin_wasm_memory_atomic_wait32(bar+1,seq,10000000000LL)==2)__builtin_trap();
    }
#endif
}
__attribute__((export_name("run")))
void run(const Op *ops,int len,int tid,int n,int*bar,float *scratch){
    float *p=scratch+tid*24576,*temp=p+8192;
    for(int i=0;i<len;i++){
        const Op*o=ops+i;
        if(len==201 && i==163){
            // Stream the upsampled branch of the last decoder join.
            // Reserve 16 channels, not another 64 x 320 x 320 tensor.
            for(int k=0;k<1152;k+=128){
                int first=k/9;
                Op a=*o,b=o[1];
                if(first<64){
                    a.m=min(16,64-first);
                    a.src[0]+=first*a.w*a.h;
                    other(&a,tid,n);
                    sync(bar,n);
                    b.first=64-first;
                }else{
                    b.first=0;
                    b.src[1]+=(first-64)*b.w*b.h;
                }
                section(&b,tid,n,p,temp,k,k+128);
                sync(bar,n);
            }
            i++;
        }else if(len==15 && i==0){
            // Only the channels needed by this 128-term reduction, including
            // the one channel at either end that straddles two reductions.
            for(int k=0;k<576;k+=128){
                Op a=*o;
                int first=k/9;
                a.m=min(16,64-first);
                a.weight+=first*147;a.bias+=first;
                section(&a,tid,n,p,temp,0,0);
                sync(bar,n);norm(&a,tid,n);sync(bar,n);
                section(o+1,tid,n,p,temp,k,min(k+128,576));
                sync(bar,n);
            }
            norm(o+1,tid,n);i++;
        }else if(len==15 && i==13){
            for(int start=0;start<64;start+=16){
                Op a=*o;a.m=16;
                a.weight+=start*a.c;a.bias+=start;
                transpose(&a,tid,n,p,temp);
                sync(bar,n);norm(&a,tid,n);sync(bar,n);
                finish(o+1,tid,n,p,start);
                sync(bar,n);
            }
            i++;
        }else if(o->type==1)section(o,tid,n,p,temp,0,0);
        else if(o->type==5)transpose(o,tid,n,p,temp);
        else other(o,tid,n);
        if((o->flags&2)&&!(len==15 && (i==1||i==14))){sync(bar,n);norm(o,tid,n);}
        sync(bar,n);
    }
}

// Round at each pass exactly as in the Float32Array implementation.
__attribute__((export_name("blur")))
void blur(float *a,float *tmp,int w,int h,int rounds){
    for(int pass=0;pass<rounds;pass++){
        for(int y=0;y<h;y++){
            float *row=a+y*w;
            for(int x=0;x<w;x++)
                tmp[y*w+x]=((double)row[max(0,x-1)]+2.0*row[x]+row[min(w-1,x+1)])*.25;
        }
        for(int y=0;y<h;y++){
            float *above=tmp+max(0,y-1)*w, *below=tmp+min(h-1,y+1)*w;
            for(int x=0;x<w;x++)
                a[y*w+x]=((double)above[x]+2.0*tmp[y*w+x]+below[x])*.25;
        }
    }
}
