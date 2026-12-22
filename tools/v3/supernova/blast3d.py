# Supernova blast as film studios make one: thin luminous sheets of gas, sampled by tens of millions of points, thrown outward and folded by a swirling (divergence-free) flow.
# Where a sheet is seen edge-on its light piles up into a filament, as in the Veil Nebula. python3 blast3d.py <N millions> <res> <keys> <out dir> : every key frame in one pass, with the way each part of the gas moves to the next
import numpy as np, numba as nb, sys, time
from PIL import Image
G=96
def field(seed,smooth):
    r=np.random.default_rng(seed); k=np.fft.fftfreq(G)*G; kx,ky,kz=np.meshgrid(k,k,k,indexing='ij'); k2=kx*kx+ky*ky+kz*kz
    filt=np.exp(-k2/(2*smooth**2)); A=[np.fft.fftn(r.standard_normal((G,G,G)))*filt for _ in range(3)]
    c=[1j*(ky*A[2]-kz*A[1]),1j*(kz*A[0]-kx*A[2]),1j*(kx*A[1]-ky*A[0])]; v=np.stack([np.fft.ifftn(q).real for q in c],-1); return (v/np.sqrt((v**2).sum(-1).mean())).astype(np.float32)
def scalar(seed,smooth):
    r=np.random.default_rng(seed); k=np.fft.fftfreq(G)*G; kx,ky,kz=np.meshgrid(k,k,k,indexing='ij'); f=np.fft.ifftn(np.fft.fftn(r.standard_normal((G,G,G)))*np.exp(-(kx*kx+ky*ky+kz*kz)/(2*smooth**2))).real; return (f/f.std()).astype(np.float32)
@nb.njit(fastmath=True,inline='always')
def idx(x):
    i=np.floor(x); f=x-i; j=int(i)%G; return j,(j+1)%G,f
@nb.njit(fastmath=True,inline='always')
def s3(F,x,y,z):
    a,a1,f=idx(x*G);b,b1,g=idx(y*G);c,c1,h=idx(z*G)
    return ((F[a,b,c]*(1-h)+F[a,b,c1]*h)*(1-g)+(F[a,b1,c]*(1-h)+F[a,b1,c1]*h)*g)*(1-f)+((F[a1,b,c]*(1-h)+F[a1,b,c1]*h)*(1-g)+(F[a1,b1,c]*(1-h)+F[a1,b1,c1]*h)*g)*f
@nb.njit(fastmath=True,inline='always')
def v3(F,x,y,z):
    a,a1,f=idx(x*G);b,b1,g=idx(y*G);c,c1,h=idx(z*G); w0=(1-f)*(1-g)*(1-h);w1=(1-f)*(1-g)*h;w2=(1-f)*g*(1-h);w3=(1-f)*g*h;w4=f*(1-g)*(1-h);w5=f*(1-g)*h;w6=f*g*(1-h);w7=f*g*h
    p,q,r,s,t,u,v,w=F[a,b,c],F[a,b,c1],F[a,b1,c],F[a,b1,c1],F[a1,b,c],F[a1,b,c1],F[a1,b1,c],F[a1,b1,c1]
    return (p[0]*w0+q[0]*w1+r[0]*w2+s[0]*w3+t[0]*w4+u[0]*w5+v[0]*w6+w[0]*w7,p[1]*w0+q[1]*w1+r[1]*w2+s[1]*w3+t[1]*w4+u[1]*w5+v[1]*w6+w[1]*w7,p[2]*w0+q[2]*w1+r[2]*w2+s[2]*w3+t[2]*w4+u[2]*w5+v[2]*w6+w[2]*w7)
