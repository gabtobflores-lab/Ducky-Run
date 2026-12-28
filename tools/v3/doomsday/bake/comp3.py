from comp import *
ex=float(sys.argv[1]) if len(sys.argv)>1 else 1.; SKX=1.15
S=lambda n,d=False: rd('full/'+n+'.exr',d)
k,z=S('street_key',True); a=S('street_amb'); f=S('street_fire'); tf=S('tower_fire') if True else None; fk,fz=S('far_key',True); fa=S("far_amb"); tk,tz=S('tower_key',True); tk=tk*(0 if 'notower' in sys.argv else 1); ta=S('tower_amb'); h,w=z.shape; x,y=grid(w,h)
air=[np.stack([zoom(q[...,c],(h/q.shape[0],w/q.shape[1]),order=1)[:h,:w] for c in range(1)],-1) for q in (S('air0_key'),S('air1_key'))]
sk=np.mean([np.load('full/sky%d.npy'%i) for i in (1,2,3)],0); yy=(.5-y)/.62*sk.shape[0]-.5; xx=(x/.80+.5)*sk.shape[1]-.5
from scipy.ndimage import map_coordinates as mc
sk=np.stack([mc(sk[...,c],[yy,xx],order=1,mode='nearest') for c in range(4)],-1)
d=dirs(x,y); c=np.clip(d@KEY,0,1)[...,None]; e=np.maximum(d[...,2],0)[...,None]
clear=(np.array([1.,.33,.07])*(4.6*np.exp(-e*13.)*(.25+.75*c**10)+1.1*np.exp(-e*4.)*c**12)+np.array([1.,.56,.22])*3.*np.exp(-e*26.)*c**30)+np.array([.020,.040,.052])   # the bare sky behind the smoke
def fog(col,zz,m=1.): hh=np.maximum(EYE+(y+.10)/FOC*zz,0); T=np.exp(-zz/520.*m*(.12+.88*np.exp(-hh/55.)))[...,None]; return T
A=air[0 if 'notower' in sys.argv else 1]
print('air',A.max(),np.percentile(A,[50,90,99])); warm=np.array([1.,.335,.075]); amb=np.array([.030,.058,.074])
hz=lambda T: warm*A*1.0*(1-T)+amb*(1-T)*(.6+.4*(1-e))+warm*.10*(1-T)*c**6
def over(bg,L,zz,al): T=fog(None,zz); return bg*(1-al)+al*(L*T+0*hz(T))+0
bg=clear*(1-sk[...,3:])+sk[...,:3]*SKX
Tall=fog(None,np.where(k[...,3]>.5,z,np.where(tk[...,3]>.5,tz,np.where(fk[...,3]>.5,fz,1500.))))
KG=np.array([1.05,.80,.52]); AG=1.
c1=bg*(1-.55*np.exp(-e*14.)); 
for (q,qa,zz) in ((fk,fa,fz),(tk,ta,tz),(k,a,z)):
    al=q[...,3:]; L=q[...,:3]*KG+qa[...,:3]*AG+(f[...,:3] if q is k else tf[...,:3] if q is tk and tf is not None else 0); c1=c1*(1-al)+L*fog(None,np.minimum(zz,5e3))*(al>0)
skyw=(1-np.maximum(np.maximum(k[...,3],tk[...,3]),fk[...,3]))[...,None]; hs=hz(Tall); g=c1+hs*(1-skyw)+hs*skyw*(.10+.90*np.exp(-e*9.))
water=y<-.10; 
# the mirror: what stands above, upside down, rippled
yr=(-.20-y); jy=(.5-yr)*h-.5; r=np.random.RandomState(3); d2=EYE*FOC/np.maximum(-.10-y,.0008); nx=gf(r.normal(size=(h,w)),(.8,5)); ny=gf(r.normal(size=(h,w)),(.7,6)); am=np.clip((-.10-y)*22,0,3.); jx=np.arange(w)[None]+nx*18*am*h/640; jy=jy+ny*60*am*h/640
m=np.stack([mc(g[...,i],[jy,jx],order=1,mode='nearest') for i in range(3)],-1); co=(-.10-y)/np.sqrt((y+.10)**2+FOC**2); F=(.06+.94*np.clip(1-co,0,1)**5)[...,None]*.95
Tw=fog(None,np.minimum(d2,3000.)); wat=(m*F+np.array([.004,.008,.011]))*1.+hz(Tw)*.55; al=k[...,3:]; T0=fog(None,z); g=np.where(water[...,None],wat*(1-al)+(k[...,:3]*KG+a[...,:3]*AG+f[...,:3])*T0+hz(T0)*al,g)
g0_=g; g=bloom(g,h/170); L=(g@np.array([.2126,.7152,.0722]))[...,None]; w_=np.exp(-L*7.); g=g*(1-w_)+w_*(L+(g-L)*.75)*np.array([.80,1.02,1.16]); NT='notower' in sys.argv; b_=np.minimum(g0_,6.); hh_=h; B=.09*gf(b_,(hh_/170,hh_/170,0))+.05*gf(b_,(hh_/42,hh_/42,0))*np.array([1.,.8,.6]); np.save('full/B0.npy' if NT else 'full/B1.npy',np.stack([np.asarray(Image.fromarray(B[...,i].astype('f4'),'F').resize((250,320),Image.BOX)) for i in range(3)],-1)); im=film(g,ex); im=(im*255).astype('u1'); Image.fromarray(im).save('c.png'); m=int(h*.462/2); Image.fromarray(im[:,w//2-m:w//2+m]).resize((int(2*m*1400/h),1400),3).save('c_ph.png'); Image.fromarray(im).resize((int(w*1400/h),1400),3).save('c_w.png')
