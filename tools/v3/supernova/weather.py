# the living world's surface, seen from close by: a patch of it (stereographic, the star's side up; finest in the middle, where a phone looks, coarser to the sides: WX, below) with real weather. The air moves: a slow
# wind with four storms turning in it. Everything that floats is followed back along that wind to where it came from, which is what draws cloud out into bands, hooks and spirals. Then what a satellite sees: great
# systems, sheets of small cells, streets of cumulus, thin ice cloud above it all; lit by a low sun. n_w0: how thick the cloud is; n_w1: the light on it; n_w2: the ground's height (.5: the shore). python3 weather.py makes them here in under a minute; python3 weather.py look: only a picture to judge them by
import numpy as np, numba as nb, sys, time, os
from PIL import Image
from scipy.ndimage import gaussian_filter as gf, gaussian_filter1d as g1
@nb.njit(inline='always')
def h(ix,iy,s):
    n=(ix*374761393+iy*668265263+s*974711)&0xffffffff
    n=((n^(n>>13))*1274126177)&0xffffffff; return (n^(n>>16))&0xffffffff
@nb.njit(inline='always')
def gn(x,y,s):
    ix=int(np.floor(x));iy=int(np.floor(y));fx=x-ix;fy=y-iy;u=fx*fx*fx*(fx*(fx*6-15)+10);v=fy*fy*fy*(fy*(fy*6-15)+10);r=0.
    for a in range(2):
        for b in range(2):
            an=(h(ix+a,iy+b,s)&4095)/4096.*6.2831853;d=np.cos(an)*(fx-a)+np.sin(an)*(fy-b);r+=d*(u if a else 1-u)*(v if b else 1-v)
    return r*1.5
@nb.njit(inline='always')
def fbm(x,y,o,s,g=.5):
    a=.5;r=0.
    for i in range(o): r+=a*gn(x,y,s+i);X=x*1.62+y*1.18;y=-x*1.18+y*1.62;x=X+3.7;a*=g
    return r
@nb.njit(inline='always')
def rid(x,y,o,s):
    a=.5;r=0.;w=1.;t=0.
    for i in range(o):
        n=1-abs(gn(x,y,s+i))*1.7
        if n<0:n=0.
        n=n*n*w;r+=a*n;t+=a;w=min(1.,n*2);X=x*1.62+y*1.18;y=-x*1.18+y*1.62;x=X+3.7;a*=.55
    return r/t
@nb.njit(inline='always')
def wor(x,y,s):   # 1 in the middle of a puff, 0 in the crease between two
    ix=int(np.floor(x));iy=int(np.floor(y));m=9.
    for a in range(-1,2):
        for b in range(-1,2):
            q=h(ix+a,iy+b,s);dx=ix+a+(q&1023)/1023.-x;dy=iy+b+((q>>10)&1023)/1023.-y;d=dx*dx+dy*dy
            if d<m:m=d
    return 1-min(1.,np.sqrt(m)*1.05)
@nb.njit(inline='always')
def puff(x,y,s):   # single puffs, each its own size, many of them missing
    ix=int(np.floor(x));iy=int(np.floor(y));m=0.
    for a in range(-1,2):
        for b in range(-1,2):
            q=h(ix+a,iy+b,s);px=ix+a+.5+((q&1023)/1023.-.5)*.95;py=iy+b+.5+(((q>>10)&1023)/1023.-.5)*.95;z=((q>>20)&1023)/1023.;r=.16+.80*z*z*z;d=1-((px-x)**2+(py-y)**2)/(r*r)
            if d>0: m=1-(1-m)*(1-d)
    return m
K,EX,EY=2.6,.80,.40   # how the picture is laid out: x = EX sinh(K s)/sinh(K), y = EY s
ST=np.array([[.058,-.030,.062,1.],[-.205,.150,.085,1.],[-.120,-.155,.050,-1.],[.36,.02,.09,1.],[-.47,-.06,.09,1.],[.235,.215,.07,-1.]],np.float64)   # the storms: where, how large, which way they turn
@nb.njit(inline='always')
def psi(x,y):
    p=.060*fbm(x*2.4+1,y*4.2,2,11)+.016*fbm(x*8.+5,y*11.,2,17)
    return p
