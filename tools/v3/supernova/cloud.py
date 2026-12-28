"""The Supernova's cloud, filmed as a real volume: thin folded sheets and threads of gas, torn into fingers as they fly out, lit from inside by what is left of the star.
Everything is measured against the cloud's own radius, so between two of its ages it only grows. n_c0 .. n_c6: one picture for each age (AGE in gas.js): the far half and the near half side by side
(light, as the game's film takes it), and under them, at half the size, how much shines through each. python3 cloud.py makes them here in about a quarter of an hour (python3 cloud.py 384 160: a quick, rough look, in ./look)"""
import numpy as np, os, sys, time
from PIL import Image
from numba import njit, prange
@njit(inline='always')
def h3(ix,iy,iz,s):
    n=(ix*374761393+iy*668265263+iz*1274126177+s*974634777)&0xffffffff; n=((n^(n>>13))*1274126177)&0xffffffff; return n^(n>>16)
@njit(inline='always',fastmath=True)
def gd(h,x,y,z):
    k=h&15; u=x if k<8 else y; v=y if k<4 else (x if k==12 or k==14 else z); return (u if (k&1)==0 else -u)+(v if (k&2)==0 else -v)
@njit(fastmath=True)
def ns(x,y,z,s):   # smooth noise, about -1 .. 1
    ix=int(np.floor(x)); iy=int(np.floor(y)); iz=int(np.floor(z)); x-=ix; y-=iy; z-=iz; u=x*x*x*(x*(x*6-15)+10); v=y*y*y*(y*(y*6-15)+10); w=z*z*z*(z*(z*6-15)+10)
    a=gd(h3(ix,iy,iz,s),x,y,z); b=gd(h3(ix+1,iy,iz,s),x-1,y,z); c=gd(h3(ix,iy+1,iz,s),x,y-1,z); d=gd(h3(ix+1,iy+1,iz,s),x-1,y-1,z)
    e=gd(h3(ix,iy,iz+1,s),x,y,z-1); f=gd(h3(ix+1,iy,iz+1,s),x-1,y,z-1); g=gd(h3(ix,iy+1,iz+1,s),x,y-1,z-1); h=gd(h3(ix+1,iy+1,iz+1,s),x-1,y-1,z-1)
    a+=(b-a)*u; c+=(d-c)*u; e+=(f-e)*u; g+=(h-g)*u; a+=(c-a)*v; e+=(g-e)*v; return a+(e-a)*w
@njit(inline='always',fastmath=True)
def ss(a,b,v):
    v=(v-a)/(b-a); v=0. if v<0 else 1. if v>1 else v; return v*v*(3-2*v)
@njit(fastmath=True)
def field(x,y,z,A,det,o):
    """o: how much gas shines here (thread, sheet, heart), how much dust stands here, how far out in the shell. A: age, 0 fresh .. 1 torn into threads"""
    r=np.sqrt(x*x+y*y+z*z)+1e-6; o[:]=0.
    if r>1.32: return
    dx=x/r; dy=y/r; dz=z/r
    # the great lumps of it: the shell is nowhere round
    lo=ns(dx*1.35+1.4,dy*1.35+6.,dz*1.35,1); l2=ns(dx*3.4,dy*3.4+5.,dz*3.4,2); l3=ns(dx*7.6,dy*7.6,dz*7.6+2.,3); fing=max(0.,l2*.65+l3*.45)
    Rs=.70+.16*lo+.10*l2+(.14+.26*A)*fing; q=(r-Rs)/.21
    if q>1.9: return
    # stretched along the way out, and folded: what lies further in has been pulled longer
    g=.55+2.15*r; px=dx*g; py=dy*g; pz=dz*g; w=.34
    wx=ns(px*1.9+7.,py*1.9,pz*1.9,4); wy=ns(px*1.9,py*1.9+3.,pz*1.9,5); wz=ns(px*1.9,py*1.9,pz*1.9+9.,6); px+=w*wx; py+=w*wy; pz+=w*wz
    vx=ns(px*4.6,py*4.6,pz*4.6,7); vy=ns(px*4.6+4.,py*4.6,pz*4.6,8); vz=ns(px*4.6,py*4.6+8.,pz*4.6,9); k=.085+.045*A; px+=k*vx; py+=k*vy; pz+=k*vz
    n1=ns(px*2.6,py*2.6,pz*2.6,10); n2=ns(px*3.3+5.,py*3.3,pz*3.3,11); m1=ns(px*6.8,py*6.8,pz*6.8,12); m2=ns(px*8.1,py*8.1+4.,pz*8.1,13)
    s1=np.exp(-(n1/.085)**2); s2=np.exp(-(n2/.075)**2); t1=np.exp(-(m1/.12)**2); t2=np.exp(-(m2/.12)**2); f3=0.; f4=0.
    if det>0:
        c1=ns(px*17.,py*17.,pz*17.,14); c2=ns(px*21.+3.,py*21.,pz*21.,15); f3=np.exp(-(c1/.17)**2); f4=np.exp(-(c2/.17)**2)
        if det>1: d1=ns(px*41.,py*41.,pz*41.,16); f3=.72*f3+.5*np.exp(-(d1/.2)**2)
    env=np.exp(-q*q*(1.5 if q<0 else 3.2)); inn=ss(1.0,.28,r/Rs); body=(env+.10*inn)*ss(.07,.27,r)
    den=.5+.62*ns(px*1.0+2.,py*1.0,pz*1.0,17)+.22*ns(px*2.7,py*2.7+6.,pz*2.7,19); den=ss(.30+.20*A,.86+.06*A,den); den*=den
    th=(np.exp(-(n1/.040)**2-(n2/.036)**2)*5.5+np.exp(-(n1/.036)**2-(m1/.060)**2)*2.4+np.exp(-(m1/.050)**2-(m2/.050)**2)*1.5+s1*s2*.8+(s1*t1+s2*t2)*.62+t1*t2*.42+(t1*f3+t2*f4)*.36+f3*f4*.20)   # where two sheets cross, a thread
    sh=(s1*.34+s2*.30+t1*.13+t2*.10+f3*.06)
    o[0]=th*body*(.05+2.6*den)*(1.+.5*A); o[1]=sh*body*(.10+1.5*den)*(1.-.45*A); o[2]=np.exp(-(r/.27)**2)*(.7+.9*(n1+n2)+.5*m1)+.10*np.exp(-(r/.36)**2); o[3]=ss(.05,.50,ns(px*1.7+9.,py*1.7,pz*1.7,18)*.9+.55*m1+.2*n2)*env*(.4+den); o[4]=q
