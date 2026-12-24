# the star, seen from close by. Its gas can only move along its magnetic field, so that is worked out first: pairs of strong poles (the active regions), a scatter of weak ones, and a slow swirl. Noise is then combed along the
# lines of it, which gives what telescopes see: fibres that arch from pole to pole, spots with combed edges, dark ropes lying between. n_s0: the fibres; n_s1: how hot each place is; n_s2: where it burns (above .5) and where a
# cool rope or a spot lies (below); n_s3: which way the field runs, so that the fibres can flow. n_l0, n_l1, n_l2: what stands over its edge, unrolled (round it, and up), each thread drawn by itself: great arches, loops, small jets.
# python3 sun.py 1536 2048 <a new folder> makes them all (and two pictures to judge them by) in about a minute and a half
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
@nb.njit(parallel=True)
def ground(N,E):
    O=np.zeros((N,N,5))
    for j in nb.prange(N):
        for i in range(N):
            x=((i+.5)/N*2-1)*E;y=(1-(j+.5)/N*2)*E;wx=fbm(x*3,y*3+4,4,41)*.16;wy=fbm(x*3+9,y*3,4,45)*.16
            O[j,i,0]=np.exp(-edge((x+wx)*6.5,(y+wy)*6.5,51)*7.)*.7+np.exp(-edge((x+wx)*17,(y+wy)*17,53)*6.)*.5   # the net of the great cells
            O[j,i,1]=fbm(x*1.9+2,y*1.9,6,61);O[j,i,2]=fbm((x+wx)*7,(y+wy)*7,5,67);O[j,i,3]=fbm(x*22,y*22,3,71);O[j,i,4]=1-min(1.,edge(x*60+wx*40,y*60+wy*40,77)*2.2)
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
def disc(N):
    M=768;D=field(M,P,E);Z=np.random.RandomState(3).rand(N,N);k=N/2048.
    fine=nz(lic(D,gf(Z,.75*k),int(34*k)+4,1.));co=nz(lic(D,gf(np.random.RandomState(4).rand(N,N),2.6*k),int(80*k)+6,1.3));wide=nz(lic(D,gf(np.random.RandomState(5).rand(N,N),7.*k),int(120*k)+6,2.))
    e=nz(gf(lic(D,gf(np.random.RandomState(6).rand(N,N),11*k),int(150*k)+6,2.2),1.2*k));fib=.66*fine+.60*co+.26*wide;fib=np.tanh(nz(fib)*.60)
    g=ground(N,E);y,x=np.mgrid[0:N,0:N];x=((x+.5)/N*2-1)*E;y=(1-(y+.5)/N*2)*E
    act=np.zeros((N,N));spot=np.zeros((N,N))
    for i,(a,b,q,ee) in enumerate(AR):
        r=np.hypot(x-a+g[...,2]*.05,y-b+np.roll(g[...,2],99,0)*.05);act+=abs(q)*np.exp(-(r/.105)**2)*.95+abs(q)*np.exp(-(r/.24)**2)*.30
        rr=(.046 if i in(0,2,5) else .026)*abs(q);spot=np.maximum(spot,sm(rr*1.25,rr*.55,r)+.42*sm(rr*2.3,rr*1.5,r))
    act*=np.clip(.72+.55*g[...,1]*1.6+.16*wide+.18*g[...,2]*2,.15,2.)
    dr=np.minimum.reduce([rope(x,y,[(-.95,.02),(-.62,-.12),(-.28,-.10),(.02,-.22),(.20,-.42)],.040,1),rope(x,y,[(.05,.30),(.30,.36),(.52,.28),(.80,.12)],.034,2),rope(x,y,[(.10,-.86),(.30,-.74),(.62,-.66),(.86,-.46)],.030,3),rope(x,y,[(-.80,.62),(-.50,.70),(-.20,.92)],.034,4)])
    dr=dr+.34*e*.8+.22*co*.6+g[...,2]*.9;ro=sm(1.25,.45,dr)
    heat=.40+.050*nz(g[...,0])+.060*nz(g[...,1])+.045*nz(g[...,2])+.020*nz(g[...,3])+.022*nz(g[...,4])
    hot=np.clip(act,0,1.5);S0=np.clip(.5+.5*fib,0,1);S1=np.clip(heat+.26*hot,0,1);cold=np.maximum(ro*.85,np.clip(spot,0,1));S2=np.clip(.5+.5*np.clip(hot,0,1)*(1-cold)-.5*cold,0,1)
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
def arcade(O,c,d,h,n,sk,sp,br,ym,s):   # loops of thin gas, one inside the other, standing on two spots
    M=64;X=np.zeros(M);Y=np.zeros(M);A=np.zeros(M)
    for i in range(n):
        g=np.random.normal();z=np.random.random();k=.35+.95*z**.8;dd=d*k*(1+.05*np.random.normal());hh=h*k**1.25*(1+.10*np.random.normal());cc=c+np.random.normal()*d*.13+sk*.3*k*d;grp=gn(k*3.2+s,7.5,s+21);hh*=1+.55*grp;b=br*np.exp(1.15*g+2.2*gn(k*6.5+s,2.5,s+23))*(.35+.65*(1-z))*.9
        q=1. if np.random.random()>.22 else .25+.5*np.random.random();rv=np.random.random()>.5;w1=(np.random.random()-.5)*sp;w2=(np.random.random()-.5)*sp
        for m in range(M):
            t=m/(M-1);an=np.pi*t;e=np.sin(an);X[m]=cc-np.cos(an)*dd*.5*(1+.12*e*k)+(sk+grp*.55)*hh*e*e*.9+w1*e*dd+(.016*gn(t*2.6+k*2.,k*5.,s)+.005*gn(t*7.,i*3.1,s))*e;Y[m]=max(0.,hh*e**.95*(1+w2)+(.014*gn(t*2.6+9.,k*5.,s)+.004*gn(t*7.+9.,i*3.1,s))*e)
            u=t if rv else 1-t;A[m]=b*(.40+1.5*np.exp(-min(t,1-t)*11.)+.35*np.exp(-((t-.5)/.2)**2))*min(1.,max(0.,(q-u)*9.))
        stroke(O,X,Y,A,ym)
