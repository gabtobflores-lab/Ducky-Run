"""Puts the rendered street, tower, sky, water and dust into the pictures the shader reads. python3 atlas.py   (folder full/, sim/sc)"""
import sys; sys.argv=[sys.argv[0]]
from comp import *
import json; from PIL import Image
D='full/'; W,H=1250,1600; TOPH=1420; S=lambda n,d=False: rd(D+n+'.exr',d)
rs=lambda a,w,h: np.stack([cv(a[...,i],w,h) for i in range(a.shape[2])],-1) if a.ndim==3 else cv(a,w,h)
def cv(a,w,h): return np.asarray(Image.fromarray(a.astype('f4'),'F').resize((w,h),Image.BOX if w*1.5<a.shape[1] else Image.BICUBIC))
enc=lambda c,K: np.clip(np.sqrt(np.maximum(c,0)/K),0,1)
lum=lambda c: c[...,:3]@np.array([.2126,.7152,.0722])
KG=np.array([1.05,.80,.52]); KC=2.2; KA=.30; KF=2.5; KS=2.0; AK=7.0; BK=1.0
k,z=S('street_key',True); a=S('street_amb'); f=S('street_fire'); al=k[...,3]
def fill(c,al,n=6):   # colour runs on a little past the edge, so nothing dark or light creeps in when it is scaled
    c=c.copy(); m=al>.02; c[m]=c[m]/al[m][...,None]; w=m.astype('f4')
    b=np.stack([gf(c[...,i]*w,n) for i in range(3)],-1)/(gf(w,n)[...,None]+1e-4); return np.where(m[...,None],c,b)
tiles={}; SH=dict(tint=dict(w=1048,c=[4,4,0],a=np.zeros((2400,1048,3),'f4')),light=dict(w=2048,c=[4,4,0],a=np.zeros((2600,2048,1),'f4')))
def slot(n,im,at=None):   # colour goes on one sheet, grey on the other
    o=SH['light' if im.ndim==2 else 'tint']; im=im[...,None] if im.ndim==2 else im; h,w=im.shape[:2]; cur=o['c']
    if at is None:
        if cur[0]+w+4>o['w']: cur[0]=4; cur[1]+=cur[2]+6; cur[2]=0
        x,y=cur[0],cur[1]; cur[0]+=w+8; cur[2]=max(cur[2],h)
    else: x,y=at; cur[2]=max(cur[2],y+h-cur[1])
    o['a'][y-3:y+h+3,x-3:x+w+3]=np.pad(im,((3,3),(3,3),(0,0)),mode='edge'); tiles[n]=[x,y,w,h]