@njit(parallel=True,fastmath=True)
def shade(NR,NT,NP,A):   # the star's light, dimmed by the gas it has come through: by direction and distance
    L=np.zeros((NR,NT,NP),np.float32)
    for j in prange(NT):
        o=np.zeros(5); th=(j+.5)/NT*np.pi; st=np.sin(th); ct=np.cos(th)
        for k in range(NP):
            ph=(k+.5)/NP*2*np.pi; ta=0.
            for i in range(NR):
                r=(i+.5)/NR*1.32; field(r*st*np.cos(ph),r*st*np.sin(ph),r*ct,A,0,o); ta+=(o[3]*3.4+o[0]*1.0+o[1]*.25)*1.32/NR; L[i,j,k]=ta
    return L
@njit(inline='always',fastmath=True)
def tl(L,r,x,y,z):
    NR,NT,NP=L.shape; a=min(max(r/1.32*NR-.5,0.),NR-1.001); b=min(max(np.arccos(min(max(z/r,-1.),1.))/np.pi*NT-.5,0.),NT-1.001); c=(np.arctan2(y,x)/(2*np.pi)%1.)*NP-.5
    if c<0: c+=NP
    i=int(a); j=int(b); k=int(c); a-=i; b-=j; c-=k; k1=(k+1)%NP; k=k%NP
    f=lambda i,j: L[i,j,k]*(1-c)+L[i,j,k1]*c
    return (f(i,j)*(1-b)+f(i,j+1)*b)*(1-a)+(f(i+1,j)*(1-b)+f(i+1,j+1)*b)*a
