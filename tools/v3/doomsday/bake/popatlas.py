"""The burst that takes a ball: python3 popatlas.py a.npz -> pop.webp, pop.json.  Its own light and its cover, one pair a moment"""
import numpy as np, cv2, json, os, sys
from PIL import Image
q=np.load(sys.argv[1]); o=q['o']; T=q['t']; N,_,H,W=o.shape; ppu=W/2.; TW,TH=200,232; HW=.86; cy=1.15; up=1.27   # the window: +-.86 wide, from .73 below the middle to 1.27 above it
x0=W/2-HW*ppu; sc=2*HW*ppu/TW; y0=H-(cy+up)*ppu; G=2; C=10; pick=[i for i in range(N) if T[i]<=2.75]; big=[]
for f in pick:
    c=[cv2.warpAffine(o[f,i].astype('f4'),np.array([[sc,0,x0+.5*sc-.5],[0,sc,y0+.5*sc-.5]]),(TW,TH),flags=cv2.INTER_LINEAR|cv2.WARP_INVERSE_MAP,borderMode=cv2.BORDER_CONSTANT,borderValue=0) for i in range(3)]; e=np.minimum(np.meshgrid(np.r_[np.linspace(0,1,12),np.ones(TW-24),np.linspace(1,0,12)],np.r_[np.linspace(0,1,12),np.ones(TH-24),np.linspace(1,0,12)])[0],1); big+=[np.clip(c[0]/16,0,1)**(1/3),c[2]*e]
R=-(-len(big)//C); im=np.zeros((R*(TH+G),C*(TW+G)),'f4')
for i,p in enumerate(big): x,y=(i%C)*(TW+G),(i//C)*(TH+G); im[y:y+TH,x:x+TW]=p
I=Image.fromarray((np.clip(im,0,1)*255+.5).astype('u1')); I.save('pop.png'); I.convert('RGB').save('pop.webp',quality=76,method=6); print(I.size,len(pick),os.path.getsize('pop.webp')//1024,'kB'); json.dump(dict(W=TW,H=TH,G=G,C=C,T=[round(float(T[f]),3) for f in pick],hw=HW,up=up),open('pop.json','w'))
