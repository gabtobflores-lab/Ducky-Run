"""The last tower's fall, worked out as real pieces: every bay of every storey is a body tied to its neighbours; ties bend, stretch and snap. python3 fall.py out.npz"""
import numpy as np, math, sys, time
from numba import njit
from scipy.ndimage import gaussian_filter as gf
NX,NY,NF,BAY,FH=7,7,47,3.6,3.8; YAW=math.radians(33); TX,TY=-3.,252.; G=9.81*1.45
exec(open('../dmg.py').read())
rng=np.random.RandomState(5)
ix,iy,iz=[q.ravel() for q in np.meshgrid(np.arange(NX),np.arange(NY),np.arange(NF),indexing='ij')]; L=np.stack([(ix+.5)*BAY-NX*BAY/2,(iy+.5)*BAY-NY*BAY/2,(iz+.5)*FH],-1).astype(float)
D=Dmg(NX*BAY,NY*BAY,NF*FH,301,TWC,TWB); ok=D(L)>.2; ID=-np.ones((NX,NY,NF),int); ID[ix[ok],iy[ok],iz[ok]]=np.arange(ok.sum()); L=L[ok]; cell=np.stack([ix,iy,iz],-1)[ok]; n=len(L); c,s=math.cos(YAW),math.sin(YAW)
W=lambda q: np.stack([TX+q[...,0]*c-q[...,1]*s,TY+q[...,0]*s+q[...,1]*c,q[...,2]],-1); X0=W(L)
A,B=[],[]
for d in [(1,0,0),(0,1,0),(0,0,1),(1,1,0),(1,-1,0),(1,0,1),(1,0,-1),(0,1,1),(0,1,-1),(1,1,1),(1,1,-1),(1,-1,1),(-1,1,1)]:
    q=cell+d; m=((q>=0)&(q<[NX,NY,NF])).all(1); j=np.full(n,-1); j[m]=ID[q[m,0],q[m,1],q[m,2]]; k=j>=0; A.append(np.where(k)[0]); B.append(j[k])