@njit(parallel=True,fastmath=True)
def shoot(n,steps,M,A,H,L,ext):   # H: how hot it still is; the picture reaches from -ext to ext
    im=np.zeros((n,n,8),np.float32)
    for j in prange(n):
        o=np.zeros(5)
        for i in range(n):
            u=((i+.5)/n*2-1)*ext; v=(1-(j+.5)/n*2)*ext; D=4.2; dl=np.sqrt(u*u+v*v+D*D); ex=u/dl; ey=v/dl; ez=-D/dl; bb=-D*ez; cc=D*D-1.32**2; dd=bb*bb-cc
            if dd<=0: im[j,i,3]=1.; im[j,i,7]=1.; continue
            dd=np.sqrt(dd); t0=bb-dd; ds=2*dd/steps; jt=((h3(i,j,5,99)>>4)&1023)/1024.; tr0=tr1=tr2=1.; c0=c1=c2=0.; hf=0
            for s in range(steps):
                t=t0+(s+jt)*ds; X=ex*t; Y=ey*t; Z=D+ez*t
                if hf==0 and Z<0: im[j,i,0]=c0; im[j,i,1]=c1; im[j,i,2]=c2; im[j,i,3]=tr1; hf=1; tr0=tr1=tr2=1.; c0=c1=c2=0.   # the far half, filmed for itself
                x=M[0,0]*X+M[1,0]*Y+M[2,0]*Z; y=M[0,1]*X+M[1,1]*Y+M[2,1]*Z; z=M[0,2]*X+M[1,2]*Y+M[2,2]*Z
                field(x,y,z,A,2,o); g=o[0]+o[1]+o[2]+o[3]
                if g<1e-4: continue
                r=np.sqrt(x*x+y*y+z*z)+1e-6; tau=tl(L,r,x,y,z); lit=np.exp(-tau*1.1)*.30/(r*r+.10)+.05; q=o[4]; ou=ss(-.9,.9,q)
                # its colours: the heart blue-white, the threads gold where they are hot and rose where they are not, the thin gas ahead of them violet
                ht=min(1.,H*2.1*np.exp(-r*r*1.35)*(.45+1.3*lit)); co=1.-ht; f=ns(x*1.35+3.,y*1.35,z*1.35,21)*1.6; f1=ss(.0,.6,f); f2=ss(-.12,-.60,f)*ss(.35,.9,r)
                a0=1.*ht+co*(1.-.60*f2); a1=(.10+.47*ht)*ht+co*(.150+.045*f1+.25*f2); a2=(.09+.16*ht)*ht+co*(.090+.17*f1+.75*f2)
                e=o[0]*(1.7+13.*H*np.exp(-r*r*2.2))*(.20+lit*1.9)*(1.-.45*f2*co); c_0=a0*e; c_1=a1*e; c_2=a2*e
                # the sheets: ember red, rose and night blue, as different gases shine
                hh=min(1.,1.5*H*np.exp(-r*r*2.4)); e=o[1]*(1.0*lit+.07+2.6*H*np.exp(-r*r*3.))*(1.-.35*f2*(1-hh))
                c_0+=e*(1.05-.12*f1-.80*f2)*(1-hh)+e*1.25*hh; c_1+=e*(.16+.03*f1+.26*f2)*(1-hh)+e*.62*hh; c_2+=e*(.13+.20*f1+.85*f2)*(1-hh)+e*.22*hh
                e=o[2]*(.42+9.*H*H)*(.6+.9*o[1]+.6*o[0]); c_0+=e*(.36+.70*min(1.,H*1.7)); c_1+=e*(.60+.26*min(1.,H*1.7)); c_2+=e*(1.10-.40*min(1.,H*1.7))
                k0=(o[3]*2.6+o[0]*1.3+o[1]*.35)*ds; k1=k0*1.35; k2=k0*1.65
                c0+=tr0*c_0*ds; c1+=tr1*c_1*ds; c2+=tr2*c_2*ds; tr0*=np.exp(-k0); tr1*=np.exp(-k1); tr2*=np.exp(-k2)
                if tr0<.004 and hf==1: break
            im[j,i,4]=c0; im[j,i,5]=c1; im[j,i,6]=c2; im[j,i,7]=tr1
    return im
def rot(y,p,z=.35):
    cy,sy,cp,sp,cz,sz=np.cos(y),np.sin(y),np.cos(p),np.sin(p),np.cos(z),np.sin(z); return np.array([[cz,-sz,0],[sz,cz,0],[0,0,1.]])@np.array([[1,0,0],[0,cp,-sp],[0,sp,cp]])@np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]])
def small(a,n): return np.stack([np.asarray(Image.fromarray(a[...,i]).resize((n,n),Image.LANCZOS)) for i in range(a.shape[2])],-1)
def pack(p,f,n=640,q=86,k=1.25):
    H=p.shape[0]; yy,xx=np.mgrid[0:H,0:H]; r=np.hypot(xx/H*2-1,yy/H*2-1); ed=np.clip((1.-r)/.10,0,1)[...,None]; ed=ed*ed*(3-2*ed); S=np.zeros((n+n//2,2*n,3))
    for j in (0,1):
        c=small(p[...,j*4:j*4+3]*ed,n); t=small(1-(1-p[...,j*4+3:j*4+4])*ed,n//2); S[:n,j*n:j*n+n]=np.sqrt(1-np.exp(-np.maximum(c*k,0)*.62)); S[n:,j*(n//2):j*(n//2)+n//2]=np.clip(t,0,1)
    Image.fromarray((np.clip(S,0,1)*255+.5).astype('u1')).save(f,quality=q,method=6); print(f,os.path.getsize(f)//1024,'kB',flush=True)
if __name__=='__main__':
    n,st=(int(sys.argv[1]),int(sys.argv[2])) if len(sys.argv)>2 else (1024,380); o=os.path.dirname(os.path.abspath(__file__)) if n==1024 else 'look'; os.makedirs(o,exist_ok=True)
    for i,a in enumerate((.3,.8,1.5,2.6,4.5,8,15)):   # a: seconds since the blast
        A=1-np.exp(-a/3.2); H=np.exp(-a/1.5); pack(shoot(n,st,rot(3.15,.3),A,H,shade(48,64,128,A),1.10),'%s/n_c%d.webp'%(o,i))
