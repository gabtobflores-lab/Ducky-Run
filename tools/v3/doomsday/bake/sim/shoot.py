"""Pictures of the dust: python3 shoot.py folder W H first step out   -> out/f%02d.npy (H,W,6): light and cover of what is behind the tower, up to mid street, and near"""
import numpy as np, sys, math, os, time
from numba import njit, prange
from scipy.ndimage import gaussian_filter as gf
D=sys.argv[1]; W,H=int(sys.argv[2]),int(sys.argv[3]); A,ST=int(sys.argv[4]),int(sys.argv[5]); OUT=sys.argv[6]; os.makedirs(OUT,exist_ok=True)
S=np.load(D+'/solid.npy'); nx,ny,nz=S.shape; X0,Y0=-85.,8.; h=200./nx if abs(200./nx-322./ny)<.4 else None; src=open('dust.py').read(); import re
h=float(sys.argv[7]); FR=np.load(D+'/times.npy'); z=np.load('fall.npz'); FO,FT0,FFPS=z['out'],float(z['T0']),float(z['FPS'])
KEL=math.radians(8.5); KAZ=math.radians(1.5); EYE,FOC=6.,.75
sys.path.insert(0,'..'); sys.argv=['x','x']; import importlib.util as iu; sp=iu.spec_from_file_location('sky','../sky.py'); sk=iu.module_from_spec(sp); sp.loader.exec_module(sk); NZ=sk.NZ; smp=sk.smp
@njit(parallel=True,fastmath=True)
def light(r,occ,ext,sx,sz,h):   # how much of the fire's light reaches each place: it comes from the end of the street, a little downwards
    nx,ny,nz=r.shape; L=np.zeros((nx,ny,nz,2),'f4'); 
    for i in prange(nx):
        for l in range(nz): L[i,ny-1,l,0]=1.; L[i,ny-1,l,1]=1.
    for j in range(ny-2,-1,-1):
        for i in prange(nx):
            for l in range(nz):
                x=min(max(i+sx,0.),nx-1.001); z=l+sz; a=int(x); f=x-a
                if z>=nz-1: p0=1.; p1=1.; d=0.
                else:
                    b=int(z); g=z-b; p0=(L[a,j+1,b,0]*(1-f)+L[a+1,j+1,b,0]*f)*(1-g)+(L[a,j+1,b+1,0]*(1-f)+L[a+1,j+1,b+1,0]*f)*g; p1=(L[a,j+1,b,1]*(1-f)+L[a+1,j+1,b,1]*f)*(1-g)+(L[a,j+1,b+1,1]*(1-f)+L[a+1,j+1,b+1,1]*f)*g; d=.5*(r[a,j+1,b]+r[i,j,l])
                t=math.exp(-d*ext*h); o=1.-occ[i,j,l]; L[i,j,l,0]=p0*t*o; L[i,j,l,1]=p1*math.exp(-d*ext*h*.22)*(.25+.75*o)
    return L
@njit(fastmath=True)
def tri(q,x,y,z):
    nx,ny,nz=q.shape
    if x<0 or y<0 or x>=nx-1 or y>=ny-1 or z>=nz-1: return 0.
    z=max(z,0.); a=int(x); b=int(y); c=int(z); f=x-a; g=y-b; e=z-c
    return ((q[a,b,c]*(1-f)+q[a+1,b,c]*f)*(1-g)+(q[a,b+1,c]*(1-f)+q[a+1,b+1,c]*f)*g)*(1-e)+((q[a,b,c+1]*(1-f)+q[a+1,b,c+1]*f)*(1-g)+(q[a,b+1,c+1]*(1-f)+q[a+1,b+1,c+1]*f)*g)*e
