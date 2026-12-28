"""The sky over Doomsday: smoke of a burning city, as a real volume, lit from the horizon behind it. python3 sky.py out.npy [w h]"""
import numpy as np, sys, time
from numba import njit, prange
W,H=[int(x) for x in (sys.argv[2:4] or (500,400))]
N=96
def worley(n,c,seed):   # tiling: 1 at the points, 0 far from them
    r=np.random.RandomState(seed); P=(np.stack(np.meshgrid(*[np.arange(c)]*3,indexing='ij'),-1)+r.rand(c,c,c,3))/c
    from scipy.spatial import cKDTree
    t=cKDTree(P.reshape(-1,3)%1.,boxsize=1.); g=(np.stack(np.meshgrid(*[np.arange(n)]*3,indexing='ij'),-1)+.5)/n; d,_=t.query(g.reshape(-1,3),workers=4); return np.clip(1-d.reshape(n,n,n)*c/1.05,0,1)
def value(n,c,seed):
    r=np.random.RandomState(seed).rand(c,c,c); g=(np.arange(n)+.5)/n*c; i=np.floor(g).astype(int); f=g-i; f=f*f*(3-2*f); A=lambda k:r[np.ix_(*[(i+q)%c for q in k])]; o=0
    for a in (0,1):
        for b in (0,1):
            for d in (0,1): o=o+A((a,b,d))*(f if a else 1-f)[:,None,None]*(f if b else 1-f)[None,:,None]*(f if d else 1-f)[None,None,:]
    return o
NZ=np.stack([worley(N,4,1)*.62+worley(N,8,2)*.26+worley(N,16,3)*.12, worley(N,6,4)*.6+worley(N,12,5)*.27+worley(N,24,6)*.13, value(N,3,7)*.55+value(N,6,8)*.28+value(N,12,9)*.17],-1).astype('f4')
@njit(fastmath=True)
def smp(NZ,x,y,z,c):
    n=NZ.shape[0]; x=x*n-.5; y=y*n-.5; z=z*n-.5; i=int(np.floor(x)); j=int(np.floor(y)); k=int(np.floor(z)); u=x-i; v=y-j; w=z-k; i%=n; j%=n; k%=n; i1=(i+1)%n; j1=(j+1)%n; k1=(k+1)%n
    return ((NZ[i,j,k,c]*(1-u)+NZ[i1,j,k,c]*u)*(1-v)+(NZ[i,j1,k,c]*(1-u)+NZ[i1,j1,k,c]*u)*v)*(1-w)+((NZ[i,j,k1,c]*(1-u)+NZ[i1,j,k1,c]*u)*(1-v)+(NZ[i,j1,k1,c]*(1-u)+NZ[i1,j1,k1,c]*u)*v)*w
@njit(fastmath=True)
def ss(a,b,x):
    x=min(max((x-a)/(b-a),0.),1.); return x*x*(3-2*x)
PL=np.array([[-900.,3100.,130.,250.,.10,.05],[1250.,3600.,170.,300.,-.12,-.04],[-2300.,5200.,300.,420.,.16,.05],[330.,5200.,120.,260.,.20,0.]],'f8')   # columns of smoke: x, y, radius at the foot, how it widens, how it leans
BASE,TOP=1000.,3000.
@njit(fastmath=True)
def dens(NZ,PL,x,y,z,fine):
    if z<0. or z>TOP: return 0.
    wx=(smp(NZ,x/5200.+.3,y/5200.,z/5200.,2)-.5)*600.; wy=(smp(NZ,x/4100.+.7,y/4100.+.2,z/4100.,2)-.5)*600.; o=-1.
    if z<BASE*1.7:
        for p in range(PL.shape[0]):   # the columns
            q=z/1000.; cx=PL[p,0]+PL[p,4]*z+wx*q*.7; cy=PL[p,1]+PL[p,5]*z+wy*q*.4; R=PL[p,2]+PL[p,3]*q**1.2*(1.+1.6*ss(700.,1100.,z)); o=max(o,1.-np.sqrt((x-cx)**2+(y-cy)**2)/R)
        if o>-.6: o+=(smp(NZ,x/900.,y/900.,z/900.-.1,0)-.55)*1.5
    # the ceiling: it hangs in lumps, great ones and small ones
    big=smp(NZ,(x+wx)/4200.,(y+wy)/4200.+.31,z/5200.+.2,0); mid=smp(NZ,(x+wx)/1500.+.4,(y+wy)/1500.,z/1900.,0); sag=(big-.42)*1150.+(mid-.45)*430.
    o=max(o,min((z-(BASE+330.-sag))/420.,1.)*.9); gap=ss(.34,.50,smp(NZ,x/9000.+.2,y/7600.+.1,.3,2)*.7+big*.3); o-=(1.-gap)*1.1*ss(500.,1000.,z)
    if o<-.10: return 0.
    if fine: o-=(1.-smp(NZ,(x+wx)/560.,(y+wy)/560.,z/560.,1))*.42-.12+(1.-smp(NZ,x/190.,y/190.,z/190.,1))*.20-.06
    return min(max(o,0.)*4.,1.)
@njit(parallel=True,fastmath=True)
def march(NZ,PL,W,H,KEY):
    out=np.zeros((H,W,4),'f4'); EXT=1/95.
    for j in prange(H):
        y=.5-(j+.5)/H*.62
        for i in range(W):
            x=((i+.5)/W-.5)*.80; l=np.sqrt(x*x+.5625+(y+.10)**2); dx=x/l; dy=.75/l; dz=(y+.10)/l
            if dz<.004: dz=.004
            T=1.; r=0.; g=0.; b=0.; c=dx*KEY[0]+dy*KEY[1]+dz*KEY[2]; ph=.5+.55*max(c,0.)**6+.9*max(c,0.)**40; s=900.+40.*np.random.random(); far=min(14000.,TOP/dz)
            while s<far and T>.012:
                px=dx*s; py=dy*s; pz=dz*s; d=dens(NZ,PL,px,py,pz,True); h=20.+s*.009
                if d<=0.: s+=h*1.7; continue
                tk=0.; q=18.
                for k in range(8): tk+=dens(NZ,PL,px+KEY[0]*q,py+KEY[1]*q,pz+KEY[2]*q-q*.05,k<4)*q*.62; q*=1.62
                tk*=EXT; key=np.exp(-tk*.85)+.13*np.exp(-tk*.16)
                near=.07+.93*np.exp(-max(8200.-py,0.)/2300.-abs(px)/5200.)   # the fire is far away behind the city: overhead it is nearly night
                dn=dens(NZ,PL,px,py,pz-110.,True)+dens(NZ,PL,px,py,pz-330.,False)*2.; am=np.exp(-dn*.7); a=1.-np.exp(-d*h*EXT); k=T*a; L=key*ph*near*4.2; e=min(near*1.6,1.)
                r+=k*(L+.030*am); g+=k*(L*(.25+.17*e)+.040*am); b+=k*(L*(.045+.075*e)+.050*am); T*=1.-a; s+=h
            out[j,i,0]=r; out[j,i,1]=g; out[j,i,2]=b; out[j,i,3]=1.-T
    return out
KEL=np.radians(1.2); KEY=np.array([.03,np.cos(KEL),np.sin(KEL)])
if __name__=='__main__': t=time.time(); o=march(NZ,PL,W,H,KEY); np.save(sys.argv[1],o); print(time.time()-t,o.max((0,1)),o.mean((0,1)))
