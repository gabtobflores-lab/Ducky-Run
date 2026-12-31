# the star, seen from close by. Its gas can only move along its magnetic field, so that is worked out first: pairs of strong poles (the active regions), a scatter of weak ones, and a slow swirl. What telescopes see is then built
# on it: a dark red ground, covered with short clumped flecks combed a little along the field, gathered on the net of the great cells; a few small places that burn white; round those, and only there, long faint threads from pole
# to pole; and dark ropes of cooler gas. n_s0: flecks and threads; n_s1: how hot each place is; n_s2: where it burns (above .5) and where a cool rope or a spot lies (below); n_s3: which way the field runs, so that all of it can
# flow. n_l0, n_l1: endless pictures of small flecks and of long strands; n_l2: the short jets along its edge, unrolled (round it, and up).
# python3 sun.py 1536 <a new folder> makes them all (and one picture to judge them by) in about a minute
import numpy as np, numba as nb, sys, time, os
from PIL import Image
from scipy.ndimage import gaussian_filter as gf, zoom
@nb.njit(inline='always')
def h(ix,iy,s):
    n=(ix*374761393+iy*668265263+s*974711)&0xffffffff
    n=((n^(n>>13))*1274126177)&0xffffffff; return (n^(n>>16))&0xffffffff
@nb.njit(inline='always')
def gn(x,y,s,wx=1<<20):   # smooth noise; wx: after how many cells it repeats, across
    ix=int(np.floor(x));iy=int(np.floor(y));fx=x-ix;fy=y-iy;u=fx*fx*fx*(fx*(fx*6-15)+10);v=fy*fy*fy*(fy*(fy*6-15)+10);r=0.
    for a in range(2):
        for b in range(2):
            an=(h((ix+a)%wx,iy+b,s)&4095)/4096.*6.2831853;d=np.cos(an)*(fx-a)+np.sin(an)*(fy-b);r+=d*(u if a else 1-u)*(v if b else 1-v)
    return r*1.5
@nb.njit(inline='always')
def fbm(x,y,o,s,g=.5):
    a=.5;r=0.
    for i in range(o): r+=a*gn(x,y,s+i);X=x*1.62+y*1.18;y=-x*1.18+y*1.62;x=X+3.7;a*=g
    return r
@nb.njit(inline='always')
def pf(x,y,o,s,w,g=.5):   # the same, but it closes on itself round the star
    a=.5;r=0.
    for i in range(o): r+=a*gn(x,y,s+i,w);x*=2;y*=2;w*=2;a*=g
    return r
@nb.njit(inline='always')
def edge(x,y,s):   # how near the wall between two cells
    ix=int(np.floor(x));iy=int(np.floor(y));a1=9.;a2=9.
    for a in range(-1,2):
        for b in range(-1,2):
            q=h(ix+a,iy+b,s);dx=ix+a+(q&1023)/1023.-x;dy=iy+b+((q>>10)&1023)/1023.-y;d=dx*dx+dy*dy
            if d<a1:a2=a1;a1=d
            elif d<a2:a2=d
    return np.sqrt(a2)-np.sqrt(a1)
E=1.66
rs=np.random.RandomState(11)
AR=[(-.36,-.60,1.,.030),(-.13,-.70,-.95,.026),(.40,-.16,.90,.032),(.60,-.27,-.85,.024),(-.52,.22,.85,.028),(-.30,.33,-.9,.026),(.10,.62,-.6,.024),(.28,.70,.65,.024),(.86,.50,.7,.03),(1.05,.42,-.7,.03),(-1.05,-.35,.7,.03),(-.92,-.55,-.7,.03),(.42,-1.02,.6,.03),(.62,-.98,-.62,.03)]
P=[(x,y,q,e) for x,y,q,e in AR]
for i in range(300):
    x,y=(rs.rand(2)*2-1)*E;P.append((x,y,(.035+.11*rs.rand()**1.5)*(1 if i&1 else -1),.016))
P=np.array(P,np.float64)
@nb.njit(inline='always')
def B(x,y,P):
    bx=0.;by=0.;f=0.
    for k in range(P.shape[0]):
        dx=x-P[k,0];dy=y-P[k,1];r2=dx*dx+dy*dy+P[k,3]*P[k,3];w=P[k,2]/(r2*np.sqrt(r2+.03));bx+=dx*w;by+=dy*w;f+=P[k,2]*np.exp(-r2/.012)
    e=.004;c=2.9;s0=fbm(x*c,y*c,3,5);sx=(fbm((x+e)*c,y*c,3,5)-s0)/e;sy=(fbm(x*c,(y+e)*c,3,5)-s0)/e
    return bx+sy*1.7,by-sx*1.7,f
