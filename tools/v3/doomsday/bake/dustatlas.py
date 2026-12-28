"""The dust as one sheet of grey pictures: python3 dustatlas.py -> dust.png/.webp, dust.json.  Light and cover, mid street and near, and how it moves from one picture to the next"""
import numpy as np, cv2, json, os
from PIL import Image
D='sim/sg'; T=np.load('sim/dc/times.npy'); N=len(T); W,H=200,204; FW,FH=50,51; KL=2.0; NN=[i for i in range(N) if i>=20]; Y1=.70
o=np.stack([np.load(D+'/f%02d.npy'%i).astype('f4')[:448] for i in range(N)]); o=np.stack([[cv2.resize(o[f,...,c],(W,H),interpolation=cv2.INTER_AREA) for c in range(4)] for f in range(N)])   # N,4,H,W: near light, near cover, mid light, mid cover
print('near max per frame',[round(float(q),2) for q in o[:,1].max((1,2))][15:30])
def flow(a,b):
    A=[np.clip(np.sqrt(np.maximum(q[0],0)/KL)*.6*255+q[1]*.4*255,0,255).astype('u1') for q in (a,b)]; f=cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM); f.setFinestScale(0); v=f.calc(A[0],A[1],None); w=cv2.GaussianBlur(np.maximum(a[1],b[1]),(0,0),4)[...,None]; w=np.clip(w*3,0,1); v=cv2.GaussianBlur(v*w,(0,0),5)/(cv2.GaussianBlur(w,(0,0),5)[...,None]+.05); return v/np.array([W,H])
tiles=[]; idx={}
def add(n,im): idx[n]=len(tiles); tiles.append(im)
lab=[]; big=[]; small=[]
for f in range(N): big+= [('ml%d'%f,np.sqrt(np.clip(o[f,2]/KL,0,1))),('ma%d'%f,o[f,3])]
for f in NN: big+=[('nl%d'%f,np.sqrt(np.clip(o[f,0]/KL,0,1))),('na%d'%f,o[f,1])]
FM=.10; mx=[]
for f in range(N):
    g=min(f+1,N-1); v=flow(o[f,2:4],o[g,2:4]); u=flow(o[f,0:2],o[g,0:2]) if f>=20 else v*0; mx.append((abs(v).max(),abs(u).max()))
    for q in (v[...,0],v[...,1],u[...,0],u[...,1]): small.append(np.clip(cv2.resize(q,(FW,FH),interpolation=cv2.INTER_AREA)/FM*.5+128/255,0,1))
print('flow max',np.array(mx).max(0),'p95',np.percentile(np.array(mx),90,axis=0))
C=12; R=-(-len(big)//C); G=2; sw,sh=C*(W+G),R*(H+G); fc=sw//(FW+G); fr=-(-len(small)//fc); im=np.zeros((sh+fr*(FH+G),sw),'f4'); im[sh:]=128/255
for i,(n,q) in enumerate(big): x,y=(i%C)*(W+G),(i//C)*(H+G); im[y:y+H,x:x+W]=q; im[y+H:y+H+G,x:x+W]=q[-1]; im[y:y+H,x+W:x+W+G]=q[:,-1:]
for i,q in enumerate(small): x,y=(i%fc)*(FW+G),sh+(i//fc)*(FH+G); im[y:y+FH,x:x+FW]=q; im[y+FH:y+FH+G,x:x+FW]=q[-1]; im[y:y+FH,x+FW:x+FW+G]=q[:,-1:]
I=Image.fromarray((np.clip(im,0,1)*255+.5).astype('u1')); I.save('dust.png'); I.convert('RGB').save('dust.webp',quality=72,method=6); print(I.size,len(big),len(small),os.path.getsize('dust.webp'))
json.dump(dict(size=I.size,W=W,H=H,G=G,C=C,sh=sh,FW=FW,FH=FH,fc=fc,N=N,N0=20,T=[round(float(q),2) for q in T],KL=KL,FM=FM,Y1=Y1),open('dust.json','w'))