@njit(parallel=True,fastmath=True)
def billow(q,gq,nx,ny,nz,h,T,X0,Y0,S,NZ,YF,FA_):   # the coarse cloud of the simulation, broken up into heads great and small
    o=np.zeros((nx,ny,nz),'f4'); fx,fy,fz=q.shape[0]/nx,q.shape[1]/ny,q.shape[2]/nz
    for i in prange(nx):
        for j in range(ny):
            for l in range(nz):
                d=tri(q,(i+.5)*fx-.5,(j+.5)*fy-.5,(l+.5)*fz-.5)
                g=tri(gq,(i+.5)*fx-.5,(j+.5)*fy-.5,(l+.5)*fz-.5)
                if YF<300.:
                    x_=X0+(i+.5)*h; y_=Y0+(j+.5)*h; z_=(l+.5)*h; u=y_-YF-6.*math.sin(x_*.11+1.)-4.*math.sin(x_*.27+T*.7); HH=15.+30.*min(max(u/75.,0.),1.)+5.*math.sin(x_*.09+y_*.05+T*.5); w_=min(max(u/16.,0.),1.)*min(max((HH-z_)/11.,0.),1.)*min(max((26.-abs(x_-.5))/3.,0.),1.)*FA_; g=max(g,w_*1.0); d=max(d,w_*.9)
                if g<.02: continue
                X=X0+(i+.5)*h; Y=Y0+(j+.5)*h; Z=(l+.5)*h; a=smp(NZ,X/70.+.1,(Y+T*9.)/70.,(Z-T*3.)/70.,0); b=smp(NZ,X/30.,(Y+T*10.)/30.,(Z-T*4.)/30.,1); c=smp(NZ,X/14.+.4,(Y+T*10.5)/14.,(Z-T*4.3)/14.,1)
                y=max(Y-100.,0.)/150.; o[i,j,l]=max(g*1.10+(1.15*(a-.52)+1.00*(b-.50)+.62*(c-.5))*min(1.35-g*.8,1.)*min(g*3.2,1.)*(1.25-.35*min(y,1.))-.42,-1.)+1.
    return o
@njit(fastmath=True)
def dens(r,X,Y,Z,X0,Y0,h,NZ,T):   # how deep inside, with the small heads standing out of the great ones
    s=tri(r,(X-X0)/h-.5,(Y-Y0)/h-.5,Z/h-.5)-1.
    if s<-.42: return s
    nr=max(1.-Y/170.,0.); a=smp(NZ,X/19.,(Y+T*11.)/19.,(Z-T*4.6)/19.,1); b=smp(NZ,X/9.2+.3,(Y+T*11.5)/9.2,(Z-T*4.8)/9.2,1); m=min(max(s*4.+1.25,0.),1.); s+=(.62*(a-.56)+.34*(b-.56))*(.35+.65*m)
    if nr>0.: s+=.24*nr*(smp(NZ,X/4.3+.6,(Y+T*12.)/4.3,(Z-T*5.)/4.3,1)-.56)
    return s
