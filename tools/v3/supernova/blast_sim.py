# the Supernova: the gas of the blast. python3 blast_sim.py 126 78 vol.npz 5 (about two minutes), then blast_pack.py
# the star's layers, thrown outward: a small fluid simulation in the blast's own (growing) space. Heavy inner layers push through the light gas ahead of them and tear into fingers and mushrooms (Rayleigh-Taylor), as in a real supernova
import numpy as np, sys, time
from scipy import fft
from scipy.ndimage import map_coordinates, gaussian_filter
N=int(sys.argv[1]) if len(sys.argv)>1 else 96; ST=int(sys.argv[2]) if len(sys.argv)>2 else 60; out=sys.argv[3] if len(sys.argv)>3 else 'vol.npz'
SV=[int(ST*.30),int(ST*.60),ST]; S=[]; rng=np.random.default_rng(int(sys.argv[4]) if len(sys.argv)>4 else 11); f32=np.float32
ax=(np.arange(N,dtype=f32)+.5)/N*2-1; Z,Y,X=np.meshgrid(ax,ax,ax,indexing='ij'); r=np.sqrt(X*X+Y*Y+Z*Z)+1e-5
k=fft.fftfreq(N)*N; KZ,KY,KX=np.meshgrid(k,k,fft.rfftfreq(N)*N,indexing='ij'); K2=KX**2+KY**2+KZ**2; K2[0,0,0]=1
def noise(lo,hi,p):
    w=rng.standard_normal((N,N,N)).astype(f32); F=fft.rfftn(w,workers=3); kk=np.sqrt(K2); F*=(kk>=lo)*(kk<=hi)*kk**(-p); a=fft.irfftn(F,s=(N,N,N),workers=3).astype(f32); return a/a.std()
n1=noise(1,4,1.); n2=noise(4,12,1.6); n3=noise(10,40,1.2)
rr=r*(1+.060*n1*np.clip(r*3,0,1)+.075*n2)+.014*n3
sm=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
rho=sm(.56,.50,rr)*sm(.10,.22,rr)*(1+.35*n2*.5)            # the heavy shell
lay=np.clip((rr-.12)/.42,0,1).astype(f32)                    # which layer of the star it came from
rho=rho.astype(f32); v=np.zeros((3,N,N,N),f32)
G=np.stack(np.meshgrid(*[np.arange(N,dtype=f32)]*3,indexing='ij'))
dirs=np.stack([Z,Y,X])/r; dt=.9; t0=time.time()
def adv(q,vel,o=1):
    c=G-dt*vel; return map_coordinates(q,c,order=1,mode='nearest')
def advM(q,vel):                                              # sharper: forward, back, and correct
    a=adv(q,vel); b=map_coordinates(a,G+dt*vel,order=1,mode='nearest'); c=a+.5*(q-b)
    from scipy.ndimage import minimum_filter,maximum_filter
    p=np.floor(np.clip(G-dt*vel,0,N-1.001)).astype(np.int32); mn=None
    for dz in (0,1):
        for dy in (0,1):
            for dx in (0,1):
                s=q[p[0]+dz,p[1]+dy,p[2]+dx]; mn=s if mn is None else np.minimum(mn,s); mx=s if dz+dy+dx==0 else np.maximum(mx,s)
    return np.clip(c,mn,mx)
for i in range(ST):
    f=1.15*np.exp(-i/ST*1.0); env=sm(1.02,.80,r)
    v+=dt*f*.085*(N/96)*(rho*(1-.35*sm(.5,.95,r)))[None]*dirs*env*(1+.30*(Y*.85+X*.45+Z*.2)**2/r**2)[None]
    w=np.stack(np.gradient(v[0])+np.gradient(v[1])+np.gradient(v[2])).reshape(3,3,N,N,N)   # keep the small eddies alive
    om=np.stack([w[1,2]-w[2,1],w[2,0]-w[0,2],w[0,1]-w[1,0]])*-1; m=np.sqrt((om**2).sum(0)); g=np.stack(np.gradient(m)); g/=np.sqrt((g**2).sum(0))+1e-4
    v+=dt*.10*np.cross(g,om,axis=0)
    F=[fft.rfftn(a,workers=3) for a in v]; D=(KZ*F[0]+KY*F[1]+KX*F[2])/K2
    v=np.stack([fft.irfftn(F[0]-KZ*D,s=(N,)*3,workers=3),fft.irfftn(F[1]-KY*D,s=(N,)*3,workers=3),fft.irfftn(F[2]-KX*D,s=(N,)*3,workers=3)]).astype(f32)*.992
    c=np.abs(v).max(); 
    if c>4: v*=4/c
    o=v.copy(); v=np.stack([adv(a,o) for a in o]); rho=advM(rho,o); lay=advM(lay,o)
    if i+1 in SV: S.append((rho.astype(np.float16),lay.astype(np.float16)))
    if i%10==9: print(i+1,round(time.time()-t0,1),'vmax',round(float(c),2),'mass',round(float(rho.sum()),0),flush=True)
np.savez_compressed(out,rho=S[-1][0],lay=S[-1][1],r0=S[0][0],l0=S[0][1],r1=S[1][0],l1=S[1][1])