@nb.njit(inline='always')
def wind(x,y):
    e=.002;p=psi(x,y);u=(psi(x,y+e)-p)/e;v=-(psi(x+e,y)-p)/e;u+=.10*np.sin(y*11.)
    for k in range(ST.shape[0]):
        dx=x-ST[k,0];dy=y-ST[k,1];q=np.sqrt(dx*dx+dy*dy)/ST[k,2];w=ST[k,3]*.62*np.exp(-q*q*.45)/(.35+q)*min(1.,q*4.)/max(q*ST[k,2],1e-5)*ST[k,2]
        u-=dy/ST[k,2]*w*.62;v+=dx/ST[k,2]*w*.62;u-=dx*w*.55*.8;v-=dy*w*.55*.8   # round, and slowly inwards
    return u,v
@nb.njit(parallel=True)
def winds(Gx,Gy):   # that wind, once for every place
    O=np.zeros((Gy,Gx,2))
    for j in nb.prange(Gy):
        for i in range(Gx): O[j,i,0],O[j,i,1]=wind((i/(Gx-1)*2-1)*1.1,(1-j/(Gy-1)*2)*.62)
    return O
@nb.njit(inline='always')
def at(V,x,y):
    a=min(V.shape[1]-1.001,max(0.,(x/1.1*.5+.5)*(V.shape[1]-1)));b=min(V.shape[0]-1.001,max(0.,(.5-y/.62*.5)*(V.shape[0]-1)));i=int(a);j=int(b);f=a-i;g=b-j
    return (V[j,i,0]*(1-f)+V[j,i+1,0]*f)*(1-g)+(V[j+1,i,0]*(1-f)+V[j+1,i+1,0]*f)*g,(V[j,i,1]*(1-f)+V[j,i+1,1]*f)*(1-g)+(V[j+1,i,1]*(1-f)+V[j+1,i+1,1]*f)*g