@nb.njit(parallel=True)
def field(N,P,E):
    O=np.zeros((N,N,3))
    for j in nb.prange(N):
        for i in range(N):
            x=((i+.5)/N*2-1)*E;y=(1-(j+.5)/N*2)*E;bx,by,f=B(x,y,P);O[j,i,0]=bx;O[j,i,1]=by;O[j,i,2]=f
    return O
@nb.njit(parallel=True)
def lic(D,Z,L,st):   # noise, combed along the field
    N=Z.shape[0];M=D.shape[0];O=np.zeros((N,N));k=M/N
    for j in nb.prange(N):
        for i in range(N):
            s=0.;wt=0.
            for sg in (-1.,1.):
                x=i+0.;y=j+0.;px=0.;py=0.
                for n in range(L):
                    a=min(M-1.001,max(0.,x*k));b=min(M-1.001,max(0.,y*k));ia=int(a);ib=int(b);fa=a-ia;fb=b-ib
                    dx=(D[ib,ia,0]*(1-fa)+D[ib,ia+1,0]*fa)*(1-fb)+(D[ib+1,ia,0]*(1-fa)+D[ib+1,ia+1,0]*fa)*fb
                    dy=(D[ib,ia,1]*(1-fa)+D[ib,ia+1,1]*fa)*(1-fb)+(D[ib+1,ia,1]*(1-fa)+D[ib+1,ia+1,1]*fa)*fb
                    l=np.sqrt(dx*dx+dy*dy)+1e-9;x+=sg*dx/l*st;y-=sg*dy/l*st
                    a=min(N-1.001,max(0.,x));b=min(N-1.001,max(0.,y));ia=int(a);ib=int(b);fa=a-ia;fb=b-ib
                    w=.5+.5*np.cos(3.14159*(n+1)/(L+1));s+=w*((Z[ib,ia]*(1-fa)+Z[ib,ia+1]*fa)*(1-fb)+(Z[ib+1,ia]*(1-fa)+Z[ib+1,ia+1]*fa)*fb);wt+=w
            O[j,i]=s/wt
    return O
nz=lambda a:(a-a.mean())/a.std()
sm=lambda a,b,v:(lambda q:q*q*(3-2*q))(np.clip((v-a)/(b-a),0,1))
def rope(X,Y,pts,w,seed):   # a long dark rope of cooler gas through these places
    p=np.array(pts,float);t=np.linspace(0,1,len(p));u=np.linspace(0,1,260)
    from scipy.interpolate import CubicSpline
    c=CubicSpline(t,p)(u);d=np.full(X.shape,9.);
    for k in range(260):
        q=np.hypot(X-c[k,0],Y-c[k,1])/(w*(.35+.9*np.sin(np.pi*min(1,max(0,u[k]*.94+.03)))**.6));d=np.minimum(d,q)
    return d
BIG=(0,2,5);rs2=np.random.RandomState(23).rand(20,2)
@nb.njit(parallel=True)
def ground2(N,E):
    O=np.zeros((N,N,6))
    for j in nb.prange(N):
        for i in range(N):
            x=((i+.5)/N*2-1)*E;y=(1-(j+.5)/N*2)*E;wx=fbm(x*9,y*9+4,4,41)*.055;wy=fbm(x*9+9,y*9,4,45)*.055
            O[j,i,0]=1-min(1.,edge((x+wx)*20,(y+wy)*20,53)*1.9)          # the net of the great cells
            O[j,i,1]=fbm(x*1.5+2,y*1.5,5,61)                              # quiet and busy lands
            O[j,i,2]=fbm((x+wx)*11,(y+wy)*11,5,67,.6)                     # clumps
            O[j,i,3]=fbm((x+wx)*34,(y+wy)*34,4,71,.6)                     # small clumps
            O[j,i,4]=fbm((x+wx*.6)*90,(y+wy*.6)*90,3,79,.6)
            O[j,i,5]=fbm(x*4.2+7,y*4.2,5,83)
    return O