GA=2.399963229728653; HALF=1.16; CAM=4.2; MV=64
@nb.njit(parallel=True,fastmath=True)
def sheet(N,off,F1,F2,F3,S1,S2,par,Ts,rots,RES,TH,SUB,skip):
    r0,lump,fing,a1,a2,a3,so,thick,patch,cs,emi=par; K=len(Ts); out=np.zeros((TH,K,RES,RES,3),np.float32); mf=np.zeros((TH,K,MV,MV,3),np.float64); mb=np.zeros((TH,K,MV,MV,3),np.float64); ct,st=np.cos(.42),np.sin(.42)
    for th in nb.prange(TH):
        O=out[th];MF=mf[th];MB=mb[th]
        for i in range(th+skip*TH,N,TH):
            z=1-2*(i+.5)/N; q=np.sqrt(max(0.,1-z*z)); a=GA*i+off; dx=q*np.cos(a);dy=q*np.sin(a);dz=z; j=((i*0.7548776662466927+off)%1.)-.5
            e0=.5+.5*np.tanh(1.5*(s3(S1,dx*.24+.5+so,dy*.24,dz*.24+.2+so)*patch+(1-patch)*1.2+.45*s3(S2,dx*.30+so*1.3,dy*.30,dz*.30+so)*patch)); e0=e0*e0*e0*1.35*emi
            if e0<.004*emi: continue
            n1=s3(S1,dx*.16+so,dy*.16+so*.7,dz*.16+.3); fg=max(0.,s3(S2,dx*.62+so*.4,dy*.62+.21,dz*.62+so*.9)); fg=fg*fg*.55-.25; r=r0*(1+lump*n1)+thick*j
            m=.5+.5*np.tanh(1.3*s3(S1,dx*.2+so*2,dy*.2+.4,dz*.2)); x,y,zz=dx*r,dy*r,dz*r; T=0.; pu=pv=0.; pe=0.
            for k in range(K):
                n=SUB*3 if k==0 else SUB; h=(Ts[k]-T)/n; T=Ts[k]
                for _ in range(n):
                    u=v3(F1,x*.17+so,y*.17+.13,zz*.17+so*.5); v=v3(F2,x*.42+.37,y*.42+so,zz*.42); w=v3(F3,x*1.05+so,y*1.05,zz*1.05+.61); g=fing*fg
                    x+=h*(a1*u[0]+a2*v[0]+a3*w[0]+g*dx); y+=h*(a1*u[1]+a2*v[1]+a3*w[1]+g*dy); zz+=h*(a1*u[2]+a2*v[2]+a3*w[2]+g*dz)
                X,Y,Z=x,y,zz; R=np.sqrt(X*X+Y*Y+Z*Z)
                if cs<1.5 and R>.80: q2=(.80+.20*np.tanh((R-.80)/.20))/R; X*=q2;Y*=q2;Z*=q2;R*=q2
                cr,sr=np.cos(rots[k]),np.sin(rots[k]); X1=X*cr+Z*sr; Z1=-X*sr+Z*cr; Y1=Y*ct-Z1*st; Z1=Y*st+Z1*ct; pz=CAM/(CAM-Z1); U=X1*pz/HALF*.5+.5; V=-Y1*pz/HALF*.5+.5
                e=e0*(.16+.84*(.5+.5*np.tanh(Z1*2.6+.25)))
                if cs<.5: kk=min(1.,max(0.,(R-.62)/.36)); m2=m*(1-.75*kk); cR=1.; cG=.13+.47*m2+.03*(1-kk); cB=.055+.13*m2+.09*(1-m)*(1-kk)
                elif cs<1.5: kk=min(1.,R/.55); q3=m*.45+kk*.55; cR=.92-.80*q3; cG=.14+.16*q3; cB=.42+.52*q3
                else: cR=.20; cG=.46; cB=1.
                if k>0:
                    dU,dV=U-pu,V-pv; ia,ib=int(pu*MV),int(pv*MV)
                    if 0<=ia<MV and 0<=ib<MV: MF[k-1,ib,ia,0]+=pe*dU; MF[k-1,ib,ia,1]+=pe*dV; MF[k-1,ib,ia,2]+=pe
                    ia,ib=int(U*MV),int(V*MV)
                    if 0<=ia<MV and 0<=ib<MV: MB[k,ib,ia,0]+=e*dU; MB[k,ib,ia,1]+=e*dV; MB[k,ib,ia,2]+=e
                pu,pv,pe=U,V,e
                sx=U*RES-.5;sy=V*RES-.5;ix=int(np.floor(sx));iy=int(np.floor(sy))
                if ix<0 or iy<0 or ix>=RES-1 or iy>=RES-1: continue
                fz=sx-ix;gz=sy-iy
                for q4 in range(4):
                    jx=ix+(q4&1);jy=iy+(q4>>1);ww=e*(fz if q4&1 else 1-fz)*(gz if q4>>1 else 1-gz); O[k,jy,jx,0]+=ww*cR;O[k,jy,jx,1]+=ww*cG;O[k,jy,jx,2]+=ww*cB
    return out,mf,mb
F1,F2,F3=field(1,3.2),field(2,4.2),field(3,5.5); S1,S2=scalar(4,3.0),scalar(5,4.5)
LAY=[ # r0 lump finger a1 a2 a3 seed thick patch colour light
 (.76,.09,.20,.13,.12,.052,.11,.003,1.15,0,1.15),(.64,.12,.18,.15,.14,.060,.47,.003,1.25,0,.85),(.87,.05,.10,.09,.08,.040,.71,.002,1.35,0,1.0),(.42,.18,.16,.17,.17,.065,.83,.004,1.15,1,.60),(.24,.25,.10,.14,.14,.055,.29,.02,.9,1,.30),(1.03,.010,.0,.028,.030,.016,.6,.001,1.4,2,.42)]
if __name__=='__main__':
    import os
    N=int(float(sys.argv[1])*1e6);RES=int(sys.argv[2]);K=int(sys.argv[3]);D=sys.argv[4];os.makedirs(D,exist_ok=True); t0=time.time()
    Ts=.12+np.arange(K)*float(os.environ.get('DT','.062')); rots=np.arange(K)*float(os.environ.get('DR','.030'))-.25
    A=np.zeros((K,RES,RES,3),np.float32);MF=np.zeros((K,MV,MV,3));MB=np.zeros((K,MV,MV,3))
    for li,L in enumerate(LAY):
        n=int(N*(1.2 if li<3 else .7)); o,f,b=sheet(n,li*1.7,F1,F2,F3,S1,S2,np.array(L),Ts,rots,RES,4,3,0); A+=o.sum(0)*np.float32(RES*RES/n*(1.5/HALF)**2*.6); MF+=f.sum(0)/n; MB+=b.sum(0)/n; print('sheet',li,round(time.time()-t0,1),'s',flush=True)
    np.savez(D+'/raw.npz',A=A.astype(np.float16),MF=MF.astype(np.float32),MB=MB.astype(np.float32),Ts=Ts)