@nb.njit(parallel=True)
def run(W,H,x0,x1,V):
    O=np.zeros((H,W,15));sK=np.sinh(K)
    for j in nb.prange(H):
        y=(1-(j+.5)/H*2)*EY
        for i in range(W):
            s=x0+(i+.5)/W*(x1-x0);x=EX*np.sinh(K*s)/sK;X=x;Y=y;X1=x;Y1=y
            n=30;dt=.21/n
            for k in range(n):
                u,v=at(V,X,Y);a=X-u*dt*.5;b=Y-v*dt*.5;u,v=at(V,a,b);X-=u*dt;Y-=v*dt
                if k==9:X1=X;Y1=Y
            big=fbm(X*3.1+4.3,Y*4.6+1.1,10,31,.55);sto=0.;eye=0.;arm=0.;fin=0.
            for k in range(ST.shape[0]):
                dx=x-ST[k,0];dy=y-ST[k,1];q=np.sqrt(dx*dx+dy*dy)/ST[k,2];nq=fbm(x*16.+k,y*16.,5,171)*1.5;ta=np.arctan2(dy,dx)*ST[k,3]+1.75*np.log(q+.12)+nq*.55;en=np.exp(-((q-1.05)/.72)**2);arm+=en*(np.cos(2*ta)*.62+np.cos(5*ta+nq*2+1.)*.30);fin+=np.exp(-((q-.75)/.55)**2)*np.cos(13*ta+nq*5.);sto+=np.exp(-(q/.85)**2);eye+=np.exp(-(q/.075)**2)
            O[j,i,13]=arm;O[j,i,14]=fin;O[j,i,0]=big;O[j,i,1]=sto;O[j,i,2]=eye
            wx=fbm(X1*9.,Y1*9.+3,4,61)*.018;wy=fbm(X1*9.+7,Y1*9.,4,65)*.018
            O[j,i,3]=fbm(X1*26.+2,Y1*30.,7,71,.60)                                  # torn stuff, carried a little way
            O[j,i,4]=fbm(X*9.+1,Y*26.,7,81,.62)                                     # ice cloud, drawn right out
            px=x+wx;py=y+wy
            O[j,i,5]=wor(px*205,py*205,91)*.50+wor(px*450,py*450,93)*.50            # sheets of small cells
            st=fbm((X1*.8+Y1*.6)*7.,(Y1*.8-X1*.6)*62.,3,97)
            O[j,i,6]=puff(px*480,py*480,101)*.75+puff(px*900+3,py*900,103)*.5*(.5+st);O[j,i,7]=fbm(X1*6.2+8,Y1*7.4,5,107)+st*.55   # cumulus, in streets
            O[j,i,8]=fbm(X1*4.4+15,Y1*5.2,4,113)
            O[j,i,10]=fbm(px*38.+5,py*44.,9,141,.68)                                  # as real cloud is torn: as rough close by as from afar
            O[j,i,11]=rid(X1*17.+3,Y1*30.+fbm(X1*8.,Y1*8.,3,151)*2.,6,153)            # long fine rolls
            O[j,i,12]=fbm(X1*13.,Y1*16.+9,6,157,.6)
            lx=x+fbm(x*5,y*5+3,6,101)*.10;ly=y+fbm(x*5+7,y*5,6,111)*.10
            O[j,i,9]=fbm(lx*2.3+11.2,ly*2.3+3.9,11,121,.53)+.10*rid(lx*7,ly*7,7,131)*max(0.,fbm(lx*2.3+11.2,ly*2.3+3.9,3,121)+.08)*2.4
    return O
@nb.njit(parallel=True)
def old(N,E):   # the lands are measured on this, so that they stay where they always were
    O=np.zeros((N,N))
    for j in nb.prange(N):
        for i in range(N):
            x=((i+.5)/N*2-1)*E;y=(1-(j+.5)/N*2)*E;lx=x+fbm(x*5,y*5+3,6,101)*.10;ly=y+fbm(x*5+7,y*5,6,111)*.10
            O[j,i]=fbm(lx*2.3+11.2,ly*2.3+3.9,10,121,.53)+.10*rid(lx*7,ly*7,6,131)*max(0.,fbm(lx*2.3+11.2,ly*2.3+3.9,3,121)+.08)*2.4
    return O
@nb.njit(parallel=True)
def light(H,el,S,step):   # how much of the sun, low over the top of the picture, reaches each place
    h_,w_=H.shape;O=np.ones((h_,w_))
    for i in nb.prange(w_):
        for j in range(h_):
            z=H[j,i];o=0.
            for k in range(1,S):
                q=k*step;b=j-q
                if b<0:break
                ib=int(b);fb=b-ib;hh=H[ib,i]*(1-fb)+H[min(ib+1,h_-1),i]*fb;d=(hh-z-q*el)/(1.2+q*.10)
                if d>o:o=d
            O[j,i]=1/(1+o*1.8)
    return O
