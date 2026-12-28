"""Dust, as a real fluid: thrown up by the falling pieces (fall.npz), rolling between the houses. python3 dust.py out_folder cell"""
import numpy as np, sys, math, time, os
from numba import njit, prange
import scipy.fft as sf
from scipy.ndimage import gaussian_filter as gf
OUT=sys.argv[1]; h=float(sys.argv[2]); os.makedirs(OUT,exist_ok=True)
X0,X1,Y0,Y1,Z1=-85.,115.,8.,330.,150.; nx,ny,nz=[sf.next_fast_len(int(q/h)) for q in (X1-X0,Y1-Y0,Z1)]; print(nx,ny,nz,nx*ny*nz)
# the houses
exec(open('../dmg.py').read().split('TWB')[0]); B=[]
def building(x,y,nx_,ny_,nf,seed,style='curtain',cuts=(),bites=(),bay=3.9,fh=3.8,yaw=0.,lean=(0,0),**k): B.append((x,y,nx_*bay,ny_*bay,nf*fh,seed,cuts,bites,lean))
WHAT='street'; FIRES=[]; G_={}
for q in 'tank pile bus car lamp signal cable'.split(): globals()[q]=lambda *a,**k:None
exec(open('../plan.py').read())
gx=X0+(np.arange(nx)+.5)*h; gy=Y0+(np.arange(ny)+.5)*h; gz=(np.arange(nz)+.5)*h; S=np.zeros((nx,ny,nz),bool)
for (x,y,w,d,H,seed,cuts,bites,lean) in B:
    P=np.stack(np.meshgrid(gx-x,gy-y,gz,indexing='ij'),-1); q=P.copy(); q[...,0]-=P[...,2]*lean[0]; q[...,1]-=P[...,2]*lean[1]; m=(abs(q[...,0])<w/2)&(abs(q[...,1])<d/2)&(q[...,2]<H); i=np.where(m); S[i]|=Dmg(w,d,H,seed,list(cuts),list(bites))(q[i])>0
np.save(OUT+'/solid.npy',S); fl=(~S).astype('f4')
@njit(parallel=True,fastmath=True)
def adv(q,u,v,w,k):   # carry a field along (semi-Lagrangian)
    nx,ny,nz=q.shape; o=np.empty_like(q)
    for i in prange(nx):
        for j in range(ny):
            for l in range(nz):
                x=min(max(i-k*u[i,j,l],0.),nx-1.001); y=min(max(j-k*v[i,j,l],0.),ny-1.001); z=min(max(l-k*w[i,j,l],0.),nz-1.001); a=int(x); b=int(y); c=int(z); f=x-a; g=y-b; e=z-c
                o[i,j,l]=((q[a,b,c]*(1-f)+q[a+1,b,c]*f)*(1-g)+(q[a,b+1,c]*(1-f)+q[a+1,b+1,c]*f)*g)*(1-e)+((q[a,b,c+1]*(1-f)+q[a+1,b,c+1]*f)*(1-g)+(q[a,b+1,c+1]*(1-f)+q[a+1,b+1,c+1]*f)*g)*e
    return o
@njit(parallel=True,fastmath=True)
def fixup(q,a,b,u,v,w,k):   # MacCormack keeps the curls sharp; never past what was there before
    nx,ny,nz=q.shape; o=np.empty_like(q)
    for i in prange(nx):
        for j in range(ny):
            for l in range(nz):
                x=min(max(i-k*u[i,j,l],0.),nx-1.001); y=min(max(j-k*v[i,j,l],0.),ny-1.001); z=min(max(l-k*w[i,j,l],0.),nz-1.001); A=int(x); B=int(y); C=int(z); lo=1e9; hi=-1e9
                for d in range(8): e=q[A+(d&1),B+((d>>1)&1),C+(d>>2)]; lo=min(lo,e); hi=max(hi,e)
                o[i,j,l]=min(max(a[i,j,l]+.5*(q[i,j,l]-b[i,j,l]),lo),hi)
    return o
