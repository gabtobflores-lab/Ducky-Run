# the living world's surface, seen from close by: a patch of it (stereographic, the star's side up) with real weather: great curling systems, fronts, fields of small cumulus, each lit and shadowed by a low sun. R: how thick the cloud is; G: the light on it; B: the ground's height (.5: the shore)
import numpy as np, numba as nb, sys, time
from PIL import Image
from scipy.ndimage import gaussian_filter as gf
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
def bil(x,y,o,s,g=.5):   # puffs: round on top, creased between
    a=.5;r=0.;t=0.
    for i in range(o): r+=a*(1-abs(gn(x,y,s+i))*2.0);t+=a;X=x*1.62+y*1.18;y=-x*1.18+y*1.62;x=X+3.7;a*=g
    return r/t
@nb.njit(inline='always')
def rid(x,y,o,s):
    a=.5;r=0.;w=1.;t=0.
    for i in range(o):
        n=1-abs(gn(x,y,s+i))*1.7
        if n<0:n=0.
        n=n*n*w;r+=a*n;t+=a;w=min(1.,n*2);X=x*1.62+y*1.18;y=-x*1.18+y*1.62;x=X+3.7;a*=.55
    return r/t
@nb.njit(inline='always')
def puff(x,y,s,jit):   # single puffs, each its own size
    ix=int(np.floor(x));iy=int(np.floor(y));m=0.
    for a in range(-1,2):
        for b in range(-1,2):
            q=h(ix+a,iy+b,s);px=ix+a+.5+((q&1023)/1023.-.5)*jit;py=iy+b+.5+(((q>>10)&1023)/1023.-.5)*jit;r=.30+.62*((q>>20)&1023)/1023.;d=1-((px-x)**2+(py-y)**2)/(r*r)
            if d>0: m=1-(1-m)*(1-d)
    return m
@nb.njit(inline='always')
def wor(x,y,s):   # 1 in the middle of a puff, 0 in the crease between two
    ix=int(np.floor(x));iy=int(np.floor(y));m=9.
    for a in range(-1,2):
        for b in range(-1,2):
            q=h(ix+a,iy+b,s);dx=ix+a+(q&1023)/1023.-x;dy=iy+b+((q>>10)&1023)/1023.-y;d=dx*dx+dy*dy
            if d<m:m=d
    return 1-min(1.,np.sqrt(m)*1.05)
@nb.njit(inline='always')
def wf(x,y,s): return wor(x,y,s)*.50+wor(x*2.1+3.1,y*2.1+1.7,s+1)*.27+wor(x*4.3+7.7,y*4.3+2.9,s+2)*.15+wor(x*8.9+1.3,y*8.9+5.1,s+3)*.08
V=np.array([[.20,.17,.150,2.3],[-.36,.40,.16,-1.7],[-.14,-.30,.15,1.8],[.44,-.14,.14,-1.5]],np.float64)   # the storms: where, how large, how far they have turned
@nb.njit(parallel=True)
def run(N,E):
    O=np.zeros((N,N,7))
    for j in nb.prange(N):
        for i in range(N):
            x=((i+.5)/N*2-1)*E;y=(1-(j+.5)/N*2)*E;X=x;Y=y
            for k in range(4):
                dx=X-V[k,0];dy=Y-V[k,1];r2=(dx*dx+dy*dy)/(V[k,2]*V[k,2]);a=V[k,3]*np.exp(-r2*1.1)/(1+.6*r2);c=np.cos(a);s=np.sin(a);X=V[k,0]+c*dx-s*dy;Y=V[k,1]+s*dx+c*dy
            wx=fbm(X*2.2+1,Y*2.2,5,11);wy=fbm(X*2.2,Y*2.2+9,5,21);A=X+wx*.22;B=Y+wy*.22
            big=fbm(A*2.1+4,B*2.9,9,31,.56)                                   # the systems
            # what the edges break into: puffs, not threads. They stand where they stand; the wind only bends them a little
            px=x+wx*.030;py=y+wy*.030
            O[j,i,4]=wf(px*15,py*15,41)*.55+wf(px*44,py*44,47)*.45
            st=fbm(A*3.4+B*1.2,B*8.+7,7,51,.60)                              # high cloud, drawn out along the wind
            C=x+wx*.10+(X-x)*.35;Q=y+wy*.10+(Y-y)*.35
            O[j,i,5]=fbm(C*7.+2,Q*9.+5,5,131,.58);O[j,i,6]=fbm(A*6.+2,B*15.,6,141,.6)
            cell=wf(px*34,py*34,71)                                          # small cumulus, in fields
            reg=fbm(x*3.4+8,y*3.4,4,91)
            O[j,i,0]=big+.10*fbm(A*7.,B*9.,4,61,.5);O[j,i,1]=st;O[j,i,2]=cell+reg*.55+fbm(px*9+3,py*9,4,97)*.35
            lx=x+fbm(x*5,y*5+3,6,101)*.10;ly=y+fbm(x*5+7,y*5,6,111)*.10
            O[j,i,3]=fbm(lx*2.3+11.2,ly*2.3+3.9,10,121,.53)+.10*rid(lx*7,ly*7,6,131)*max(0.,fbm(lx*2.3+11.2,ly*2.3+3.9,3,121)+.08)*2.4
    return O