A=np.concatenate(A); B=np.concatenate(B); R0=np.linalg.norm(X0[A]-X0[B],axis=1); mid=(X0[A]+X0[B])/2; ml=(L[A]+L[B])/2
# how much each tie bears: concrete varies, and there are weak storeys where the fires were
soft=gf(rng.rand(NX,NY,NF),1.2,mode='nearest'); soft=(soft-soft.min())/np.ptp(soft); st=.45+1.1*soft[cell[A][:,0],cell[A][:,1],cell[A][:,2]]
for z,w,q in ((58,5.,0.),(101,6.,float(sys.argv[7]) if len(sys.argv)>7 else .4)): st*=1-q*np.exp(-((ml[:,2]-z)/w)**2)
diag=np.array([1.]*len(A)); diag[np.concatenate([np.full(len(q),i) for i,q in enumerate([])]).astype(int) if False else []]=1
PRM=[float(q) for q in (sys.argv[2:] or '3.2 2.6 -4.5 15 1.0'.split())]; hinge=np.exp(-np.maximum(ml[:,2]-22,0)/16)*np.clip((3-((mid[:,0]-TX)))/8,0,1); brk=1-(float(sys.argv[9]) if len(sys.argv)>9 else 0.)*np.exp(-((ml[:,2]-101)/5.)**2); ET,EC=.030*st*PRM[4]*(1+PRM[0]*hinge)*brk,.075*st*PRM[4]*(1+PRM[1]*hinge)
@njit(fastmath=True)
def run(X,V,A,B,R0,ET,EC,live,T0,T1,dt,every,K,C,G,zfoot,cut,cutT,out,outA,ev,W0):
    n=len(X); F=np.zeros_like(X); nb=len(A); step=0; fr=0; ne=0; T=T0; hx=4.2; tot=np.zeros(n); left=np.zeros(n)
    for b in range(nb): tot[A[b]]+=1; tot[B[b]]+=1
    while T<T1:
        F[:]=0.; F[:,2]=-G
        for b in range(nb):
            if live[b]==0: continue
            if T>cutT[b]: live[b]=0; continue
            i,j=A[b],B[b]; dx=X[j,0]-X[i,0]; dy=X[j,1]-X[i,1]; dz=X[j,2]-X[i,2]; d=math.sqrt(dx*dx+dy*dy+dz*dz)+1e-9; e=(d-R0[b])/R0[b]
            if e>ET[b] or e<-EC[b]:
                live[b]=0
                if ne<len(ev): ev[ne,0]=T; ev[ne,1]=(X[i,0]+X[j,0])/2; ev[ne,2]=(X[i,1]+X[j,1])/2; ev[ne,3]=(X[i,2]+X[j,2])/2; ev[ne,4]=(V[i,0]+V[j,0])/2; ev[ne,5]=(V[i,1]+V[j,1])/2; ev[ne,6]=(V[i,2]+V[j,2])/2; ev[ne,7]=0; ne+=1
                continue
            ux,uy,uz=dx/d,dy/d,dz/d; rv=(V[j,0]-V[i,0])*ux+(V[j,1]-V[i,1])*uy+(V[j,2]-V[i,2])*uz; f=K*e+C*rv; F[i,0]+=f*ux; F[i,1]+=f*uy; F[i,2]+=f*uz; F[j,0]-=f*ux; F[j,1]-=f*uy; F[j,2]-=f*uz
        if step%4==0:   # who is near whom, for pieces that are no longer tied
            head={}; nxt=np.full(n,-1)
            for i in range(n):
                k=(int(math.floor(X[i,0]/hx)),int(math.floor(X[i,1]/hx)),int(math.floor(X[i,2]/hx)))
                if k in head: nxt[i]=head[k]
                head[k]=i
        for i in range(n):
            if left[i]>.72 : continue
            a,b_,c=int(math.floor(X[i,0]/hx)),int(math.floor(X[i,1]/hx)),int(math.floor(X[i,2]/hx))
            for p in range(-1,2):
                for q in range(-1,2):
                    for r in range(-1,2):
                        k=(a+p,b_+q,c+r)
                        if k not in head: continue
                        j=head[k]
                        while j>=0:
                            if j!=i:
                                dx=X[j,0]-X[i,0]; dy=X[j,1]-X[i,1]; dz=X[j,2]-X[i,2]; d=math.sqrt(dx*dx+dy*dy+dz*dz)+1e-6
                                if d<3.1:
                                    e=(3.1-d)/3.1; ux,uy,uz=dx/d,dy/d,dz/d; rv=(V[j,0]-V[i,0])*ux+(V[j,1]-V[i,1])*uy+(V[j,2]-V[i,2])*uz; f=min(K*.30*e-6.*min(rv,0.),900.); F[i,0]-=f*ux*.5; F[i,1]-=f*uy*.5; F[i,2]-=f*uz*.5; F[j,0]+=f*ux*.5; F[j,1]+=f*uy*.5; F[j,2]+=f*uz*.5
                            j=nxt[j]
        for i in range(n):
            if X[i,2]<zfoot[i]:   # the ground: it gives nothing back
                if V[i,2]<-7. and ne<len(ev): ev[ne,0]=T; ev[ne,1]=X[i,0]; ev[ne,2]=X[i,1]; ev[ne,3]=X[i,2]; ev[ne,4]=V[i,0]; ev[ne,5]=V[i,1]; ev[ne,6]=V[i,2]; ev[ne,7]=1; ne+=1
                F[i,2]+=K*.25*(zfoot[i]-X[i,2])-18.*V[i,2]; F[i,0]-=9.*V[i,0]; F[i,1]-=9.*V[i,1]
            for a in range(3): V[i,a]+=dt*(F[i,a]-.02*V[i,a])
            if T>13.95:
                if V[i,2]>0.: V[i,2]*=.985
                V[i,0]*=.9988; V[i,1]*=.9988
            for a in range(3): X[i,a]+=dt*V[i,a]
        if step%every==0 or step%4==0:
            left[:]=0.
            for b in range(nb):
                if live[b]: left[A[b]]+=1; left[B[b]]+=1
            for i in range(n): left[i]/=max(tot[i],1.)
        if step%every==0 and fr<len(out): out[fr]=X; outA[fr]=left; fr+=1
        T+=dt; step+=1
    return fr,ne