@njit(parallel=True,fastmath=True)
def shoot(r,L0,L1,AM,W,H,h,X0,Y0,ext,NZ,smp_t,T,cuts):
    o=np.zeros((H,W,6),'f4')
    for j in prange(H):
        y=.5-(j+.5)/H; ky=(y+.10)/.75
        for i in range(W):
            q=((i+.5)/W-.5)*2.; kx=(abs(q)**1.35*(1 if q>0 else -1)*.392)/.75   # finer in the middle, where a phone looks
            n=math.sqrt(1+kx*kx+ky*ky); far=322. if ky>=-6./322. else 6./-ky; c=(kx*KX+KY+ky*KZ)/n; ph=.42+1.5*max(c,0.)**10+2.2*max(c,0.)**60
            Y=9.+h*.7*np.random.random(); seg=0; Tr=1.; l=0.
            for s in range(3):
                Tr=1.; l=0.; e=min(cuts[s],far)
                while Y<e and Tr>.006:
                    st=h*.62*(.55+Y/200.); X=kx*Y; Z=6.+ky*Y; sd=dens(r,X,Y,Z,X0,Y0,h,NZ,T)
                    if sd>.0:
                        d=min(sd*7.,1.); k=(1.-math.exp(-d*ext*2.6*st*n))*Tr; g0=tri(L0,(X-X0)/h-.5,(Y-Y0)/h-.5,Z/h-.5); g1=tri(L1,(X-X0)/h-.5,(Y-Y0)/h-.5,Z/h-.5); g2=tri(AM,(X-X0)/h-.5,(Y-Y0)/h-.5,Z/h-.5); u=1.; v=1.
                        if k>.004:
                            q1=2.6+Y*.012; u=min(max(.02+(sd-dens(r,X,Y-q1*.45,Z+q1,X0,Y0,h,NZ,T))*2.1+(sd-dens(r,X+q1*.8,Y-q1*1.4,Z+q1*2.6,X0,Y0,h,NZ,T))*.9,0.),1.9); v=min(max(.25+(sd-dens(r,X,Y+q1*.9,Z+q1*.9,X0,Y0,h,NZ,T))*1.6,.05),1.7)
                        l+=k*(g0*ph*(.40+.60*v)+g1*.30*(.5+.5*ph)*(.04+.62*v+.80*u)+.10*g2*(.06+1.6*u)); Tr-=k
                    elif sd<-.40: Y+=st*.6
                    Y+=st
                o[j,i,s*2]=l; o[j,i,s*2+1]=1.-Tr
    return o
KX,KY,KZ=math.sin(KAZ)*math.cos(KEL),math.cos(KAZ)*math.cos(KEL),math.sin(KEL)
if __name__=='__main__':
    for f in range(A,len(FR),ST):
        t=time.time(); r=np.load(D+'/d%02d.npz'%f)['r'].astype('f4'); T=FR[f]; a=(T-FT0)*FFPS; h0=h; h2=2.2; q=[int(200/h2),int(322/h2),int(150/h2)]; g_=gf(r/(r+.40),5.5/h); r=billow(r,g_,q[0],q[1],q[2],h2,T,X0,Y0,S,NZ,float(np.interp(T,[13.7,14.2,15.,16.,17.,18.,19.,20.4],[330,225,160,105,64,32,12,2])),float(np.interp(T,[13.7,14.4,18.5,20.4],[0,1,1,.8]))); sg=r.astype('f4'); r=(np.clip((r-1.)*3.4,0,1)*1.1).astype('f4'); k=int(np.clip(a,0,len(FO)-2)); P=FO[k]+(FO[k+1]-FO[k])*min(max(a-k,0),1); occ=np.zeros_like(r)
        for d in ((0,0,0),(1.2,0,1.2),(-1.2,0,-1.2),(1.2,0,-1.2),(-1.2,0,1.2)): i=((P+d-[X0,Y0,0])/h2).astype(int); m=((i>=0)&(i<r.shape)).all(1); i=i[m]; np.add.at(occ,(i[:,0],i[:,1],i[:,2]),.10*(2.5/h2)**2)
        S2=S[np.ix_(*[np.minimum((np.arange(n)+.5)*m/n,m-1).astype(int) for n,m in zip(r.shape,S.shape)])]; occ=np.minimum(occ,.8)+S2; AM=np.exp(-np.cumsum(r[:,:,::-1],2)[:,:,::-1]*h2*.05).astype('f4'); occ=np.minimum(occ,1).astype('f4'); EXT=.16; L=light(r,occ,EXT,math.tan(KAZ),math.tan(KEL),h2); o=shoot(sg,L[...,0].copy(),L[...,1].copy(),AM,W,H,h2,X0,Y0,EXT,NZ,0,T,np.array([92.,238.,322.])); np.save(OUT+'/f%02d.npy'%f,o.astype('f2')); print(f,'%.2f'%T,'%.1fs'%(time.time()-t),flush=True)