# ---- the street and the tower: the light of the fire on them, in colour, and what they cover
key=fill(k[...,:3]*KG,al); st=np.dstack([enc(key,KC),al])[:TOPH]
tk=S('tower_key'); ta=S('tower_amb'); tf=S('tower_fire'); ys,xs=np.where(tk[...,3]>.02); X0,X1,Y0,Y1=max(xs.min()-6,0),xs.max()+7,max(ys.min()-6,0),ys.max()+7; print('tower',X0,X1,Y0,Y1); c=slice(Y0,Y1),slice(X0,X1); tw=np.dstack([enc(fill(tk[c][...,:3]*KG,tk[c][...,3]),KC),tk[c][...,3]])
AW=W+8+(X1-X0)+4; art=np.zeros((TOPH,AW,4),'f4'); art[:,:W]=st; tx=W+6; art[4:4+Y1-Y0,tx:tx+X1-X0]=tw; tiles['TW']=[tx,4,X1-X0,Y1-Y0]
Image.fromarray((np.clip(art,0,1)*255+.5).astype('u1')).save('city.png')
# ---- the rest
amb=fill(a[...,:3],a[...,3])[:TOPH]; slot('AM',enc(lum(amb),KA)); AC=[(amb[al[:TOPH]>.5].mean(0)/lum(amb[al[:TOPH]>.5].mean(0)[None])[0]).tolist()]
ft=fill(tf[c][...,:3],tk[c][...,3]); at=fill(ta[c][...,:3],tk[c][...,3]); slot('TA',enc(lum(at),KA)); slot('TF',enc(lum(ft),KF))
dp=np.where(al>.02,60./(60.+np.minimum(z,4000)),0); m=al>.4; w=m.astype('f4'); dd=gf(dp*w,5)/(gf(w,5)+1e-4); dp=np.where(m,dp,dd); slot('DP',rs(dp[:TOPH],521,592),(1262,950)); ff=fill(f[...,:3],f[...,3])[:TOPH]*al[:TOPH,:,None]; slot('FI',enc(lum(rs(ff,625,710)),KF),(4,1432)); SH['light']['c'][:]=[637,1546,596]
fk,fz=S('far_key',True); fa=S('far_amb'); q=slice(int(.30*H),int(.62*H)); slot('FA',rs(fk[...,3][q],1000,410)); 
sk=np.mean([np.load(D+'sky%d.npy'%i) for i in (1,2,3) if os.path.exists(D+'sky%d.npy'%i)],0); sk=np.stack([gf(sk[...,i],.6) for i in range(4)],-1); 
yy=np.linspace(0,1,sk.shape[0])[:,None,None]; hi=np.clip((.42-yy)/.30,0,1); bl=np.stack([gf(sk[...,i],64) for i in range(3)],-1); wd=np.stack([gf(sk[...,i],150) for i in range(3)],-1); c_=sk[...,:3]*(1-hi*.96)+bl*hi*.96; L_=lum(c_)[...,None]; M_=lum(wd)[...,None]*1.05; sk[...,:3]=c_*(1-hi)+hi*np.where(L_>M_,c_*(M_+(L_-M_)*.16)/np.maximum(L_,1e-5),c_); sk[...,3:]=sk[...,3:]+(1-sk[...,3:])*np.clip((.36-yy)/.14,0,1); rm=sk[...,:3].mean(1,keepdims=True); sk[...,:3]+=(rm-sk[...,:3])*hi*.72   # overhead the smoke is even and dark: nothing there may draw the eye
slot('SK',enc(rs(sk[...,:3],1024,794),KS)); slot('SA',rs(sk[...,3],256,198))
mk,mz=S('mirror_key',True); ma=S('mirror_amb'); fl=lambda q:q[::-1]; mal=fl(mk[...,3]); mc=fl(fill(mk[...,:3]*KG+ma[...,:3]*1.0,mk[...,3])); q=slice(int(.6*H*mal.shape[0]/H),None); slot('MI',enc(rs(mc[q],625,320),KC)); slot('MA',rs(mal[q],625,320))
for n,i in (('A0','air0_key'),('A1','air1_key')): slot(n,np.clip(rs(S(i)[...,0]/AK,250,320),0,1)**.5)
for n in ('B0','B1'): b=np.load(D+n+'.npy'); hy=np.clip((.30-np.linspace(0,1,b.shape[0]))/.22,0,1)[:,None,None]; b=b+(b.mean(1,keepdims=True)-b)*hy*.85; slot(n,np.clip(b/BK,0,1)**.5)
print(tiles); H1={}
for n,o in SH.items(): HP=o['c'][1]+o['c'][2]+4; q=(np.clip(o['a'][:HP],0,1)*255+.5).astype('u1'); Image.fromarray(q if q.shape[2]==3 else q[...,0]).save(n+'.png'); H1[n]=[o['w'],HP]
for n in SH:   # no two tiles may lie on each other
    q=[(k,tiles[k]) for k in tiles if k!='TW' and (k in ('SK','MI','B0','B1'))==(n=='tint')]
    for i,(p,a) in enumerate(q):
        for r_,b in q[i+1:]: assert a[0]+a[2]+3<=b[0] or b[0]+b[2]+3<=a[0] or a[1]+a[3]+3<=b[1] or b[1]+b[3]+3<=a[1],(p,r_,a,b)
json.dump(dict(t=tiles,A=[AW,TOPH],P=H1['tint'],L=H1['light'],K=dict(KC=KC,KA=KA,KF=KF,KS=KS,AK=AK,BK=BK),TB=[X0/W,Y0/H,(X1-X0)/W,(Y1-Y0)/H],AC=AC),open('atlas.json','w'),default=float)
for n,qq in (('city',82),('tint',82),('light',80)): im=Image.open(n+'.png'); (im.convert('RGB') if im.mode=='L' else im).save(n+'.webp',quality=qq,method=6,alpha_quality=80); print(n,im.size,os.path.getsize(n+'.webp'))