FPS=12; T0,T1=7.5,17.1; SUB=190; dt=1/FPS/SUB; every=SUB
c0=float(sys.argv[8]) if len(sys.argv)>8 else 820.; K=(c0/3.7)**2*3.7*.20; C=2*.10*(c0/3.7)*.35
base=X0[:,2]<FH*1.01; zfoot=np.where(base,X0[:,2],1.7)
# the strike tears the right-hand foot away, and what is left cannot carry it
wx=(mid[:,0]-TX)*1.+(mid[:,1]-TY)*-.25; cutT=np.full(len(A),99.); low=mid[:,2]<34; edge=wx>PRM[2]; blast=edge&(mid[:,2]>3)&(mid[:,2]<3+(PRM[3]-3)*np.clip((wx-PRM[2])/9,.2,1)); cutT[blast]=7.6+.10*rng.rand(blast.sum())+np.clip(9-wx[blast],0,20)*.045
# cracks that run through it on the way down, slanting and ragged, and pieces that come loose
CR=[(103.,.55,10.15,.75),(62.,-.45,11.35,.55),(140.,-.35,11.0,.5)] if len(sys.argv)<=10 else eval(sys.argv[10])
nn=gf(rng.rand(NX,NY,NF),.9,mode='nearest'); nn=(nn-nn.mean())/nn.std(); ax=(X0[:,0]-TX)
for z0,sl,t0,du in CR:
    side=X0[:,2]+sl*ax*1.+2.6*nn[cell[:,0],cell[:,1],cell[:,2]]>z0; m=side[A]!=side[B]; u=np.clip((mid[m,0]-TX+13)/26,0,1); cutT[m]=np.minimum(cutT[m],t0+du*u)
for i in range(70):
    o=rng.randint(n); 
    if not ((cell[o,:2]==0)|(cell[o,:2]==6)).any(): continue
    rad=3.+5.*rng.rand()**2; near=np.linalg.norm(X0-X0[o],axis=1)<rad; m=near[A]!=near[B]; cutT[m]=np.minimum(cutT[m],8.+4.6*rng.rand()**.8)
if __name__=='__main__':
    X=X0.copy(); V=np.zeros_like(X); live=np.ones(len(A),'i8'); nfr=int((T1-T0)*FPS)+1; out=np.zeros((nfr,n,3)); oA=np.zeros((nfr,n)); ev=np.zeros((60000,8)); t=time.time()
    # let it settle under its own weight first
    Z=np.zeros((1,n,3)); ZA=np.zeros((1,n)); run(X,V,A,B,R0,ET*9,EC*9,live,0.,1.6,dt,10**9,K,C*5,G,zfoot,0,np.full(len(A),99.),Z,ZA,ev[:1],0); V[:]=0; XS=X.copy()
    LEAN=.042; X[:,0]+=np.maximum(X[:,2]-6,0)*LEAN; V[:,0]=np.maximum(X[:,2]-10,0)*.030
    fr,ne=run(X,V,A,B,R0,ET,EC,live,T0,T1,dt,every,K,C,G,zfoot,0,cutT,out,oA,ev,0); print('t',time.time()-t,'nodes',n,'ties',len(A),'left',live.sum(),'events',ne,'settled',(XS-X0)[:,2].min())
    np.savez_compressed(sys.argv[1],X0=X0,XS=XS,out=out[:fr],left=oA[:fr],ev=ev[:ne],cell=cell,A=A,B=B,live=live,FPS=FPS,T0=T0)