sm=lambda a,b,v:(lambda q:q*q*(3-2*q))(np.clip((v-a)/(b-a),0,1))
def make(W,H,x0=-1.,x1=1.):
    O=run(W,H,x0,x1,winds(1400,800));k=H/1536.;big,sto,eye,torn,ice,cell,cum,reg,rg2,g,ruf,rol,mid,arm,fin=[O[...,i] for i in range(15)]
    big=big*(1-.62*sto)+.62*sto*gf(big,5.*k);c=big*1.55+sto*.40-.20+mid*(.42-.25*sto)+arm*.42                                                          # the systems: deep in the middle, and torn, at every size, towards their edge
    e=ruf*.95+torn*.40;body=sm(-.06,.34,c+e*(.62-.30*sm(.1,.6,c)));body=np.clip(body*(.80+.30*sm(.0,.5,c)+.30*ruf)-eye*1.1,0,1)
    deep=sm(.20,.60,c)*body;veil=sm(-.30,.35,c+.25*ice)*.26*(.75+.35*rol)                     # a thin veil runs ahead of them
    sheet=sm(.05,.42,rg2+.30*mid+.25*ruf)*sm(.60,.10,body)*sm(.18,.70,cell*.75+.55*ruf+.25)*.62   # sheets of small cells, never closed
    pop=sm(.02,.42,reg+.35*mid)*sm(.30,.05,body)*sm(.16,1.,cum)*.66*(1-sheet)
    cir=(1-.8*sto)*sm(.10,.75,ice*.9+.30*c+.55*(rol-.35))*.42*(1-.5*deep)
    T=1-(1-body*.985)*(1-sheet)*(1-pop)*(1-cir)*(1-veil)
    Hh=(gf(body,1.4*k)*7.+deep*(4.+7.*np.clip(ruf*1.3+.35,0,1.4)+2.2*cell+1.1*rol+2.6*np.clip(mid+.3,0,1)+5.*np.clip(arm,0,1)+1.5*fin)+body*ruf*5.+sheet*(1.2+2.0*cell)+pop*3.4+cir*.8)*k
    Hs=gf(Hh,.6*k);L=light(Hs,.42,56,1.4*k);gy=np.gradient(gf(Hh,.9*k),axis=0);gx=np.gradient(gf(Hh,.9*k),axis=1);n=1/np.sqrt(1+gx*gx+gy*gy);lam=np.clip(.72+(gy*.95-gx*.12)*.40*n,0,1.5)
    G=(.46+.54*L)*(.36+.74*lam)*(.70+.30*sm(0,.85,T));G=np.clip(G/np.percentile(G[T>.35],98.5),0,1)
    o=old(320,.62);yo=(1-(np.arange(320)+.5)/320*2)[:,None]*.62;adj=lambda a,y:a-.17*np.exp(-((y-.045)/.075)**2)+.13*sm(-.06,-.16,y);o=adj(o,yo);yy=(1-(np.arange(H)+.5)/H*2)[:,None]*EY;gg=np.clip((adj(g,yy)-np.percentile(o,56))/(o.std()*5.2)+.5,0,1)
    return T,G,gg,Hs
def look(T,G,gg,Hs,f):
    land=gg>.5;sea=np.array([.006,.032,.10])+np.array([.01,.09,.10])*np.clip((gg[...,None]-.455)/.045,0,1)**1.5*.8;la=np.array([.045,.075,.028])+np.array([.16,.10,.05])*np.clip((gg[...,None]-.52)*5,0,1);c=np.where(land[...,None],la,sea);c=c*(.35+.65*light(Hs,.42,56,1.4*T.shape[0]/1536.)[...,None])
    c=c*(1-T[...,None])+T[...,None]*(G[...,None]*np.array([1.,.98,.95])+(1-G[...,None])*np.array([.16,.22,.34]))*.95;Image.fromarray((np.clip(c,0,1)**(1/2.2)*255).astype('uint8')).save(f,quality=92)
if __name__=='__main__':
    t=time.time();here=os.path.dirname(os.path.abspath(__file__))
    if len(sys.argv)>1 and sys.argv[1]=='look':T,G,gg,Hs=make(1000,1536,-.49,.49);print(time.time()-t,'cover',T.mean());look(T,G,gg,Hs,'look_wx.jpg')
    else:
        T,G,gg,Hs=make(2048,1536);print(time.time()-t,'cover',T.mean(),'land',(gg>.5).mean())
        for n,a,q in(('n_w0',T,60),('n_w1',G,58),('n_w2',gg,78)):Image.fromarray((a*255+.5).astype('uint8')).save((sys.argv[1] if len(sys.argv)>1 else here)+'/'+n+'.webp',quality=q,method=6)