@nb.njit
def arch(O,c,w,h,th,ln,n,br,ym,s):   # a great arch of flame: many threads wound round each other, thin at the feet, torn at the top, raining back
    M=90;X=np.zeros(M);Y=np.zeros(M);A=np.zeros(M)
    for i in range(n):
        o=np.random.normal();lay=int(np.random.random()*7);o=o*.55+(lay-3)*.33;t0=np.random.random()*1.25-.25;t1=t0+.10+.65*np.random.random()**1.6;t0=max(0.,t0);t1=min(1.,t1);b=br*np.exp(.75*np.random.normal())*np.exp(-o*o*.30)
        if t1<=t0+.02:continue
        for m in range(M):
            t=t0+(t1-t0)*m/(M-1);an=np.pi*t;e=np.sin(an);th_=th*(.30+.95*e**1.3);tw=o*np.cos(2.2*3.14159*t+lay*.9)*.75+o*.45
            nx=gn(t*4.2+s,o*.55+lay*.31,s)*.62+gn(t*11.,o*1.4+s,s+3)*.40+gn(t*27.,o*3.+s,s+5)*.17;ny=gn(t*4.2,o*.55+lay*.31+7.3,s+7)*.62+gn(t*11.,o*1.4+3.,s+9)*.40+gn(t*27.,o*3.+1.,s+11)*.15
            r=(tw+nx*1.25)*th_;fx=-np.cos(an);X[m]=c+fx*(w*.5+r*.8)*(1+.20*e)+ln*e*e+ny*th_*.6;Y[m]=max(0.,h*e**.95+r*e*1.05+ny*th_*.55*e)
            gp=min(1.,max(.05,.62+1.9*gn(t*3.1+s*.37,lay*1.7,s+13)));A[m]=b*gp*(.75+.55*e)*min(1.,m/9.)*min(1.,(M-1-m)/9.)
        stroke(O,X,Y,A,ym)
    for i in range(n//5):   # what falls back: down along the field, faster as it goes
        t=.18+.64*np.random.random();an=np.pi*t;e=np.sin(an);x=c-np.cos(an)*w*.5*(1+.16*e)+ln*e*e+np.random.normal()*th*.35;y=h*e**.95-th*.3*np.random.random();ll=h*(.12+.55*np.random.random()**1.5);b=br*.55*np.exp(.8*np.random.normal());sg=(x-c)*.35/h
        for m in range(M):
            u=m/(M-1);yy=y-ll*u;X[m]=x+sg*ll*u*u*.9+.007*gn(yy*24.,x*60.,s+15)+.003*gn(yy*70.,x*150.,s+16);Y[m]=max(0.,yy);A[m]=b*np.sin(np.pi*min(1.,u*.92+.04))**1.2*(.35+.9*max(0.,.4+gn(yy*40.,x*90.,s+17)))
        stroke(O,X,Y,A,ym)
@nb.njit
def hedge(O,c,w,h,n,br,ym,s):   # a hedge of flame: upright threads, leaning together
    M=40;X=np.zeros(M);Y=np.zeros(M);A=np.zeros(M)
    for i in range(n):
        x=np.random.normal()*.42;hh=h*np.exp(-x*x*2.2)*(.35+.75*np.random.random())*(1+.55*gn(x*7.+s,1.5,s));b=br*np.exp(.7*np.random.normal());le=.25*gn(x*3.+s,4.5,s+1)
        for m in range(M):
            u=m/(M-1);Y[m]=hh*u;X[m]=c+x*w+le*hh*u*u*2.+(gn(u*2.6+x*5.,x*9.+s,s+2)*.030+gn(u*7.,x*26.+s,s+3)*.010)*min(1.,u*3.)*(h/.10);A[m]=b*(1-u)**.7*(.4+.9*max(0.,.35+gn(u*5.,x*40.,s+4)))
        stroke(O,X,Y,A,ym)
@nb.njit
def fur(O,n,ym):   # the short jets that stand all along the edge
    M=14;X=np.zeros(M);Y=np.zeros(M);A=np.zeros(M)
    for i in range(n):
        x=np.random.random()*np.pi;g=gn(x*2.546*4,2.5,301,32//4);hh=(.006+.016*np.random.random()**1.5)*(1+1.1*g)+(.022*np.random.random() if np.random.random()<.05 else 0.);le=(gn(x*2.546*6,7.5,303,48//4)*1.1+np.random.normal()*.30);b=np.exp(.6*np.random.normal())
        for m in range(M):
            u=m/(M-1);Y[m]=hh*u;X[m]=x+le*hh*(u+.5*u*u);A[m]=b*(1-u)**1.1
        stroke(O,X,Y,A,ym)
def over(W,Hd):
    k=W/2048.;S=2;A=np.zeros((Hd*S,W*S));L=np.zeros((Hd*S,W*S));F=np.zeros((Hd*S,W*S));q=k*S;seed(7)
    for c,d,h,n,sk,sp,br in [(1.36,.21,.150,330,.10,.10,1.),(1.47,.10,.060,130,-.1,.08,1.1),(2.37,.17,.125,240,-.15,.1,.9),(1.80,.12,.055,120,.0,.1,.8),(.30,.24,.17,300,.1,.1,1.),(.62,.12,.07,120,0.,.1,.9),(2.86,.20,.13,260,.1,.1,.9),(.95,.14,.08,140,-.1,.1,.8)]:arcade(L,c,d,h,int(n*1.0),sk,sp,br,YM,int(c*100))
    for c,w,h,th,ln,n,br in [(2.00,.33,.265,.040,.060,2600,.62),(.05,.26,.20,.032,-.05,1700,.62),(2.70,.17,.12,.021,-.03,900,.7),(1.10,.18,.115,.021,-.03,900,.62)]:arch(A,c,w,h,th,ln,n,br*.5,YM,int(c*37)+3)
    for c,w,h,n in [(1.62,.13,.085,420),(2.27,.09,.060,260),(.75,.15,.10,420),(2.95,.10,.07,260),(.45,.10,.06,240),(1.22,.08,.05,200)]:hedge(A,c,w,h,n,.55,YM,int(c*53)+5)
    fur(F,int(15000*1.0),YM)
    out=[]
    for O,bl in ((A,.9),(L,.7),(F,.7)):
        O=gf(O,(bl*q,bl*q),mode=('nearest','wrap'));O=O.reshape(Hd,S,W,S).mean((1,3));out.append(O)
    return out
if __name__=='__main__':
    N=int(sys.argv[1]) if len(sys.argv)>1 else 1536;W=int(sys.argv[2]) if len(sys.argv)>2 else 2048;t=time.time();here=sys.argv[3] if len(sys.argv)>3 else os.path.dirname(os.path.abspath(__file__));im=lambda a:Image.fromarray((np.clip(a,0,1)*255+.5).astype('uint8'))
    if N:
        s=disc(N);print('disc',time.time()-t);im(s[0]).save(here+'/n_s0.webp',quality=58,method=6);im(s[1]).resize((768,768),Image.LANCZOS).save(here+'/n_s1.webp',quality=80,method=6);im(s[2]).resize((768,768),Image.LANCZOS).save(here+'/n_s2.webp',quality=80,method=6);im(s[3]).save(here+'/n_s3.webp',quality=92,method=6)
        f,g,a=s[:3];hh=g+(f-.5)*(.34+.5*np.clip(a-.5,0,1))-.42*np.clip(.5-a,0,1)*2*(.8+.4*f)+np.clip(a-.5,0,1)*f*.7
        c=np.stack([np.interp(hh,[0,.2,.42,.62,.85,1.1],v) for v in ([10,110,235,255,255,255],[1,14,82,168,226,250],[0,3,8,40,130,225])],-1);y,x=np.mgrid[0:N,0:N];r=np.hypot(x/N*2-1,y/N*2-1)*E;c[r>1.61]=0;Image.fromarray(c.astype('uint8')).save(here+'/look_disc.jpg',quality=92)
    if W:
        o=over(W,W//4);print('over',time.time()-t);tn=lambda a,p:(lambda v:np.clip(1-np.exp(-v*1.5),0,1)/(1-np.exp(-1.5)))(a/np.percentile(a[a>a.max()*.02],p));o=[np.clip(tn(o[0],98.6),0,1),np.clip(tn(o[1],97),0,1),np.clip(tn(o[2],99),0,1)]
        for i in range(3):im(o[i]).save(here+'/n_l%d.webp'%i,quality=70,method=6)
        from scipy.ndimage import map_coordinates as mc
        K=1200;y,x=np.mgrid[0:K,0:K].astype(float);px=(x-K*.42)/(K*.42);py=(y+K*.18)/(K*.42)*-1;r=np.hypot(px,py);an=np.arctan2(py,px)%np.pi;yy=np.maximum(r-1,0);s=lambda a:mc(a,[np.sqrt(yy/YM)*(W//4)-.5,an/np.pi*W-.5],order=1,mode='grid-wrap')*(yy>0)*(yy<YM)
        A,L,F=[s(a) for a in o];im3=np.stack([A*1.0+L*.95+F*.9,A*.40+L*.62+F*.45,A*.10+L*.28+F*.12],-1);im3+=np.stack([A**3*.6,A**3*.55,A**3*.4],-1);im(im3**.8).save(here+'/look_over.jpg',quality=92)
    print({f:os.path.getsize(here+'/'+f)//1024 for f in sorted(os.listdir(here)) if f.startswith(('n_s','n_l'))},time.time()-t)
