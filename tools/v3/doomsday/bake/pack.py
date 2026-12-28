"""The fall, packed for the phone: python3 pack.py -> fall.bin (deflated). Every piece: where it is and how it has turned, six times a second"""
import numpy as np, zlib, json
z=np.load('sim/fall2.npz'); X0=z['X0']; O=z['out']; left=z['left']; cell=z['cell']; A,B=z['A'],z['B']; n=len(X0); XS=X0
O=O[:95]; left=left[:95]; FS=2; idx=np.arange(0,95,FS); F=len(idx)
# ties alive at a frame: from their length then
Q=np.zeros((F,n,4)); Q[...,3]=1; rng=np.random.RandomState(4); spin=rng.normal(size=(n,3))*1.6; lastR=np.repeat(np.eye(3)[None],n,0); dt=FS/12.
def mat2q(R):
    t=np.trace(R,axis1=1,axis2=2); q=np.zeros((len(R),4)); w=np.sqrt(np.maximum(1+R[:,0,0]+R[:,1,1]+R[:,2,2],0))/2; x=np.sqrt(np.maximum(1+R[:,0,0]-R[:,1,1]-R[:,2,2],0))/2; y=np.sqrt(np.maximum(1-R[:,0,0]+R[:,1,1]-R[:,2,2],0))/2; zz=np.sqrt(np.maximum(1-R[:,0,0]-R[:,1,1]+R[:,2,2],0))/2
    q[:,0]=np.copysign(x,R[:,2,1]-R[:,1,2]); q[:,1]=np.copysign(y,R[:,0,2]-R[:,2,0]); q[:,2]=np.copysign(zz,R[:,1,0]-R[:,0,1]); q[:,3]=w; return q/np.linalg.norm(q,axis=1)[:,None]
def rotv(w): a=np.linalg.norm(w,axis=1)[:,None,None]+1e-9; k=w/a[:,:,0]; K=np.zeros((len(w),3,3)); K[:,0,1]=-k[:,2]; K[:,0,2]=k[:,1]; K[:,1,0]=k[:,2]; K[:,1,2]=-k[:,0]; K[:,2,0]=-k[:,1]; K[:,2,1]=k[:,0]; return np.eye(3)+np.sin(a)*K+(1-np.cos(a))*(K@K)
d0=X0[B]-X0[A]; R0=np.linalg.norm(d0,axis=1); alive=np.ones(len(A),bool)
for f,i in enumerate(idx):
    d=O[i][B]-O[i][A]; alive&=abs(np.linalg.norm(d,axis=1)/R0-1)<.12; M=np.zeros((n,3,3)); m=alive; o=d[m][:,:,None]*d0[m][:,None,:]; np.add.at(M,A[m],o); np.add.at(M,B[m],o); c=np.zeros(n); np.add.at(c,A[m],1); np.add.at(c,B[m],1)
    U,S,V=np.linalg.svd(M+np.eye(3)*1e-6); D=np.linalg.det(U@V); U[:,:,2]*=np.sign(D)[:,None]; R=U@V; ok=(c>=5)&(S[:,2]>.3); mv=np.linalg.norm(O[min(i+FS,len(O)-1)]-O[i],axis=1)/dt; free=rotv(spin*np.clip(mv/14,0,1)[:,None]*dt)@lastR; R=np.where(ok[:,None,None],R,free); lastR=R; Q[f]=mat2q(R)
    if f: s=np.sign((Q[f]*Q[f-1]).sum(1)); Q[f]*=np.where(s==0,1,s)[:,None]
ID={tuple(c):i for i,c in enumerate(cell)}; inner=np.array([all(tuple(c+d) in ID for d in np.array([(1,0,0),(-1,0,0),(0,1,0),(0,-1,0),(0,0,1),(0,0,-1)])) for c in cell]); DR=np.array([(-1,0,0),(1,0,0),(0,-1,0),(0,1,0),(0,0,-1),(0,0,1)]); mask=np.array([sum((tuple(c+d) not in ID)<<i for i,d in enumerate(DR)) for c in cell]); keep=~inner|((1-left[idx]).max(0)>.30); O=O[:,keep]; Q=Q[:,keep]; left=left[:,keep]; cell=cell[keep]; X0=X0[keep]; mask=mask[keep]; n=len(X0)
P=np.round((O[idx]+[60,-180,0])*30).astype(int); P=np.clip(P,-32768,65535)&0xffff; print('range',O[idx].min((0,1)),O[idx].max((0,1)))
q=np.round(Q*100).astype(int); L=np.round((1-left[idx])*24).astype(int); L=np.maximum.accumulate(L,0)
# frames as differences of differences: smooth motion packs small
def dd(a,m): e=a.copy(); e[1:]=a[1:]-a[:-1]; g=e.copy(); g[2:]=e[2:]-e[1:-1]; return g%m
Pd=dd(P,65536).transpose(2,0,1); raw=np.concatenate([(Pd&255).astype('u1').ravel(),(Pd>>8).astype('u1').ravel(),(dd(q,256)).transpose(2,0,1).astype('u1').ravel(),(dd(L,256)).astype('u1').ravel(),cell.T.astype('u1').ravel(),mask.astype('u1')]); b=zlib.compress(raw.tobytes(),9); open('fall.bin','wb').write(b); print('nodes',n,'frames',F,'raw',len(raw),'packed',len(b))
np.savez('pack.npz',Q=Q,P=O[idx],L=L,cell=cell,X0=X0)