def mac(q,u,v,w,k): a=adv(q,u,v,w,k); return fixup(q,a,adv(a,u,v,w,-k),u,v,w,k)
kx,ky=[2*np.cos(2*np.pi*np.fft.fftfreq(n))-2 for n in (nx,ny)]; kz=2*np.cos(np.pi*np.arange(nz)/nz)-2; lam=(kx[:,None,None]+ky[None,:,None]+kz[None,None,:]).astype('f4'); lam[0,0,0]=1
def project(u,v,w,src):
    d=np.empty_like(u); d[:]=.5*(np.roll(u,-1,0)-np.roll(u,1,0)+np.roll(v,-1,1)-np.roll(v,1,1)); w2=np.pad(w,((0,0),(0,0),(1,1)),mode='edge'); w2[:,:,0]=-w[:,:,0]; d+=.5*(w2[:,:,2:]-w2[:,:,:-2])-src; d-=d.mean(); q=sf.dct(d,type=2,axis=2,workers=4); q=sf.fft2(q,axes=(0,1),workers=4); q/=lam; q[0,0,0]=0; p=sf.idct(sf.ifft2(q,axes=(0,1),workers=4).real.astype('f4'),type=2,axis=2,workers=4)
    u-=.5*(np.roll(p,-1,0)-np.roll(p,1,0)); v-=.5*(np.roll(p,-1,1)-np.roll(p,1,1)); p2=np.pad(p,((0,0),(0,0),(1,1)),mode='edge'); w-=.5*(p2[:,:,2:]-p2[:,:,:-2])
@njit(parallel=True,fastmath=True)
def curl(u,v,w,rho,eps,dt,h):   # gives back the small whirls the grid swallows
    nx,ny,nz=u.shape; ox=np.zeros_like(u); oy=np.zeros_like(u); oz=np.zeros_like(u); m=np.zeros_like(u)
    for i in prange(1,nx-1):
        for j in range(1,ny-1):
            for l in range(1,nz-1):
                a=(w[i,j+1,l]-w[i,j-1,l]-v[i,j,l+1]+v[i,j,l-1])*.5/h; b=(u[i,j,l+1]-u[i,j,l-1]-w[i+1,j,l]+w[i-1,j,l])*.5/h; c=(v[i+1,j,l]-v[i-1,j,l]-u[i,j+1,l]+u[i,j-1,l])*.5/h; ox[i,j,l]=a; oy[i,j,l]=b; oz[i,j,l]=c; m[i,j,l]=math.sqrt(a*a+b*b+c*c)
    for i in prange(2,nx-2):
        for j in range(2,ny-2):
            for l in range(2,nz-2):
                if rho[i,j,l]<.004: continue
                a=m[i+1,j,l]-m[i-1,j,l]; b=m[i,j+1,l]-m[i,j-1,l]; c=m[i,j,l+1]-m[i,j,l-1]; s=eps*h*dt/(math.sqrt(a*a+b*b+c*c)+1e-3)
                u[i,j,l]+=s*(b*oz[i,j,l]-c*oy[i,j,l]); v[i,j,l]+=s*(c*ox[i,j,l]-a*oz[i,j,l]); w[i,j,l]+=s*(a*oy[i,j,l]-b*ox[i,j,l])
