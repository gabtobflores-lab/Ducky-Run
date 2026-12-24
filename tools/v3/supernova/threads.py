# the threads of gas on a sphere of directions, unrolled as an octahedron (no seams but the fold, which is padded in the shader by clamping)
import numpy as np, numba as nb, sys, time
from PIL import Image
@nb.njit(inline='always')
def h(ix,iy,iz,s):
    n=(ix*374761393+iy*668265263+iz*1274126177+s*974711)&0xffffffff
    n=((n^(n>>13))*1274126177)&0xffffffff; return (n^(n>>16))&0xffffffff
G=np.array([[1,1,0],[-1,1,0],[1,-1,0],[-1,-1,0],[1,0,1],[-1,0,1],[1,0,-1],[-1,0,-1],[0,1,1],[0,-1,1],[0,1,-1],[0,-1,-1],[1,1,0],[-1,1,0],[0,-1,1],[0,-1,-1]],np.float64)
@nb.njit(inline='always')
def gn(x,y,z,s):
    ix=int(np.floor(x));iy=int(np.floor(y));iz=int(np.floor(z));fx=x-ix;fy=y-iy;fz=z-iz
    u=fx*fx*fx*(fx*(fx*6-15)+10);v=fy*fy*fy*(fy*(fy*6-15)+10);w=fz*fz*fz*(fz*(fz*6-15)+10);r=0.
    for a in range(2):
        for b in range(2):
            for c in range(2):
                g=G[h(ix+a,iy+b,iz+c,s)&15];d=g[0]*(fx-a)+g[1]*(fy-b)+g[2]*(fz-c)
                r+=d*(u if a else 1-u)*(v if b else 1-v)*(w if c else 1-w)
    return r
@nb.njit(inline='always')
def fbm(x,y,z,o,s):
    a=.5;r=0.
    for i in range(o): r+=a*gn(x,y,z,s+i);x=x*2.03+5.1;y=y*2.03-3.7;z=z*2.03+1.9;a*=.5
    return r
@nb.njit(inline='always')
def ridge(x,y,z,o,s,sharp):   # a net of threads, finer threads growing out of the thick ones
    a=1.;r=0.;w=1.;t=0.
    for i in range(o):
        n=1-abs(gn(x,y,z,s+i))*sharp
        if n<0:n=0.
        n=n*n*w;r+=a*n;t+=a;w=min(1.,n*1.9);x=x*2.07+3.3;y=y*2.07-1.1;z=z*2.07+7.7;a*=.62
    return r/t
@nb.njit(inline='always')
def wor(x,y,z,s):   # distance to the wall between two bubbles
    ix=int(np.floor(x));iy=int(np.floor(y));iz=int(np.floor(z));f1=9.;f2=9.
    for a in range(-1,2):
        for b in range(-1,2):
            for c in range(-1,2):
                q=h(ix+a,iy+b,iz+c,s);px=ix+a+(q&1023)/1023.;py=iy+b+((q>>10)&1023)/1023.;pz=iz+c+((q>>20)&1023)/1023.
                d=(px-x)**2+(py-y)**2+(pz-z)**2
                if d<f1:f2=f1;f1=d
                elif d<f2:f2=d
    return np.sqrt(f2)-np.sqrt(f1)
@nb.njit(parallel=True)
def run(N):
    O=np.zeros((N,N,4))
    for j in nb.prange(N):
        for i in range(N):
            x=(i+.5)/N*2-1;y=(j+.5)/N*2-1;z=1-abs(x)-abs(y)
            if z<0: ox=x;x=(1-abs(y))*(1 if ox>=0 else -1);y=(1-abs(ox))*(1 if y>=0 else -1)
            l=np.sqrt(x*x+y*y+z*z);x/=l;y/=l;z/=l
            wx=fbm(x*1.5+1,y*1.5,z*1.5,4,11);wy=fbm(x*1.5,y*1.5+7,z*1.5,4,21);wz=fbm(x*1.5,y*1.5,z*1.5+3,4,31)
            X=x+wx*.70;Y=y+wy*.70;Z=z+wz*.70
            vx=fbm(X*7+1,Y*7,Z*7,3,41);vy=fbm(X*7,Y*7+7,Z*7,3,51);vz=fbm(X*7,Y*7,Z*7+3,3,61)
            A=X+vx*.12;B=Y+vy*.12;C=Z+vz*.12
            c1=np.exp(-wor(A*1.75,B*1.75,C*1.75,71)*13.);c2=np.exp(-wor(A*4.1+4,B*4.1,C*4.1,72)*10.);c3=np.exp(-wor(A*10+4,B*10,C*10,73)*7.)
            r=ridge(A*1.5,B*1.5,C*1.5,7,81,2.5);env=fbm(x*1.3+9,y*1.3,z*1.3,3,91)*2.0+.45
            O[j,i,0]=(c1*.75+c2*.55*(.25+c1)+c3*.35*(.15+c2)+r*.55)*(.12+1.2*min(1.2,max(0.,env)))     # the net: walls of bubbles, torn into threads
            O[j,i,1]=ridge(A*3.0+3,B*3.0,C*3.0,7,111,2.8)*(.35+1.1*min(1.,max(0.,fbm(x*2.6,y*2.6+4,z*2.6,4,121)*1.8+.5)))  # hair: finer, loose
            O[j,i,2]=fbm(X*1.6+2,Y*1.6,Z*1.6,7,131)*1.5+.5                                                      # soft gas, and how far this part has flown
            O[j,i,3]=c2*.5+c3*.5
    return O
N=int(sys.argv[1]) if len(sys.argv)>1 else 1024
t=time.time();O=run(N);print(time.time()-t)
out=[]
for k in range(3):
    a=O[...,k];lo,hi=np.percentile(a,[1 if k<2 else .3,99.7]);a=np.clip((a-lo)/(hi-lo),0,1);out.append(a);print(k,lo,hi,a.mean())
im=np.stack(out,-1);Image.fromarray((im*255+.5).astype('uint8')).save('fil.png');Image.fromarray((im*255+.5).astype('uint8')).save('fil.webp',quality=82,method=6)
import os;print(os.path.getsize('fil.webp'))
