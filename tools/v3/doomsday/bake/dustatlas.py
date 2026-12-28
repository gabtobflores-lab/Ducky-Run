"""All the dust as one sheet of grey pictures: python3 dustatlas.py -> dust.webp, dust.json.  First what rises where the tower stood (light and cover), then the wall that comes up the street; small ones: how each picture moves into the next, and how far off the wall is"""
import numpy as np, cv2, json, os, sys
from PIL import Image
D2='sim'; T=np.load(D2+'/dc/times.npy'); NM=int((T<=14.4).sum()); W,H=200,204; FW,FH=50,51; KL=2.0; G=2; C=12
o=np.stack([np.load(D2+'/sg/f%02d.npy'%i).astype('f4')[:448,:,2:4] for i in range(NM)]); o=np.stack([[cv2.resize(o[f,...,c],(W,H),interpolation=cv2.INTER_AREA) for c in range(2)] for f in range(NM)])
def flow(a,b):
    A=[np.clip(np.sqrt(np.maximum(q[0],0)/KL)*.6*255+q[1]*.4*255,0,255).astype('u1') for q in (a,b)]; f=cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM); f.setFinestScale(0); v=f.calc(A[0],A[1],None); w=cv2.GaussianBlur(np.maximum(a[1],b[1]),(0,0),4)[...,None]; w=np.clip(w*3,0,1); v=cv2.GaussianBlur(v*w,(0,0),5)/(cv2.GaussianBlur(w,(0,0),5)[...,None]+.05); return v/np.array([W,H])
big=[]; small=[]; FM=.10; sml=lambda q: cv2.resize(q.astype('f4'),(FW,FH),interpolation=cv2.INTER_AREA)
for f in range(NM): big+=[np.sqrt(np.clip(o[f,0]/KL,0,1)),o[f,1]]
for f in range(NM): v=flow(o[f],o[min(f+1,NM-1)]); small+=[np.clip(sml(v[...,i])/FM*.5+128/255,0,1) for i in (0,1)]
z=np.load('front.npz'); q=z['o']; TT=z['t']; Y=z['Y']; NF=len(q); S=q.shape[-1]; FM2=.25; wall=[]; dep=[]
vx=(np.arange(S)+.5)/S*2-1; px=np.sign(vx)*abs(vx)**1.35*.392; vy=(np.arange(S)+.5)/S; py=np.where(vy<.84,.5-vy/.84*.7,-.2-(vy-.84)/.16*.3); PX,PY=np.meshgrid(px,py)
def uv(x,y): u=np.sign(x)*np.minimum(abs(x)/.392,1.3)**(1/1.35)*.5+.5; v=np.where(y>-.2,(.5-y)/.7*.84,.84+(-.2-y)/.3*.16); return u,v
mx=0
for f in range(NF):
    L,A,K,D=q[f]; wall+=[np.sqrt(np.clip((np.minimum(A*.32,.3)+L*1.1)/1.6,0,1)),K]; w=np.clip(K,1e-3,1); D=np.where(K>.05,D,0); bl=lambda a,s: cv2.GaussianBlur(a.astype('f4'),(0,0),s); Df=bl(D*w,3)/(bl(w*(K>.05),3)+1e-4)
    for s in (9,30,90): Df=np.where(K>.05,Df,bl(D*w,s)/(bl(w*(K>.05),s)+1e-4)) if s==9 else np.where(bl((K>.05)*1.,s/3)>.02,Df,bl(D*w,s)/(bl(w*(K>.05),s)+1e-4))
    Df=np.clip(Df,3,256); g=min(f+1,NF-1); dY=(Y[g]-Y[f])*.84; dt=TT[g]-TT[f]; y2=np.maximum(Df+dY,Df*.76); X=PX/.75*Df; Z=(PY+.1)/.75*Df; u,v=uv(X/y2*.75,(Z+6.5*dt)/y2*.75-.1); a,b=uv(PX,PY); fx,fy=u-a,v-b; mx=max(mx,np.percentile(abs(fx),95),np.percentile(abs(fy),95)); small+=[np.clip(sml(k)/FM2*.5+128/255,0,1) for k in (fx,fy)]; dep.append(np.sqrt(sml(Df)/256))
print('wall flow p95 max',mx,'mids',NM,'wall',NF); i0=len(small); small+=dep
sw=C*(W+G); r1=-(-len(big)//C); y1=r1*(H+G); C2=sw//(S+G); r2=-(-len(wall)//C2); y2=y1+r2*(S+G); fc=sw//(FW+G); r3=-(-len(small)//fc); im=np.zeros((y2+r3*(FH+G),sw),'f4'); im[y2:]=128/255
def put(L,C,w,h,y0):
    for i,p in enumerate(L): x,y=(i%C)*(w+G),y0+(i//C)*(h+G); im[y:y+h,x:x+w]=p; im[y+h:y+h+G,x:x+w]=p[-1]; im[y:y+h,x+w:x+w+G]=p[:,-1:]
put(big,C,W,H,0); put(wall,C2,S,S,y1); put(small,fc,FW,FH,y2)
I=Image.fromarray((np.clip(im,0,1)*255+.5).astype('u1')); I.save('dust.png'); I.convert('RGB').save('dust.webp',quality=int(os.environ.get('Q',72)),method=6); print(I.size,os.path.getsize('dust.webp')//1024,'kB')
json.dump(dict(size=I.size,W=W,H=H,G=G,C=C,sh=y2,y1=y1,C2=C2,S=S,FW=FW,FH=FH,fc=fc,NM=NM,NF=NF,id=i0,T=[round(float(q),2) for q in T[:NM]],TW=[round(float(q),2) for q in TT],KL=KL,FM=FM,FM2=FM2),open('dust.json','w'))