z=np.load('fall.npz'); FO,FT0,FFPS=z['out'],float(z['T0']),float(z['FPS']); ev=z['ev']; ev=ev[np.argsort(ev[:,0])]
rng=np.random.RandomState(3); u,v,w,r,tm=[np.zeros((nx,ny,nz),'f4') for _ in range(5)]; dt=1/20.; T=7.55; TE=20.6; FR=np.r_[np.arange(7.8,12.6,.30),np.arange(12.6,17.2,.22),np.arange(17.2,20.5,.45)]; np.save(OUT+'/times.npy',FR); fi=0; t0=time.time(); step=0
Lx,Ly=X0,Y0
def idx(p): return ((p-[X0,Y0,0])/h).astype(int)
def inside(i): return ((i>=0)&(i<[nx,ny,nz])).all(1)
def add(F,i,val): np.add.at(F,(i[:,0],i[:,1],i[:,2]),val)
PUF,BUO,GRW,PSH=[float(q) for q in (sys.argv[3:7] or (7,4,2.5,9))]; src=np.zeros_like(u)
while T<TE:
    src*=math.exp(-dt/.45); inj=np.zeros_like(u)
    a=(T-FT0)*FFPS; k=int(np.clip(a,0,len(FO)-2)); mv=T<FT0+(len(FO)-2)/FFPS; Pn=FO[k]+(FO[k+1]-FO[k])*min(max(a-k,0),1); Vn=(FO[k+1]-FO[k])*FFPS if mv else np.zeros_like(Pn)
    i=idx(Pn); ok=inside(i)&(np.linalg.norm(Vn,axis=1)>2)
    if ok.any():   # the pieces drag the air along
        c=np.zeros_like(u); add(c,i[ok],1.); mm=c>0
        for F,q in ((u,0),(v,1),(w,2)): s=np.zeros_like(u); add(s,i[ok],Vn[ok,q].astype('f4')); F[mm]+=(s[mm]/c[mm]-F[mm])*.45
        j=rng.rand(len(Pn))<.05; sel=ok&j; add(inj,i[sel],.16*GRW*(27/h**3)); 
    e=ev[(ev[:,0]>=T-dt)&(ev[:,0]<T)]   # what snaps and what strikes the ground throws dust
    if len(e):
        g=e[:,7]>.5; q=e[:,1:4]+rng.normal(size=(len(e),3))*2.2; i=idx(q); m=inside(i); amt=np.where(g,.80,.30)*GRW*(27/h**3); add(inj,i[m],amt[m].astype('f4')); add(tm,i[m],(.5*amt[m]).astype('f4'))
        g&=m
        if g.any(): d=rng.normal(size=(g.sum(),2)); d/=np.linalg.norm(d,axis=1)[:,None]; sp=np.minimum(np.abs(e[g,6]),45.)*(.9+.8*rng.rand(g.sum())); add(u,i[g],(d[:,0]*sp).astype('f4')); add(v,i[g],(d[:,1]*sp-.35*sp).astype('f4')); add(w,i[g],(sp*.55).astype('f4')); np.clip(u,-60,60,u); np.clip(v,-60,60,v); np.clip(w,-60,60,w)
    inj=gf(inj,1.5); r+=inj; tm+=inj*.4; src+=PUF*np.minimum(inj,.6)*np.exp(-r*.25)
    if 7.6<T<8.1: x,y=[q[None] if 0 else q for q in np.meshgrid(gx,gy,indexing='ij')]; b=np.exp(-(((x-5)/11)**2+((y-243)/10)**2)); r[:,:,:int(16/h)]+=(b[...,None]*dt*2.6).astype('f4'); u[:,:,:int(16/h)]+=((x-2)*b*dt*2.6)[...,None].astype('f4'); v[:,:,:int(16/h)]+=((y-252)*b*dt*4)[...,None].astype('f4'); w[:,:,:int(14/h)]+=(b*dt*30)[...,None].astype('f4')   # the strike at its foot
    w+=dt*(np.minimum(tm,1.5)*BUO*2.-np.minimum(r,2.)*1.2); v-=dt*(1.5+PSH*(1. if 13.<T<17. else 0.))*np.minimum(r,1.)   # warm dust climbs, heavy dust runs down the street
    curl(u,v,w,r,.42,dt,h)
    for F in (u,v,w): F*=fl
    project(u,v,w,src*h)
    for F in (u,v,w): F*=fl; F*=1-.10*dt
    k=dt/h; u,v,w,r2,tm2=[adv(q,u,v,w,k) for q in (u,v,w)]+[mac(r,u,v,w,k),adv(tm,u,v,w,k)]; r=np.maximum(r2,0)*fl*(1-.045*dt); tm=tm2*(1-.35*dt); r[:3]=0; r[-3:]=0; r[:,-3:]=0
    T+=dt; step+=1
    if fi<len(FR) and T>=FR[fi]-1e-6: np.savez(OUT+'/d%02d.npz'%fi,r=r.astype('f2'),v=np.stack([u,v,w],-1)[::3,::3,::3].astype('f2'),T=T); fi+=1
    if step%60==0: print('%.2f'%T,'%.0fs'%(time.time()-t0),'max',r.max(),'sum',r.sum()*h**3,'vmax',abs(v).max(),flush=True)