def disc(N):
    M=768;D=field(M,P,E);k=N/2048.;g=ground2(N,E);y,x=np.mgrid[0:N,0:N];x=((x+.5)/N*2-1)*E;y=(1-(y+.5)/N*2)*E
    rn=lambda s,a:gf(np.random.RandomState(s).rand(N,N),a*k)
    sh=nz(lic(D,rn(3,1.5),int(13*k)+3,1.));md=nz(lic(D,rn(4,3.2),int(26*k)+4,1.2));lo=nz(lic(D,rn(5,.95),int(120*k)+6,1.2));lw=nz(lic(D,rn(6,3.4),int(150*k)+6,1.5))
    fl=.80*sh+.62*md+.62*nz(g[...,3])+.52*nz(g[...,2])+.46*nz(g[...,0])+.34*nz(g[...,4])+.40*nz(g[...,1]);fl=nz(fl)
    fleck=sm(-.35,2.5,fl)**1.15                                             # mostly dark, some of it bright
    env=np.zeros((N,N));core=np.zeros((N,N));spot=np.zeros((N,N));q0=nz(g[...,5])
    for i,(a,b,q,ee) in enumerate(AR):
        r=np.hypot((x-a)*(.8+.3*rs2[i,0])+g[...,2]*.11+(y-b)*.3*(rs2[i,1]-.5),y-b+np.roll(g[...,2],99,0)*.11);env=np.maximum(env,abs(q)*np.exp(-(r/.27)**2));core=np.maximum(core,abs(q)*np.exp(-(r/.092)**2)*(1.12 if i in BIG else .74))
        rr=(.034 if i in(0,2,5) else .0)*abs(q);spot=np.maximum(spot,sm(rr*1.35+1e-6,rr*.5,np.hypot(x-a-.03,y-b+.02)))
    cl_=.55*nz(g[...,2])+.62*nz(g[...,3])+.55*sh+.3*nz(g[...,4]);hot=np.clip(core*1.25+core*.52*cl_-.16,0,1.4)*(1-.9*spot)
    thr=np.clip(lo*.62+lw*.55-.35,0,3.)/2.2*np.clip(env*1.5-.10,0,1)          # threads, from pole to pole, only near the hot places
    dr=np.minimum.reduce([rope(x,y,[(-.95,.02),(-.62,-.12),(-.28,-.10),(.02,-.22),(.20,-.42)],.026,1),rope(x,y,[(.05,.30),(.30,.36),(.52,.28),(.80,.12)],.022,2),rope(x,y,[(.10,-.86),(.30,-.74),(.62,-.66),(.86,-.46)],.020,3),rope(x,y,[(-.80,.62),(-.50,.70),(-.20,.92)],.024,4)])
    ro=sm(1.9,.35,dr+.30*md*.7+.34*nz(g[...,3])*.6+.3*nz(g[...,2]))
    S0=np.clip(fleck*(1-.35*np.clip(env*1.3,0,1))+.75*thr,0,1)
    S1=np.clip(.30+.055*nz(g[...,1])+.030*q0+.030*nz(g[...,0])+.34*gf(hot,16*k)+.30*gf(hot,46*k)+.10*env,0,1)
    cold=np.clip(np.maximum(ro*.80,spot),0,1);S2=np.clip(.5+.5*np.clip(hot,0,1)*(1-cold*.8)-.5*cold*(1-np.clip(hot,0,1)),0,1)
    m=field(256,P,E);l=np.hypot(m[...,0],m[...,1])+1e-6;S3=np.stack([.5+.5*m[...,0]/l,.5+.5*m[...,1]/l,np.full((256,256),.5)],-1);S3=np.stack([gf(S3[...,i],.8) for i in range(3)],-1)
    return S0,S1,S2,S3
# --- over the edge: thousands of glowing threads, each one drawn. x: round the star (half of it: the other half is the same), y: how high (1: the star's own radius)
YM=.62
@nb.njit
def stroke(O,X,Y,A,ym):   # one thread: lay its light down, place by place
    H,W=O.shape
    for k in range(len(X)-1):
        x0=X[k]/np.pi*W;x1=X[k+1]/np.pi*W;y0=np.sqrt(max(Y[k],0.)/ym)*H;y1=np.sqrt(max(Y[k+1],0.)/ym)*H;l=np.sqrt((x1-x0)**2+(y1-y0)**2);n=int(l*1.6)+1
        for q in range(n):
            f=(q+.5)/n;x=x0+(x1-x0)*f-.5;y=y0+(y1-y0)*f-.5;a=(A[k]+(A[k+1]-A[k])*f)*l/n
            if y<0. or y>=H-1:continue
            ix=int(np.floor(x));iy=int(y);u=x-ix;v=y-iy;O[iy,ix%W]+=a*(1-u)*(1-v);O[iy,(ix+1)%W]+=a*u*(1-v);O[iy+1,ix%W]+=a*(1-u)*v;O[iy+1,(ix+1)%W]+=a*u*v