@nb.njit(parallel=True)
def light(H,dx,dy,el,S,step):   # how much of the sun reaches each place across the heights of the cloud (dx, dy: towards the sun)
    N=H.shape[0];O=np.ones((N,N))
    for j in nb.prange(N):
        for i in range(N):
            z=H[j,i];o=0.
            for k in range(1,S):
                q=k*step;a=i+dx*q;b=j+dy*q
                if a<0 or b<0 or a>=N-1 or b>=N-1:break
                ia=int(a);ib=int(b);fa=a-ia;fb=b-ib;hh=(H[ib,ia]*(1-fa)+H[ib,ia+1]*fa)*(1-fb)+(H[ib+1,ia]*(1-fa)+H[ib+1,ia+1]*fa)*fb
                d=(hh-z-q*el)/(1.2+q*.10)
                if d>o:o=d
            O[j,i]=1/(1+o*2.2)
    return O
if __name__=='__main__':
    N=int(sys.argv[1]) if len(sys.argv)>1 else 1280;t=time.time();E=.62;O=run(N,E);k=N/1280.
    sm=lambda a,b,v:(lambda q:q*q*(3-2*q))(np.clip((v-a)/(b-a),0,1))
    big,st,cell,g=[O[...,i] for i in range(4)];ed=O[...,4];ed=(ed-ed.mean())/ed.std();nz=lambda a:(a-a.mean())/a.std();bn=nz(big);sn=nz(st);cn=nz(cell)
    mid=nz(O[...,5]);thin=nz(O[...,6])
    body=np.clip((bn+.55*mid+.35)/2.9,0,1)                                      # the systems, with their own gaps and bands; from nothing to deep over a long way
    er=.62*sm(1.9,-1.9,ed)+.10                                                   # how much the creases between the puffs take away
    dens=np.clip((body-er*(1-.80*body))/(1-er*(1-.80*body)),0,1);dens=sm(.0,.60,dens)
    veil=sm(.05,.75,body)*(.34+.30*sm(-1,1.6,thin))*sm(.95,.4,dens)              # and a thin veil about them
    cum=sm(.85,1.85,cn)*sm(.9,-.5,bn)                                            # small cloud, where there is no great system
    ci=sm(.4,2.6,sn+.5*bn)*.42                                                   # high thin cloud
    T=1-(1-dens*.97)*(1-cum*.88)*(1-ci)*(1-veil);rel=np.clip(.5+ed*.24,0,1);H=(gf(dens,2.2*k)*11+dens*(rel*6.5+np.clip(mid,-1,2)*1.6)+cum*5.0+ci*1.0+veil*1.5)*k
    Hs=gf(H,.7*k);L=light(Hs,.10,-1.,.40,72,1.35*k)
    gy,gx=np.gradient(gf(H,1.1*k));n=1/np.sqrt(1+gx*gx+gy*gy);lam=np.clip(.70+(-gx*.10+gy*1.0)*.42*n,0,1.5)
    G=(.34+.66*L)*(.30+.80*lam);G=G*(.74+.26*sm(0,.8,T));G=np.clip(G/np.percentile(G[T>.35],98.5),0,1)
    yy=(1-(np.arange(N)+.5)/N*2)[:,None]*E;g=g-.17*np.exp(-((yy-.045)/.075)**2)+.13*sm(-.06,-.16,yy);gg=(g-np.percentile(g,56))/(g.std()*5.2)+.5;gg=np.clip(gg,0,1)
    print('t',time.time()-t,'cover',T.mean(),'land',(gg>.5).mean())
    im=np.stack([T,G,gg],-1);Image.fromarray((im*255+.5).astype('uint8')).save('wx.png')
    # a quick look at it, flat
    land=gg>.5;sea=np.array([.010,.045,.13])+np.array([.01,.07,.09])*np.clip((gg[...,None]-.42)/.08,0,1)*.6;la=np.array([.10,.11,.06])+np.array([.18,.13,.07])*np.clip((gg[...,None]-.5)*4,0,1);c=np.where(land[...,None],la,sea)
    c=c*(.45+.55*light(Hs,.10,-1.,.40,72,1.35*k)[...,None]);c=c*(1-T[...,None])+T[...,None]*(G[...,None]*np.array([1.,.98,.95])+(1-G[...,None])*np.array([.10,.15,.26]))*.95
    Image.fromarray((np.clip(c,0,1)**(1/2.2)*255).astype('uint8')).save('wx_look.jpg',quality=90)