@nb.njit
def seed(s): np.random.seed(s)
@nb.njit
def fur(O,n,ym):   # the short jets that stand all along the edge
    M=14;X=np.zeros(M);Y=np.zeros(M);A=np.zeros(M)
    for i in range(n):
        x=np.random.random()*np.pi;g=gn(x*2.546*4,2.5,301,32//4);hh=(.006+.016*np.random.random()**1.5)*(1+1.1*g)+(.022*np.random.random() if np.random.random()<.05 else 0.);le=(gn(x*2.546*6,7.5,303,48//4)*1.1+np.random.normal()*.30);b=np.exp(.6*np.random.normal())
        for m in range(M):
            u=m/(M-1);Y[m]=hh*u;X[m]=x+le*hh*(u+.5*u*u);A[m]=b*(1-u)**1.1
        stroke(O,X,Y,A,ym)
def over(W,Hd):   # the short jets
    k=W/2048.;S=2;F=np.zeros((Hd*S,W*S));seed(7);fur(F,15000,YM);F=gf(F,(.7*k*S,.7*k*S),mode=('nearest','wrap'));return F.reshape(Hd,S,W,S).mean((1,3))
def endless(W,H):   # two pictures without an end or an edge: small flecks, for looking at its face from close by; and long fine strands (they run upward), for what stands over its edge
    from scipy.ndimage import map_coordinates as mc
    rn=lambda s,a,b:nz(gf(np.random.RandomState(s).rand(H,W),(b,a),mode='wrap'));y,x=np.mgrid[0:H,0:W].astype(float);wp=lambda a,dx,dy:mc(a,[y+dy,x+dx],order=1,mode='grid-wrap')
    A=rn(1,70,70)*46+rn(2,24,24)*13;B=rn(3,70,70)*46+rn(4,24,24)*13
    f=.75*wp(rn(5,1.5,5.5),A,B)+.62*wp(rn(6,5.,1.4),B,A)+.62*wp(rn(7,3.2,9.),B,-A)+.50*rn(8,9,9)+.42*rn(9,22,22)+.28*rn(10,1.3,1.3);fl=sm(-.45,2.6,nz(f))**1.1
    a=rn(11,34,60)*9+rn(12,9,30)*2.6;t=.70*wp(rn(13,1.05,46),a,0*a)+.62*wp(rn(14,2.3,70),a,0*a)+.45*wp(rn(15,6.5,80),a,0*a)+.42*wp(rn(16,4,9),a,0*a)+.42*rn(17,16,22);st=sm(-.35,2.7,nz(t))**1.15
    return fl,st
def heat(f,g,a): act=np.maximum(a-.5,0)*2;cold=np.maximum(.5-a,0)*2;return (.02+g*.62+f*(.10+.95*g))*(1-.62*cold)+act*.62*(.55+.6*f)   # as the shader reads the three pictures
def fire(h):
    q=lambda a,b:sm(a,b,h)[...,None];mx=lambda c,d,t:c*(1-t)+np.array(d)*t;c=mx(np.array([.030,.002,.001]),[.50,.032,.006],q(.05,.30));c=mx(c,[1.55,.25,.022],q(.24,.52));c=mx(c,[3.1,1.15,.22],q(.48,.78));c=mx(c,[6.,4.4,2.6],q(.78,1.15));return np.sqrt(1-np.exp(-c*.62))
if __name__=='__main__':
    N=int(sys.argv[1]) if len(sys.argv)>1 else 1536;t=time.time();here=sys.argv[2] if len(sys.argv)>2 else os.path.dirname(os.path.abspath(__file__));im=lambda a:Image.fromarray((np.clip(a,0,1)*255+.5).astype('uint8'))
    if N:
        s=disc(N);im(s[0]).save(here+'/n_s0.webp',quality=56,method=6);im(s[1]).resize((768,768),Image.LANCZOS).save(here+'/n_s1.webp',quality=80,method=6);im(s[2]).resize((1024,1024),Image.LANCZOS).save(here+'/n_s2.webp',quality=72,method=6);im(s[3]).save(here+'/n_s3.webp',quality=92,method=6)
        y,x=np.mgrid[0:N,0:N];r=np.hypot(x/N*2-1,y/N*2-1)*E;c=fire(heat(*s[:3]));c[r>1.61]=0;im(c).save(here+'/look_disc.jpg',quality=92)
    o=over(2048,512);tn=lambda a,p:(lambda v:np.clip(1-np.exp(-v*1.5),0,1)/(1-np.exp(-1.5)))(a/np.percentile(a[a>a.max()*.02],p));f,st=endless(1024,512)
    for n,a in (('l0',f),('l1',st),('l2',np.clip(tn(o,99),0,1))): im(a).save(here+'/n_%s.webp'%n,quality=62,method=6)
    print({f:os.path.getsize(here+'/'+f)//1024 for f in sorted(os.listdir(here)) if f.startswith(('n_s','n_l'))},round(time.time()-t))
